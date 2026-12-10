# zama staking (operator staking + rewarder + protocol staking) audit

scope: `contracts/testnet/ethereum/staking/OperatorStakingRenameTokenV2/contracts/`
- `OperatorStaking.sol`
- `OperatorRewarder.sol`
- `ProtocolStaking.sol`

date: 2026-12-10
result: 1 p1, 1 p2, 1 low

## p1 — operator rewarder omits shares in redemption from reward denominator

`OperatorRewarder` uses `operatorStaking().totalSupply()` as the denominator in `earned()` and `transferHook()`. however, shares pending redemption remain entitled to rewards: `OperatorStaking._convertToShares` and `_convertToAssets` both use `totalSupply() + totalSharesInRedemption()`. the rewarder never references `totalSharesInRedemption` (grep confirms zero occurrences).

impact: once `totalSharesInRedemption > 0`, the reward denominator is too small. `earned()` over-estimates, and `transferHook` computes inflated `virtualAmount`. a redeeming staker can claim phantom rewards at the expense of remaining stakers. concrete trace: totalSupply 50, totalSharesInRedemption 50, H=2000, TV=-1000. A holds 10 shares, `_rewardsPaid[A]=100`. H rises to 3000. A calls `requestRedeem(10)`. rewarder computes `virtualAmount = (3000-1000)*10/50 = 400` using `totalSupply=50` instead of effective 100. `_rewardsPaid[A]` becomes -300. A now holds 0 shares but `earned = 300`, while true entitlement is 100. remaining stakers lose 200.

fix: use `operatorStaking().totalSupply() + operatorStaking().totalSharesInRedemption()` as denominator in both `earned()` and `transferHook()`.

## p2 — unpaid fee underflow bricks fee and reward accounting

`_unpaidFee` computes `totalAssetsPlusPaidRewards - _lastClaimTotalAssetsPlusPaidRewards`. `_totalAssetsPlusPaidRewards()` includes `protocolStaking().earned(operatorStaking)`, which can decrease when another staker unstakes (`ProtocolStaking._updateRewards` decrements `_totalVirtualPaid` on weight decrease). after `_claimFee` snapshots `_lastClaim` (especially with `feeBasisPoints = 0`, where snapshot equals total exactly), any subsequent decrease makes the subtraction underflow.

impact: `claimFee`, `setFee`, `setMaxFee`, `historicalReward`, and `unpaidFee` all revert permanently. no recovery path short of upgrade. DoS on fee collection and fee configuration.

fix: guard the subtraction (return 0 if total <= lastClaim) or use signed arithmetic.

## low — rounding loss in unpaid fee is permanent

`_unpaidFee` floors `(delta * fee) / 10_000`. when `delta * fee < 10_000` the fee is 0 but `_claimFee` still snapshots `_lastClaim = total`, permanently discarding the rounding remainder. minor, no fund loss beyond dust.