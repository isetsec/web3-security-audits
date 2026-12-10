# bridge ui state synchronization failure

## context
- **severity:** P2 (state desynchronization / potential double-submission risk)
- **network/environment:** LitVM LiteForge (Zeeve RPC), chain id: 4441, rpc: https://rpc.testnet.liteforge.zeeve.net/. os/tools: iOS, MetaMask Mobile.
- **objective:** analyze frontend state desynchronization risks when on-chain transaction execution succeeds but ui fails to reflect the state.

## steps to reproduce
1. connect MetaMask to LitVM LiteForge Testnet (Zeeve RPC).
2. claim zkLTC from faucet.
3. initiate a bridge transaction of 0.01 zkLTC to Sepolia via the Withdraw function.
4. approve the transaction in MetaMask.
5. observe the frontend ui status after transaction submission.

## expected behavior
the ui should display a "success" or "pending" status and accurately update the user's balance after the transaction is confirmed on-chain.

## actual behavior
the ui returns a "status unavailable" error, failing to sync frontend state with on-chain data. 
**security impact:** this desynchronization can mislead users into believing the transaction failed, prompting redundant re-submissions. in a bridge protocol, this could lead to transaction queue congestion or unintended double-spending attempts.

## evidence
- **tx hash/log:** 0x0d4b66b9c01f2dd4af13adcd780711be90b621868b0fcd48b27b90b08ae41e1a
- **explorer link/status:** SUCCESS (confirmed in 0.253s)
- **x thread:** https://x.com/setriawindra_z/status/2123820084317782166
- **status:** published

## reproducibility
1/1 (observed consistently during the bridging attempt on 2026-11-20)

## duplicate check
no similar issue found in public discussions at the time of testing.
