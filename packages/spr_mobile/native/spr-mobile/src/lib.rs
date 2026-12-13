//! Flutter's side of `spr-wallet`: a Dart callback as the wallet's transport.

use flutter_rust_bridge::{frb, DartFnFuture};
use spr_wallet::{Transport, TransportFailure, TransportRequest, TransportResponse};

/// What a Dart transport answered. A Dart callback returns no typed error.
#[frb(non_opaque)]
pub enum TransportOutcome {
    Response(TransportResponse),
    Failure(TransportFailure),
}

/// A transport that answers each request with `send`, which must not call the
/// wallet: the wallet waits for it.
pub fn transport(
    send: impl Fn(TransportRequest) -> DartFnFuture<TransportOutcome> + Send + Sync + 'static,
) -> Transport {
    Transport::new(move |request| {
        let answer = send(request);
        Box::pin(async move {
            match answer.await {
                TransportOutcome::Response(response) => Ok(response),
                TransportOutcome::Failure(failure) => Err(failure),
            }
        })
    })
}
