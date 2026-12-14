//! How the bridge renders `spr-wallet`. Each item only carries its attributes
//! onto the item of the same name there, and one that matches nothing is
//! dropped without a message. When the pin moves, add an item for each new
//! plain type and accessor, regenerate, and read the diff of the Dart API.

use flutter_rust_bridge::frb;
use spr_wallet::{CachedOutput, PreparedTransaction};

#[frb(non_opaque)]
pub struct CacheTarget {}

#[frb(non_opaque)]
pub enum MergeInputs {}

#[frb(non_opaque, dart_metadata = ("freezed"))]
pub struct ActivityEntry {}

#[frb(non_opaque)]
pub enum Operation {}

#[frb(non_opaque)]
pub enum Payment {}

#[frb(non_opaque)]
pub struct OutputOpening {}

#[frb(non_opaque)]
pub struct TransactionPayment {}

#[frb(non_opaque, dart_metadata = ("freezed"))]
pub struct TransactionLookup {}

#[frb(non_opaque)]
pub enum WalletError {}

#[frb(ignore)]
pub struct TransactionSignature {}

#[frb(external)]
impl CachedOutput {
    #[frb(sync)]
    pub fn copy(&self) {}
    #[frb(sync, getter)]
    pub fn target(&self) {}
    #[frb(sync, getter)]
    pub fn amount(&self) {}
    #[frb(sync, getter)]
    pub fn commitment(&self) {}
    #[frb(sync, getter)]
    pub fn mint(&self) {}
}

#[frb(external)]
impl PreparedTransaction {
    #[frb(sync, getter)]
    pub fn operation(&self) {}
    #[frb(sync, getter)]
    pub fn fee_payer(&self) {}
    #[frb(sync, getter)]
    pub fn last_valid_block_height(&self) {}
    #[frb(sync, getter)]
    pub fn message(&self) {}
    #[frb(sync, getter)]
    pub fn priority_fee_lamports(&self) {}
    #[frb(sync, getter)]
    pub fn signers(&self) {}
    #[frb(sync, getter)]
    pub fn cached_output(&self) {}
    #[frb(sync, getter)]
    pub fn output_openings(&self) {}
    #[frb(ignore)]
    pub fn signed_transaction(&self) {}
}
