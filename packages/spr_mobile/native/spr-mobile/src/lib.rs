use spr_hasher::{Hasher, Poseidon};

mod activity;
mod asset;
mod error;
mod transport;
mod wallet;

pub use activity::{
    ActivityEntry, ActivityKind, TransactionLookup, TransactionLookupStatus, TransactionOutput,
};
pub use asset::MintConfig;
pub use error::WalletError;
pub use transport::{
    ProverTeeNetwork, Transport, TransportFailure, TransportOutcome, TransportRequest,
    TransportResponse,
};
pub use wallet::{
    derivation_message, CacheTarget, CachedOutput, MobileWallet, Operation, Output, OutputOpening,
    PreparedTransaction, RegistrationStatus, SpendLimit, SpendableNote, TokenBalance,
    UnresolvedAssets, WalletConfig, WalletKeys, WalletOverview,
};

pub fn sdk_version() -> String {
    env!("CARGO_PKG_VERSION").to_string()
}

pub fn poseidon_hash(inputs: Vec<Vec<u8>>) -> Result<Vec<u8>, WalletError> {
    if inputs.is_empty() || inputs.len() > 12 {
        return Err(WalletError::PoseidonInputCountInvalid {
            count: inputs.len() as u64,
        });
    }
    if let Some((index, input)) = inputs
        .iter()
        .enumerate()
        .find(|(_, input)| input.len() != 32)
    {
        return Err(WalletError::PoseidonInputLengthInvalid {
            index: index as u64,
            length: input.len() as u64,
        });
    }
    let refs = inputs.iter().map(Vec::as_slice).collect::<Vec<_>>();
    Poseidon::hashv(&refs)
        .map(|hash| hash.to_vec())
        .map_err(|failure| spr_client::ClientError::from(failure).into())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn poseidon_binding_validates_inputs() {
        assert!(poseidon_hash(vec![]).is_err());
        assert!(poseidon_hash(vec![vec![0; 31]]).is_err());
        assert_eq!(poseidon_hash(vec![vec![0; 32]]).unwrap().len(), 32);
    }
}
