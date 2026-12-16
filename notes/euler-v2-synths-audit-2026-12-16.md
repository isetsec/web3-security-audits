# euler-v2 synths review (2026-12-16)

- target: euler-v2
- commit: `93a1de4`
- scope: `src/Synths/` — `PegStabilityModule.sol`, `HookTargetSynth.sol`, `ESynth.sol`, `ERC20EVCCompatible.sol`, `EulerSavingsRate.sol`, `IRMSynth.sol`
- method: manual review + cross-check hook dispatch (`src/EVault/Dispatch.sol`, `src/EVault/shared/Base.sol`), referensi silang `audits/` yAudit reports

## verdict

no high/critical found in scope. 4 low/qa observations below.

## low / qa observations

1. `EulerSavingsRate.gulp()` resets `interestSmearEnd` even when `toGulp == 0`.
   - `gulp()` calls `updateInterestAndReturnESRSlotCache()` first (so accrued interest is crystallized before reset), then unconditionally sets `lastInterestUpdate = now` and `interestSmearEnd = now + 2 weeks`.
   - when there is no new donation (`assetBalance - _totalAssets - interestLeft == 0`), calling `gulp()` is permissionless and only extends the smear window. repeat calls delay accrual of remaining `interestLeft`.
   - residual behavior related to yAudit #331 (precision loss in early interest accrual). no direct profit path because `totalAssets()` view is unchanged across the reset, but it is a griefing vector on yield timing.

2. `EulerSavingsRate` dust precision edge: when `interestLeft` is small and `accrued == 0`, `gulp()` still updates `lastInterestUpdate`, which can freeze accrual for that dust amount. extends #331.

3. `ESynth.burn()` does not check minter status.
   - any caller can burn their own balance (or with allowance), but `minters[sender].minted` is only decremented if `sender` is a minter. a non-minter burn does not reduce a minter's `minted` counter.
   - griefing: a user who mints synth through `PegStabilityModule` and then burns directly can exhaust `minters[PSM].minted` capacity without returning the counter.
   - requires the attacker to post underlying into PSM first (costly), so not a profit path. low/qa.

4. `IRMSynth` constructor does not check `targetQuote != 0`.
   - if `targetQuote == 0`, quote is always `>= targetQuote`, so rate always decays toward `BASE_RATE`. misconfiguration, not an exploit.

## positive checks

- `HookTargetSynth.caller()` spoofing: `Base.invokeHookTarget` appends the EVC-authenticated `account` (not a user-supplied param) as the trailing 20 bytes. `receiver` in `deposit` does not affect the hook caller. no spoof path found.
- `PegStabilityModule` rounding: floor for `amountOut` quotes, ceil for `amountIn` quotes. round-trip is not profitable. fee accrual is conservative.
- `Dispatch.delegateToModuleView` trailing-caller encoding matches `ProxyUtils.useViewCaller()`; `viewDelegate` requires `msg.sender == address(this)`.
- `ESynth` mint capacity check (`type(uint128).max` guard + capacity check) is correct.
- `EulerSavingsRate` `withdraw`/`redeem` call `updateInterestAndReturnESRSlotCache()` before `super.*`; storage update order for `_totalAssets` matches yAudit OZ synth fix note.