//! Flutter's side of `spr-wallet`: a Dart callback as the wallet's transport.

use std::thread;

use flutter_rust_bridge::{frb, DartFnFuture};
use futures::executor::block_on;
use spr_wallet::{
    Transport, TransportFailure, TransportFuture, TransportRequest, TransportResponse,
};

/// What a Dart transport answered. A Dart callback returns no typed error.
#[frb(non_opaque)]
pub enum TransportOutcome {
    Response(TransportResponse),
    Failure(TransportFailure),
}

/// A transport that answers each request with `send`, which must not wait for
/// the wallet to close: closing waits for it.
pub fn transport(
    send: impl Fn(TransportRequest) -> DartFnFuture<TransportOutcome> + Send + Sync + 'static,
) -> Transport {
    Transport::new(move |request| answered(send(request)))
}

/// `answer` as the wallet takes it.
fn answered(answer: DartFnFuture<TransportOutcome>) -> TransportFuture {
    let mut answer = Awaited(Some(answer));
    Box::pin(async move {
        let outcome = answer.0.as_mut().expect("held until it answers").await;
        answer.0.take();
        match outcome {
            TransportOutcome::Response(response) => Ok(response),
            TransportOutcome::Failure(failure) => Err(failure),
        }
    })
}

/// A Dart answer not yet taken. The wallet drops a request past its bound,
/// and the bridge panics on every later callback once Dart answers one whose
/// future is gone: a dropped one waits for its answer on a thread of its own.
struct Awaited(Option<DartFnFuture<TransportOutcome>>);

impl Drop for Awaited {
    fn drop(&mut self) {
        if let Some(answer) = self.0.take() {
            let _ = thread::Builder::new()
                .name("spr-mobile-late-answer".into())
                .spawn(move || drop(block_on(answer)));
        }
    }
}

#[cfg(test)]
mod tests {
    use futures::channel::oneshot;

    use super::*;

    fn failure() -> TransportOutcome {
        TransportOutcome::Failure(TransportFailure {
            message: "late".into(),
            status: None,
        })
    }

    #[test]
    fn an_answer_reaches_the_wallet() {
        let answer = block_on(answered(Box::pin(async { failure() })));
        assert_eq!(
            answer.err().map(|failure| failure.message),
            Some("late".into())
        );
    }

    #[test]
    fn a_dropped_request_still_takes_its_answer() {
        let (answer, awaited) = oneshot::channel();
        drop(answered(Box::pin(async move {
            awaited.await.expect("an answer")
        })));
        assert!(answer.send(failure()).is_ok());
    }
}
