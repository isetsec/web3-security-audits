## wallet integration denial of service (EIP-6963 failure)

**context:**
- **severity:** P2 (High - Denial of Service for non-MetaMask users)
- **network/environment:** SimpleChain Testnet, Chain ID: 1913, os/tools: MacBook Mid-2012 (Catalina) / Brave, wallet: Rabby Wallet v0.94.18, timestamp: 2026-11-28 23:47 (UTC+7)
- **objective:** analyze dapp wallet connection flow and multi-provider compatibility.

**steps to reproduce:**
1. install and activate Rabby Wallet (v0.94.18) on Brave browser. ensure MetaMask is disabled.
2. open SimpleChain Task Hub (`https://task.simplechain.com`).
3. click "Connect Wallet".
4. observe the modal: it only displays "ChainBox" and "MetaMask". Rabby is not listed.
5. click "MetaMask" to attempt connection (as Rabby injects as an EIP-1193 provider).
6. the DApp incorrectly shows "Install MetaMask Wallet" instead of triggering the Rabby pop-up.

**expected behavior:**
dapp should detect Rabby via EIP-6963 (Multi Injected Provider Discovery) or trigger the Rabby extension pop-up when clicking MetaMask.

**actual behavior:**
dapp relies solely on legacy `window.ethereum` injection and ignores the EIP-6963 standard. clicking MetaMask forces a "Please install MetaMask" screen, completely blocking Rabby users from interacting with the protocol.

**security impact:** 
this creates an access control/denial of service (DoS) condition for users utilizing modern multi-provider wallets. by failing to parse EIP-6963, the dapp breaks the user journey and may inadvertently push users toward installing redundant extensions, increasing their local attack surface.

**evidence:**
- **devtools/console error:** EIP-6963 provider object is not parsed by the DApp.
- **x thread:** https://x.com/setriawindra_z/status/2126729305019584799
- **status:** Draft

**reproducibility:**
3/3 (always fails)

**duplicate check:**
no similar issues found on GitHub/Discord.
