# Zolana mobile demo

A private wallet on devnet. Every send, withdrawal and merge is proved by
devnet-e's attested prover: the SDK verifies the prover against the network's
signed policy (`ProverTeeNetwork.devnet`) and encrypts each request to its
enclave.

A payment takes at most eight input notes (`WalletConfig.maxSpendInputs: 8`).
If an amount plus its app fee needs more, the payment sheet asks you to merge
first. Choose **Merge with TEE**, turn on **Allow merges**, then merge the
selected asset. A merge combines up to 24 notes on one tree without changing
the private balance; public SOL pays network fees. Close the sheet to refresh
balances and history, then retry the payment. Repeat merges if needed. Turn
**Allow merges** off to opt out on chain. Merges appear in history as self
transfers.

Build the wallet with `--dart-define=ZOLANA_API_KEY=...`, a Helius key for the
devnet RPC, indexer and prover; `--dart-define=ZOLANA_RPC_URL=...` supplies
another Solana devnet RPC. The Network menu includes the prover URL, which
defaults to `https://devnet.helius-rpc.com/v1/spr`. A loopback `http` prover,
a local test cluster's, is used without a policy.

From the repository root:

```sh
cd packages/spr_mobile/example
flutter run --release -d YOUR_DEVICE_ID --dart-define=ZOLANA_API_KEY=...
```
