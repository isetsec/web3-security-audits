# smart contract security research - setria windra z

independent smart contract security researcher based in batam, indonesia.

current focus: defi protocols, merkle distributions, access control.

## core skills
- defi protocol testing & invariant checking
- smart contract exploit reproduction (foundry poc)
- mathematical logic & state transition analysis
- access control & signature verification flaws
- merkle distribution & signature scheme review

## audit notes

| target | module | date | result | notes |
|---|---|---|---|---|
| zama-protocol | host-contracts (fhevm) | 2026-12-19 | clean | [link](notes/zama-protocol-host-contracts-audit-2026-12-19.md) |
| euler-v2 | evault + periphery | 2026-12-19 | clean (no high/critical) | [link](notes/euler-v2-evault-audit-2026-12-19.md) |
| euler-v2 | synths | 2026-12-16 | no high/critical (known low, dup oz audit) | [link](notes/euler-v2-synths-audit-2026-12-16.md) |
| euler-evk | evk | 2026-12-12 | clean | [link](notes/euler-evk-audit-2026-12-12.md) |
| sablier-v2-core | airdrops | 2026-12-11 | clean (no high/critical, 6 informational) | [link](notes/sablier-airdrops-audit-2026-12-11.md) |
| zama-protocol | token (erc20 + oft adapter) | 2026-12-10 | clean | [link](notes/zama-token-audit-2026-12-10.md) |
| angle-core | oracle, perpetual manager, stable master | 2026-12-09 | no p1/p2 | [link](notes/angle-core-audit-2026-12-09.md) |
| morpho-blue | - | 2026-12-08 | clean | [link](notes/morpho-audit-2026-12-08.md) |
| ajna-core | - | 2026-12-08 | clean | [link](notes/ajna-audit-2026-12-08.md) |

## proof of work (pocs)
this repository contains my exploit reproductions and security research.

### damn vulnerable defi (completed)
*   [x] sideentrance (flashloan manipulation)
*   [x] truster (arbitrary call)
*   [x] the rewarder (accounting flaw)

### ctf practice
- litvm ctf 2026-11 — `targets/ctf-practice/2026-11-litvm/`

### research targets
- morpho-blue, ajna-core, angle-core, zama-protocol, sablier-v2-core, euler-v2
- located in `targets/` (some gitignored due to size)

## repo structure
- `notes/` — audit notes and writeups per target
- `poc/` — foundry exploit reproductions (runnable)
- `targets/` — cloned protocol repos (large ones gitignored)
- `scripts/` — helper scripts

## setup
- solidity: 0.8.19 (some targets pinned to older versions, see per-target notes)
- foundry (poc), slither (static analysis)
- run a poc: `forge test --match-path poc/<file>.t.sol -vvv`
- note: local `forge test` on mac catalina has a known broken-pipe issue; some pocs verified via `cast` or github actions.

## disclaimer
all code in this repository is for educational purposes and authorized security research only.