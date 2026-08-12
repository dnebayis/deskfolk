# Security

- No mainnet deployment before audit and checklist completion.
- Core contracts are immutable and use role-minimized ownership.
- Claims, unstaking, and repayment remain available during emergency pauses.
- ETF purchases enforce allowlisted adapters, fresh quotes, minimum output, measured balance deltas,
  and an atomic five-lane population snapshot.
- Custody transitions settle reward debt before ownership changes.
- Mandate activation, rebalancing, claiming and custody-driven accrual transitions are protected by
  a shared reentrancy lock; immutable creator, registry and routing recipients reject zero addresses.
- Minting requires exact payment, is reentrancy-guarded, and forwards the full native amount to an
  immutable nonzero recipient after successful minting; the NFT contract should retain zero ETH.
- Stateful invariants enforce exact burn accounting, lane-population conservation, collection supply
  and wallet mint caps across randomized activation and rebalance sequences. Integration tests cover
  reserve solvency, reward conservation and single-beneficiary custody transitions.
- AMM and loan fees always send the 70% staker share to the staking vault; when empty, the vault
  records it as `undistributed` rather than silently converting it into protocol reserve.
- Liquidation restores full principal through DeskAMM before paying a fixed 150 DESK keeper reward;
  residual sale equity is returned to the borrower.
- NFT traits are finalized from a future block only after mint payment and supply state are committed.
  Random AMM purchases similarly escrow payment before future-block selection; anyone can finalize,
  and the delivery has no receiver callback that could selectively revert an unwanted result.
- Custody registration requires the module to hold the NFT. Settlement, suspension and resumption
  require that same recorded custodian and derive the beneficiary internally.
- The AMM opening threshold is one-way; later trades depend on actual payout solvency, so a normal
  first sale cannot disable subsequent exits or loan liquidations.
- Paid random requests reserve one inventory unit each. Immediate specific purchases cannot reduce
  inventory below the outstanding request count, preserving permissionless finalization liveness.

## Pashov-assisted review

The local `pashov/skills` checkout was updated to commit `c577eb7` before review. Twelve independent
audit perspectives reviewed access control, state transitions, numerical accounting, adversarial
tokens, AMM behavior, loans, rewards, minting and trust assumptions. Confirmed findings were fixed
before the current canonical deployment: temporal and zero-holder ETF capture, a reversible AMM
opening condition, callback-assisted random-buy rejection, same-transaction trait grinding,
zero-staker fee loss, fee-on-transfer insolvency, liquidation blocked by an ETF transfer, and module
authority not bound to actual custody.

The Pashov X-Ray artifacts are stored in `x-ray/x-ray.md`, `x-ray/entry-points.md`,
`x-ray/invariants.md` and `x-ray/architecture.svg`. Slither completed after the fixes; its remaining
reports are documented review items: future-block entropy is bias-resistant for ordinary users but
not validator-proof, the five-lane atomic harvest necessarily loops over a fixed set, and production
swap adapters must not self-certify quotes. Reentrancy warnings around trusted immutable tokens are
also covered by guards and state-ordering tests.

Medusa 1.5.1 and Echidna 2.3.3 are installed locally. The generated Fizz suite contains 11 global
and 17 operation-specific properties, including repeated staking and AMM round trips. Three coverage
cycles reached 76–100% on stateful production targets; the renderer is intentionally verified by
deterministic and visual tests instead. A 500,000-call property run found one repeated harness-only
mint-balance assertion, which was corrected. The Codex application then blocked further active
security-tool sessions, so an uninterrupted clean rerun remains a mainnet gate and must be performed
outside this task with the checked-in configuration.

## Unresolved mainnet trust boundary

Testnet uses a deliberately permissioned mock adapter. A mainnet adapter must obtain a fresh quote
from an independent canonical venue or oracle; an adapter that both quotes and executes can approve
its own manipulated price. Canonical ETF addresses, transfer restrictions, halt behavior and KYC
semantics must be reverified immediately before any mainnet proposal.
