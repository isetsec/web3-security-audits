# ajna audit

date: 2026-12-08
compiler: solc 0.8.18

scope:
- `TakerActions`
- `ERC721Pool`
- `Buckets`
- `LenderActions`
- `Deposits`
- `SettlerActions`

result: no p1/p2.

suspected nft lock bug in `ERC721Pool`, but it's a false positive after checking `SettlerActions` (there is lp compensation). fenwick tree in `Deposits` is solid. rounding direction always favors protocol. code is too safe, no high/critical found.