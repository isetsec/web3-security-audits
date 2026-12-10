## bridge relayer halt due to frontend csp `eval` restriction

**context:**
- **severity:** P2 - infrastructure/relayer failure. withdrawal (burn) transaction succeeds on LitVM, but the frontend/relayer crashes due to a Content Security Policy (CSP) block. this prevents the automated relayer from processing the claim, leaving funds stuck in a pending state and misinforming the user.
- **network/environment:** LitVM LiteForge (Zeeve RPC), Chain ID: 4441, RPC URL: https://rpc.testnet.liteforge.zeeve.net/, os/tools: MacBook Mid-2012 / Brave (Hardware Accel OFF), wallet: MetaMask / Rabby, timestamp: 2026-11-28 17:00 (UTC+7)
- **objective:** verify cross-chain withdrawal claim status and relayer execution after 0.05 zkLTC withdrawal from LitVM to Sepolia.

**steps to reproduce:**
1. go to `https://bridge.liteforge.zeeve.net` and connect wallet.
2. execute a Withdraw of 0.05 zkLTC from LitVM LiteForge to Ethereum Sepolia.
3. wait for the LitVM transaction to succeed (Tx: `0x4d94133ca4af29bf5da62b84ffb873cbf65dd6eab022ded6a013476895b4c945`).
4. navigate to the **Activity** tab.
5. observe the card for the withdrawal showing **"Status unavailable"** and **"processing response error"**.
6. click the "Refresh" button on the card.
7. open DevTools (Inspect) -> Console / Issues tab.

**expected behavior:**
the ui should fetch the latest claim status from the relayer/API, display "Success", and the 0.05 zkLTC should be minted to the user's Sepolia address.

**actual behavior:**
the ui displays "processing response error". inspecting the browser console reveals a critical error: **"Content Security Policy of your site blocks the use of 'eval' in JavaScript"**. this causes the frontend JavaScript to crash, preventing the refresh button from making any network requests (network tab remains empty upon clicking refresh). 

**security impact:** the automated relayer claim process is halted. users experiencing this cannot complete their withdrawal without manual intervention, leading to a denial of service (DoS) on the bridge's withdrawal mechanism and temporary asset lockup.

**evidence:**
- **cURL:** N/A (network tab is empty because the js execution crashes before making a request).
- **HAR file:** N/A (no request initiated).
- **RPC verification (curl+jq):** tx `0x4d94133ca4af29bf5da62b84ffb873cbf65dd6eab022ded6a013476895b4c945` returns `status: 0x1` (success) on LitVM.
- **tx hash/log:** `0x4d94133ca4af29bf5da62b84ffb873cbf65dd6eab022ded6a013476895b4c945`
- **explorer link/status:** `https://explorer.testnet.liteforge.zeeve.net/tx/0x4d94133ca4af29bf5da62b84ffb873cbf65dd6eab022ded6a013476895b4c945` (SUCCESS).
- **x thread:** https://x.com/setriawindra_z/status/2126638994960285947
- **status:** Draft

**reproducibility:**
2/2 (consistent across MetaMask and Rabby).

**duplicate check:**
no identical CSP issue reported in Discord `#liteforge-testnet` yet, though general "pending/stuck" withdrawal reports exist.

**devtools/console error:**
`Content Security Policy of your site blocks the use of 'eval' in JavaScript` (Refused to evaluate a string as JavaScript because 'unsafe-eval' is not an allowed source of script).
