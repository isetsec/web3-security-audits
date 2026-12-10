# zama FHEVM host contracts audit notes

- target: Zama FHEVM host contracts (Immunefi bounty, max $250k in cUSDC)
- repo: `zama-ai/zama-protocol` (frozen deploy source, commit `HEAD` main)
- scope reviewed: `contracts/mainnet/ethereum/host-contracts/`
- date: 2026-12-10
- result: no P1/P2 found; 2 medium liveness findings; 1 design flag

## summary

reviewed all eight host contracts deployed on ethereum mainnet: ACL, InputVerifier, KMSVerifier, FHEVMExecutor, ProtocolConfig, HCULimit, PauserSet, KMSGeneration. no confidentiality breach, no signature forgery, no access control bypass. remaining findings are liveness griefing (require governance intervention) and info. the core FHEVM security model — ACL handle access, EIP712 input verification, KMS consensus, HCU limits — holds.

## scope & method

- read every host contract module including internal helpers, signature verification, and transient storage management.
- traced key flows: input verification (EIP712 + handle binding + chain binding), user decryption delegation, KMS epoch activation quorum, HCU per-tx/per-block limits, keygen/CRS consensus.
- verified handle layout (`keccak[0:21] || index || chainId || type || version`) for collision and type confusion.
- verified cross-chain replay protection (chainId bound in EIP712 and handle).
- verified signature malleability protection (OpenZeppelin ECDSA everywhere).

## findings

### f46 - medium - context creation requires 100% of new committee confirmation

location: `ProtocolConfig.sol` (`_hasContextCreationQuorum`)

- context creation quorum is asymmetric: previous committee needs `n - t` confirmations, new committee needs `n` (all) confirmations.
- one new KMS node can refuse to confirm and block the context switch indefinitely.
- recovery requires governance `destroyKmsContext()` + re-trigger rotation.
- by design per code comments (new committee assumed healthy on introduce), but a griefing vector per rotation cycle.
- recommendation: document the liveness assumption, or allow governance to lower the new-committee confirmation bar under timelock.

### f48 - medium - epoch activation requires unanimous dataHash, one KMS node can lock epoch

location: `ProtocolConfig.sol` (`confirmEpochActivation`)

- each signer confirms once per epoch, keyed by signer (not by dataHash).
- if one KMS node submits divergent keys/CRS (wrong dataHash), it locks its single vote to that dataHash. honest nodes converge on the correct dataHash but `digestCount` tops out at `N-1`, never `N`.
- epoch stays Pending forever; governance must `destroyKmsEpoch()` and re-trigger rotation.
- by design per code comments (unanimity required), but one node can cost one rotation cycle per epoch.
- recommendation: allow idempotent re-confirm per dataHash, or majority-of-hash with canonical tie-break.

### f41 - high-impact design flag - FHE randomness seed is predictable

location: `FHEVMExecutor.sol` (`_generateSeed`)

- seed = `keccak256(SEED_DOMAIN_SEPARATOR, counterRand, ACL, chainId, blockhash(n-1), block.timestamp)[0:16]`.
- all inputs are public or miner-controlled. if the coprocessor derives FHE randomness deterministically from this seed, `fheRand`/`fheRandBounded` are predictable to miners and observers, enabling rigging of on-chain FHE lotteries/auctions/games.
- if the coprocessor uses an external TRNG (KMS) and the seed is only for retry determinism, this is not exploitable.
- needs confirmation from Zama docs / coprocessor spec before reporting. not a smart contract bug by itself.

## closed / not-a-bug

- ACL `allowForDecryption` accepting transient allowance: transient access = handle ownership, not escalation. `FHEVMExecutor` grants transient to `msg.sender` who owns every result handle.
- InputVerifier handle layout: `indexHandle` extraction at byte 21 (mask `0x...ff00...00` >> 80) and `chainId` extraction at bytes 22-29 (>> 16) are correct, no off-by-one.
- InputVerifier signature replay: EIP712 digest binds `ctHandles`, `extraData`, `contractChainId`; transient proof cache keyed by `keccak(contract, user, proof)`; cache rollback safe on revert.
- KMSVerifier context swap: `_hashDecryptionResult` binds `extraData` (which contains contextId) so context cannot be swapped without invalidating signatures.
- FHEVMExecutor `_checkScalarRange` Uint256 no-op: correct by construction, no uint256 exceeds `type(uint256).max`.
- ProtocolConfig first context stuck: `initializeFromEmptyProxy` activates context directly, skipping Pending + quorum.
- HCULimit `checkHCUFor*` external: all gated `msg.sender == FHEVM_EXECUTOR_ADDRESS`; counter reset per block guarded by `lastSeenBlockNumber`.
- KMSGeneration consensus split: `_checkKmsContextSignerMatchesTxSender` enforces `node.signerAddress == recovered signer` and `isKmsSignerForContext`, so one node cannot submit multiple signatures via different tx senders.
- PauserSet: trivial access control, all mutating functions `onlyACLOwner`, null/duplicate checks proper.

## conclusion

host contracts are heavily audited (multiple Zama audits + internal review) and the security model is solid. the unreviewed surface is the oracle rewrite adjacent flow inside FHEVMExecutor (covered in this pass) and the layerzero OFT bridge. remaining surface: `contracts/mainnet/ethereum/staking/`, `contracts/mainnet/ethereum/token/`, `contracts/mainnet/bnb/token/ZamaOFT/`. pivot to ZamaOFT next.