# sideentrance exploit poc

reproduction of the sideentrance flashloan challenge from damn vulnerable defi.

## vulnerability
the pool contract fails to track its actual token balance correctly during a flashloan. by taking a flashloan and depositing it back into the pool's own balance within the same transaction, the attacker can artificially inflate their internal deposit balance and withdraw more funds than originally provided.

## run
execute the poc using foundry:

    forge test --match-path test/SideEntrance.t.sol -vv
