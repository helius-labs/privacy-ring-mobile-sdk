## 0.1.0

Unreleased.

* Add `transaction(signature, prepared: payment)` to authenticate dummy padding
  from saved output openings. Exact-balance payment details can be read after
  restoring the prepared transaction without scanning wallet history. Signature-only
  lookup still returns `incomplete` when padding cannot be authenticated.

* Add `spendableUtxos()` with stable commitment IDs, mint, amount, tree ID and
  merge eligibility, excluding zero-value and reserved UTXOs.
* Add `MergeInputs.exact(ids: ...)` to `prepareCachedMerge`: exactly these
  UTXOs, in order. Infer the mint and reject missing, reserved, duplicate or
  incompatible inputs without replacements. The sponsored example persists every round's IDs before merging
  so new arrivals and restarts cannot change the plan.

* Return `blockTime` (Unix seconds) and `fee` (network fee in lamports) from
  transaction lookup's existing RPC response. `payments` lists each outgoing
  private payment and public withdrawal separately, with recipient, mint,
  amount and `isPublic`, excluding change and padding. `TransactionLookup`
  compares by value.
* Add `ActivityEntry.blockTime` and private `recipients` to activity, overview
  and transaction lookup, the same rows from every read. Timestamps come from
  bounded per-slot RPC reads, newest first, cached for the open wallet;
  unavailable times stay null and are retried after a growing wait. Recipient
  tags need no extra RPC reads. The existing per-asset rows and their
  identities are preserved.

* The native wallet is the `spr-wallet` crate of privacy-rings.
  `ActivityEntry.recipients` and `TransactionLookup.payments` are required
  constructor parameters.
* `prepareRegistration` takes `feePayer`: another account pays the network
  fee and the record's rent, and signs first.
* A private payment fails with `WalletError.recipientKeysMismatch` unless the
  RPC and the indexer hold the same keys for its recipient.
* `transaction(signature)` reads only events the confirmed transaction
  emitted and fails when the RPC returns a transaction the signature did not
  sign; without the RPC's transaction it returns `incomplete`.
* Wallet calls run side by side: a read does not wait for a proof, and two
  spends prepared at once take different UTXOs. `close()` waits for the calls
  in flight. The signer may call the wallet while it is asked, and a wallet
  opened without a signer fails before anything is prepared.
* `TransactionLookup.status` is a `LookupStatus`.
* A spend or cached merge whose transaction would exceed the v1 limits fails
  before the prover is asked. A cached merge takes 50 inputs at most.
* `WalletConfig.proverWire` selects the prover wire version, `ProverWire.v2`
  by default: the wallet takes the signed policy and the proofs of that
  version alone, so it no longer moves to version 1 where a network publishes
  no version 2 policy.
* `prepareMerging(true)` fails for an account that is not registered;
  `prepareRegistration(enableMerging: true)` registers it with merging on.
* The default transport drops a request at its `timeoutMs`.
* `package:spr_mobile/testing.dart` exports `WalletBackend`,
  `NativeTransport` and the native types a test fakes.
* A send that `close()` interrupts keeps its `transactionOutcomeUnknown` or
  `transactionNotIndexed` error.
* A Solana RPC or indexer read that the transport fails without a response in
  the first half of its bound is sent once more, within the same bound. The
  send of a transaction is not.
* A transaction that may have gone out before has the outcome RPC history
  shows when the chain refuses a new send, and `transactionOutcomeUnknown`,
  its UTXOs still held, when history has none: one sent without an outcome,
  passed to `confirm` or restored. Every prepared transaction of the same
  message shares this, in any wallet the app has open and for five minutes
  after the last one is dropped, and a second `submit` of it waits for the
  first.
* A send the chain ran and refused fails `submit` with the chain's error at
  once: history is not read for it.
* `submit` and `confirm` hold a spend's UTXOs again when they were released
  since it was prepared, as by the chain's refusal of an earlier send.
  `submit` fails with nothing sent when another prepared transaction holds
  one by now, unless the transaction may have gone out before.
* Only the RPC's confirmed status settles a transaction in `submit`,
  `confirm` and `waitForTransaction`; an indexed event alone does not. The
  indexer has the transaction once it has its event in the confirmed slot.
* A prepared transaction is used only by the wallet that prepared it: the
  same account and keys over the same RPC and indexer. `refresh`, `submit`, `confirm`
  and `exportPreparedTransaction` fail for another wallet's.
* `refresh` fails for a merge whose proof expired, cached or not.
* A wallet of configured mints reads a transaction that also moves another
  asset as `ready`, with the rows of its own assets; an output of its own
  assets that does not open still reads as `incomplete`.
* The sponsored example abandons a run whose cache expired before its
  payment was signed: the backend closes the cache once no relayed merge can
  still land, and the app releases the run's UTXOs.
* Pin privacy-rings `7090c22` (SDK 0.10.0). Transact and merge instructions
  carry the prover's attestation of the proof, which the shielded pool
  requires once a network ends its `unattested-proofs` window. The signed
  policy is read from `tee-policy/v2/<network>.json`, or from
  `tee-policy/<network>.json` on wire version 1. Gateways use `/v1/spr`,
  `/attestation` and `Spr-Tee*` headers; update backend proxies together.
  A read leaves out an output that does not hash to its commitment, reads the
  asset registry again when a later page brings an unknown asset, and reads a
  funded but unallocated user-record address as unregistered.
* Transaction lookup leaves out an output whose asset is not in the registry
  and returns the other rows and outputs with status `incomplete`, as
  `activity()` lists them.
* Pin Zolana #537, whose history reads use paginated indexer responses; the
  indexer must run the Photon release that serves them.
* Expose `proverTeeNetwork` for SDK-verified signed mainnet/devnet policies.
  The Rust client owns policy refresh, expiry and re-attestation.
* Use the signed devnet policy in both examples instead of bundled measurements.

* Use the finalized core ceremony keys; upgrade the matching prover and
  on-chain verifier with this SDK.

* Target Zolana v0.6.0-alpha and its new shielded-pool program. Add
  `Deployment.devnet()` (devnet-e) and `Deployment.mainnet()` with their Photon,
  Nitro and trusted attestation policies. Select the matching policy for each
  public prover origin; explicit application policies take precedence.
* Version prepared snapshots for the new program; earlier snapshots are
  rejected.

* Add `prepareRegistration(enableMerging: true)` to register and select
  `PoseidonCtrV1` in the same message. The default remains register-only.

* Add sponsored cache merges: `prepareCachedMerge` builds unsigned
  CreateCache + MergeTransact; `prepareCachedSpend` consumes verified
  cache slots. The sponsor signs merges and the user signs
  the final payment. Both paths enforce the supplied priority fee cap.
* Add wallet-authenticated prepared-transaction export/restore, retaining cache
  descriptors, output openings and pending reservations across restarts.
* Add synchronous-only proving (`proverSyncOnly`). The example also supports encrypted queued-proof status polling.
  Include an `x-sf-auth` proxy, validating sponsor relayer, persistent
  run journal and Flutter sponsored-flow example for the pinned v0.5 protocol.
* Recognize cached spends in cold transaction lookup and the example's independent
  output checks.


* Fix historical transaction recovery in `waitForTransaction`, `confirm` and
  lost-send handling: search RPC history and accept matching indexed events.
  Missing history remains `transactionOutcomeUnknown` after blockhash expiry.

* `SprWallet.transaction(signature)` fetches and decrypts one signature
  without history pagination. Its result distinguishes ready (possibly empty),
  pending indexing, not found and incomplete details. Outgoing reads can also
  fetch confirmed public settlements and recipient/asset metadata.
* Activity rows now include a stable `index`: the pool's asset id, consistent
  across signature lookup, `activity()` and `overview()`.

* A prepared spend exposes its output openings, including change and padding,
  so an application's signer can recompute commitments and check the message.
  The example performs these checks before signing. Seeds stay inside the SDK.

* Built on Zolana v0.5.0-alpha, which devnet-d runs: shielded pool
  `spp3CfN2Y7se74A27bBpnAkmjXyEb2YmmZafhFrC9xt`, user registry
  `regy3WAeRXMYuMYxr5iK3Bf9Arr3PcxGxyzAddbiqDQ`. The viewing key is an X25519
  key.
* Proof requests go only to a prover that attests to the enclave the
  Zolana SDK pins, encrypted to it, the Helius gateway included; only a
  loopback prover gets plaintext.
* On Android the package requests `android.permission.INTERNET`, which
  Flutter's template grants only to debug and profile builds: a release
  app without it could not reach the network.
* `SprWallet`: registration, deposit and spends of SOL and SPL Token /
  Token-2022 assets, proved by the attested prover at
  `WalletConfig.proverUrl`. The Solana key stays with the
  application's `SolanaSigner`.
* The wallet keeps no chain state: `balances()`, `privateBalance()`,
  `activity()` and every spend read the indexer when they run.
  The wallet holds every mint the shielded pool registered, reading a mint's
  asset id and token program when a call names it or a read meets its
  UTXOs; `WalletConfig.mints` limits it to the listed mints, each with its
  token program, and then reads only their asset ids. A mint the pool has
  not registered yet reads as no balance and no history, and its first
  deposit registers it in the same transaction:
  `Operation.deposit.createsSplInterface` shows the extra rent. A spend takes the
  largest UTXOs first, at most 40 from at most two trees, as the Zolana
  SDK selects them, and fails with `WalletError.mergeRequired` or
  `WalletError.tooManyInputTrees` beyond that and with
  `WalletError.amountZero` for a zero amount.
* `WalletConfig.maxSpendInputs` caps the UTXOs a spend takes
  (40 when unset); a spend that needs more fails with
  `WalletError.mergeRequired` before proving.
* `TokenBalance` reports `amount`, `reserved` included; `utxos`, how many
  the amount is in; `reserved`, what this wallet's prepared spends hold; and
  `limits`, the most one spend of 2, 4, 8 or 16 outputs can take now without
  a merge, from the unreserved UTXOs within the width's UTXO cap and two
  trees. A spend with `k` private outputs uses `k + 1` outputs, public
  outputs take no slot.
* `WalletConfig.reuseUtxosMs` lets a spend take its UTXOs from a read made
  within that window instead of reading the indexer again; a send or a
  confirmation ends the reuse. A spend's other lookups, the recipient's
  registration or token account, run beside the read, and the wait for
  the indexer to reach the RPC's slot is asked again after a tenth of a
  second at first.
* `activity()`: the wallet's history, newest first, as the Zolana SDK
  classifies it: `deposit`, `received`, `sent`, `withdrawal` or
  `selfTransfer`.
* `overview()`: the balances and the history from one read of the indexer,
  for a screen that shows both.
  `unresolvedAssets` lists asset ids and mints that remain unresolved after
  refreshing the pool's registrations. Their UTXOs are excluded from balances
  and history, so non-empty lists mean the portfolio is incomplete.
* `spend` / `prepareSpend` take `payments` of one asset, proved together in
  one transaction: `Payment.private`, a UTXO for a registered wallet with its
  amount hidden and the UTXO tagged with the recipient's Solana address on
  chain, and `Payment.public`, funds to a Solana account with recipient and
  amount public, tokens to its associated token account, which the spend
  creates when it does not exist, the fee payer paying its rent. The
  application's fee is one more private output to its registered collector.
  `Operation_Spend` lists the payments in order and the recipients whose
  token account it creates. An empty list fails with `WalletError.noPayments`.
* `prepareRegistration`, `prepareDeposit`, `prepareSpend`, `submit` and
  `confirm` for applications that sign and send transactions themselves.
  `feePayer` lets another account pay the network fee of a spend.
* Priority fees: `WalletConfig.priorityFeeLamports`, and
  `priorityFeeLamports` on every `prepare` method and on `register`,
  `deposit`, `spend`, `setMerging` and `merge`, set a total fee per transaction
  in lamports. A call overrides the configured fee, including with zero.
  `PreparedTransaction.priorityFeeLamports` reads the fee from the message
  header before signing; `refresh` preserves it.
* Merges: `setMerging` / `prepareMerging` and `mergingEnabled()` for the
  account's opt-in, and `merge` / `prepareMerge` to combine up to 52 UTXOs of
  one asset on one tree into one.
  A merge needs only the fee payer's signature and expires ten minutes after
  it is prepared.
* `submit` looks the signature up after a send error that is not the chain's
  verdict, using RPC history and indexed events. It returns
  `WalletError.transactionOutcomeUnknown` when neither source establishes
  an outcome, including after blockhash expiry.
  A spend of a UTXO the chain already spent fails with
  `WalletError.utxosAlreadySpent`.
* Balances, activity and every spend wait for the indexer to reach the RPC's
  confirmed slot, and fail with `WalletError.indexerBehind` when it does not
  within about ten seconds.
* `close()` aborts the default transport's requests in flight instead of
  waiting for them; the step they held fails with `WalletError.walletClosed`.
* `registrationStatus()`: `notRegistered`, `registered` or `conflict`.
  `register()` never replaces a record that holds other keys.
* Prepared spends reserve their UTXOs, so the next spend selects others;
  `release(tx)` frees them, and so does a send with a verdict: landed,
  refused by the chain, or a UTXO already spent. A send whose
  outcome is unknown keeps them. `waitForTransaction(signature,
  lastValidBlockHeight:)` waits for a transaction sent before a restart and
  ends confirmed, refused or unknown, as `submit` does.
* `refresh(tx)`: a prepared transaction with a new blockhash and the same
  proof, for slow approvals. It holds the UTXOs of `tx`, for no shorter than
  `tx` did: a `release` of either frees them, and so does a verdict of
  either, except the chain's refusal of `tx` before the refreshed one's, and
  that of the refreshed one while `tx` is being sent or may have gone out.
  Every prepared transaction carries its
  `operation`, `feePayer`, `signers`, `message` and `lastValidBlockHeight`.
  `operation` has one variant per kind, each with its own fields
  (`Operation_Spend` its `mint`, `outputs` and `createdTokenAccounts`,
  `Operation_Merging` whether it
  turns merges on); the application builds
  its approval text from it, and the `SolanaSigner` receives the transaction
  it signs.
* `exportKeys()` and `SprWallet.openWithKeys()`: open the wallet from its
  saved derived keys, without a derivation signature; the signer is optional.
* `close()` for lock and account switch: it fails the calls made after it and a
  `prepare` call that is running at the time, never signs or submits after the
  call, and releases the native wallet once the running calls end.
* Proving: every spend and merge is proved with the Zolana SDK's prover
  client at `WalletConfig.proverUrl` (a Zolana prover, or the application's
  backend, which proxies the prover's `/prove/<key>` routes), through the
  wallet's transport. The device verifies the returned proof against the
  pinned verifying key before it builds the message.
* The wallet never opens a connection: every request (Solana RPC, indexer,
  proofs) goes through a transport in Dart, the
  package's own on `package:http` by default, or the application's networking
  passed as `transport` to `SprWallet.open` and
  `SprWallet.openWithKeys`. With the default transport, `open` refuses
  plaintext URLs off loopback unless `allowInsecureHttp` is passed. A
  transport returns each response with its headers, and throws
  `TransportResponseLost` when a body fails after its status arrived, so a
  proof request is not sent twice. Every request carries `timeoutMs`, and
  the wallet fails it a second after that whatever the transport does.
* Errors are `WalletError`s with the data of what happened: amounts,
  accounts, mints. They carry no key material, and `api-key` values in them
  are masked. Misuse of the Dart API is an `ArgumentError` (a plaintext URL
  off loopback, a signer for another account) or a `StateError` (a call that
  signs on a wallet without a signer).
* `WalletError.transactionNotIndexed` carries the signature of a transaction
  that landed and the indexer did not have in time: wait for it with
  `waitForTransaction`, never send it again.
* `poseidonHash`: the Rust Poseidon primitive.
* `initSprMobile()` loads the native library on every platform.
* Android native libraries are aligned for 16 KB memory pages.
* Signed precompiled native libraries for Android (API 24+) and iOS (15+);
  building from source with Rust is the fallback.
* iOS: a build hook bundles the native library as
  `mopro_flutter_bindings.framework`, so apps build with Swift Package
  Manager or CocoaPods.
