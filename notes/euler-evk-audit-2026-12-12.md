# euler v2 (evk) — smart contract audit

- target: euler-vault-kit (euler v2, evk)
- date: 2026-12-12
- scope: `src/` full manual review (evault core, modules, shared libs, factory, irm)
- method: manual review, no automated tooling on this pass

## verdict

clean. no high, critical, or medium findings. evk is a matured, heavily audited codebase (`audits/`, certora specs, medusa config present in repo). accounting, auth boundaries, and state machine verified consistent with documented invariants.

## informational

### i-01 unvalidated oracle and unit of account at initialization

- file: `src/EVault/modules/Initialize.sol`
- only `asset` is validated via `AddressUtils.checkContract`. `oracle` and `unitOfAccount` from proxy metadata are not validated.
- impact: a creator can deploy a vault with an eoa or broken oracle, causing health checks and liquidations to revert (dos). trust assumption on vault creator, no protocol-wide impact.

### i-02 pull assets credits requested amount, not received amount

- file: `src/EVault/shared/AssetTransfers.sol`
- `pullAssets` increases tracked `cash` by the requested `amount`, not the actual received delta.
- impact: fee-on-transfer tokens break the cash accounting and can make the vault insolvent. known design assumption (vault assets must be non-fot, non-rebasing). no runtime guard.

### i-03 retroactive interest fee

- file: `src/EVault/shared/Cache.sol` (`initVaultCache`)
- `interestFee` is read at accrual time, not at the time interest was generated.
- impact: a governor fee increase applies to interest accrued over a prior period if the vault was not touched in between. centralization / config concern, likely intentional.

### i-04 operator griefing on disable controller and balance forwarder

- files: `src/EVault/modules/RiskManager.sol`, `src/EVault/modules/BalanceForwarder.sol`
- `disableController`, `enableBalanceForwarder`, and `disableBalanceForwarder` use `EVCAuthenticate` without rejecting operator auth.
- impact: an operator can toggle these on behalf of the owner. griefing only (no fund loss), and the operator is owner-trusted.

### i-05 decimals revert on malformed token

- file: `src/EVault/modules/Token.sol`
- `decimals()` does `abi.decode(data, (uint8))` on a successful staticcall. a token returning a 32-byte word with value > 255 causes a revert.
- impact: view revert for exotic tokens only, not exploitable.

### i-06 owed muldiv is checked, extreme accumulator can revert debt queries

- file: `src/EVault/shared/types/Owed.sol`
- `mulDiv` uses checked multiplication. an extremely large interest accumulator (theoretical, decades at max rate without update) would make `getCurrentOwed` revert.
- impact: theoretical dos on debt queries, not practical.

### i-07 beacon proxy centralization via factory upgrade admin

- files: `src/GenericFactory/BeaconProxy.sol`, `src/GenericFactory/GenericFactory.sol`
- the factory `upgradeAdmin` controls the implementation for all upgradeable beacon proxies.
- impact: by design. an admin key compromise upgrades all upgradeable vaults at once. operational risk, not a code bug.

## verified safe (positive notes)

- dispatcher routing: `viewDelegate` is self-only and not reachable via any user-controlled self-call. no arbitrary delegatecall primitive.
- init front-run: mitigated by atomic `createProxy` + `initialize(msg.sender)` in the factory.
- auth direction in `initOperation`: `(CONTROLLER_NEUTRAL_OPS & op) == 0` correctly gates controller check. `OP_LIQUIDATE` non-neutral is intentional.
- ltv ramp math: no div-by-zero on zero `rampDuration`, no underflow in unchecked block, timestamp cast safe.
- share/asset conversion rounding favors the vault on all paths.
- `UserStorage` packing: shares/owed/forwarder flag do not overlap, `setOwed`/`setBalance` preserve other fields.
- `AmountCap.resolve`: bounded by 10^63 * 1023 / 100, no overflow.
- liquidation uses bid/ask for health and mid price for liquidation, ltv applied after quote.