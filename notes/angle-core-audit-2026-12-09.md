# angle-core audit notes

- target: angle-core (CDP stablecoin)
- scope: oracle modules, perpetual manager, stable master, AgToken
- commit: `f41182f` (HEAD, main)
- date: 2026-12-09
- result: no P1/P2 found

## summary

reviewed post-audit code paths (oracle rewrite sep 2022, FullMath refactor mar 2023) plus pre-audit core (perpetual manager, stable master, agToken). no high/critical issues. remaining findings are medium/low/info and do not warrant a PoC.

## scope & method

- read oracle circuit (single + multi hop, keeper + non-keeper variants) and FullMath.
- traced liquidation flow: `PerpetualManagerFront` -> `_checkLiquidation` -> `_closePerpetual` -> payout.
- checked setter invariants (target/limit HA hedge, stale period, keeper registry).
- verified AgToken burn paths and `updateStocksUsers` guard.
- confirmed post-audit commits (`f7c293d`, `f41182f`) are the least reviewed surface.

## findings

### f2 - medium - `tx.origin` used for keeper whitelist

location: `contracts/oracle/utils/ChainlinkUtilsWithKeeper.sol`

- `keeperRegistry.isTrusted(tx.origin)` allows any contract invoked by a trusted keeper EOA to bypass the post-update pause.
- requires keeper EOA to be induced into calling a malicious contract within the pause window.
- impact: oracle pause bypass, re-enables oracle-update sandwiching.
- recommendation: use `msg.sender` or a dedicated keeper entrypoint.

### f5 - low - single `stalePeriod` per circuit

- one `stalePeriod` applies to all feeds in a circuit; mixing fast and slow feeds can cause permanent revert (functional DoS).
- recommendation: per-feed stale period.

### f6 - info - timestamp underflow

- `block.timestamp - updatedAt` reverts if a feed returns a future timestamp. fail-safe DoS only.

### f7 - info - keeper registry centralization

- guardian can swap `keeperRegistry`, whitelisting arbitrary keepers and bypassing pause.
- trust assumption, not a bug.

### f10 - low - closing fee based on `committedAmount`

- `_getNetCashOutAmount` computes fees on `committedAmount`, not `cashOutAmount`, making fees protocol-favorable in losing positions.
- design choice.

### f11 - info - stale `perpetualData` after burn

- `getCashOutAmount` returns stale data for burned perpetuals; consumers must check existence first.

### f12 - info - self-liquidation

- HAs can call `liquidatePerpetuals` on their own perpetual and collect keeper fees, front-running external keepers.
- not a bug, race condition only.

## closed / not-a-bug

- fullmath `_mulDiv`: 0.8-safe port, 512-bit handled, `f41182f` is cosmetic (reindent + stale comment).
- multi-hop oracle: `castedRatio` always passed as `0`, every feed gets full sanity check.
- forceClose underflow: blocked by `require(_targetHAHedge <= _limitHAHedge)`.
- 100% liquidation penalty: by design, confirmed in `CollateralSettlerERC20` comments.
- burn reentrancy: `AgToken` has no transfer hooks.
- `burnNoRedeem`: public by design, guarded by `stocksUsers >= amount`, not profitable to manipulate.

## conclusion

angle-core is battle-tested and heavily audited. the only unreviewed surface is the oracle rewrite, and it is clean. no P1/P2. move on to a less saturated target.