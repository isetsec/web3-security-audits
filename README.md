# smart contract security research - setria windra z

independent smart contract security researcher based in batam, indonesia.

## core skills
- defi protocol testing & invariant checking
- smart contract exploit reproduction (foundry poc)
- mathematical logic & state transition analysis
- access control & signature verification flaws

## proof of work (pocs)
this repository contains my exploit reproductions and security research. 

### damn vulnerable defi (completed)
*   [x] sideentrance (flashloan manipulation)
*   [x] truster (arbitrary call)
*   [x] the rewarder (accounting flaw)

### ctfs & bug bounty practice
*   targets and scripts are located in the `targets/` directory.

## setup & execution
execute any poc using foundry:

    forge test --match-path test/[filename].t.sol -vvv

## disclaimer
all code in this repository is for educational purposes and authorized security research only.
