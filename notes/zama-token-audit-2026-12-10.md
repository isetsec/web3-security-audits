# zama token audit

date: 2026-12-10
compiler: solc 0.8.24

scope:
- `contracts/testnet/ethereum/token/ZamaERC20/contracts/ZamaERC20.sol`
- `contracts/testnet/ethereum/token/ZamaOFTAdapter/contracts/ZamaOFTAdapter.sol`

result: no p1/p2.

`ZamaERC20` extends standard OZ ERC20, ERC20Permit, ERC1363, ERC20Burnable, AccessControl, and Pausable. `mint` is protected by `MINTER_ROLE` and `whenNotPaused`. recovery functions (`recoverEther`, `recoverERC20`, `recoverERC721`) are protected by `DEFAULT_ADMIN_ROLE` with null recipient checks. clean.

`ZamaOFTAdapter` is a 4-line wrapper over LayerZero `OFTAdapter` passing constructor args. no additional logic or overrides. clean.