# audit notes - 2026-12-08

## Morpho (solc 0.8.19)
- checked: SharesMathLib, MathLib, Morpho.sol, UtilsLib, SafeTransferLib.
- result: safe. slither reentrancy is false positive. uint128 casting is safe because of require.
- conclusion: code is too battle-tested, no high/critical found.

## Ajna (solc 0.8.18)
- checked: TakerActions, ERC721Pool, Buckets, LenderActions, Deposits.
- result: safe. suspected nft lock bug in ERC721Pool, but it's a false positive after checking SettlerActions (there is lp compensation).
- fenwick tree in Deposits is solid. rounding direction always favors protocol.
- conclusion: code is too safe, no high/critical found.

## next step
- find new target (Pendle V2 or newer experimental protocol).