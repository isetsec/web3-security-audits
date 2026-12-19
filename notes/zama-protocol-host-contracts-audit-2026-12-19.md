# zama protocol host contracts audit — 2026-12-19

scope: `contracts/mainnet/ethereum/host-contracts/` — acl, fhevmexecutor, hculimit, inputverifier, kmsverifier, kmsgeneration, protocolconfig, pauserset. immunefi bounty (`https://immunefi.com/bug-bounty/zama/`). staking contracts (`contracts/mainnet/ethereum/staking/`) also reviewed — out of immunefi scope.

## verdict

clean. no p1/p2 findings.

## contracts reviewed

- ACL.sol — allow/allowTransient, deny list, delegation (per-contract + wildcard), pause, acceptOwnership hook
- FHEVMExecutor.sol — computation dispatch, handle metadata, ACL.allowTransient for handles, cast/trivialEncrypt/verifyInput
- HCULimit.sol — block/tx/depth limits via transient storage, computation allowlist, block-hcu whitelist
- InputVerifier.sol — eip712 cross-chain signature verify, threshold sig dedup via transient storage, proof cache
- KMSVerifier.sol — eip712 public decryption verify, kms context from extraData
- KMSGeneration.sol — prep-keygen / keygen / crsgen consensus state machine (signer ↔ tx-sender binding per context)
- ProtocolConfig.sol — kms context + epoch lifecycle, source of truth for thresholds/signers; mirror path for non-canonical hosts
- PauserSet.sol — pauser membership (immutable, no proxy)

## notes (not findings)

- `UUPSUpgradeableEmptyProxy.onlyFromEmptyProxy` requires `_getInitializedVersion() == 1`, but a fresh oz v5 proxy starts at 0. deploy flow likely pre-sets version to 1 before calling `initializeFromEmptyProxy`. verify against actual deploy script (private fhevm monorepo).
- `KMSVerifier.verifyDecryptionEIP712KMSSignatures` returns `bool` (does not revert on threshold-not-reached). callers must check the return value. `InputVerifier.verifyInput` reverts on failure — asymmetric design, footgun for integrators.
- `ProtocolConfig` is the source of truth for signers/thresholds consumed by `KMSVerifier` and `KMSGeneration`. trust boundary: any bug in ProtocolConfig cascades to KMS verification.
- `_extractKmsContextId` (KMSVerifier) and `_extractContextIdFromExtraData` (KMSGeneration) fall back to `getCurrentKmsContextId()` for empty/v0 extraData. only relevant for migrated state; new requests pin v2.

## testnet

host contracts on testnet mirror mainnet. only substantive diffs: `FHEVMHostAddresses.sol` (per-network addresses) and the bundled `FHEVMExecutor/contracts/HCULimit.sol` (testnet uses an older HCULimit without allowlist). no additional attack surface.

## staking (out of immunefi scope)

- `ProtocolStaking._updateRewards` resets `_totalVirtualPaid` / `_lastUpdateReward` / `_lastUpdateTimestamp` when `_totalEligibleStakedWeight` hits 0, but does NOT reset `_paid[user]`. traced stake → unstake → re-stake → claim; total minted balances to `H1 + H2` (correct). no over-mint found.
- `OperatorRewarder.transferHook` (mint/burn/transfer) preserves existing users' allocations and charges new users for retroactive share. verified via invariant.
- `OperatorStaking.requestRedeem` `assert(releaseTime >= lastReleaseTime)`: `unstake` returns `max(now + cooldown, protocolStaking_last)`, controller's stored releaseTime is monotonically ≤ protocolStaking's last. holds.
- `OperatorStaking.redeem` when `assets == 0` doesn't decrement `_totalSharesInRedemption` — if slashing wipes assets to 0, shares stay in redemption forever. minor / not theft.
- `OperatorStaking.setRewarder` shutdown ordering correct: old rewarder claims pending rewards before `rewardsRecipient` switch. balance at shutdown covers all pending claims.