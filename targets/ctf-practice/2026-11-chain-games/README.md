# chain games (polygon) - validatorshare drain
- root cause: `restake()` mints unbacked shares due to `initialRewardPerShare` = 0 on fresh contracts.
- impact: ~36m chain drained (~$20k) from stakemanager pool.
- poc: see `ChainGames_exp.sol`. run: `forge test --match-contract ChainGamesExp -vv`
