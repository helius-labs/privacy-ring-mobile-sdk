# Zolana Mobile SDK

A Flutter SDK for private Zolana payments on Android and iOS. `SprWallet`
registers, shields, sends privately and unshields, building every
transaction with the Zolana Rust client and getting its proof from an
attested prover, with the proof verified on the device. The Solana key stays
with the application's signer.

Targets the attested-proof protocol of
[privacy-rings #694](https://github.com/helius-labs/privacy-rings/pull/694):
the prover signs each proof, and the wallet carries that attestation into
every transact and merge instruction.

Pins privacy-rings commit `7090c22c34ce45d3aa57059ace062aef8ab959ee` and shielded-pool program
`ring1GaLCuJnkUMVkX2JeZLTTX17wKsV4fZmPVzXANW`. Applications supply RPC, indexer
and prover URLs and select `proverTeeNetwork`, the SDK-pinned signed policy of
the prover's enclave. A missing policy fails before HTTP.
Deployment endpoints are configured by the application.
See [SDK configuration](packages/spr_mobile/README.md). Earlier programs'
UTXOs and pending transactions require their matching SDK and deployment.

## Layout

- `packages/spr_mobile/native/spr-mobile`: the Dart callback as the transport of
  `spr-wallet`, the wallet in privacy-rings `sdk-libs/wallet`.
- `packages/spr_mobile`: the Flutter plugin, and an example devnet wallet.
- `scripts`: packaging and platform checks.

The generated native library keeps Mopro's internal
`mopro_flutter_bindings` stem. Applications import the public Dart package as
`package:spr_mobile/spr_mobile.dart`.

## Demo

The example is a private wallet on Zolana devnet with two built-in demo accounts,
A and B, so one phone can pay itself privately. Their keys are public in
`example/lib/demo_keys.dart`: fund them with devnet SOL only, for example from
faucet.solana.com. The wallet screen switches between SOL and TEST, a devnet
SPL Token mint the demo accounts hold 1,000 of (`example/lib/demo_assets.dart`;
account A is its mint authority). Before signing a send or
unshield, the example checks the message's output commitments and public
transfers against the original payment request, using output openings from
the SDK. This policy lives in `example/lib/spend_checks.dart`.

Install Flutter and the platform toolchain. Then:

```sh
cd packages/spr_mobile/example
flutter pub get
flutter run --release -d YOUR_DEVICE_ID --dart-define=ZOLANA_API_KEY=...
```

To send privately from A to B on a device or simulator, merge B's UTXOs, and
shield, send and unshield the demo token:

```sh
flutter test integration_test/devnet_wallet_test.dart -d DEVICE \
  --dart-define=ZOLANA_E2E=true --dart-define=ZOLANA_API_KEY=...
```

`ZOLANA_API_KEY` is a Helius key: the example reaches Solana devnet RPC and
the devnet-e indexer and prover through Helius with it. It is compiled into
that build only; do not commit it.

The build uses the precompiled native libraries (see below). When no release
matches the sources, it builds them from source with Rust. Android source builds need the NDK version Flutter selects (28.2.13676358
for Flutter 3.47), installed through Android Studio's SDK Manager. Set both
variables to its directory before running Flutter:

```sh
export ANDROID_NDK_HOME="$HOME/Library/Android/sdk/ndk/28.2.13676358"
export ANDROID_NDK_ROOT="$ANDROID_NDK_HOME"
```

## Validation

```sh
cargo test --workspace
cd packages/spr_mobile
flutter pub get
flutter analyze
flutter test
cd example
flutter pub get
flutter analyze
```

## Rust dependencies

The Flutter-facing crate pins `mopro-ffi` to `sergeytimoshin/mopro` revision
`c1071f96fa5a28dca8e567dd3944331047450a2b`, and the wallet crate `spr-wallet`
to one `privacy-rings` revision, which must be on its `main`.

## Precompiled binaries

The `Precompiled binaries` workflow runs on every push to `main`:

1. It computes the crate hash of `packages/spr_mobile/rust` and its path
   dependency `native/spr-mobile`; the pinned `spr-wallet` revision is in
   their manifests.
2. It builds the library for Android (`aarch64`, `armv7`, `x86_64`) and iOS
   (device, `arm64` and `x86_64` simulator).
3. It signs every file and uploads it to the release `precompiled_<hash>`.
   Targets that the release already has are skipped.
4. It builds the example app for Android and iOS without Rust, from the
   uploaded files only.

The signing key is the repository secret `CARGOKIT_PRIVATE_KEY`, 64 bytes as
hex. Its public key is pinned in `packages/spr_mobile/rust/cargokit.yaml`. To
rotate the key, run `dart run build_tool gen-key` in
`packages/spr_mobile/cargokit/build_tool`, then replace the secret and the
public key together. Releases signed with the old key stop verifying.

## Wallet implementation

The wallet is the `spr-wallet` crate of privacy-rings (`sdk-libs/wallet`),
with its unit tests. The bridge generates Dart from it:
`packages/spr_mobile/rust/src/third_party/spr_wallet.rs` says which of its
types are plain Dart values and which accessors are getters; nothing checks
that file against the crate, so read the diff of the generated Dart API when
the pin moves. This repository
adds the transport's constructor in `native/spr-mobile`, the Dart package and
the example.

## Current boundary

`SprWallet` builds transactions and gets their proofs; the application signs
them, and either the wallet or the application sends them. The wallet holds
SOL and the SPL tokens the shielded pool has registered, keeps its state in
memory, and merges UTXOs on request.

The end-to-end wallet tests register, deposit, send a private transfer, check
the recipient's balance, and unshield from a second, stale
session of the sender; merge UTXOs; and deposit, transfer and withdraw an SPL
token. Zolana's devnet-e deployment runs the pinned release; the demo accounts
avoid devnet airdrop limits once funded. `ZOLANA_E2E_MINT` names the token: the
demo token `Y8FDajuDMQWu7d5ES3jbZ67NzZta266WuFgQ92N4yd6`, which account A
mints; without it the test creates a mint and registers it with the shielded
pool:

```sh
ZOLANA_E2E_RPC_URL="https://beta-devnet.helius-rpc.com/?api-key=$API_KEY" \
ZOLANA_E2E_INDEXER_URL="https://devnet.helius-rpc.com/v1/spr?api-key=$API_KEY" \
ZOLANA_E2E_PROVER_URL="https://devnet.helius-rpc.com/v1/spr?api-key=$API_KEY" \
ZOLANA_E2E_TEE_NETWORK=devnet \
ZOLANA_E2E_SENDER_SEED=a0a60f24c56c18101be405cc2ddb750d88961c1ee781bd17cd174fe1f5ff55dd \
ZOLANA_E2E_RECIPIENT_SEED=7138835c906af341f4eec548684b5204d5b617b19573a0dd758050982601bb67 \
ZOLANA_E2E_MINT=Y8FDajuDMQWu7d5ES3jbZ67NzZta266WuFgQ92N4yd6 \
# in a privacy-rings checkout at the pinned commit
cargo test -p spr-wallet --release --test wallet_flow -- --ignored --nocapture --test-threads 1
```

A local cluster started by `just` in the zolana repository works as well.

See `packages/spr_mobile/README.md` for the lock contract. Closing drains work;
it does not promise secure erasure of all Dart copies.

## Distribution checks

```sh
bash scripts/test-consumer.sh android
bash scripts/test-consumer.sh ios
ZOLANA_TEST_DEVICE=emulator-5554 bash scripts/test-consumer.sh device
```

These build a separate extracted-package consumer with fresh Dart dependency
resolution. The device check loads the native library and calls it. CI runs
it on Android emulators and an iOS simulator.
