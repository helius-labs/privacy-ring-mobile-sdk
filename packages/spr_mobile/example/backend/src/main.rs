//! A devnet integration example, not a production sponsorship service.
use axum::{
    body::Bytes,
    extract::{DefaultBodyLimit, Path, State},
    http::{HeaderMap, Method, StatusCode, Uri},
    response::{IntoResponse, Response},
    routing::{get, post},
    Json, Router,
};
use base64::{engine::general_purpose::STANDARD, Engine};
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use solana_keypair::Keypair;
use solana_message::VersionedMessage;
use solana_pubkey::Pubkey;
use solana_signer::Signer;
use spr_client::{compile_message, rpc::sign_transaction, ComputeBudgetConfig};
use spr_interface::{
    instruction::{tag, CreateCacheData, MergeTransactIxData},
    pda,
};
use spr_program::instruction::{CacheWriteAccounts, CloseCache, CreateCache, MergeTransact};
use spr_user_registry_interface::user_record_pda;
use spr_wallet::CacheTarget;
use std::{
    collections::BTreeMap,
    path::PathBuf,
    str::FromStr,
    sync::Arc,
    time::{Duration, SystemTime, UNIX_EPOCH},
};
use subtle::ConstantTimeEq;
use tokio::sync::{Mutex, Semaphore};

type Result<T> = std::result::Result<T, Failure>;
struct Failure(StatusCode, &'static str);
impl IntoResponse for Failure {
    fn into_response(self) -> Response {
        (self.0, Json(json!({"error": self.1}))).into_response()
    }
}
fn bad(message: &'static str) -> Failure {
    Failure(StatusCode::BAD_REQUEST, message)
}
/// A fault of this server, not of the request.
fn failed(message: &'static str) -> Failure {
    Failure(StatusCode::INTERNAL_SERVER_ERROR, message)
}
fn unavailable() -> Failure {
    Failure(
        StatusCode::BAD_GATEWAY,
        "upstream request failed; reconcile submission before retrying",
    )
}
fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_secs() as i64
}

struct App {
    token: String,
    sponsor: Keypair,
    prover: reqwest::Url,
    /// Sent upstream to the prover as its bearer token.
    prover_token: Option<String>,
    rpc_url: String,
    http: reqwest::Client,
    /// Locked for each read-modify-write of a run.
    journal: Mutex<Journal>,
    /// Synchronous proofs in flight.
    proving: Semaphore,
}
/// The runs, one file each.
struct Journal {
    dir: PathBuf,
}
#[derive(Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct Run {
    id: String,
    owner: String,
    target: CacheTarget,
    slots: u8,
    submissions: BTreeMap<u8, Submission>,
}
#[derive(Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct Submission {
    message: String,
    transaction: String,
    signature: String,
    /// No later than the last block height its blockhash is valid at.
    last_valid_block_height: u64,
}
/// What the chain says of a signed transaction.
enum Fate {
    Landed,
    /// It ran and failed with this error.
    Failed(String),
    /// Its blockhash is gone and it never landed: it never will.
    Expired,
    /// It may still land.
    Pending,
}
/// For how many blocks a blockhash is valid.
const BLOCKHASH_BLOCKS: u64 = 150;
#[derive(Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
struct StartRun {
    owner: String,
    tree_id: u16,
    slots: u8,
}
#[derive(Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
struct Relay {
    slot: u8,
    message: String,
}

impl Journal {
    fn path(&self, id: &str) -> Result<PathBuf> {
        if id.len() != 16 || !id.bytes().all(|c| c.is_ascii_hexdigit()) {
            return Err(bad("invalid run id"));
        }
        Ok(self.dir.join(format!("{id}.json")))
    }
    fn load(&self, id: &str) -> Result<Run> {
        let bytes = std::fs::read(self.path(id)?)
            .map_err(|_| Failure(StatusCode::NOT_FOUND, "run not found"))?;
        serde_json::from_slice(&bytes).map_err(|_| failed("invalid run journal"))
    }
    fn save(&self, run: &Run) -> Result<()> {
        use std::io::Write;
        let path = self.path(&run.id)?;
        let temporary = path.with_extension("tmp");
        let mut options = std::fs::OpenOptions::new();
        options.write(true).create(true).truncate(true);
        #[cfg(unix)]
        {
            use std::os::unix::fs::OpenOptionsExt;
            options.mode(0o600);
        }
        let mut file = options
            .open(&temporary)
            .map_err(|_| failed("cannot persist run"))?;
        file.write_all(&serde_json::to_vec(run).map_err(|_| failed("cannot encode run"))?)
            .map_err(|_| failed("cannot persist run"))?;
        file.sync_all().map_err(|_| failed("cannot sync run"))?;
        std::fs::rename(temporary, path).map_err(|_| failed("cannot commit run"))?;
        std::fs::File::open(&self.dir)
            .and_then(|d| d.sync_all())
            .map_err(|_| failed("cannot sync journal"))?;
        Ok(())
    }
    fn count(&self) -> Result<usize> {
        Ok(std::fs::read_dir(&self.dir)
            .map_err(|_| failed("cannot read journal"))?
            .count())
    }
}

impl App {
    fn authorize(&self, headers: &HeaderMap) -> Result<()> {
        let supplied = headers
            .get("x-sf-auth")
            .and_then(|v| v.to_str().ok())
            .unwrap_or("");
        // Demo shared bearer token; production must bind runs to authenticated users.
        if !bool::from(supplied.as_bytes().ct_eq(self.token.as_bytes())) {
            return Err(Failure(StatusCode::UNAUTHORIZED, "invalid x-sf-auth"));
        }
        Ok(())
    }
    async fn rpc(&self, method: &str, params: Value) -> Result<Value> {
        self.rpc_answer(method, params)
            .await?
            .map_err(|_| unavailable())
    }
    async fn block_height(&self, commitment: &str) -> Result<u64> {
        self.rpc("getBlockHeight", json!([{"commitment": commitment}]))
            .await?
            .as_u64()
            .ok_or_else(unavailable)
    }
    async fn fate(&self, submission: &Submission) -> Result<Fate> {
        // The height first: a transaction that lands meanwhile has a status.
        let height = self.block_height("finalized").await?;
        let statuses = self
            .rpc(
                "getSignatureStatuses",
                json!([[submission.signature], {"searchTransactionHistory":true}]),
            )
            .await?;
        let status = &statuses["value"][0];
        Ok(if status.is_null() {
            if height > submission.last_valid_block_height {
                Fate::Expired
            } else {
                Fate::Pending
            }
        } else if status["err"].is_null() {
            Fate::Landed
        } else {
            Fate::Failed(status["err"].to_string())
        })
    }
    /// The RPC's result, or the message of the error it answered with.
    async fn rpc_answer(
        &self,
        method: &str,
        params: Value,
    ) -> Result<std::result::Result<Value, String>> {
        let answer: Value = self
            .http
            .post(&self.rpc_url)
            .timeout(Duration::from_secs(30))
            .json(&json!({"jsonrpc":"2.0","id":1,"method":method,"params":params}))
            .send()
            .await
            .map_err(|_| unavailable())?
            .error_for_status()
            .map_err(|_| unavailable())?
            .json()
            .await
            .map_err(|_| unavailable())?;
        if let Some(error) = answer.get("error") {
            return Ok(Err(error["message"].as_str().unwrap_or("").to_owned()));
        }
        answer
            .get("result")
            .cloned()
            .map(Ok)
            .ok_or_else(unavailable)
    }
}

async fn start(
    State(app): State<Arc<App>>,
    headers: HeaderMap,
    Json(request): Json<StartRun>,
) -> Result<Json<Run>> {
    app.authorize(&headers)?;
    Pubkey::from_str(&request.owner).map_err(|_| bad("invalid owner"))?;
    if request.slots == 0 || request.slots > 4 {
        return Err(bad("example supports one to four merge slots"));
    }
    let journal = app.journal.lock().await;
    if journal.count()? >= 128 {
        return Err(Failure(
            StatusCode::TOO_MANY_REQUESTS,
            "example run quota reached",
        ));
    }
    let nonce = rand::random::<u64>() >> 1;
    let run = Run {
        id: format!("{nonce:016x}"),
        owner: request.owner,
        slots: request.slots,
        target: CacheTarget {
            sponsor: app.sponsor.pubkey().to_string(),
            nonce,
            tree_id: request.tree_id,
            expires_at: now() + 600,
            slot: 0,
            max_priority_fee_lamports: 10_000,
            compute_unit_limit: 400_000,
        },
        submissions: BTreeMap::new(),
    };
    journal.save(&run)?;
    Ok(Json(run))
}

/// Reconstruct the only permitted message from trusted run terms and decoded
/// merge data, then require byte equality. This rejects extra instructions,
/// accounts, signers, altered privileges, version changes and header changes.
fn validate(run: &Run, slot: u8, bytes: &[u8]) -> Result<VersionedMessage> {
    if bytes.len() + 65 > 4096 || slot >= run.slots || now() >= run.target.expires_at {
        return Err(bad("run expired or transaction outside limits"));
    }
    let message: VersionedMessage =
        wincode::deserialize_exact(bytes).map_err(|_| bad("invalid message"))?;
    let VersionedMessage::V1(v1) = &message else {
        return Err(bad("expected v1 message"));
    };
    if v1.instructions.len() != 2 || v1.instructions[1].data.first() != Some(&tag::MERGE_TRANSACT) {
        return Err(bad("expected exactly CreateCache and MergeTransact"));
    }
    let data = MergeTransactIxData::deserialize(&v1.instructions[1].data[1..])
        .map_err(|_| bad("invalid merge data"))?;
    if data.cache_slot != Some(slot)
        || data.expiry_unix_ts <= now() as u64
        || data.expiry_unix_ts > run.target.expires_at as u64
        || !(2..=50).contains(&data.nullifiers.len())
    {
        return Err(bad("merge does not match run slot, expiry or input limit"));
    }
    let fee = v1.config.priority_fee.unwrap_or(0);
    if fee > run.target.max_priority_fee_lamports {
        return Err(bad("priority fee exceeds run limit"));
    }
    let payer = Pubkey::from_str(&run.target.sponsor).map_err(|_| bad("invalid sponsor"))?;
    let owner = Pubkey::from_str(&run.owner).map_err(|_| bad("invalid owner"))?;
    let create = CreateCache {
        payer,
        data: CreateCacheData {
            write_authority: payer,
            nonce: run.target.nonce,
            tree_id: run.target.tree_id,
            expires_at: run.target.expires_at,
        },
    };
    let merge = MergeTransact {
        input_tree: pda::tree(run.target.tree_id),
        output_tree: pda::tree(run.target.tree_id),
        payer,
        user_record: user_record_pda(&owner).0,
        data,
        cache: Some(CacheWriteAccounts {
            cache: create.cache(),
            writer: payer,
        }),
    };
    let canonical = compile_message(
        &payer,
        &[create.instruction(), merge.instruction()],
        *message.recent_blockhash(),
        ComputeBudgetConfig::new(run.target.compute_unit_limit).with_priority_fee(fee),
    )
    .map_err(|_| bad("cannot compile merge"))?;
    if canonical.serialize() != bytes {
        return Err(bad("message differs from allowed sponsored transaction"));
    }
    Ok(message)
}

async fn relay(
    State(app): State<Arc<App>>,
    Path(id): Path<String>,
    headers: HeaderMap,
    Json(request): Json<Relay>,
) -> Result<Json<Value>> {
    app.authorize(&headers)?;
    let bytes = STANDARD
        .decode(&request.message)
        .map_err(|_| bad("invalid message base64"))?;
    let submission = {
        let journal = app.journal.lock().await;
        let mut run = journal.load(&id)?;
        let previous = run.submissions.get(&request.slot);
        if let Some(same) = previous.filter(|previous| previous.message == request.message) {
            same.clone()
        } else {
            // Other bytes take a slot only once its transaction cannot.
            if let Some(previous) = previous {
                if !matches!(app.fate(previous).await?, Fate::Failed(_) | Fate::Expired) {
                    return Err(Failure(
                        StatusCode::CONFLICT,
                        "slot already submitted; reconcile its signature",
                    ));
                }
            }
            let message = validate(&run, request.slot, &bytes)?;
            if run.target.sponsor != app.sponsor.pubkey().to_string() {
                return Err(bad("run sponsor changed"));
            }
            let tx = sign_transaction(message, &[&app.sponsor])
                .map_err(|_| failed("cannot sign merge"))?;
            let submission = Submission {
                last_valid_block_height: app.block_height("confirmed").await? + BLOCKHASH_BLOCKS,
                message: request.message,
                signature: tx.signatures[0].to_string(),
                transaction: STANDARD.encode(
                    wincode::serialize(&tx).map_err(|_| failed("cannot serialize transaction"))?,
                ),
            };
            run.submissions.insert(request.slot, submission.clone());
            journal.save(&run)?; // Durable BEFORE the first network submission.
            submission
        }
    };
    // A retry submits identical signed bytes, never signs a replacement.
    let params = json!([submission.transaction, {
        "encoding":"base64","preflightCommitment":"confirmed","maxRetries":0
    }]);
    let (outcome, reason) = match app.rpc_answer("sendTransaction", params).await {
        Ok(Ok(_)) => ("submitted", None),
        // Refused now; an earlier send of the same bytes may have landed.
        Ok(Err(refusal)) => match app.fate(&submission).await {
            Ok(Fate::Landed) => ("submitted", None),
            Ok(Fate::Failed(error)) => ("failed", Some(error)),
            Ok(Fate::Expired) => ("expired", None),
            Ok(Fate::Pending) => ("rejected", Some(refusal)),
            Err(_) => ("unknown", None),
        },
        Err(_) => ("unknown", None),
    };
    Ok(Json(
        json!({"signature": submission.signature, "outcome": outcome, "reason": reason}),
    ))
}

async fn status(
    State(app): State<Arc<App>>,
    Path(id): Path<String>,
    headers: HeaderMap,
) -> Result<Json<Value>> {
    app.authorize(&headers)?;
    let run = app.journal.lock().await.load(&id)?;
    let signatures: Vec<_> = run.submissions.values().map(|s| &s.signature).collect();
    let statuses = app
        .rpc(
            "getSignatureStatuses",
            json!([signatures, {"searchTransactionHistory":true}]),
        )
        .await?;
    Ok(Json(json!({"run":run,"statuses":statuses})))
}

async fn close(
    State(app): State<Arc<App>>,
    Path(id): Path<String>,
    headers: HeaderMap,
) -> Result<Json<Value>> {
    app.authorize(&headers)?;
    let run = app.journal.lock().await.load(&id)?;
    // Never invalidate an in-flight final payment. Example cleanup is after
    // expiry; funds remain spendable through the normal indexed tree path.
    if now() < run.target.expires_at {
        return Err(bad("cleanup is allowed only after cache expiry"));
    }
    let payer = app.sponsor.pubkey();
    if run.target.sponsor != payer.to_string() {
        return Err(bad("run sponsor changed"));
    }
    // A merge that lands after the close would create the cache again.
    for submission in run.submissions.values() {
        if matches!(app.fate(submission).await?, Fate::Pending) {
            return Err(Failure(
                StatusCode::CONFLICT,
                "a merge of the run may still land",
            ));
        }
    }
    let cache = pda::cache(&payer, run.target.nonce).0;
    // No merge created it, or an earlier call closed it.
    let account = app
        .rpc(
            "getAccountInfo",
            json!([cache.to_string(), {"commitment":"confirmed","encoding":"base64"}]),
        )
        .await?;
    if account["value"].is_null() {
        return Ok(Json(json!({"signature": null})));
    }
    let block = app
        .rpc("getLatestBlockhash", json!([{"commitment":"confirmed"}]))
        .await?;
    let hash = block["value"]["blockhash"]
        .as_str()
        .ok_or_else(unavailable)?
        .parse()
        .map_err(|_| unavailable())?;
    let ix = CloseCache {
        cache,
        rent_recipient: payer,
        writer: None,
    }
    .instruction();
    let message = compile_message(&payer, &[ix], hash, ComputeBudgetConfig::new(200_000))
        .map_err(|_| bad("cannot build cleanup"))?;
    let tx =
        sign_transaction(message, &[&app.sponsor]).map_err(|_| failed("cannot sign cleanup"))?;
    let encoded =
        STANDARD.encode(wincode::serialize(&tx).map_err(|_| failed("cannot encode cleanup"))?);
    app.rpc(
        "sendTransaction",
        json!([encoded, {"encoding":"base64","skipPreflight":false}]),
    )
    .await?;
    Ok(Json(json!({"signature":tx.signatures[0].to_string()})))
}

async fn proxy(
    State(app): State<Arc<App>>,
    headers: HeaderMap,
    method: Method,
    uri: Uri,
    body: Bytes,
) -> Result<Response> {
    app.authorize(&headers)?;
    let route = uri
        .path()
        .strip_prefix("/v1/spr")
        .ok_or_else(|| bad("invalid proxy route"))?;
    let attestation = method == Method::GET && route == "/attestation";
    let prove_route = |path: &str| {
        path.strip_prefix("/prove/").is_some_and(|key| {
            !key.is_empty() && key.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
        })
    };
    let prove = method == Method::POST && prove_route(route);
    let status = method == Method::GET && route.strip_suffix("/status").is_some_and(prove_route);
    if !attestation && !prove && !status {
        return Err(Failure(
            StatusCode::NOT_FOUND,
            "only attestation, proof and proof status routes are exposed",
        ));
    }
    let header_true = |name| headers.get(name).and_then(|v| v.to_str().ok()) == Some("true");
    if prove || status {
        if !headers.contains_key("spr-tee") || !headers.contains_key("spr-tee-enc") {
            return Err(bad("encrypted TEE request required"));
        }
        if prove
            && (headers.get("content-type").and_then(|v| v.to_str().ok())
                != Some("application/octet-stream")
                || body.is_empty()
                || !(header_true("x-sync") ^ header_true("x-async"))
                || (headers.contains_key("x-sync") && headers.contains_key("x-async")))
        {
            return Err(bad(
                "encrypted proof request requires exactly one delivery mode",
            ));
        }
        if status {
            // Inspect without rebuilding the original query: TEE binds its
            // exact encoding as well as the method and relative route.
            let parsed = reqwest::Url::parse(&format!("https://proxy.invalid{uri}"))
                .map_err(|_| bad("invalid status query"))?;
            let query: Vec<_> = parsed.query_pairs().collect();
            if query.len() != 1
                || query[0].0 != "jobId"
                || query[0].1.is_empty()
                || !headers.contains_key("spr-tee-ciphertext")
                || !body.is_empty()
                || headers.contains_key("x-sync")
                || headers.contains_key("x-async")
            {
                return Err(bad("encrypted status request with one jobId required"));
            }
        }
    }
    // Queued proofs, their status polls and the attestation are short: only
    // a proof answered in its own response holds a place.
    let _permit = (prove && header_true("x-sync"))
        .then(|| app.proving.try_acquire())
        .transpose()
        .map_err(|_| Failure(StatusCode::TOO_MANY_REQUESTS, "example proxy is busy"))?;
    let mut upstream = app.prover.clone();
    upstream.set_path(&format!(
        "{}{}",
        app.prover.path().trim_end_matches('/'),
        route
    ));
    upstream.set_query(uri.query());
    let mut request = app.http.request(method, upstream);
    if status {
        request = request.timeout(Duration::from_secs(30));
    }
    for name in [
        "content-type",
        "x-sync",
        "x-async",
        "spr-tee",
        "spr-tee-enc",
        "spr-tee-ciphertext",
    ] {
        if let Some(value) = headers.get(name) {
            request = request.header(name, value);
        }
    }
    // Optional upstream credentials stay server-side and do not alter the
    // method/path/query authenticated by TEE encryption.
    if let Some(token) = &app.prover_token {
        request = request.bearer_auth(token);
    }
    let mut answer = request.body(body).send().await.map_err(|_| unavailable())?;
    let response_headers = answer.headers().clone();
    let mut bytes = Vec::new();
    while let Some(chunk) = answer.chunk().await.map_err(|_| unavailable())? {
        if bytes.len() + chunk.len() > 8 * 1024 * 1024 {
            return Err(unavailable());
        }
        bytes.extend_from_slice(&chunk);
    }
    let mut response = (answer.status(), bytes).into_response();
    for name in [
        "content-type",
        "spr-tee",
        "spr-tee-enc",
        "spr-tee-ciphertext",
        "retry-after",
    ] {
        if let Some(value) = response_headers.get(name) {
            response.headers_mut().insert(name, value.clone());
        }
    }
    Ok(response)
}

#[tokio::main]
async fn main() -> std::result::Result<(), Box<dyn std::error::Error>> {
    let token = std::env::var("SF_AUTH_TOKEN")?;
    if token.len() < 16 {
        return Err("SF_AUTH_TOKEN must contain at least 16 characters".into());
    }
    let key: Vec<u8> = serde_json::from_slice(&std::fs::read(std::env::var("SPONSOR_KEYPAIR")?)?)?;
    let sponsor = Keypair::try_from(key.as_slice())?;
    let prover = reqwest::Url::parse(&std::env::var("PROVER_URL")?)?;
    if prover.scheme() != "https"
        || prover.query().is_some()
        || prover.fragment().is_some()
        || !prover.username().is_empty()
        || prover.password().is_some()
    {
        return Err("PROVER_URL must be HTTPS without credentials, query or fragment".into());
    }
    let journal =
        PathBuf::from(std::env::var("RUN_DIR").unwrap_or_else(|_| ".example-runs".into()));
    std::fs::create_dir_all(&journal)?;
    let app = Arc::new(App {
        token,
        sponsor,
        prover,
        prover_token: std::env::var("PROVER_BEARER_TOKEN").ok(),
        rpc_url: std::env::var("RPC_URL")?,
        journal: Mutex::new(Journal { dir: journal }),
        proving: Semaphore::new(4),
        http: reqwest::Client::builder()
            .redirect(reqwest::redirect::Policy::none())
            .timeout(Duration::from_secs(600))
            .build()?,
    });
    let routes = Router::new()
        .route("/runs", post(start))
        .route("/runs/{id}", get(status))
        .route("/runs/{id}/merges", post(relay))
        .route("/runs/{id}/close", post(close))
        .route("/v1/spr/{*path}", get(proxy).post(proxy))
        .layer(DefaultBodyLimit::max(2 * 1024 * 1024))
        .with_state(app);
    let address = std::env::var("LISTEN_ADDR").unwrap_or_else(|_| "127.0.0.1:8788".into());
    let listener = tokio::net::TcpListener::bind(&address).await?;
    println!("Example proxy/relayer listening on {address}");
    axum::serve(listener, routes).await?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use spr_interface::instruction::instruction_data::merge_transact::{
        MergeOutputEncryption, MergeProof,
    };

    fn fixture() -> (Run, VersionedMessage) {
        fixture_of(Keypair::new().pubkey(), [0; 32], now())
    }
    /// A run `payer` sponsors from `at` and the merge of its first slot under
    /// `blockhash`.
    pub(crate) fn fixture_of(
        payer: Pubkey,
        blockhash: [u8; 32],
        at: i64,
    ) -> (Run, VersionedMessage) {
        let owner = Pubkey::new_from_array([7; 32]);
        let run = Run {
            id: "0000000000000001".into(),
            owner: owner.to_string(),
            slots: 2,
            target: CacheTarget {
                sponsor: payer.to_string(),
                nonce: 1,
                tree_id: 0,
                expires_at: at + 600,
                slot: 0,
                max_priority_fee_lamports: 5_000,
                compute_unit_limit: 400_000,
            },
            submissions: BTreeMap::new(),
        };
        let create = CreateCache {
            payer,
            data: CreateCacheData {
                write_authority: payer,
                nonce: 1,
                tree_id: 0,
                expires_at: run.target.expires_at,
            },
        };
        let merge = MergeTransact {
            input_tree: pda::tree(0),
            output_tree: pda::tree(0),
            payer,
            user_record: user_record_pda(&owner).0,
            cache: Some(CacheWriteAccounts {
                cache: create.cache(),
                writer: payer,
            }),
            data: MergeTransactIxData {
                attestation: None,
                expiry_unix_ts: (at + 300) as u64,
                proof: MergeProof::zeroed(),
                output_utxo_hash: [1; 32],
                output_encryption: MergeOutputEncryption::PoseidonCtrV1 {
                    salt: [0; 16],
                    ciphertext: [[0; 32]; 3],
                },
                private_tx_hash: [0; 32],
                nullifiers: vec![[1; 32], [2; 32]],
                utxo_tree_root_index: 0,
                nullifier_tree_root_index: 0,
                cache_slot: Some(0),
            },
        };
        let message = compile_message(
            &payer,
            &[create.instruction(), merge.instruction()],
            blockhash.into(),
            ComputeBudgetConfig::new(400_000).with_priority_fee(5_000),
        )
        .unwrap();
        (run, message)
    }
    #[test]
    fn accepts_only_exact_run_transaction() {
        let (run, message) = fixture();
        assert!(validate(&run, 0, &message.serialize()).is_ok());
        assert!(validate(&run, 1, &message.serialize()).is_err());
        let mut other = run.clone();
        other.owner = Keypair::new().pubkey().to_string();
        assert!(validate(&other, 0, &message.serialize()).is_err());
        other = run.clone();
        other.target.nonce += 1;
        assert!(validate(&other, 0, &message.serialize()).is_err());
        for change in 0..4 {
            let mut altered = message.clone();
            let VersionedMessage::V1(v1) = &mut altered else {
                unreachable!()
            };
            match change {
                0 => v1.config.priority_fee = Some(5_001),
                1 => v1.instructions.push(v1.instructions[0].clone()),
                2 => v1.account_keys[0] = Keypair::new().pubkey(),
                _ => v1.config.compute_unit_limit = Some(1_400_000),
            }
            assert!(validate(&run, 0, &altered.serialize()).is_err());
        }
    }
    #[test]
    fn rejects_expired_or_malformed_runs_and_messages() {
        let (mut run, message) = fixture();
        run.target.expires_at = now() - 1;
        assert!(validate(&run, 0, &message.serialize()).is_err());
        assert!(validate(&run, 0, &[0; 40]).is_err());
        assert!(validate(&run, 0, &[0; 4096]).is_err());
    }
}

#[cfg(test)]
mod http_tests {
    use super::*;
    use axum::body::to_bytes;

    /// An RPC that answers each method with what `answers` holds for it, and
    /// an app over it with an empty journal.
    async fn app_over_rpc() -> (Arc<App>, Arc<std::sync::Mutex<Value>>) {
        let answers = Arc::new(std::sync::Mutex::new(json!({})));
        let upstream = Router::new().route(
            "/",
            post({
                let answers = answers.clone();
                move |Json(request): Json<Value>| async move {
                    let answer =
                        answers.lock().unwrap()[request["method"].as_str().unwrap()].clone();
                    Json(answer)
                }
            }),
        );
        let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
        let rpc_url = format!("http://{}", listener.local_addr().unwrap());
        tokio::spawn(async move { axum::serve(listener, upstream).await.unwrap() });
        let dir = std::env::temp_dir().join(format!("relay-{:016x}", rand::random::<u64>()));
        std::fs::create_dir(&dir).unwrap();
        let app = App {
            token: "token".into(),
            sponsor: Keypair::new(),
            prover: "https://prover.invalid".parse().unwrap(),
            prover_token: None,
            rpc_url,
            http: reqwest::Client::new(),
            journal: Mutex::new(Journal { dir }),
            proving: Semaphore::new(1),
        };
        (Arc::new(app), answers)
    }

    /// A relay says what became of the slot's transaction, and signs other
    /// bytes for the slot only once that transaction cannot take effect.
    #[tokio::test]
    async fn a_relay_reports_the_fate_of_the_slots_transaction() {
        let (app, answers) = app_over_rpc().await;
        let at = now();
        let merge = |blockhash: [u8; 32]| tests::fixture_of(app.sponsor.pubkey(), blockhash, at);
        let (run, first) = merge([1; 32]);
        app.journal.lock().await.save(&run).ok().unwrap();
        let relay = |message: &VersionedMessage| {
            let headers =
                HeaderMap::from_iter([("x-sf-auth".parse().unwrap(), "token".parse().unwrap())]);
            let request = Relay {
                slot: 0,
                message: STANDARD.encode(message.serialize()),
            };
            let relayed = relay(
                State(app.clone()),
                Path(run.id.clone()),
                headers,
                Json(request),
            );
            async move {
                relayed
                    .await
                    .map(|Json(answer)| answer)
                    .map_err(|failure| failure.0)
            }
        };
        let rpc = |height: u64, sent: Value, status: Value| {
            *answers.lock().unwrap() = json!({
                "getBlockHeight": {"result": height},
                "sendTransaction": sent,
                "getSignatureStatuses": {"result": {"value": [status]}},
            });
        };
        let refused = json!({"error": {"code": -32002, "message": "Blockhash not found"}});
        let outcome = |answer: Value| (answer["outcome"].clone(), answer["reason"].clone());

        rpc(100, json!({"result": "signature"}), Value::Null);
        let sent = relay(&first).await.unwrap();
        assert_eq!(outcome(sent.clone()), (json!("submitted"), Value::Null));

        rpc(100 + BLOCKHASH_BLOCKS, refused.clone(), Value::Null);
        let again = relay(&first).await.unwrap();
        assert_eq!(again["signature"], sent["signature"]);
        assert_eq!(
            outcome(again),
            (json!("rejected"), json!("Blockhash not found"))
        );
        let (_, second) = merge([2; 32]);
        assert_eq!(relay(&second).await.err(), Some(StatusCode::CONFLICT));

        rpc(100, refused.clone(), json!({"err": null}));
        assert_eq!(
            outcome(relay(&first).await.unwrap()),
            (json!("submitted"), Value::Null)
        );
        assert_eq!(relay(&second).await.err(), Some(StatusCode::CONFLICT));

        rpc(
            100,
            refused.clone(),
            json!({"err": {"InstructionError": [1, "Custom"]}}),
        );
        let failed = outcome(relay(&first).await.unwrap());
        assert_eq!(failed.0, json!("failed"));
        assert!(failed.1.as_str().unwrap().contains("InstructionError"));

        rpc(101 + BLOCKHASH_BLOCKS, refused.clone(), Value::Null);
        assert_eq!(
            outcome(relay(&first).await.unwrap()),
            (json!("expired"), Value::Null)
        );

        *answers.lock().unwrap() = json!({"sendTransaction": refused});
        assert_eq!(
            outcome(relay(&first).await.unwrap()),
            (json!("unknown"), Value::Null)
        );
        *answers.lock().unwrap() = json!({});
        assert_eq!(
            outcome(relay(&first).await.unwrap()),
            (json!("unknown"), Value::Null)
        );

        // The expired transaction gives its slot to the same merge, signed again.
        rpc(
            101 + BLOCKHASH_BLOCKS,
            json!({"result": "signature"}),
            Value::Null,
        );
        let replaced = relay(&second).await.unwrap();
        assert_ne!(replaced["signature"], sent["signature"]);
        assert_eq!(outcome(replaced), (json!("submitted"), Value::Null));
        assert_eq!(relay(&first).await.err(), Some(StatusCode::CONFLICT));
    }

    /// A cache is closed after its run expired, once no merge of the run can
    /// still land, and only when there is one.
    #[tokio::test]
    async fn a_cache_is_closed_once_no_merge_of_its_run_can_land() {
        let (app, answers) = app_over_rpc().await;
        let headers =
            || HeaderMap::from_iter([("x-sf-auth".parse().unwrap(), "token".parse().unwrap())]);
        let closed = |run: &Run| {
            let closing = close(State(app.clone()), Path(run.id.clone()), headers());
            async move {
                closing
                    .await
                    .map(|Json(answer)| answer["signature"].clone())
                    .map_err(|failure| failure.0)
            }
        };
        let rpc = |height: u64, cache: Value| {
            *answers.lock().unwrap() = json!({
                "getBlockHeight": {"result": height},
                "getSignatureStatuses": {"result": {"value": [null]}},
                "getAccountInfo": {"result": {"value": cache}},
                "getLatestBlockhash": {"result": {"value": {
                    "blockhash": "11111111111111111111111111111111"
                }}},
                "sendTransaction": {"result": "signature"},
            });
        };
        let save = |at: i64| {
            let (mut run, _) = tests::fixture_of(app.sponsor.pubkey(), [1; 32], at);
            let sent = Submission {
                message: String::new(),
                transaction: String::new(),
                signature: String::new(),
                last_valid_block_height: 100,
            };
            run.submissions.insert(0, sent);
            let app = app.clone();
            async move {
                app.journal.lock().await.save(&run).ok().unwrap();
                run
            }
        };
        rpc(101, Value::Null);
        let live = save(now()).await;
        assert_eq!(closed(&live).await, Err(StatusCode::BAD_REQUEST));
        let expired = save(now() - 601).await;

        rpc(100, json!({"lamports": 1}));
        assert_eq!(closed(&expired).await, Err(StatusCode::CONFLICT));
        rpc(101, Value::Null);
        assert_eq!(closed(&expired).await, Ok(Value::Null));
        rpc(101, json!({"lamports": 1}));
        assert!(closed(&expired).await.unwrap().is_string());
    }

    /// A relay tells a send the RPC refused from one it did not answer.
    #[tokio::test]
    async fn an_rpc_error_is_an_answer_with_its_message() {
        let upstream = Router::new().route(
            "/",
            post(|| async {
                Json(json!({"jsonrpc": "2.0", "id": 1, "error": {
                    "code": -32002, "message": "Blockhash not found"
                }}))
            }),
        );
        let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
        let address = listener.local_addr().unwrap();
        let task = tokio::spawn(async move {
            axum::serve(listener, upstream).await.unwrap();
        });
        let app = App {
            token: "token".into(),
            sponsor: Keypair::new(),
            prover: "https://prover.invalid".parse().unwrap(),
            prover_token: None,
            rpc_url: format!("http://{address}"),
            http: reqwest::Client::new(),
            journal: Mutex::new(Journal {
                dir: PathBuf::new(),
            }),
            proving: Semaphore::new(1),
        };
        let answer = app.rpc_answer("sendTransaction", json!([])).await;
        assert_eq!(answer.ok(), Some(Err("Blockhash not found".to_owned())));
        assert!(app.rpc("sendTransaction", json!([])).await.is_err());
        task.abort();
    }

    #[tokio::test]
    async fn queued_tee_jobs_preserve_encryption_delivery_and_exact_status_query() {
        use spr_prover_tee::{seal_response, EncryptedRequest, ProverKeyPair};
        use std::sync::atomic::{AtomicUsize, Ordering};
        let fixture = Arc::new(ProverKeyPair::<[u8; 32]>::derive(&[42; 32]));
        let key = *fixture.public_key();
        let polls = Arc::new(AtomicUsize::new(0));
        let upstream = Router::new().route(
            "/{*path}",
            get({
                let fixture = fixture.clone();
                let polls = polls.clone();
                move |uri: Uri, headers: HeaderMap, body: Bytes| {
                    let fixture = fixture.clone();
                    let polls = polls.clone();
                    async move {
                        assert_eq!(uri.to_string(), "/prove/merge_24_1/status?jobId=job%2F1");
                        assert!(headers.get("x-sf-auth").is_none());
                        assert!(headers.get("x-sync").is_none());
                        assert!(headers.get("x-async").is_none());
                        assert!(body.is_empty());
                        let opened = fixture
                            .open(
                                "GET",
                                &uri.to_string(),
                                &hex::decode(headers["spr-tee-enc"].to_str().unwrap()).unwrap(),
                                &hex::decode(headers["spr-tee-ciphertext"].to_str().unwrap())
                                    .unwrap(),
                            )
                            .unwrap();
                        assert!(opened.plaintext.is_empty());
                        let response = match polls.fetch_add(1, Ordering::Relaxed) {
                            0 => json!({"status":"processing"}),
                            1 => json!({"status":"completed","result":{"opaqueProof":"test"}}),
                            _ => json!({"status":"failed","error":"test failure"}),
                        };
                        (
                            [("spr-tee", "v1")],
                            seal_response(
                                &opened.response_key,
                                200,
                                &serde_json::to_vec(&response).unwrap(),
                            )
                            .unwrap(),
                        )
                    }
                }
            })
            .post(move |uri: Uri, headers: HeaderMap, body: Bytes| {
                let fixture = fixture.clone();
                async move {
                    assert_eq!(uri.path(), "/prove/merge_24_1");
                    assert_eq!(headers["x-async"], "true");
                    assert!(headers.get("x-sync").is_none());
                    assert!(headers.get("x-sf-auth").is_none());
                    let opened = fixture
                        .open(
                            "POST",
                            &uri.to_string(),
                            &hex::decode(headers["spr-tee-enc"].to_str().unwrap()).unwrap(),
                            &body,
                        )
                        .unwrap();
                    assert_eq!(opened.plaintext, b"private witness");
                    (
                        StatusCode::ACCEPTED,
                        [("spr-tee", "v1")],
                        seal_response(
                            &opened.response_key,
                            202,
                            br#"{"jobId":"job/1","status":"queued"}"#,
                        )
                        .unwrap(),
                    )
                }
            }),
        );
        let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
        let address = listener.local_addr().unwrap();
        let task = tokio::spawn(async move {
            axum::serve(listener, upstream).await.unwrap();
        });
        let app = Arc::new(App {
            token: "token".into(),
            sponsor: Keypair::new(),
            prover: format!("http://{address}").parse().unwrap(),
            prover_token: None,
            rpc_url: String::new(),
            http: reqwest::Client::new(),
            journal: Mutex::new(Journal {
                dir: PathBuf::new(),
            }),
            proving: Semaphore::new(1),
        });
        for (method, route, expected) in [
            (Method::POST, "/prove/merge_24_1", "queued"),
            (
                Method::GET,
                "/prove/merge_24_1/status?jobId=job%2F1",
                "processing",
            ),
            (
                Method::GET,
                "/prove/merge_24_1/status?jobId=job%2F1",
                "completed",
            ),
            (
                Method::GET,
                "/prove/merge_24_1/status?jobId=job%2F1",
                "failed",
            ),
        ] {
            let post = method == Method::POST;
            let encrypted = EncryptedRequest::encrypt(
                &key,
                method.as_str(),
                route,
                if post { b"private witness" } else { b"" },
            )
            .unwrap();
            let mut headers = HeaderMap::new();
            for (name, value) in [
                ("x-sf-auth", "token"),
                ("spr-tee", "v1"),
                ("spr-tee-enc", &encrypted.enc),
            ] {
                headers.insert(name, value.parse().unwrap());
            }
            let body = if post {
                headers.insert("content-type", "application/octet-stream".parse().unwrap());
                headers.insert("x-async", "true".parse().unwrap());
                Bytes::from(encrypted.body.clone())
            } else {
                headers.insert(
                    "spr-tee-ciphertext",
                    hex::encode(&encrypted.body).parse().unwrap(),
                );
                Bytes::new()
            };
            let uri: Uri = format!("/v1/spr{route}").parse().unwrap();
            if !post {
                let mut missing_auth = headers.clone();
                missing_auth.remove("x-sf-auth");
                assert!(matches!(
                    proxy(
                        State(app.clone()),
                        missing_auth,
                        method.clone(),
                        uri.clone(),
                        body.clone()
                    )
                    .await,
                    Err(Failure(StatusCode::UNAUTHORIZED, _))
                ));
                let mut plaintext = headers.clone();
                plaintext.remove("spr-tee-ciphertext");
                assert!(matches!(
                    proxy(
                        State(app.clone()),
                        plaintext,
                        method.clone(),
                        uri.clone(),
                        body.clone()
                    )
                    .await,
                    Err(Failure(StatusCode::BAD_REQUEST, _))
                ));
                assert!(matches!(
                    proxy(
                        State(app.clone()),
                        headers.clone(),
                        method.clone(),
                        "/v1/spr/prove/merge_24_1/status?jobId=a&jobId=b"
                            .parse()
                            .unwrap(),
                        body.clone()
                    )
                    .await,
                    Err(Failure(StatusCode::BAD_REQUEST, _))
                ));
            }
            let response = proxy(State(app.clone()), headers, method, uri, body)
                .await
                .ok()
                .unwrap();
            assert_eq!(
                response.status(),
                if post {
                    StatusCode::ACCEPTED
                } else {
                    StatusCode::OK
                }
            );
            assert_eq!(response.headers()["spr-tee"], "v1");
            let bytes = to_bytes(response.into_body(), 4096).await.unwrap();
            let (status, plain) = encrypted.decrypt(&bytes).unwrap();
            assert_eq!(status, if post { 202 } else { 200 });
            let value: Value = serde_json::from_slice(&plain).unwrap();
            assert_eq!(value["status"], expected);
        }
        assert_eq!(polls.load(Ordering::Relaxed), 3);
        task.abort();
    }

    #[tokio::test]
    async fn proxy_auth_routes_and_encrypted_bytes_are_preserved() {
        let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
        let address = listener.local_addr().unwrap();
        let upstream = Router::new().route(
            "/prove/merge_8_1",
            post(|headers: HeaderMap, body: Bytes| async move {
                assert!(headers.get("x-sf-auth").is_none());
                assert_eq!(headers["x-sync"], "true");
                assert_eq!(headers["spr-tee-enc"], "opaque-key");
                assert_eq!(body.as_ref(), &[1, 2, 3]);
                (
                    [
                        ("spr-tee", "1"),
                        ("content-type", "application/octet-stream"),
                    ],
                    vec![4u8, 5, 6],
                )
            }),
        );
        let task = tokio::spawn(async move {
            axum::serve(listener, upstream).await.unwrap();
        });
        let app = Arc::new(App {
            token: "token".into(),
            sponsor: Keypair::new(),
            prover: format!("http://{address}").parse().unwrap(),
            prover_token: None,
            rpc_url: String::new(),
            http: reqwest::Client::new(),
            journal: Mutex::new(Journal {
                dir: PathBuf::new(),
            }),
            proving: Semaphore::new(1),
        });
        let mut headers = HeaderMap::new();
        for (name, value) in [
            ("x-sf-auth", "token"),
            ("x-sync", "true"),
            ("spr-tee", "1"),
            ("spr-tee-enc", "opaque-key"),
            ("content-type", "application/octet-stream"),
        ] {
            headers.insert(name, value.parse().unwrap());
        }
        let uri: Uri = "/v1/spr/prove/merge_8_1".parse().unwrap();
        let response = proxy(
            State(app.clone()),
            headers.clone(),
            Method::POST,
            uri.clone(),
            Bytes::from_static(&[1, 2, 3]),
        )
        .await
        .ok()
        .unwrap();
        assert_eq!(response.headers()["spr-tee"], "1");
        assert_eq!(
            to_bytes(response.into_body(), 100).await.unwrap().as_ref(),
            &[4, 5, 6]
        );
        headers.remove("x-sf-auth");
        assert!(matches!(
            proxy(
                State(app.clone()),
                headers.clone(),
                Method::POST,
                uri,
                Bytes::new()
            )
            .await,
            Err(Failure(StatusCode::UNAUTHORIZED, _))
        ));
        headers.insert("x-sf-auth", "token".parse().unwrap());
        assert!(matches!(
            proxy(
                State(app),
                headers,
                Method::GET,
                "/v1/spr/prove/../keys".parse().unwrap(),
                Bytes::new()
            )
            .await,
            Err(Failure(StatusCode::NOT_FOUND, _))
        ));
        task.abort();
    }
}
