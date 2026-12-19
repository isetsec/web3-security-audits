# euler-v2 evault + periphery audit

- date: 2026-12-19
- scope: `src/EVault/` (all modules, shared utils, types, libs, dispatch/routing), `src/GenericFactory/`, `src/InterestRateModels/`, `src/ProtocolConfig/`, `src/SequenceRegistry/`, `src/Synths/`
- result: no high/critical findings. verdict: clean.

## evault core (clean)

reviewed:
- modules: liquidation, borrowing, vault, token, initialize, riskmanager, governance, balanceforwarder
- shared utils: base, evcclient, cache, assettransfers, balanceutils, borrowutils, liquidityutils, ltvutils
- types: types, shares, assets, owed, configamount, ltvconfig, amountcap, snapshot, vaultcache, flags
- libs: safeerc20lib, conversionhelpers, rpow, proxyutils, revertbytes, addressutils
- dispatch / evault routing, constants, dtoken

key checks verified:
- ltv & max liquidation discount capped at `CONFIG_SCALE` via `toConfigAmount()` (reverts > 1e4).
- borrow/supply caps enforced via snapshot initialized in `initOperation()` after `updateVault()`, checked in `checkVaultStatus()`.
- all state-mutating ops routed through EVC (`assert(msg.sender == address(evc))`), no direct bypass.
- dispatch assembly: `delegateToModuleView` mstore ordering safe, `viewDelegate` self-only + staticcall context, `callThroughEVCInternal` abi layout matches evc.call, `PROXY_METADATA_LENGTH` (64) matches proxy trailing data.
- conversion math: virtual deposit 1e6 on shares↔assets, owed shift-31 ceil/floor consistent, rpow returns overflow flag instead of reverting (cache keeps old accumulator on overflow), amountcap 0 = unlimited & no overflow in resolve.
- `decreaseBorrow` reverts on over-repay (`E_RepayTooMuch`), `transferBorrow` dust handling checked.

## periphery (clean)

- GenericFactory / BeaconProxy / MetaProxyDeployer: 4 zero-byte prefix + trailingData; `createProxy` checks desired implementation, nonReentrant, initializes component; upgrade functions admin-only. minor note: metaproxy trailingData has no length cap (only BeaconProxy ≤128) — gas/DoS low, non-issue.
- IRMLinearKink: vault-only on state path; overflow in external irm call swallowed gracefully by vault (keeps old rate).
- ProtocolConfig: all setters admin-only, bounds `<= CONFIG_SCALE`, `min <= max`.
- SequenceRegistry: simple monotonic counter per designator.

## synths (known lows only)

- `EulerSavingsRate.gulp()` unconditionally resets `lastInterestUpdate` and `interestSmearEnd` even when `toGulp == 0`, allowing anyone to indefinitely delay yield distribution. reproduced with local foundry PoC (4 tests pass on solc 0.8.23).
- duplicate of OpenZeppelin Synths audit report: L-06 ("the gulp function can be used to push forward the interest distribution deadline indefinitely") and CR-01 ("assets can be lost if gulp is called with empty deposit"). not novel.
- ESynth totalSupply ignored-accounts subtraction, minter capacity checks, allowance on burn, owner-only allocate/deallocate — clean.
- PegStabilityModule: floor/ceil rounding consistent, fee bounds < BPS_SCALE, immutable token refs.
- HookTargetSynth: deposit restricted to vault asset, fallback reverts.
- IRMSynth: `computeInterestRate` callable by anyone (only adjusts rate per interval) — low/info.

## notes

- foundry env for this repo needed solc 0.8.23 (`--use 0.8.23`) because test mocks require `^0.8.23`; 0.8.22 fails compile.
- local PoC for gulp reset was removed after confirming duplicate.