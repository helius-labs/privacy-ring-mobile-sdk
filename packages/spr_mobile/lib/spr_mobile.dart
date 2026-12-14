library;

export 'src/http_transport.dart' show HttpTransport, TransportResponseLost;
export 'src/init.dart';
export 'src/wallet.dart' hide NativeTransport, WalletBackend;
export 'src/rust/frb_generated.dart' show RustLib;
// The native wallet is reached through SprWallet, which closes it and makes
// a native transport from a SprTransport.
export 'src/rust/third_party/spr_wallet.dart'
    hide Wallet, Transport, TransportFailure, derivationMessage;
