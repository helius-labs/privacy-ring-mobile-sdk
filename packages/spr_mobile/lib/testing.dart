/// For tests: a `SprWallet` opened over a fake of the native wallet, passed
/// as the `backend` of `SprWallet.open` and `SprWallet.openWithKeys`.
library;

export 'src/rust/third_party/spr_mobile.dart'
    show TransportOutcome, TransportOutcome_Failure, TransportOutcome_Response;
export 'src/rust/third_party/spr_wallet.dart' show TransportFailure, Wallet;
export 'src/wallet.dart' show NativeTransport, WalletBackend;
