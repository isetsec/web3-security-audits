# chain games (polygon) - validatorshare restake drain

- date: 2026-11-15
- chain: polygon
- protocol: chain games ($CHAIN) - fork of polygon validatorshare
- severity: critical (pool drain, ~$20k)
- exploit tx: https://polygonscan.com/tx/0x3705970a2eb947041640522d36d34822fc6a0eed3d0a9f05fff986da273019b4
- poc: `ChainGames_exp.sol`

## summary

chain games runs a fork of polygon's validatorshare delegated-staking system for its CHAIN token. an attacker bought a 1,000 CHAIN voucher, inflated that stake into 36,007,148 shares by recycling the balance through throwaway contracts that each called `restake()`, sold the inflated balance into an unbond, waited out the withdrawal delay, and claimed. this drained the stakemanager pool of nine delegators, reported ~$20k.

## target / references

| contract | address |
|---|---|
| CHAIN token | `0xd55fCe7CDaB84d84f2EF3F99816D765a2a94a509` |
| StakeManager (pool / transferFunds) | `0x1CB1f66BDe215161d4b6598DDc2dEfBBc009C5A4` |
| ValidatorShare (validatorId 13) | `0x4B197ce70aF7FaECE9544EF29B76c1cCcD54d7aC` |
| USDC/CHAIN pool (Uniswap V3, 0.3%) | `0xa4e9cff312f719bf663cd88d2118aaa16a0b574f` |
| USDC | `0x3c499c542cEF5E3811e1192ce70d8cC03d5c3359` |
| UniV3 SwapRouter02 | `0x68b3465833fb72A70ecDF485E0e4C7bD8665Fc45` |
| attacker EOA | `0x571d0ec17d84fdee89f5c9cf6b2fd930205e776f` |
| attacker contract | `0xc11dce2b74ce1717909c4c8d95e32b4cec5691fe` |

## root cause

`ValidatorShare.restake()` reinvests a delegator's accrued liquid rewards into new shares. the reward credited to an address is computed as:
