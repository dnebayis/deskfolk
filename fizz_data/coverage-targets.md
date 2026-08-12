# Coverage Targets

Fuzz profile: via_ir required (stack too deep), optimizer_runs=0 — coverage deflated ~10%, targets adjusted.

| Contract | Role | Target |
| --- | --- | ---: |
| DeskfolkNFT | Identity state machine | 70% |
| MandateRegistry | Core reward accounting | 70% |
| DeskAMM | Core market | 70% |
| DeskStakingVault | Core staking | 70% |
| DeskLoanVault | Core lending | 70% |
| RevenueRouter | Router/integration | 40% |

`DeskfolkRenderer` is excluded because it has no state-changing entry points. Registry/vault
contract-to-contract plumbing is covered through user flows instead of being fuzzed as an arbitrary
external caller. Production ETF issuer and canonical adapter behavior remain external integration
boundaries and are not simulated beyond the project mocks.

## Cycle 1 — 2026-08-12

| Contract | Role | Target | Hit | Status |
| --- | --- | ---: | ---: | --- |
| DeskfolkNFT | Identity state machine | 70% | 76% | ✅ |
| MandateRegistry | Core reward accounting | 70% | 90% | ✅ |
| ETFRewardVault | Core reward accounting (indirect) | 70% | 57% | ❌ |
| DeskAMM | Core market | 70% | 76% | ✅ |
| DeskStakingVault | Core staking | 70% | 83% | ✅ |
| DeskLoanVault | Core lending | 70% | 87% | ✅ |
| RevenueRouter | Router/integration | 40% | 70% | ✅ |

## Cycle 2 — 2026-08-12

| Contract | Role | Target | Hit | Status |
| --- | --- | ---: | ---: | --- |
| DeskfolkNFT | Identity state machine | 70% | 76% | ✅ |
| MandateRegistry | Core reward accounting | 70% | 92% | ✅ |
| ETFRewardVault | Core reward accounting (indirect) | 70% | 67% | ❌ |
| DeskAMM | Core market | 70% | 76% | ✅ |
| DeskStakingVault | Core staking | 70% | 83% | ✅ |
| DeskLoanVault | Core lending | 70% | 87% | ✅ |
| RevenueRouter | Router/integration | 40% | 70% | ✅ |

Cycle 2 added combined reward, market, staking and liquidation flows. Inspection showed ETF purchase
calls were still blocked by deliberately advanced time making mock adapter quotes stale; cycle 3
refreshes mock quotes at execution time, matching a real keeper's fresh-quote requirement.

## Cycle 3 — 2026-08-12

| Contract | Role | Target | Hit | Status |
| --- | --- | ---: | ---: | --- |
| DeskfolkNFT | Identity state machine | 70% | 76% | ✅ |
| MandateRegistry | Core reward accounting | 70% | 92% | ✅ |
| ETFRewardVault | Core reward accounting (indirect) | 70% | 86% | ✅ |
| DeskAMM | Core market | 70% | 76% | ✅ |
| DeskStakingVault | Core staking | 70% | 83% | ✅ |
| DeskLoanVault | Core lending | 70% | 87% | ✅ |
| RevenueRouter | Router/integration | 40% | 86% | ✅ |

Cycle 3 refreshed adapter quotes immediately before keeper execution and funded every mock adapter
output path. All stateful target contracts met their coverage floor after 511,648 calls with zero
property failures. `DeskfolkRenderer` remains intentionally excluded from the stateful target set;
its SVG branches are covered by deterministic renderer and visual-regression tests.
