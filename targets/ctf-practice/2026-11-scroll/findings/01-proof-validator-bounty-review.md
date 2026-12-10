# proof validator bounty - public disclosure analysis

## context
- **type:** public disclosure analysis (threat intelligence)
- **source:** Scroll bug bounty disclosure, november 2026
- **network/environment:** Scroll mainnet (batch finalization / proof validator)
- **objective:** analyze the disclosed proof validator bug, its exploit preconditions, and what the 7-day turnaround reveals about protocol assumptions in ZK rollup batch validation.

## summary
Scroll received a bounty report on 3 nov 2026 and registered a validator fix for batch version 10 on 10 nov 2026 - a 7-day turnaround. the bug allowed a previously valid proof to be accepted for a new public input, enabling arbitrary state root and withdrawal root finalization.

## exploit preconditions
exploitation required **either**:
1. a **permissioned prover** role, or
2. **forced batch mode** active after 7 days without finalization.

Scroll confirmed that forced mode never activated and that all 748 finalizations during the bug window used normal proofs.

## security takeaway
the guard held - but only because the precondition never triggered. a proof validator that accepts stale proofs for new inputs is a consensus-level risk regardless of whether the path was reachable in practice. the relevant security question is not "did it happen" but "what assumption made it possible."

## evidence
- **source:** Scroll public bounty disclosure (nov 2026)
- **status:** patched, no exploitation observed
- **original research by author:** no - this note reviews a public disclosure.

## reproducibility
N/A - public disclosure analysis, not reproduced locally.

## duplicate check
N/A - external disclosure, not submitted by author.
