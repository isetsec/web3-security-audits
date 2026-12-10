# sablier-v2-core airdrops audit - 2026-12-11

scope: 5 contracts in airdrops module (MerkleBase, MerkleInstant, MerkleLL, MerkleLT, MerkleVCA, MerkleExecute)
result: no high/critical. 6 informational.

## checked & closed (by design)
- fee overpayment `msg.value` not refunded -> `MerkleBase._preProcessClaim` L225-L232 sends entire msg.value to comptroller. by design, test `MerkleBase.t.sol` L73 confirm ("fee accrued may not equal sum of msg.value").
- `EXPIRATION == 0` permanent clawback lock after grace -> `hasExpired` L123-L125 returns false forever, `clawback` reverts permanently. by design, test `hasExpired.t.sol` L14 + `MerkleVCA.t.sol` L125 confirm non-VCA supports zero expiration.
- `SablierFactoryMerkleLL` no explicit param validation -> relies on Lockup revert + atomic revert + clawback recovery. not exploitable.
- LT `unchecked` uint40 overflow on `vestingStartTime + duration` -> self-inflicted admin misconfig, not attacker-triggered.
- `SablierMerkleExecute` permissionless TARGET -> trust-creator, TARGET public immutable, ipfsCID available. informational.
- factory LL/LT/Instant missing explicit `expiration` check -> intentional per test suite, only VCA forbids zero.

## checked & clean
- `SablierMerkleBase._preProcessClaim`: CEI correct, `_claimedBitMap.set(index)` L253 before external comptroller call L259. leaf = `keccak256(bytes.concat(keccak256(abi.encode(index, recipient, amount))))` L240 (double-hash + encode, no collision).
- `SablierMerkleSignature`: `_verifyClaimSignature` L118 covers (index, recipient, to, amount, validFrom). `_verifyAttestationSignature` L95 covers expireAt, bound to msg.sender. `_domainSeparator` L146 uses chainid + address(this), replay-safe.
- `SablierMerkleInstant`: all claim variants call `_preProcessClaim` before `_postProcessClaim`, `safeTransfer` used.
- `SablierMerkleVCA._calculateClaimAmount` L247: division safe (elapsed < total in mid range). `unchecked` L266-L269 safe (guards above). factory `_checkDeploymentParams` L174 rejects `unlockPercentage > uUNIT`, prevents L272 underflow.
- `SablierMerkleExecute.claimAndExecute`: nonReentrant + bitmap pre-set. forceApprove reset to 0 after call. `amountTransferred == amount` exact check. SELECTOR fixed 4 bytes.
- `SablierMerkleLL._postProcessClaim`: direct transfer if end <= now, else stream. unlockAmounts math safe.
- `SablierMerkleLT._calculateStartTimeAndTranches` L203: rounding adjusted to last tranche L255-L258, sum(tranches) == claimAmount. factory L164 rejects `totalPercentage != uUNIT`.

## informational
1. `SablierFactoryMerkleLL` missing explicit percentage/cliff validation (mitigated by Lockup revert).
2. LT `unchecked` uint40 overflow (self-inflicted admin misconfig).
3. `SablierMerkleExecute` permissionless, malicious creator can set TARGET to drain claim (trust-creator, TARGET public).
4. `SablierMerkleExecute` no `TARGET != TOKEN` check (user-only impact).
5. `_verifyClaimSignature` `validFrom` no upper bound (mitigated by one-time claim + merkle proof).
6. LL/LT/Instant missing explicit `expiration` check (intentional per tests).

## not in scope
- lockup module (battle-tested)
- flow module (reviewed prior session, clean)