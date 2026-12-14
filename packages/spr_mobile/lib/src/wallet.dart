import 'dart:async';
import 'dart:typed_data';

import 'http_transport.dart';
import 'rust/third_party/spr_mobile.dart' as native;
import 'rust/third_party/spr_wallet.dart' as native;
import 'rust/third_party/spr_wallet.dart' show PreparedTransaction, WalletError;

/// Signs as one Solana account: a platform keystore, a wallet adapter or a
/// remote custodian. The Solana secret key never enters this package.
///
/// [signMessage] is asked for two things: once, the Zolana derivation message
/// that opens the wallet, with no [transaction], and then each prepared
/// transaction's message, with the [transaction] to show the user before
/// signing.
abstract interface class SolanaSigner {
  /// Base58 public key.
  String get publicKey;

  /// Ed25519 signature over [message].
  Future<Uint8List> signMessage(
    Uint8List message, {
    PreparedTransaction? transaction,
  });
}

/// Sends one HTTP request of the wallet. The wallet never opens a connection:
/// Solana RPC and indexer calls (`POST`, JSON) and proof requests (`POST` to
/// `WalletConfig.proverUrl`, with `GET` of the prover's policy, attestation
/// and a queued proof's status) all go through its transport, the package's
/// own on `package:http` or the one the application passes to
/// [SprWallet.open]. The request carries the method, the URL with its
/// `api-key`, the content type of a `POST` and the prover client's headers on
/// a proof request, nothing else; send it as it is. A proof request's body is
/// the transaction's witness, the wallet's nullifier secret included,
/// encrypted to the attested prover: do not log it.
///
/// Return the server's response whatever its status, with its headers (a
/// prover inside a TEE marks its encrypted body in them), and throw only when
/// there is none; the wallet then fails with the exception's message, never
/// its stack trace. Throw a [TransportResponseLost] when the status arrived
/// and the body could not be read: the wallet then does not send the request
/// again, so a prover does not prove the spend twice. Stop reading and throw
/// when a body exceeds [native.TransportRequest.maxResponseBytes]; the wallet
/// refuses a longer body either way. Bound each request by
/// [native.TransportRequest.timeoutMs] (up to 599 seconds for a proof
/// request, 29 for the others): the wallet, and [SprWallet.close], wait for
/// each answer, so the transport must not wait for [SprWallet.close].
typedef SprTransport = Future<native.TransportResponse> Function(
  native.TransportRequest request,
);

/// A [SprTransport] as the native wallet calls it: a failure is a message,
/// never a throw. Exported by `testing.dart`.
typedef NativeTransport = Future<native.TransportOutcome> Function(
  native.TransportRequest request,
);

/// The native calls that open a [SprWallet]; a test passes a fake as the
/// `backend` of [SprWallet.open]. Exported by `testing.dart`.
abstract interface class WalletBackend {
  Future<Uint8List> derivationMessage(String solanaPubkey);
  Future<native.Wallet> open(
    native.WalletConfig config,
    String solanaPubkey,
    Uint8List derivationSignature,
    NativeTransport transport,
  );
  Future<native.Wallet> openWithKeys(
    native.WalletConfig config,
    String solanaPubkey,
    native.WalletKeys keys,
    NativeTransport transport,
  );
}

/// A private wallet for SOL and SPL tokens.
///
/// Amounts are in base units: lamports for SOL, the mint's smallest unit for
/// a token. `mint` is the base58 mint address, or `null` for SOL. The wallet
/// looks up each mint it meets; when `WalletConfig.mints` lists mints, it
/// holds those only and other mints fail with
/// [WalletError.mintNotConfigured]. A mint the shielded pool has not
/// registered yet has no balance and no history, and its first deposit
/// registers it; spends and merges of it fail with
/// [WalletError.assetNotSupported].
///
/// Every failure throws a [WalletError], one variant per failure with its
/// data: the amounts of a short balance, the account a conflict is about. It
/// never contains key material.
///
/// The wallet keeps no chain state: [balances], [privateBalance], [activity]
/// and every spend read the wallet's UTXOs from the indexer when they run,
/// unless `WalletConfig.reuseUtxosMs` lets a spend take them from a read
/// made that recently.
/// Only the UTXOs its prepared spends reserve are kept, in memory, in this
/// open wallet: the next spend selects other UTXOs until the prepared
/// spend's outcome is known through [submit] or [confirm], it is [release]d,
/// or, for an ordinary preparation, it is past its
/// [PreparedTransaction.lastValidBlockHeight]. Cached and restored preparations
/// keep their reservations until release or a settled outcome. A spend
/// that would need a reserved UTXO fails with [WalletError.utxosReserved];
/// [native.TokenBalance.reserved] says how much the reserved UTXOs hold.
///
/// Calls run side by side: a read does not wait for a proof, and two spends
/// prepared at once take different UTXOs. Each call holds one thread of the
/// bridge's pool, which has one per CPU core. [close] it when the application
/// locks or switches accounts.
///
/// [register], [deposit] and [spend] prepare, sign with the wallet's
/// [SolanaSigner] and submit. An application that signs and sends
/// transactions itself uses the `prepare` methods, then [submit] or, after
/// sending, [confirm].
class SprWallet {
  SprWallet._(
    this.solanaPublicKey,
    this._signer,
    this._wallet,
    this.shieldedAddress,
    this._defaultTransport,
  );

  final SolanaSigner? _signer;
  final native.Wallet _wallet;

  /// The package's transport, when the application passed none; closed with
  /// the wallet.
  final HttpTransport? _defaultTransport;

  /// The native calls in flight, which [close] waits for.
  final _running = <Future<void>>{};
  Future<void>? _closing;

  /// The address other Zolana wallets pay, once [register] has published it.
  final String shieldedAddress;

  /// Base58 public key of the Solana account this wallet belongs to.
  final String solanaPublicKey;

  bool get isClosed => _closing != null;

  /// Open the wallet [signer] controls. Asks the signer to sign the Zolana
  /// derivation message; the resulting keys stay in memory for this session.
  ///
  /// Every request of the wallet goes through [transport], the application's
  /// own networking, which applies its own URL policy. Without one, the
  /// package sends with `package:http`: one connection pool per wallet,
  /// closed with it. It refuses a plaintext URL off loopback in [config]
  /// before anything else, with an [ArgumentError] that names the field,
  /// unless [allowInsecureHttp] is set: the indexer sees the wallet's view
  /// tags and a plaintext prover its witnesses, so set it only for a test
  /// cluster. The wallet opens no connection itself either
  /// way.
  static Future<SprWallet> open({
    required native.WalletConfig config,
    required SolanaSigner signer,
    SprTransport? transport,
    bool allowInsecureHttp = false,
    WalletBackend backend = const _NativeBackend(),
  }) async {
    if (transport == null) _refusePlaintext(config, allowInsecureHttp);
    final message = await backend.derivationMessage(signer.publicKey);
    final signature = await signer.signMessage(message);
    return _open(
      signer.publicKey,
      signer,
      transport,
      (transport) =>
          backend.open(config, signer.publicKey, signature, transport),
    );
  }

  /// Open the wallet of [solanaPublicKey] from [keys] that [exportKeys]
  /// returned, without asking for a signature. Fails with
  /// [WalletError.invalidWalletKeys] unless each private key yields its
  /// public key.
  ///
  /// Without a [signer], [register], [setMerging], [merge], [deposit] and
  /// [spend] throw a [StateError] before they prepare anything; the
  /// `prepare` methods, [submit] and [confirm] work. A
  /// [signer] for another account is an [ArgumentError].
  /// [transport] and [allowInsecureHttp] work as in [open].
  static Future<SprWallet> openWithKeys({
    required native.WalletConfig config,
    required String solanaPublicKey,
    required native.WalletKeys keys,
    SolanaSigner? signer,
    SprTransport? transport,
    bool allowInsecureHttp = false,
    WalletBackend backend = const _NativeBackend(),
  }) async {
    if (signer != null && signer.publicKey != solanaPublicKey) {
      throw ArgumentError.value(
        signer.publicKey,
        'signer',
        'does not sign for $solanaPublicKey',
      );
    }
    if (transport == null) _refusePlaintext(config, allowInsecureHttp);
    return _open(
      solanaPublicKey,
      signer,
      transport,
      (transport) =>
          backend.openWithKeys(config, solanaPublicKey, keys, transport),
    );
  }

  /// Opens the native wallet with [transport], or with the package's own.
  /// A failure after the native wallet opened releases it.
  static Future<SprWallet> _open(
    String solanaPublicKey,
    SolanaSigner? signer,
    SprTransport? transport,
    Future<native.Wallet> Function(NativeTransport transport) open,
  ) async {
    final http = transport == null ? HttpTransport() : null;
    native.Wallet? wallet;
    try {
      wallet = await open(_nativeTransport(transport ?? http!.send));
      return SprWallet._(
        solanaPublicKey,
        signer,
        wallet,
        await wallet.shieldedAddress(),
        http,
      );
    } catch (_) {
      wallet?.dispose();
      http?.close();
      rethrow;
    }
  }

  /// The keys [openWithKeys] opens this wallet from. They cannot move funds,
  /// but they show its balances and history and link its spends: keep them
  /// in the device's secure storage only, per account and network.
  Future<native.WalletKeys> exportKeys() => _call(_wallet.exportKeys);

  /// Whether the user registry publishes [shieldedAddress]. A `conflict`
  /// means it holds other keys: payments to this account go to them, not to
  /// this wallet.
  Future<native.RegistrationStatus> registrationStatus() =>
      _call(_wallet.registrationStatus);

  /// Spendable private balances, read from the indexer now: one per asset
  /// held in SOL and the mints the wallet knows: those of
  /// `WalletConfig.mints`, or, without the list, the ones it has met.
  ///
  /// Each [native.TokenBalance.amount] is what the indexer has confirmed,
  /// [native.TokenBalance.reserved] included: the UTXOs this wallet's
  /// prepared spends hold, in memory, in this open wallet only. A payment or
  /// change on its way appears once its transaction is confirmed and
  /// indexed. [native.TokenBalance.limits] says the most one spend can take
  /// now per proof width (2, 4, 8 or 16 outputs) without a merge, from the
  /// unreserved UTXOs. A spend with `k` private outputs uses `k + 1` outputs,
  /// its change included, and public outputs take no slot: a withdrawal, a
  /// withdrawal with one private fee, or a send to one wallet reads the entry
  /// with `outputs: 2`, a send to one wallet with a fee the entry with
  /// `outputs: 4`. The limits include any application fee the spend pays.
  Future<List<native.TokenBalance>> balances() => _call(_wallet.balances);

  /// Read unreserved, nonzero default-ring UTXOs from the indexer now.
  /// Each UTXO has a stable commitment ID, mint, amount, tree and
  /// [native.SpendableUtxo.mergeable] flag. Unresolved assets are omitted, as
  /// in [balances]. Listing does not reserve UTXOs: restore pending
  /// transactions first, and prevent conflicting spends while planning a run.
  /// Keep IDs scoped to this wallet and deployment.
  Future<List<native.SpendableUtxo>> spendableUtxos() =>
      _call(_wallet.spendableUtxos);

  /// Spendable private balance of [mint], read from the indexer now: zero
  /// for a mint the pool has not registered.
  Future<BigInt> privateBalance({String? mint}) =>
      _call(() => _wallet.privateBalance(mint: mint));

  /// Transaction history, read from the indexer now, newest first: one entry
  /// per asset each transaction moved. A spend with a UTXO for another
  /// wallet is listed as `sent`, for its whole total; one with only public
  /// outputs, whose UTXOs are all this wallet's own, as `withdrawal`. The
  /// indexer does not say which spends were withdrawals. Each row includes
  /// private [native.ActivityEntry.recipients] from non-own output tags.
  /// [native.ActivityEntry.blockTime] is Unix seconds, fetched for a bounded
  /// number of the newest uncached slots per read. A slot without a
  /// timestamp leaves it `null`, asked for again after a growing wait,
  /// without failing the activity read.
  Future<List<native.ActivityEntry>> activity() => _call(_wallet.activity);

  /// Fetch and decrypt every activity row for one signature, without scanning
  /// wallet history. May also read the confirmed transaction and asset or
  /// recipient registrations. Works for a freshly opened wallet.
  ///
  /// Only [native.LookupStatus.ready] with an empty list means no
  /// rows for the wallet's configured assets. Pending indexing, unavailable
  /// transactions and incomplete details have distinct statuses; network
  /// errors throw. Row identities match [activity] and [overview].
  /// [native.TransactionLookup.blockTime] and [native.TransactionLookup.fee]
  /// come from the same RPC response (Unix seconds and lamports). Outgoing
  /// [native.TransactionLookup.payments] separate private payments, including
  /// application fees, from public withdrawals, excluding change and padding.
  /// Public SPL recipients are settlement token accounts.
  ///
  /// Supply [prepared], including a restored spend, to authenticate dummy
  /// padding on exact-balance payments. Each padding commitment is verified;
  /// saved amounts do not substitute for on-chain details. Without these
  /// openings, an exact-balance send may return `incomplete`. This status
  /// describes activity details, not confirmation of the payment. It carries
  /// rows only when an output's asset is not in the registry: the rows cover
  /// the other outputs, as [activity] reports them.
  Future<native.TransactionLookup> transaction(
    String signature, {
    native.PreparedTransaction? prepared,
  }) => _call(
    () => _wallet.transaction(
      signature: signature,
      openings: prepared?.outputOpenings ?? const [],
    ),
  );

  /// [balances] and [activity] from one read of the indexer, which each of
  /// them makes on its own, and the assets of UTXOs the read could not count.
  /// A non-empty [native.WalletOverview.unresolvedAssets] means the balances
  /// and history are incomplete.
  Future<native.WalletOverview> overview() => _call(_wallet.overview);

  /// Publish [shieldedAddress] so others can send to this wallet. `null` when
  /// it is already registered. Fails with [WalletError.registrationConflict]
  /// when the registry holds other keys; the wallet never replaces them.
  /// Set [enableMerging] to select `PoseidonCtrV1` after register in the same
  /// message. It defaults to `false`. An existing registration still returns
  /// `null`; use [prepareMerging] to enable merging for it. While enabled,
  /// whoever holds this wallet's nullifier secret and UTXOs can merge them,
  /// as described on [prepareMerging].
  /// [feePayer] (this account when omitted) pays the network fee and the
  /// record's rent; another fee payer signs first, before this account.
  /// Every prepare method accepts a total [priorityFeeLamports] in lamports.
  /// When omitted, it uses `WalletConfig.priorityFeeLamports`. The fee is
  /// written into the v1 message header before the application signs it.
  Future<PreparedTransaction?> prepareRegistration({
    bool enableMerging = false,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) => _call(
    () => _prepare(
      _wallet.prepareRegistration(
        enableMerging: enableMerging,
        feePayer: feePayer,
        priorityFeeLamports: priorityFeeLamports,
      ),
    ),
  );

  /// Whether this account's user record lets merges of its UTXOs run;
  /// `false` before registration.
  Future<bool> mergingEnabled() => _call(_wallet.mergingEnabled);

  /// Turn merges of this account's UTXOs on or off; this account signs.
  /// `null` when the record already says so. Turning merging on fails for an
  /// account that is not registered: [prepareRegistration] registers it with
  /// merging on. While merging is on, a merge
  /// proved with this wallet's nullifier secret needs no signature of this
  /// account: whoever holds the secret and the UTXOs, such as the prover at
  /// `WalletConfig.proverUrl`, can merge them. A merge cannot move funds.
  Future<PreparedTransaction?> prepareMerging(
    bool enabled, {
    BigInt? priorityFeeLamports,
  }) => _call(
    () => _prepare(
      _wallet.prepareMerging(
        enabled: enabled,
        priorityFeeLamports: priorityFeeLamports,
      ),
    ),
  );

  /// Combine the smallest UTXOs of [mint] (SOL when null) on one tree into
  /// one: at most [maxInputs], 24 when null, 51 at most. A spend takes at most
  /// 40 UTXOs, so merge when it fails with [WalletError.mergeRequired] or
  /// [WalletError.tooManyInputTrees], then prepare it again. UTXOs that
  /// prepared spends reserve are left out, and the merge reserves its own.
  /// Fails with [WalletError.nothingToMerge] below two UTXOs, and with
  /// [WalletError.mergingDisabled] until [prepareMerging] turned merging on.
  ///
  /// A merge needs no signature of this account: [feePayer] (this account
  /// when null) pays and signs alone. The prover receives this wallet's
  /// nullifier secret and every merged amount. The proof expires ten minutes
  /// after this call, and [refresh] does not extend it.
  Future<PreparedTransaction> prepareMerge({
    String? mint,
    int? maxInputs,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) => _call(
    () => _prepare(
      _wallet.prepareMerge(
        mint: mint,
        maxInputs: maxInputs,
        feePayer: feePayer,
        priorityFeeLamports: priorityFeeLamports,
      ),
    ),
  );

  /// A merge whose one output goes to [target]'s cache slot: CreateCache and
  /// MergeTransact, paid and signed by the target's sponsor alone. Its
  /// cachedOutput can be spent with [prepareCachedSpend] once
  /// [verifyCachedOutputs] passed. The run's priority cap and expiry are
  /// checked before anything is proved.
  ///
  /// [native.MergeInputs.smallest] takes the smallest UTXOs of a mint on the
  /// target's tree, 50 at most. [native.MergeInputs.exact] takes exactly the
  /// 2–50 listed [spendableUtxos] in that order, all available, unreserved,
  /// mergeable, of one mint and on the target's tree: nothing is substituted,
  /// dropped or reordered. Save that order: the first input determines the
  /// output blinding, so rebuilding preserves the commitment, not the
  /// transaction bytes. Reconcile an earlier attempt before releasing its
  /// reservation and rebuilding; use its saved transaction for rebroadcasts
  /// and [refresh] for a new blockhash.
  Future<PreparedTransaction> prepareCachedMerge({
    required native.CacheTarget target,
    required native.MergeInputs inputs,
    BigInt? priorityFeeLamports,
  }) => _call(
    () => _prepare(
      _wallet.prepareCachedMerge(
        target: target,
        inputs: inputs,
        priorityFeeLamports: priorityFeeLamports,
      ),
    ),
  );

  /// Move public funds from this account into the private balance. The
  /// deposit, its asset, its amount and this account are public.
  ///
  /// The first deposit of a mint into the pool also creates the mint's
  /// registry entry and vault, in the same transaction, and this account pays
  /// their rent: `Operation.deposit` then has `createsSplInterface` set, for
  /// the approval screen. A pool whose protocol config lets only its
  /// authority do that fails with [WalletError.assetNotSupported] before
  /// anything is built. Two first deposits of one mint prepared at the same
  /// time both create them, so the second to land fails.
  Future<PreparedTransaction> prepareDeposit(
    BigInt amount, {
    String? mint,
    BigInt? priorityFeeLamports,
  }) => _call(
    () => _prepare(
      _wallet.prepareDeposit(
        mint: mint,
        amount: amount,
        priorityFeeLamports: priorityFeeLamports,
      ),
    ),
  );

  /// Spend private funds of [mint] (SOL when null) on [payments], each
  /// recipient a Solana public key, in one transaction and one proof. A
  /// [native.Payment_Private] is a UTXO for a registered wallet; a
  /// [native.Payment_Public] moves funds to a Solana account, tokens to its
  /// associated token account. The application's own fee is one more private
  /// output, to its registered collector. Reads the spendable UTXOs, takes
  /// the largest first, and has the prover at `WalletConfig.proverUrl` prove
  /// the spend.
  ///
  /// What is public: this account, the asset, each public output's recipient
  /// and amount, and the Solana address each private output's UTXO is tagged
  /// with on chain. The private amounts and the change are hidden.
  ///
  /// Fails before anything is asked with [WalletError.noPayments] for an
  /// empty list and [WalletError.amountZero] for a zero amount; then with
  /// [WalletError.recipientNotRegistered] for a private recipient without a
  /// shielded address, which a public output pays instead. A public token
  /// recipient without an associated token account gets one: the transaction
  /// creates it ahead of the spend, the fee payer pays its rent, and
  /// [native.Operation_Spend.createdTokenAccounts] names the recipient. A
  /// spend with `k` private outputs proves with
  /// `k + 1` outputs, its change included, and public outputs take no slot,
  /// so it takes at most 40 UTXOs for `k <= 1`, 24 for `k <= 3`, 16 for
  /// `k <= 7` and 8 for `k <= 15`, within `WalletConfig.maxSpendInputs`.
  /// Past that it fails with [WalletError.mergeRequired], and with
  /// [WalletError.tooManyInputTrees] when the UTXOs are on more than two
  /// trees; [native.TokenBalance.limits] says what each width can take now.
  ///
  /// [feePayer] (a Solana public key, such as the application's backend)
  /// pays the network fee instead of [solanaPublicKey]. The proof binds it,
  /// so it cannot change afterwards. [PreparedTransaction.signers] is then
  /// `[feePayer, solanaPublicKey]`.
  ///
  /// The wallet verifies the proof against the pinned verifying key before
  /// it builds the message: a response that is not a proof of the pinned key
  /// fails with [WalletError.proofMalformed], a proof that does not verify
  /// with [WalletError.proofInvalid].
  Future<PreparedTransaction> prepareSpend({
    required List<native.Payment> payments,
    String? mint,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) => _call(
    () => _prepare(
      _wallet.prepareSpend(
        payments: payments,
        mint: mint,
        feePayer: feePayer,
        priorityFeeLamports: priorityFeeLamports,
      ),
    ),
  );

  /// [prepareSpend] from [cachedInputs] alone: distinct slots of one verified
  /// run cache, within the run's fee cap. Persist prepared transactions with
  /// [exportPreparedTransaction] for restoration between rounds.
  Future<PreparedTransaction> prepareCachedSpend({
    required List<native.Payment> payments,
    required List<native.CachedOutput> cachedInputs,
    String? mint,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) => _call(
    () => _prepare(
      _wallet.prepareCachedSpend(
        payments: payments,
        // Vec<CachedOutput> transfers ownership across the native bridge.
        cachedInputs: [for (final input in cachedInputs) input.copy()],
        mint: mint,
        feePayer: feePayer,
        priorityFeeLamports: priorityFeeLamports,
      ),
    ),
  );

  /// Verify the expected commitments and run metadata on the confirmed cache.
  Future<void> verifyCachedOutputs(List<native.CachedOutput> outputs) => _call(
    () => _wallet.verifyCachedOutputs(
      // Vec<CachedOutput> transfers ownership across the native bridge.
      // Keep the caller's handles usable for retries and payment approval.
      outputs: [for (final output in outputs) output.copy()],
    ),
  );

  /// Sensitive, authenticated restart state; store in secure app storage.
  Future<String> exportPreparedTransaction(PreparedTransaction transaction) =>
      _call(() => _wallet.exportPreparedTransaction(pending: transaction));

  /// Restore before preparing new payments. Reconcile saved submission
  /// signatures before releasing the restored input reservations.
  Future<PreparedTransaction> restorePreparedTransaction(String snapshot) =>
      _call(
        () => _prepare(_wallet.restorePreparedTransaction(snapshot: snapshot)),
      );

  /// [transaction] with a new blockhash and the same proof, for an approval
  /// that outlived [PreparedTransaction.lastValidBlockHeight]. Sign the new
  /// [PreparedTransaction.message]: signatures over the old one do not apply.
  /// It holds the UTXOs of [transaction]: a [release] of either frees them,
  /// and so does a verdict of either, except the chain's refusal of
  /// [transaction] before the refreshed one's, and that of the refreshed one
  /// while [transaction] is being sent or may have gone out.
  ///
  /// The proof stays valid while the trees still hold the roots it was built
  /// on: a state tree keeps its last 500 roots, about its last 500
  /// transactions. After that the program rejects the proof as stale; prepare
  /// the spend again.
  Future<PreparedTransaction> refresh(PreparedTransaction transaction) =>
      _call(() => _prepare(_wallet.refresh(pending: transaction)));

  /// Attach [signatures] (in [PreparedTransaction.signers] order), send, and
  /// wait as [confirm] does. Returns the transaction signature. A send that
  /// fails without the chain's verdict, such as a lost confirmation, is
  /// checked against RPC history and the indexer. A
  /// UTXO the chain already spent fails with [WalletError.utxosAlreadySpent].
  ///
  /// A spend's UTXOs are released once the send has an outcome: spent when
  /// it landed, free for the next spend when the chain refused it or it
  /// spent a UTXO the chain already had. An unknown outcome
  /// ([WalletError.transactionOutcomeUnknown]) does not release them; an
  /// ordinary preparation's still expire at its last valid block height.
  ///
  /// UTXOs released since [transaction] was prepared, as by the chain's
  /// refusal of an earlier send of it, are held again before it is sent.
  /// When another prepared transaction holds one by now, it fails with
  /// nothing sent, unless it may have gone out before.
  Future<String> submit(
    PreparedTransaction transaction,
    List<Uint8List> signatures,
  ) =>
      _call(() => _wallet.submit(pending: transaction, signatures: signatures));

  /// Wait for a transaction the application sent itself, by its base58
  /// [signature], as [submit] waits for a send whose response was lost:
  /// until Solana confirms it and, for shielded-pool transactions, the
  /// indexer has it, so the next balance or spend reads the UTXOs it created
  /// and not the ones it spent; the chain's error when the chain refused it;
  /// [WalletError.transactionOutcomeUnknown] when history cannot establish
  /// its outcome, even after blockhash expiry. A spend's UTXOs are held
  /// again if they were released, and released with every outcome but the
  /// unknown one.
  /// Fails with [WalletError.signatureInvalid] unless [signature] is the fee
  /// payer's signature over [PreparedTransaction.message].
  Future<void> confirm(PreparedTransaction transaction, String signature) =>
      _call(() => _wallet.confirm(pending: transaction, signature: signature));

  /// Release the UTXOs [transaction] reserves, for a prepared spend that will
  /// not be sent, such as one the user declined, so the next spend can select
  /// them. [submit] and [confirm] release them once the outcome is known,
  /// and [register], [setMerging], [merge], [deposit] and [spend] release
  /// them when the signer fails.
  Future<void> release(PreparedTransaction transaction) =>
      _call(() => _wallet.release(pending: transaction));

  /// Recover a shielded-pool transaction by its [signature], including after
  /// an application restart. Searches RPC history and accepts a matching
  /// indexed event when RPC history is unavailable. Success waits for the
  /// indexer so balances include the transaction; confirmed chain errors
  /// are returned immediately.
  ///
  /// Missing history returns [WalletError.transactionOutcomeUnknown], even
  /// after blockhash expiry: absence does not prove it never landed.
  /// [lastValidBlockHeight] can stop the wait early, but does not make a
  /// replacement payment safe. Keep the signature to check again.
  Future<void> waitForTransaction(
    String signature, {
    BigInt? lastValidBlockHeight,
  }) => _call(
    () => _wallet.waitForTransaction(
      signature: signature,
      lastValidBlockHeight: lastValidBlockHeight,
    ),
  );

  /// [prepareRegistration], signed and submitted. `null` when already
  /// registered.
  Future<String?> register({BigInt? priorityFeeLamports}) async {
    _requireSigner();
    final transaction = await prepareRegistration(
      priorityFeeLamports: priorityFeeLamports,
    );
    return transaction == null ? null : _signAndSubmit(transaction);
  }

  /// [prepareMerging], signed and submitted. `null` when the record already
  /// says so.
  Future<String?> setMerging(
    bool enabled, {
    BigInt? priorityFeeLamports,
  }) async {
    _requireSigner();
    final transaction = await prepareMerging(
      enabled,
      priorityFeeLamports: priorityFeeLamports,
    );
    return transaction == null ? null : _signAndSubmit(transaction);
  }

  /// [prepareMerge], signed and submitted by this account.
  Future<String> merge({
    String? mint,
    int? maxInputs,
    BigInt? priorityFeeLamports,
  }) async {
    _requireSigner();
    return _signAndSubmit(
      await prepareMerge(
        mint: mint,
        maxInputs: maxInputs,
        priorityFeeLamports: priorityFeeLamports,
      ),
    );
  }

  /// [prepareDeposit], signed and submitted.
  Future<String> deposit(
    BigInt amount, {
    String? mint,
    BigInt? priorityFeeLamports,
  }) async {
    _requireSigner();
    return _signAndSubmit(
      await prepareDeposit(
        amount,
        mint: mint,
        priorityFeeLamports: priorityFeeLamports,
      ),
    );
  }

  /// [prepareSpend], signed and submitted by this account.
  Future<String> spend({
    required List<native.Payment> payments,
    String? mint,
    BigInt? priorityFeeLamports,
  }) async {
    _requireSigner();
    return _signAndSubmit(
      await prepareSpend(
        payments: payments,
        mint: mint,
        priorityFeeLamports: priorityFeeLamports,
      ),
    );
  }

  /// Stop this wallet. Operations not yet started fail with
  /// [WalletError.walletClosed], and so does a running prepare or a running
  /// call that fails: the application never receives a transaction after it
  /// locks. A send that was running still reports
  /// [WalletError.transactionOutcomeUnknown] or
  /// [WalletError.transactionNotIndexed], which name its signature. Nothing
  /// is submitted after this call, and an open signer prompt's answer is
  /// dropped. The package's own transport aborts its
  /// requests at once; an application's transport should abort its own when
  /// the application locks. Waits for the running native calls, then releases
  /// the native wallet and its keys. Lock the UI without waiting for it; wait
  /// only before opening the next account.
  ///
  /// It does not recall a transaction already submitted.
  Future<void> close() => _closing ??= () {
    // Requests in flight fail now instead of holding up the lock.
    _defaultTransport?.close();
    return Future.wait(_running).then((_) => _wallet.dispose());
  }();

  /// The transaction [prepared] built, unless the wallet was closed while it
  /// was being built.
  Future<T> _prepare<T extends PreparedTransaction?>(
    Future<T> prepared,
  ) async => _opened(await prepared);

  T _opened<T>(T value) {
    _ensureOpen();
    return value;
  }

  /// The signer, before anything is prepared for it to sign.
  SolanaSigner _requireSigner() =>
      _signer ?? (throw StateError('the wallet was opened without a signer'));

  /// [transaction] signed by this account's signer and submitted.
  Future<String> _signAndSubmit(PreparedTransaction transaction) async {
    final Uint8List signature;
    try {
      final signers = transaction.signers;
      if (signers.length != 1 || signers.single != solanaPublicKey) {
        throw StateError(
          'the transaction needs other signers: ${signers.join(', ')}',
        );
      }
      signature = await _requireSigner().signMessage(
        transaction.message,
        transaction: transaction,
      );
    } catch (_) {
      // Never sent: its UTXOs are free for the next spend.
      if (!isClosed) await _wallet.release(pending: transaction);
      rethrow;
    }
    return submit(transaction, [signature]);
  }

  void _ensureOpen() {
    if (isClosed) {
      throw const WalletError.walletClosed();
    }
  }

  /// [operation] on the open wallet, among the calls [close] waits for.
  Future<T> _call<T>(Future<T> Function() operation) {
    final call = () async {
      _ensureOpen();
      try {
        return await operation();
      } catch (error) {
        // A call that failed because close() aborted it reports the close,
        // unless it names a transaction that was sent.
        if (error is! native.WalletError_TransactionOutcomeUnknown &&
            error is! native.WalletError_TransactionNotIndexed) {
          _ensureOpen();
        }
        rethrow;
      }
    }();
    final done = call.then<void>((_) {}, onError: (_) {});
    _running.add(done);
    done.whenComplete(() => _running.remove(done));
    return call;
  }
}

/// [send] as the native wallet calls it. A failure becomes its message, and
/// the status of a lost response: thrown across the bridge, it would carry
/// the Dart stack trace with it, and the wallet's callback cannot fail.
NativeTransport _nativeTransport(SprTransport send) => (request) async {
  try {
    return native.TransportOutcome.response(await send(request));
  } on TransportResponseLost catch (lost) {
    return native.TransportOutcome.failure(
      native.TransportFailure(
        message: _message(lost.cause),
        status: lost.status,
      ),
    );
  } catch (error) {
    return native.TransportOutcome.failure(
      native.TransportFailure(message: _message(error)),
    );
  }
};

String _message(Object error) {
  try {
    return '$error';
  } catch (_) {
    return 'transport error';
  }
}

/// The default transport's policy: `https`, or `http` to this device.
void _refusePlaintext(native.WalletConfig config, bool allowInsecureHttp) {
  if (allowInsecureHttp) return;
  for (final (name, url) in [
    ('rpcUrl', config.rpcUrl),
    ('indexerUrl', config.indexerUrl),
    ('proverUrl', config.proverUrl),
  ]) {
    if (!isSecureUrl(url)) {
      throw ArgumentError.value(
        _redactApiKeys(url),
        name,
        'plaintext off loopback',
      );
    }
  }
}

/// [text] with the value of every `api-key` parameter replaced by
/// `redacted`, as the native wallet masks them in its errors.
String _redactApiKeys(String text) => text.replaceAllMapped(
  RegExp(r'(api-key=)[^&#)"\s]*'),
  (match) => '${match[1]}redacted',
);

class _NativeBackend implements WalletBackend {
  const _NativeBackend();

  @override
  Future<Uint8List> derivationMessage(String solanaPubkey) =>
      native.derivationMessage(solanaPubkey: solanaPubkey);

  @override
  Future<native.Wallet> open(
    native.WalletConfig config,
    String solanaPubkey,
    Uint8List derivationSignature,
    NativeTransport transport,
  ) async => native.Wallet.open(
    config: config,
    solanaPubkey: solanaPubkey,
    derivationSignature: derivationSignature,
    transport: await native.transport(send: transport),
  );

  @override
  Future<native.Wallet> openWithKeys(
    native.WalletConfig config,
    String solanaPubkey,
    native.WalletKeys keys,
    NativeTransport transport,
  ) async => native.Wallet.openWithKeys(
    config: config,
    solanaPubkey: solanaPubkey,
    keys: keys,
    // A native transport per wallet: opening a wallet consumes it.
    transport: await native.transport(send: transport),
  );
}
