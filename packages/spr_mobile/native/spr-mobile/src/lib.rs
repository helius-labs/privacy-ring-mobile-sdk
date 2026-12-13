//! Flutter's side of `spr-wallet`: a Dart callback as the wallet's transport.

use flutter_rust_bridge::DartFnFuture;
use spr_wallet::{Transport, TransportOutcome, TransportRequest};

/// A transport that answers each request with `send`, which must not call the
/// wallet: the wallet waits for it.
pub fn transport(
    send: impl Fn(TransportRequest) -> DartFnFuture<TransportOutcome> + Send + Sync + 'static,
) -> Transport {
    Transport::new(send)
}
