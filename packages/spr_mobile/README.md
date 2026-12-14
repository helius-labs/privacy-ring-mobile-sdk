# Zolana Flutter SDK

A private Zolana wallet for Flutter. It builds every transaction on the device
and gets its proof from an attested prover. Android and iOS are supported. The
package contains its Rust sources; it does not require a sibling Zolana
checkout.

This SDK pins privacy-rings source `7090c22c34ce45d3aa57059ace062aef8ab959ee`
(SDK 0.10.0) and
shielded-pool program `ring1GaLCuJnkUMVkX2JeZLTTX17wKsV4fZmPVzXANW`.
Applications select the deployment explicitly:

```dart
final config = WalletConfig(
  rpcUrl: solanaRpcUrl,
  indexerUrl: indexerUrl,
  proverUrl: proverUrl,
  proverTeeNetwork: ProverTeeNetwork.devnet, // or mainnet
);
```

The Rust SDK downloads the network's signed policy, verifies it with its pinned
signing keys, and checks network, version and expiry. It refreshes the policy
with attestation and re-attests once after an enclave key rotation. URLs never
select a policy. A prover off loopback without `proverTeeNetwork` fails `open`
with `WalletError.proverPolicyMissing`, before any request; only a loopback
prover, such as a local test cluster's, gets plaintext requests.

The wallet speaks prover wire version 2: the prover signs each proof and the
program verifies its signature. `proverWire: ProverWire.v1` takes the policy
and the unsigned proofs of version 1, which only a program built with
`unattested-proofs` accepts. The wallet takes the policy file and the proofs
of its version alone and moves to no other; a proof of another version fails
with `WalletError.proofMalformed`.

Earlier program IDs require their matching SDK and deployment for recovery.
The public-seed Flutter example is devnet-only; supply your own signer and
mainnet endpoints when selecting `ProverTeeNetwork.mainnet`.

## Requirements

- Flutter with Dart 3.13.0 or newer. CI checks Flutter 3.47.2 (Dart 3.13.2) and
  3.47.4.
- Android: the NDK named by the app's `android.ndkVersion`.
- iOS: Xcode with its license accepted. The app may use Swift Package Manager
  or CocoaPods.
- Android API 24 or newer and iOS 15 or newer, the Flutter minimums. CI runs
  the clean consumer on Android API 26 and 35 emulators, and checks that every
  object in the iOS native library runs on iOS 16.

Rust is needed only for a build from source, see
[Native libraries](#native-libraries).

The Dart runtime, Rust runtime, and generated Flutter Rust Bridge code are pinned
to **2.11.1** together. Do not override only one of these versions. Regenerate
bindings when upgrading them.

## Native libraries

The plugin downloads precompiled native libraries from the GitHub releases of
this repository:

- Android: `arm64-v8a`, `armeabi-v7a` and `x86_64`, aligned for 16 KB memory
  pages as Google Play requires. Builds from source are aligned too, with any
  NDK. CI checks the alignment of the APK built from the released libraries
  and of one built from source.
- iOS: device (`arm64`) and simulator (`arm64`, `x86_64`), static libraries. The
  package's build hook links the library into `mopro_flutter_bindings.framework`,
  which Flutter bundles with the app.

Each file is signed. Cargokit checks the signature with the Ed25519 public key
in `rust/cargokit.yaml` and ignores a file with an invalid signature.

The release name contains a hash of the Rust sources of the plugin. If no
release matches the sources, for example after a local change, the plugin builds
the library from source. A build from source needs:

- Rust stable with the target of the platform.
- Android: an installed NDK. Set `ANDROID_NDK_HOME` and `ANDROID_NDK_ROOT` to its
  directory if the SDK installation cannot be discovered automatically.
- iOS: rustup's default `~/.cargo` and `~/.rustup`. Flutter runs the build hook
  with few environment variables, without `CARGO_HOME` and `RUSTUP_HOME`.

To always build from source, add `cargokit_options.yaml` to the app directory:

```yaml
use_precompiled_binaries: false
```

iOS builds read a new options file after `flutter clean`.

## Private wallet

`SprWallet` runs the whole flow: registration, deposit, and spends to
private and public recipients. It builds every transaction with the Zolana
Rust client and has the prover at `WalletConfig.proverUrl` prove it (see
[Proving](#proving)). The Solana secret key never enters
the package; your `SolanaSigner` (a platform keystore, a wallet adapter, a
custodian) signs two things:

1. once, the Zolana derivation message. The signature is the seed of the
   wallet's nullifier and viewing keys, which stay in memory for this session.
   A wallet opened from saved keys (see below) skips this.
2. each prepared transaction's message, with the `PreparedTransaction` to show
   the user first: its `operation`, what it moves and to whom, and its
   `feePayer`.

```dart
class KeystoreSigner implements SolanaSigner {
  @override
  String get publicKey => /* base58 account */;

  @override
  Future<Uint8List> signMessage(
    Uint8List message, {
    PreparedTransaction? transaction, // null for the derivation message
  }) => /* show the transaction, ask the user, then sign with Ed25519 */;
}

await initSprMobile();
final wallet = await SprWallet.open(
  signer: KeystoreSigner(),
  config: WalletConfig(
    rpcUrl: rpcUrl,
    indexerUrl: indexerUrl,
    proverUrl: proverUrl,
    proverTeeNetwork: ProverTeeNetwork.mainnet,
  ),
);
await wallet.register();               // once, so others can pay this wallet
await wallet.deposit(BigInt.from(500000000));
await wallet.spend(
  payments: [Payment.private(recipient: registeredAccount, amount: BigInt.from(100000000))],
);
```

- **Payments**: a spend makes one or more payments of one asset and proves them
  together, in one transaction. `Payment.private` is a UTXO for a registered
  account; `Payment.public` moves funds to a Solana account, tokens to its
  associated token account. Your application's own fee is one more private
  output, to its registered collector, on a private send and on a withdrawal
  alike:

  ```dart
  await wallet.spend(payments: [
    Payment.private(recipient: registeredAccount, amount: amount),
    Payment.private(recipient: feeCollector, amount: fee),
  ]);
  await wallet.spend(payments: [
    Payment.public(recipient: destination, amount: amount),
    Payment.private(recipient: feeCollector, amount: fee),
  ]);
  ```

  A spend with `k` private outputs proves with `k + 1` outputs, its change
  included, and public outputs take no proof slot: the circuits take at most 40
  UTXOs for `k <= 1`, 24 for `k <= 3`, 16 for `k <= 7` and 8 for `k <= 15`,
  within `WalletConfig.maxSpendInputs`. Past that the spend fails with
  `WalletError.mergeRequired`; `TokenBalance.limits` says what each width can
  take now (see [Balances](#balances)). The prepared spend's
  `Operation_Spend` lists each output in order. An empty list fails with
  `WalletError.noPayments`, a zero amount with `WalletError.amountZero`,
  before anything is asked of the network.
- **Checking before signing**: `PreparedTransaction.outputOpenings` returns the final
  output openings of a spend in proof order, including change and padding.
  Every opening contains its final blinding; neither the random transaction
  seed nor the derived output seed is exposed. Other transaction types return
  an empty list, and `refresh` preserves the openings.

  Payment policy belongs to the app. The example's `SpendChecks` parses the
  actual Solana v1 message and its default-ring `transact` instruction, reads
  recipient registrations and the output tree from the app's trusted RPC,
  recomputes each published output commitment and checks discovery tags. It
  compares private payments, the app fee, change ownership and public
  withdrawals against the UI request captured before preparation. It permits
  only the token-account creation needed by those withdrawals and caps the
  priority fee at 10,000 lamports. Unknown formats or circuits are refused.
  The signer signs the exact byte snapshot that passed these checks and shows
  the checked payment facts instead of trusting `operation` as evidence.

  This example policy checks spend outputs; it does not validate recipient
  ciphertext decryptability, audit protocol tree fees, or independently
  verify Groth16 proofs. The shielded-pool program verifies proofs during
  execution. Registration, deposit and merge approvals retain their existing
  behavior. Openings are confidential: keep them out of logs and analytics.

- **One transaction**: use `await wallet.transaction(signature)` on a detail
  screen. It requests `getShieldedTransactionsBySignature` and the confirmed
  Solana transaction, decrypts only that signature's events, and returns every
  asset row. It may read asset and recipient registrations, but never calls
  the transaction/UTXO history pagers or warms the spendable-UTXO cache.
  Rows come only from events the confirmed transaction emitted, and the call
  fails when the RPC returns a transaction `signature` did not sign.
  `result.blockTime` is Unix seconds and `result.fee` is the whole Solana
  transaction's network fee in lamports, including priority fees. Both come
  from the existing `getTransaction` response and can be `null` when that
  metadata is unavailable. They may be present while indexing is pending.

  `result.payments` keeps each outgoing payment separate: `recipient`, `mint`
  (`null` for SOL), `amount` in base units, and `isPublic`. Private payments
  have `isPublic: false`; public withdrawals have `true`, including when the
  same transaction also pays a private privacy fee. Identify an application's
  fee by its collector address; the SDK does not infer it from the amount.
  Own change and padding are excluded, and payments to the same recipient
  are not combined. Public SPL recipients are the actual settlement token
  accounts, not their wallet owners. Incoming payments and self transfers
  return an empty outgoing list. `ready` carries rows and outputs; `incomplete`
  does only when it leaves out an unregistered asset.

  ```dart
  final result = await wallet.transaction(signature);
  switch (result.status) {
    case LookupStatus.ready:
      showRows(result.entries); // Empty means no rows for configured assets.
    case LookupStatus.pendingIndexing:
      showIndexing(); // The indexer has not reached result.slot yet.
    case LookupStatus.notFound:
      showUnavailable(); // Neither indexer nor confirmed RPC found it.
    case LookupStatus.incomplete:
      showDetailsUnavailable(); // Never a guessed amount.
  }
  ```

  Network errors throw `WalletError`. `notFound` does not prove a transaction
  never existed: an RPC may prune old transactions. A fresh wallet can read
  deposits, received UTXOs, merges, default-ring sends with authenticatable
  recipient outputs, and public withdrawals without first scanning its input
  UTXOs. A missing confirmed transaction, indexed events that are not exactly
  the events it emitted, missing settlement metadata, unsupported spend formats, and recipient-tagged dummy
  padding without an opening return `incomplete`. The
  last case can occur on an exact-balance private send with no change: a cold
  reader cannot tell that padding from an unreadable recipient UTXO. These
  return no rows.

  A wallet that discovers assets also returns `incomplete` when an output's
  asset is not in the registry, with the rows and outputs of the other assets,
  the same rows `activity()` lists for the signature.

  For a payment the app prepared, retain its exported snapshot and pass the
  prepared transaction (or its restored instance) to authenticate the padding:

  ```dart
  final details = await wallet.transaction(signature, prepared: payment);
  ```

  Each dummy opening must match the published commitment and tree. Recipient
  outputs and public settlements still undergo the normal checks; saved amounts
  are never used to guess a result. This also works after restoring a prepared
  payment on a fresh wallet, without a history scan. Keep snapshots private.

  `incomplete` describes activity details, not payment confirmation. Use
  `confirm(payment, signature)` or `waitForTransaction(signature)` to recover
  confirmation; do not rebuild or repay because activity details are unavailable.
  If the snapshot is unavailable, `activity()` can reconstruct the wallet's
  history from its input UTXOs at the cost of a full scan.

  Every `ActivityEntry` from this method, `activity()` and `overview()` has
  `{signature, slot, index}`. `index` is the pool's immutable asset id (1 for
  SOL), so it does not move when rows are filtered or another asset is added.
  Mobile rows aggregate one asset per signature; this index is not the TS
  SDK's per-output leaf index and should not be compared numerically with it.

  Rows also carry `blockTime` in Unix seconds. `activity()` and `overview()`
  fill it with `getBlockTime`, newest slots first, for at most 32 uncached
  slots per read and eight requests at a time, so a long history does not
  hold up balances; the remaining rows get their time on a later read.
  Timestamps are cached for the open wallet, including those learned by
  `transaction()`. A slot the RPC has no time for leaves `null` and is asked
  for again after 30 seconds, doubling after every further miss, so a
  non-archival RPC's old slots are not re-read on every call. Balances and
  amounts still return normally. The indexer does not need to change.

  For outgoing rows, `recipients` contains sorted, unique non-own private
  recipient addresses read from published tags, with no extra registry or
  transaction calls; ring discovery tags are omitted because they are not
  wallet addresses. Tags do not identify assets, so a multi-asset signature
  repeats its recipients on each outgoing row, and `transaction()` returns
  the same rows as activity and overview. Use `result.payments` for individual
  amounts, assets and public destinations. The aggregated `kind` remains
  `sent` when any private payment goes to another wallet, including a
  withdrawal's fee collector.

- **What is public**: a deposit shows this account, the asset and the amount.
  A spend shows this account, the asset, each public output's recipient and
  amount, and the Solana address each private output's UTXO is tagged with
  on chain, so anyone can see which accounts a spend paid privately; the
  private amounts and the change are hidden. The indexer learns this wallet's
  view tags, so `allowInsecureHttp` on `open`, which lets the default
  transport use a plaintext URL off loopback, is only for a local test
  cluster.

- **Tokens**: the wallet holds every SPL Token or Token-2022 mint the
  shielded pool registered. It reads a mint's asset id and token program the
  first time a call names the mint, and when a read meets UTXOs in a mint it
  does not know yet, it reads the pool's registrations once and decrypts the
  transactions it already fetched again. UTXOs in an asset the pool has not
  registered are left out. To hold only some mints, list each in
  `WalletConfig.mints` with the token program that owns it, as your Solana SDK
  reads it:

  ```dart
  mints: [
    MintConfig(
      mint: 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v',
      tokenProgram: 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA',
    ),
  ],
  ```

  The wallet then reads only the asset id the shielded pool registered for
  each. Pass `mint` (base58) to a call; no `mint` is SOL. Amounts are in base
  units. With a list, a mint that is not in it fails with
  `WalletError.mintNotConfigured`, a token program that is neither SPL Token
  nor Token-2022 fails `open` with `WalletError.invalidTokenProgram`, and
  UTXOs in other mints are left out.
  A mint the pool has not registered yet has no balance and no history, and
  the other assets read as usual. Its first deposit registers it: the
  transaction creates the mint's registry entry and vault before the
  deposit, this account pays their rent, and `Operation.deposit` has
  `createsSplInterface` set so the approval screen can say so. A pool that
  lets only its authority register mints refuses that deposit with
  `WalletError.assetNotSupported`, as it refuses a spend or merge of a mint
  it has not registered. Two first deposits of one mint prepared at the same
  time both register it, so the second to land fails.
  `balances()` lists the private balance of SOL and of each mint the wallet
  knows.
  A public token output goes to the recipient's associated token account.
  When the recipient has none for the mint, the transaction creates it ahead
  of the spend and the fee payer pays its rent (about 0.002 SOL);
  `Operation.spend`'s `createdTokenAccounts` names those recipients, for the
  approval text. Transaction fees are paid in SOL by this account.
- **Public accounts**: read public SOL and token balances with your
  application's own Solana client.
- **Registration**: `registrationStatus()` is `notRegistered`, `registered` or
  `conflict`. A conflict means the account's user record holds other keys: set
  by another app, by a key rotation, or derived by a signer whose signatures
  change between calls. `register()` then fails with
  `WalletError.registrationConflict` and never replaces them. The wallet can
  still spend its own UTXOs.
- **Recipients** of a private output are Solana accounts that have
  registered. An unregistered one fails with
  `WalletError.recipientNotRegistered`; a public output pays it publicly.
  The RPC and the indexer must hold the same keys for a recipient, or the
  spend fails with `WalletError.recipientKeysMismatch`.
- **History**: `activity()` lists the transactions that moved this wallet's
  UTXOs, newest first, as `deposit`, `received`, `sent`, `withdrawal` or
  `selfTransfer` (merges and transfers to itself), one entry per asset. The
  Zolana SDK reads and classifies them. The indexer does not mark
  withdrawals: a spend with a UTXO for another wallet is `sent`, for its
  whole total, fee and public outputs included; one with only public
  outputs, whose UTXOs are all this wallet's own, is a `withdrawal`.
- **Freshness**: the wallet keeps no chain state. `balances()`,
  `privateBalance()`, `activity()` and every spend read the wallet's UTXOs from
  the indexer when they run, and `spend` and `deposit` return once the indexer
  has the transaction, so UTXOs spent by another session or device are never
  picked. Each of those reads is a full read of the wallet's UTXOs: a screen
  that shows balances and history calls `overview()`, which returns both from
  one read, and filters by asset itself. With `WalletConfig.reuseUtxosMs`, a
  spend prepared within that many milliseconds of the last read takes its
  UTXOs from that read instead of reading again, which saves a send screen
  that just showed the balance the indexer round trips; a send or a
  confirmation ends the reuse. A UTXO spent elsewhere in that window fails
  the spend when it is sent, with `WalletError.utxosAlreadySpent`, as one
  spent right after a read would.
- **Errors** are `WalletError`s that say what happened, with its data; the
  table below lists them. Errors never contain key material.
- **Calls side by side**: a read does not wait for a proof, and two spends
  prepared at once take different UTXOs, or the second fails with
  `WalletError.utxosReserved`. Each call holds one thread of the bridge's
  pool, which has one per CPU core: with that many calls waiting, such as
  proofs, the next call waits for a thread.
- **Tests**: `package:spr_mobile/testing.dart` exports `WalletBackend`, which
  a test implements over a fake of the native wallet and passes as the
  `backend` of `SprWallet.open`.

- **Lock and account switch**: call `wallet.close()`. Operations not yet
  started fail with `WalletError.walletClosed`, and so does a running prepare:
  the application never receives a transaction after the lock. A send that was
  running still reports `transactionOutcomeUnknown` or `transactionNotIndexed`
  with its signature. Nothing is submitted after the call and an open signer
  prompt's answer is dropped, so lock the UI without awaiting `close()`. The
  package's default transport aborts its requests in flight at once; an
  application's transport should abort its own when the application locks.
  `close()` waits for the native calls already made, those still waiting for
  a thread included. Then it releases the native wallet and its keys; copies
  of a secret that Dart or the bridge made are not guaranteed to be erased.
  Open the next account after `close()` completes. A transaction already
  submitted is not recalled.

### Errors

Every failure throws one of these `WalletError` variants. Amounts are in base units, accounts and mints base58.

| Variant | Data | When |
|---|---|---|
| `insufficientPrivateBalance` | `requested`, `available` | the spendable UTXOs of the asset do not cover the amount |
| `mergeRequired` | `amount`, `maxInputs` | the amount needs more UTXOs than one spend takes |
| `tooManyInputTrees` | `trees`, `maxTrees` | the UTXOs that cover the amount are on more trees than one spend takes (2) |
| `amountZero` | | the amount of a spend is zero |
| `noPayments` | | a spend pays nothing |
| `nothingToMerge` | `mint` | fewer than two UTXOs of the mint are free to merge on any one tree |
| `mergingDisabled` | | the account's record does not enable merging |
| `indexerBehind` | `indexerSlot`, `rpcSlot` | the indexer did not reach the RPC's confirmed slot within about ten seconds |
| `utxosAlreadySpent` | | the chain already spent a UTXO the transaction spends: the indexer was behind when it was prepared |
| `utxosReserved` | `amount` | only UTXOs a prepared spend reserves would cover the amount |
| `recipientNotRegistered` | `recipient` | the recipient has no shielded address in the registry |
| `recipientKeysMismatch` | `recipient` | the RPC and the indexer hold different shielded keys for the recipient, or the indexer none |
| `registrationConflict` | `owner` | the registry holds other keys for this account |
| `assetNotSupported` | `mint` | the shielded pool has not registered the mint, and this call cannot: a spend, a merge, or a deposit the pool lets only its authority register; or the mint is not an SPL Token or Token-2022 mint |
| `mintNotConfigured` | `mint` | `WalletConfig.mints` lists mints and this one is not among them |
| `invalidMint` | `mint` | not a base58 key |
| `invalidTokenProgram` | `mint`, `tokenProgram` | the configured token program is neither SPL Token nor Token-2022 |
| `invalidPubkey` | `value` | not a base58 public key |
| `invalidMaxSpendInputs` | `maxInputs`, `limit` | `WalletConfig.maxSpendInputs` is outside 1 to 40 |
| `invalidDerivationSignature` | | the signature is not the account's over the derivation message |
| `invalidWalletKeys` | | saved keys are malformed or do not match their public keys |
| `signatureInvalid` | | a signature is malformed or not the signer's over the message |
| `signatureCountMismatch` | `expected`, `got` | `submit` received the wrong number of signatures |
| `transactionOutcomeUnknown` | `signature`, `message` | a send went unanswered and whether it landed could not be told; wait for it before sending it again |
| `transactionNotIndexed` | `signature`, `message` | the transaction landed and the indexer did not have it in time; never send it again, and wait for it with `waitForTransaction` |
| `proverPolicyMissing` | | a prover off loopback without `WalletConfig.proverTeeNetwork` |
| `proofMalformed` | | the prover's response is not a proof of the pinned proving key |
| `proofInvalid` | | the proof does not verify against the pinned verifying key |
| `walletClosed` | | the wallet was closed, before the call or while it ran |
| `client` | `message` | any other Zolana client failure, such as a transport failure (`transport failed: ...`), with `api-key` values masked |

Match on the variant classes, `WalletError_InsufficientPrivateBalance` and so
on, to read the data:

```dart
try {
  await wallet.spend(payments: [Payment.private(recipient: account, amount: amount)]);
} on WalletError catch (e) {
  final text = switch (e) {
    WalletError_InsufficientPrivateBalance(:final available) =>
      'Only $available lamports available',
    WalletError_RecipientNotRegistered() => 'Recipient not registered',
    _ => '$e',
  };
}
```

### Opening from saved keys

`exportKeys()` returns the wallet's four derived keys. Save them in the
device's secure storage, and later open the wallet without a derivation
signature:

```dart
final keys = await wallet.exportKeys();
// later
final wallet = await SprWallet.openWithKeys(
  config: config,
  solanaPublicKey: account,
  keys: keys,
  signer: KeystoreSigner(),            // optional
);
```

| Field | Bytes | Encoding |
|---|---|---|
| `viewingPrivateKey` | 32 | clamped X25519 secret |
| `viewingPublicKey` | 33 | `0x04` and the X25519 u-coordinate |
| `nullifierPrivateKey` | 31 | nullifier secret |
| `nullifierPublicKey` | 32 | Poseidon hash of the nullifier secret |

`openWithKeys` checks each private key against its public key and fails with
`WalletError.invalidWalletKeys` otherwise; the error never contains key bytes.
Keys of another account open under another shielded address, and
`registrationStatus()` reports `conflict` for them. Without a `signer`,
`register`, `setMerging`, `merge`, `deposit` and `spend` throw a `StateError`
before they prepare anything; the `prepare` methods, `submit` and `confirm`
work. A `signer` for another account is an
`ArgumentError`.

The keys cannot move funds: spending needs the Solana account's signature.
They show the wallet's private balances and history and link its spends.
Keep them in device-only secure storage, without cloud sync or backups, per
account and network, and never send them to a backend. Store either the keys
or the 64-byte derivation signature, which derives the same keys, not both.

### Signing and sending in the application

`register`, `deposit` and `spend` prepare, sign with the `SolanaSigner` and
submit. An application that approves, signs and sends transactions itself
uses the `prepare` methods and reports back:

```dart
final tx = await wallet.prepareSpend(
  payments: [Payment.private(recipient: account, amount: amount)],
);
// Show tx.operation and tx.feePayer, sign tx.message with each of
// tx.signers, send it.
await wallet.confirm(tx, signature); // base58 transaction signature
```

For a new wallet, `prepareRegistration(enableMerging: true)` adds
`set_merge_encryption(PoseidonCtrV1)` after register in the same message.
The option defaults to `false`. An already registered wallet still returns
`null`; use `prepareMerging(true)` for it. Enabling merges lets anyone holding
the wallet's nullifier secret and UTXOs combine them without moving funds.

`tx.operation` has one variant per kind of transaction, each with only its own
fields (amounts in base units, `mint` `null` for SOL). Match on it as on
`WalletError`; the compiler checks that the switch covers every kind.

```dart
final text = switch (tx.operation) {
  Operation_Registration() => 'Register for private payments',
  Operation_Deposit(:final amount) => 'Shield $amount',
  Operation_Spend(:final payments) => 'Send ${payments.map((p) => switch (p) {
    Payment_Private(:final recipient, :final amount) => '$amount privately to $recipient',
    Payment_Public(:final recipient, :final amount) => '$amount publicly to $recipient',
  }).join(', ')}',
  Operation_Merging(:final enabled) => enabled ? 'Allow merges' : 'Stop merges',
  Operation_Merge(:final amount) => 'Combine UTXOs holding $amount',
};
```

`confirm` checks that `signature` is the fee payer's signature over
`tx.message`, waits until Solana confirms it and, for shielded-pool
transactions, until the indexer has it. `submit(tx, signatures)`
sends through the wallet's RPC instead.

- `prepareSpend` takes an optional `feePayer`, for example the application's
  backend. It pays the network fee instead of this account and signs first:
  `tx.signers` is `[feePayer, owner]`, and the fee payer's signature is the
  transaction signature. The proof binds the fee payer, so choose it at
  prepare. `spend` always uses this account.
- `prepareRegistration` takes a `feePayer` too: it pays the network fee and
  the record's rent, and `tx.signers` is `[feePayer, owner]`. `register`
  always uses this account.
- Every `prepare` method, and `register`, `deposit`, `spend`, `setMerging`
  and `merge`, accepts `priorityFeeLamports`: a total priority fee per
  transaction, in lamports. Omitting it uses `WalletConfig.priorityFeeLamports`;
  omitting both adds no priority fee. Pass zero to override a configured fee.
  The fee is written into the v1 message header before signing and exposed as
  `tx.priorityFeeLamports`. It is added to the base transaction fee and is
  independent of the compute limit, including when a spend creates token
  accounts. `refresh` preserves it; prepare again to change it.
- The message carries a recent blockhash: `tx.lastValidBlockHeight` is the
  last block height at which it can land, about 150 blocks (60–90 s) after it
  was prepared. For a slower approval, `wallet.refresh(tx)` returns it with a
  new blockhash and the same proof; sign the new `message`. It holds the
  UTXOs of `tx`: a `release` of either frees them, and so does a verdict of
  either, except the chain's refusal of `tx` before the refreshed one's, and
  that of the refreshed one while `tx` is being sent or may have gone out.
  The proof stays
  valid while the trees still hold the roots it was built on (a state tree
  keeps its last 500); after that the program rejects it as stale, and the
  spend is prepared again.
- A prepared spend reserves the UTXOs it spends, in memory, in this open
  wallet only. The next spend selects other UTXOs until the spend's outcome
  is known through `submit` or `confirm`, it is released with
  `wallet.release(tx)` (for example when the user declines it), or it is
  past its `lastValidBlockHeight`. A spend that needs a reserved UTXO fails
  with `WalletError.utxosReserved`; `TokenBalance.reserved` says how much the
  reserved UTXOs hold. `register`, `deposit` and `spend` release the UTXOs
  themselves when signing fails. A send with a verdict releases them at
  once: the chain refused it or it spent a UTXO the chain already had.
  A later `submit` or `confirm` of the spend holds them again; `submit`
  fails with nothing sent when another prepared transaction holds one by
  now, unless the spend may have gone out before.
  An unknown outcome leaves reservations unchanged; their block height
  still limits their lifetime. Reservations do not replace the application's
  pending-payment tracking.
- After a restart, call
  `wallet.waitForTransaction(signature, lastValidBlockHeight: height)` with
  the signature saved before sending. It searches RPC history, returns a
  confirmed chain error when available, and waits for indexing on success.
  Only the RPC's confirmed status settles a transaction; an indexed event
  alone does not, and the indexer has it once it has its event in the
  confirmed slot. Missing history remains
  `WalletError.transactionOutcomeUnknown`, including after blockhash expiry.
  The optional height stops waiting early; it does not establish non-inclusion.
- A send can fail after the transaction went out, for example when the RPC
  loses its confirmation. `submit` uses the same recovery checks. When its
  outcome remains unknown, keep the signature and call `waitForTransaction`
  again before preparing a replacement payment. `confirm` applies those
  checks when the application sends the transaction itself.
- Balances, activity and every spend first wait for the indexer to reach
  the RPC's confirmed slot, so a spend made moments ago, in this session or
  another, is read. An indexer still behind after about ten seconds fails
  with `WalletError.indexerBehind`; try again once it catches up.
- A spend can still select a UTXO the chain has already spent, when the
  spend landed after that slot. It fails with
  `WalletError.utxosAlreadySpent`, before or after sending; prepare it
  again once the indexer has the spend.

### Recovery

`example/lib/recovery.dart` covers three cases, and
`example/integration_test/recovery_test.dart` runs them on devnet:

- **A new phone**: open the wallet with `SprWallet.open(signer: ...)`,
  exactly as on first use. The same account derives the same keys, and every
  UTXO and the history are read from the indexer; nothing from the old phone
  is needed.
- **Reopening without a signature**: after that first open, save
  `exportKeys()` in the platform keystore and open with
  `SprWallet.openWithKeys` from then on (see
  [Opening from saved keys](#opening-from-saved-keys)). Keys that fail with
  `WalletError.invalidWalletKeys` are derived again from the signature.
- **The app closed while sending**: sign the prepared transaction in the
  application and, before `submit`, save its signature (the fee payer's,
  base58) in storage that survives a restart. Keep it when `submit` fails
  with `WalletError.transactionOutcomeUnknown`,
  `WalletError.transactionNotIndexed` (the payment succeeded and the indexer
  did not have it in time), or with
  `WalletError.walletClosed` because the app locked during the send; drop it
  on any other result. Save the transaction's `lastValidBlockHeight` with
  it. After a restart, call `waitForTransaction(signature,
  lastValidBlockHeight: height)` before anything else is sent. The example's
  `saveAndSend` and `settlePendingSend` retain the saved send on those errors:

```dart
try {
  await saveAndSend(wallet, signer, pending, tx);
} on WalletError_TransactionOutcomeUnknown {
  // Keep the signature: expiry alone does not make a replacement safe.
  await settlePendingSend(wallet, pending);
} on WalletError_Client {
  // The payment may have succeeded: finish indexing before sending again.
  await settlePendingSend(wallet, pending);
}
```

`waitForTransaction` searches RPC history, including transactions no longer
in the recent status cache. If it does not establish an outcome,
it returns `transactionOutcomeUnknown`, even after `lastValidBlockHeight`.
That height stops waiting early; it does not prove the payment never landed.
The application keeps the pending signature and decides when to check again.

### Sponsored cache merges (v0.6)

For a backend that accepts `[CreateCache, MergeTransact]`, prepare each merge
with `prepareCachedMerge`, then use each merge's `cachedOutput` in the final
`prepareCachedSpend`. `prepareMerge` is the ordinary tree flow; its `feePayer`
does not create a cache transaction.

```dart
// Plan from actual unreserved UTXOs, grouped by mint and tree. Choose enough
// value for the payment and persist every slot's ordered IDs with the run.
final utxos = await wallet.spendableUtxos();
final ids = utxos
    .where((utxo) => utxo.mint == mint && utxo.treeId == treeId && utxo.mergeable)
    .take(8)
    .map((utxo) => utxo.id)
    .toList();
// Terms and slot assigned by your authenticated backend run.
final merge = await wallet.prepareCachedMerge(
  target: CacheTarget(
    sponsor: sponsor, nonce: nonce, treeId: treeId, expiresAt: expiresAt,
    slot: slot, maxPriorityFeeLamports: priorityCap, computeUnitLimit: mergeCu,
  ),
  inputs: MergeInputs.exact(ids: ids),
  priorityFeeLamports: BigInt.from(5000),
);
final snapshot = await wallet.exportPreparedTransaction(merge);
// Persist snapshot securely BEFORE handing merge.message to the relayer.
// The sponsor signs; the wallet user does not sign this merge.
// After the relayer submits it, check its predicted output in the cache:
await wallet.verifyCachedOutputs([merge.cachedOutput!]);
final payment = await wallet.prepareCachedSpend(
  payments: [Payment.public(recipient: destination, amount: amount)],
  cachedInputs: [merge.cachedOutput!], // Or distinct slots of this same cache.
  priorityFeeLamports: BigInt.from(5000),
);
// Persist payment too, independently check its outputs, obtain user approval,
// sign payment.message and submit. No sponsor signature is needed here.
```

Cached payment preparation uses only the supplied cached inputs, from one
cache and one asset. Cached merges select original UTXOs from the target tree (24 by default,
50 at most with CreateCache); each round writes one slot. Merge outputs are also
published to the tree, but the cache removes the final payment's wait for their
indexed inclusion paths. Existing input/witness discovery still uses the indexer.

`spendableUtxos()` scans now and returns the commitment `id` (64 lowercase hex
characters), `mint` (`null` for SOL), `amount` (`BigInt` base units), `treeId` and
`mergeable`. It excludes zero-value UTXOs, ring-bound UTXOs and this wallet's
reservations, including predicted cache outputs. Data-bearing default-ring UTXOs
are marked `mergeable: false`. As with balances, unresolved assets are omitted;
`overview().unresolvedAssets` reports them. IDs survive rescans and restarts of
the same wallet on the same deployment. No nullifiers, keys or blindings are
exposed. Listing does not reserve UTXOs, and its order is not a planning contract.

`MergeInputs.exact` infers the asset and requires exactly 2–50 distinct,
available, unreserved, nonzero plain UTXOs of that asset on the target tree.
The SDK never substitutes, truncates or sorts them: the first input determines
the merge output's blinding. `MergeInputs.smallest` selects the smallest UTXOs
of a mint. A tree's UTXO count alone does not establish sufficient payment value;
sum the planned amounts and check the final spend's input limit before paying
for a run. The current mobile/backend contract uses one input/output tree.

Save the ordered IDs for **all** rounds before submitting merges, and prevent
conflicting spends until the run is settled. Prepared transactions reserve their
inputs; unprepared rounds have no SDK reservation. This protection is local to
the wallet instance, not a lock against another device or an authorized merger.
After a restart, restore prepared transactions before planning more work.

Retry a submitted merge with its saved bytes and reconcile its signature and
expected cache commitment. Rebuilding with the same ordered IDs and output tree
preserves the commitment, but encryption salts, proofs and transaction bytes can
change. Release the earlier reservation only after reconciliation establishes
that rebuilding is appropriate. `refresh` changes the blockhash, not proof roots
or run expiry. Our example relayer only accepts identical retries; it rejects
replacement messages, including refreshed ones. A production relayer must
explicitly support reconciled replacements under the original run terms.

`verifyCachedOutputs` checks the confirmed account's owner, layout, run metadata
and exact output commitments. A not-yet-created or wrong cache fails, so wait or
reconcile the relayer submission before proceeding. The fee is chosen before
preparation and must fit the run's priority cap. Full quote/prepayment validation
is the backend's responsibility. Cache cleanup is separate from the user payment
in the example, after expiry, so it does not add a sponsor signature.

Save snapshots and submission signatures across rounds. On restart, reopen the
same wallet and call `restorePreparedTransaction(snapshot)` before allowing new
spends; restored transactions include cache descriptors, openings and input
reservations. Snapshots contain private data and are authenticated, **not
encrypted**. Store them securely. Cached and restored reservations require an
explicit release or a settled outcome; a lost submission response or an expired
blockhash does not make a replacement payment safe. Refresh only an unsigned
payment; it rechecks cache validity but cannot renew its expiry or proof roots.

The [runnable proxy/relayer example](example/backend/README.md) includes
`x-sf-auth`, synchronous and queued proof routes, persistent run recovery and a Flutter entry
point (`example/lib/main_sponsored.dart`). Both use upstream
`7090c22c34ce45d3aa57059ace062aef8ab959ee` and the artifacts in
this checkout. These mobile APIs are unreleased; e30b328a does not expose them.
See the example for migration boundaries, trusted TEE policy configuration and
the production responsibilities it intentionally leaves to the client backend.

### Proving

Every spend and merge is proved by the prover at `WalletConfig.proverUrl`: a
Zolana prover, the Helius gateway, or the application's backend as a proxy of
one.

- **The requests**: the wallet asks the prover with the Zolana SDK's own
  prover client, through the wallet's transport (see
  [Networking](#networking)). It sends
  `POST <proverUrl>/prove/<key>` with `Content-Type: application/json`,
  `X-Sync: true` and the proof request as the body. `<key>` is the proving
  key's name without `.key`, for example `transfer_confidential_2_2`. The
  query of `proverUrl` (an `api-key`, for example) stays on every request.
  When the prover queues the proof and answers with a `jobId`, the wallet
  polls `GET <proverUrl>/prove/<key>/status?jobId=<jobId>` until the job
  completes or fails. Set `WalletConfig.proverSyncOnly: true` when the backend
  supports synchronous responses only; queued or asynchronous fallbacks then
  fail without sending a status-polling request.
  The Helius gateway (`https://*.helius-rpc.com/v1/spr`) routes proofs
  by their body, so for it the paths are `/prove` and `/prove/status`.
- **Attestation**: from every prover but a loopback one, the Helius gateway
  included, the wallet first fetches
  `GET <proverUrl>/attestation?nonce=<hex>`, checks that the prover
  matches the signed policy of `WalletConfig.proverTeeNetwork`, and encrypts
  every request body to it, with `Spr-Tee` and `Spr-Tee-Enc` headers.
  POST ciphertext is in the octet-stream body; encrypted GET uses the
  `Spr-Tee-Ciphertext` header. Each request is bound to its method and
  its route below `proverUrl`. A prover that does not attest fails every
  spend: no setting sends it plaintext, and with `proverTeeNetwork` set a
  loopback proxy gets encrypted requests too. Signed policies refresh
  automatically and fail closed on invalid signatures, expiry or rollback.
  Verification checks vendor evidence, freshness, nonce/key binding and the
  policy's deployment measurements and key/GPU constraints.
- **Attested proofs**: a prover of wire version 2 signs each proof, and the
  wallet puts that attestation into the transact or merge instruction. The
  shielded pool requires it once a network's program ends the
  `unattested-proofs` window; a version 1 prover's proofs carry none.
- **The application's backend** serves these routes, the attestation
  included, as a proxy of an attested Zolana prover: it forwards the body
  and the `X-Sync` / `X-Async` and `Spr-Tee*` headers to the same route
  of the prover, and returns the prover's status, headers and body as they
  are. The response carries the proof's `provingKeySha256`, which the
  wallet checks. A Zolana prover that serves these routes can also be
  `proverUrl` directly.
- **Verification on the device**: the wallet verifies the proof against the
  pinned verifying key and the public input it computed itself, before it
  builds the message. A response that is not a proof of the pinned key fails
  with `WalletError.proofMalformed`, a proof that does not verify with
  `WalletError.proofInvalid`.
  A bad proof never reaches the user's approval. A failed request fails with
  a `WalletError.client` holding the prover client's error, `prover server error: ...` (for example
  `status 401 Unauthorized: ...`), `api-key` values masked.
- **Privacy**: the request carries the transaction's full witness: the UTXOs
  it spends and creates, their amounts and owners, and the wallet's nullifier
  secret (the `nullifierPrivateKey` of `exportKeys()`). Encrypted to the
  attested prover, only the enclave reads it, not a backend or gateway that
  relays it. A loopback prover gets it in plaintext.
  None of them can move funds: every spend needs the account's signature.
  With the default transport,
  `open` refuses a plaintext `proverUrl` off loopback.
- **Retries**: the prover client sends the proof request again only when no
  response arrived. When the status arrived and the body was lost, it fails
  instead, so the prover does not prove the same spend twice (see
  `TransportResponseLost` below).

Current limits: a spend takes at most `WalletConfig.maxSpendInputs` UTXOs
(40 when unset, the most a key supports) from at most two trees and fails
with `WalletError.mergeRequired` or `WalletError.tooManyInputTrees` beyond
that (see [Merges](#merges)). A spend of zero fails with
`WalletError.amountZero`. Proof time grows with the UTXOs a spend takes, so
set the cap to the wait you accept, and merge before spends need more:
`TokenBalance.utxos` says how
many UTXOs each balance is in, and `TokenBalance.limits` what one spend can
take now.

### Balances

`balances()` returns one `TokenBalance` per asset held, and `overview()` the
same from one read with the history and `unresolvedAssets`:

- `amount` is what the indexer has confirmed for this wallet, `reserved`
  included. A payment or change on its way appears once its transaction is
  confirmed and indexed.
- `utxos` is how many spendable UTXOs the amount is in.
- `reserved` is the part of `amount` in UTXOs this wallet's prepared spends
  hold. Reservations live in memory, in this open wallet only.
- `limits` has one `SpendLimit` per proof width the pinned keys offer (2, 4,
  8 and 16 outputs), ascending: the most one spend of up to that many outputs
  can take now without a merge, from the unreserved UTXOs, largest first,
  within the width's UTXO cap and `WalletConfig.maxSpendInputs`, from at
  most two trees. A spend with `k` private outputs uses `k + 1` outputs, and
  public outputs take no slot: a withdrawal, a withdrawal with one private
  fee, or a send to one wallet reads the entry with `outputs: 2`, a send to
  one wallet with a fee the entry with `outputs: 4`. The limits include any
  application fee the spend pays. Every amount up to a limit selects; one
  more fails with `WalletError.mergeRequired`,
  `WalletError.tooManyInputTrees` or `WalletError.insufficientPrivateBalance`.

`overview().unresolvedAssets` lists asset ids and mints found in wallet UTXOs
that remain unresolved after refreshing the pool's registrations. Those UTXOs
are excluded from balances and activity. Senders can supply unregistered asset
ids, so these UTXOs do not make the whole read fail. Show the known balances
and mark the portfolio as incomplete while either list is non-empty. Later
reads include the UTXOs if their assets become registered. Mints excluded by
`WalletConfig.mints` also appear in these lists.

### Merges

A merge combines up to 52 UTXOs of one asset on one tree into one UTXO of
their sum. Merge when a spend fails with `WalletError.mergeRequired` or
`WalletError.tooManyInputTrees`, then prepare the spend again; or before
that, when `TokenBalance.utxos` grows past what a spend should take, or
`TokenBalance.limits` falls short of what the user wants to send, so that
spends stay narrow and fast.

```dart
await wallet.setMerging(true); // once per account; this account signs
final signature = await wallet.merge();
```

- **Turning merging on**: `setMerging(true)` (or `prepareMerging(true)` to
  sign in the application) writes it to this account's user record; `null`
  when the record already says so, and `mergingEnabled()` reads it. Until
  then a merge fails with `WalletError.mergingDisabled`. It fails for an
  account that is not registered, which
  `prepareRegistration(enableMerging: true)` registers with merging on.
- **What a merge takes**: `prepareMerge` takes the smallest UTXOs of `mint`
  (SOL when null) on the tree that holds the most of them, at most
  `maxInputs` (24 by default, bounded by the pinned merge shape), and leaves out UTXOs that
  prepared spends reserve. Fewer than two fails with
  `WalletError.nothingToMerge`. It reserves its UTXOs as a spend does.
- **Who signs**: nobody but the fee payer. `feePayer` (this account when
  null) pays and signs alone, so the application's backend can pay for it.
- **Proving**: as for spends, through `proverUrl`. The pinned merge shapes
  are 8, 24 and 52 inputs.
- **What the prover receives**: for each UTXO its amount,
  blinding, asset, nullifier and Merkle paths; the account's owner hash and
  nullifier public key; and the wallet's **nullifier secret**. No signing or
  viewing secret. The prover learns every merged amount and the merged UTXO,
  and keeps the nullifier secret; it cannot move funds.
- **Expiry**: the proof can be sent by anyone who holds it, until ten
  minutes after `prepareMerge`; after that the program refuses it.
  `refresh` gives a new blockhash but does not extend the expiry.
- **Stopping halfway**: each merge is its own transaction, and the wallet
  reads its UTXOs from the indexer every time. An application that stops
  between merges, or after preparing one, just prepares the next. A merge
  that was sent is confirmed with `waitForTransaction(signature)`; one that
  was not is gone with its expiry. A merge and a spend that share a UTXO
  cannot both land: the second fails, and is prepared again.
- **History**: a merge reads as `selfTransfer` of the merged amount.
- **Visible on chain**: the account (it is the owner of the record), the
  tree, and roughly how many UTXOs; not the asset or any amount.

### Networking

The wallet never opens a connection. Every request, Solana RPC and indexer
calls (`POST`, JSON) and proof requests with the prover's policy and
attestation (see [Proving](#proving)), goes through one transport in Dart:

- By default, the package's own transport on `package:http`: one connection
  pool per wallet, closed with `close()`. `open` and `openWithKeys` refuse a
  plaintext (`http`) URL off loopback in the config before anything else, with
  an `ArgumentError` that names the field, unless `allowInsecureHttp: true`
  is passed. It follows redirects, fails a request that takes longer than
  its `timeoutMs`, body included, stops reading a body past
  `maxResponseBytes`, and throws `TransportResponseLost` when a body fails
  after the status arrived.
- Or the application's: pass a `transport` to `SprWallet.open` or
  `SprWallet.openWithKeys` to send through your own stack (a proxy,
  certificate pinning, your backend). Headers, timeouts and which URLs it
  accepts are then yours; `allowInsecureHttp` does not apply.

```dart
final client = http.Client();

Future<TransportResponse> send(TransportRequest request) async {
  final clock = Stopwatch()..start();
  // `timeoutMs` bounds the whole request, body included.
  final timeout = Duration(milliseconds: request.timeoutMs);
  final response = await client
      .send(
        http.Request(request.method, Uri.parse(request.url))
          ..headers.addAll(request.headers)
          ..bodyBytes = request.body,
      )
      .timeout(timeout);
  try {
    final body = http.ByteStream(response.stream.timeout(timeout)).toBytes();
    return TransportResponse(
      status: response.statusCode,
      headers: response.headers,
      body: await body.timeout(timeout - clock.elapsed),
    );
  } catch (error) {
    throw TransportResponseLost(response.statusCode, error);
  }
}

final wallet = await SprWallet.open(
  signer: KeystoreSigner(),
  config: config,
  transport: send,
);
```

- The request carries the method, the URL with its `api-key` parameter, the
  content type of a `POST` and the prover client's headers on a proof
  request; nothing else. Send it as it is. A proof request's body is the
  transaction's witness, the nullifier secret included, encrypted to the
  attested prover: do not log it.
- A request may set `maxResponseBytes`: stop reading and throw when the body
  exceeds it.
- Return the response whatever its status, with its headers: a prover
  inside a TEE marks its encrypted body in them. Throw only when there is no
  response (no network, DNS, TLS, a timeout). The wallet then fails with a
  `WalletError.client` whose message holds `transport failed: ` and the
  exception message, never its stack trace, `api-key` values masked.
- When the status arrived and the body could not be read (a reset or a
  timeout while reading it), throw `TransportResponseLost(status, error)`.
  The server has the request and may be acting on it, so the wallet does not
  send it again: a prover would otherwise prove the same spend twice. Any
  other exception counts as no response: a proof request is sent again, and
  so is, once, a Solana RPC or indexer read that failed in the first half of
  its bound. The send of a transaction is not.
- Every request carries `timeoutMs`, the bound for the whole request, body
  included, in milliseconds: just under 600 000 for a proof request, which
  the prover may answer only when the proof is done, and 29 000 for any
  other. Use it in place of your own, and when it passes after the status
  arrived, throw `TransportResponseLost`. The wallet fails the request a
  second later whatever the transport does, and counts a request that failed
  any other way as unanswered, which it sends again: a prover would prove
  the spend twice. Abort the requests in flight when the application locks,
  and do not wait for `close()` in the transport: it waits for the
  transport's answers.
- `example/lib/app_transport.dart` is the transport above with a log of what
  it sent; the example's devnet test sends through it.

## Poseidon

`poseidonHash` exposes the Rust Poseidon primitive.

## Example and validation

The example app is a private wallet on Zolana devnet with two built-in demo
accounts (their keys are public in `example/lib/demo_keys.dart`; devnet SOL
only). Run it:

```sh
cd packages/spr_mobile/example
flutter pub get
flutter run --release -d YOUR_DEVICE_ID --dart-define=ZOLANA_API_KEY=...
```

`ZOLANA_API_KEY` is a Helius key: the example reaches Solana devnet RPC and
the devnet-e indexer and prover through Helius with it. It is compiled into
that build only; never commit it.
`ZOLANA_RPC_URL` supplies another Solana devnet RPC.

### From Xcode

Install Flutter; the build hook builds the Rust sources when no release
matches them. Then, with the workspace closed:

```sh
cd packages/spr_mobile/example
flutter pub get
flutter build ios --config-only --simulator --dart-define=ZOLANA_API_KEY=...
open ios/Runner.xcworkspace
```

Open the workspace, not `Runner.xcodeproj`, pick the Runner scheme and a
simulator, and run. Rerun `--config-only` after changing a define. If Xcode then
reports a missing `FlutterGeneratedPluginSwiftPackage`, it resolved packages
while Flutter was regenerating them: use File → Packages → Reset Package Caches.
Xcode build logs contain the defines base64-encoded; do not share logs from a
build with an API key.

From the repository root, `bash scripts/test-consumer.sh android` extracts the
package into a separate temporary consumer and builds it with fresh pub
resolution. `ZOLANA_TEST_DEVICE=emulator-5554 bash scripts/test-consumer.sh device`
also loads the native library on the device and calls it.
