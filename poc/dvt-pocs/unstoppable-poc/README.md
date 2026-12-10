# unstoppable poc

reproduction of the unstoppable challenge from damn vulnerable defi.

## vulnerability
the pool contract contains a strict invariant check (`totalAssets == token.balanceOf(this)`) inside its flashloan function. an attacker can manipulate this by directly transferring tokens to the pool contract, breaking the invariant. this causes the flashloan function to permanently revert, resulting in a denial of service (DoS) for legitimate users.

## run
execute the poc using foundry:

    forge test --match-path test/Unstoppable.t.sol -vv
