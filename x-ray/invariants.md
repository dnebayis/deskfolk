# Invariant Map

> Deskfolk | 24 guards | 12 inferred | 2 not enforced on-chain

---

## 1. Enforced Guards (Reference)

#### G-1
`quantity > 0 && quantity <= 2` · `src/DeskfolkNFT.sol:49` · bounds each public mint.

#### G-2
`mintedBy[msg.sender] + quantity <= 2` · `src/DeskfolkNFT.sol:50` · preserves lifetime wallet cap.

#### G-3
`totalSupply + quantity <= 4_444` · `src/DeskfolkNFT.sol:51` · preserves collection cap.

#### G-4
`msg.value == 0.00055 ether * quantity` · `src/DeskfolkNFT.sol:52` · prevents partial payment.

#### G-5
`block.number > seedBlock[tokenId]` · `src/DeskfolkNFT.sol:71` · separates paid mint from trait entropy.

#### G-6
`mandate < 5` · `src/MandateRegistry.sol:75` · bounds mandate array access.

#### G-7
`beneficialOwner(tokenId) == msg.sender` · `src/MandateRegistry.sol:79` · binds activation to economic owner.

#### G-8
`block.timestamp >= lastRebalance + 30 days` · `src/MandateRegistry.sol:97` · rate-limits lane movement.

#### G-9
`custodianOf(tokenId) == msg.sender` · `src/MandateRegistry.sol:122` · scopes module rights to held collateral.

#### G-10
`feeSource[msg.sender]` · `src/RevenueRouter.sol:102` · admits only protocol-controlled revenue.

#### G-11
`pendingETFQuote >= minimumHarvest` · `src/RevenueRouter.sol:192` · prevents dust executions.

#### G-12
`block.timestamp >= lastExecution + 1 days` · `src/RevenueRouter.sol:193` · rate-limits swaps.

#### G-13
`quote age <= 15 minutes` · `src/RevenueRouter.sol:205` · rejects stale or future quotes.

#### G-14
`minOut >= expected * 98%` · `src/RevenueRouter.sol:208` · enforces the 2% ceiling.

#### G-15
`activeCount(lane) == expectedCount` · `src/ETFRewardVault.sol:59` · verifies atomic population snapshot.

#### G-16
`nft.ownerOf(tokenId) == msg.sender` · `src/BeneficialOwnerRegistry.sol:51` · proves module custody.

#### G-17
`reserve >= 1_500_000 DESK` before first sale · `src/DeskAMM.sol:107` · gates one-way market launch.

#### G-18
`reserve >= 14_400 DESK` · `src/DeskAMM.sol:113` · preserves sale payout solvency.

#### G-19
`inventory.length > outstandingRandomRequests` · `src/DeskAMM.sol:132` · prevents over-reservation.

#### G-20
`block.number > selectionBlock && blockhash(selectionBlock) != 0` · `src/DeskAMM.sol:151-153` · binds delayed random settlement.

#### G-21
`withdrawalAvailableAt != 0 && block.timestamp >= withdrawalAvailableAt` · `src/DeskStakingVault.sol:91-92` · enforces exit delay.

#### G-22
`duration ∈ {7,14,30 days}` · `src/DeskLoanVault.sol:93` · bounds credit term.

#### G-23
`desk.balanceOf(this) >= 7_500 DESK` · `src/DeskLoanVault.sol:98` · prevents underfunded origination.

#### G-24
`block.timestamp > dueAt + 3 days` · `src/DeskLoanVault.sol:123` · bounds liquidation timing.

## 2. Inferred Invariants (Single-Contract)

#### I-1

`Bound` · On-chain: **Yes**

> `DeskfolkNFT.totalSupply <= 4_444` and `mintedBy[wallet] <= 2`.

**Derivation** — guard-lift: G-2/G-3; sole writes in `DeskfolkNFT.mint:54-59`.

**If violated** — collection or wallet allocation exceeds fixed policy.

#### I-2

`StateMachine` · On-chain: **Yes**

> A token seed moves `Pending → Finalized` once and cannot be rerolled.

**Derivation** — edge: `_seed == 0` at `DeskfolkNFT.sol:69` → nonzero at `:78`.

**If violated** — traits become selectively rerollable.

#### I-3

`Conservation` · On-chain: **Yes**

> Activation and rebalancing reduce DESK supply by exactly their fixed burn amounts.

**Derivation** — Δ-pair: `MandateRegistry.sol:81` ↔ `DESKToken` ERC20Burnable supply write.

**If violated** — burn demand diverges from documented economics.

#### I-4

`Conservation` · On-chain: **Yes**

> `totalAccruing == Σ activeCount[0..4]`.

**Derivation** — Δ-pair: activation `:84-85`, rebalance `:105-106`, suspend `:139-140`, resume `:151-152`.

**If violated** — ETF budgets and per-lane indexes diverge.

#### I-5

`StateMachine` · On-chain: **Yes**

> AMM state moves `Closed → Open` once.

**Derivation** — edge: `opened == false` at `DeskAMM.sol:106` → true at `:108`; no reverse write.

**If violated** — market and liquidation liveness becomes threshold-dependent.

#### I-6

`Conservation` · On-chain: **Yes**

> Random requests never exceed unreserved inventory.

**Derivation** — Δ-pair: request `DeskAMM.sol:139` ↔ finalize `:159`, guarded by G-19.

**If violated** — prepaid buyers compete for unavailable inventory.

#### I-7

`Ratio` · On-chain: **Yes**

> Revenue input is conserved by 60/25/7/3/5 routing, with dust assigned to operations.

**Derivation** — Δ-pair: `RevenueRouter.sol:104-121` bucket writes and transfers.

**If violated** — router liabilities differ from held/transferred quote.

#### I-8

`Ratio` · On-chain: **Yes**

> ETF index liabilities use actual received assets, not requested transfer amount.

**Derivation** — Δ-pair: balance delta `ETFRewardVault.sol:60-64` ↔ `rewardIndex` increase.

**If violated** — claims may exceed vault balance.

#### I-9

`Temporal` · On-chain: **Yes**

> Rebalance requires 30 days since activation or last rebalance.

**Derivation** — temporal: `MandateRegistry.sol:97-99`.

**If violated** — lane timing becomes freely manipulable.

#### I-10

`Temporal` · On-chain: **Yes**

> Loan liquidation begins strictly after term plus three-day grace.

**Derivation** — temporal: `DeskLoanVault.sol:123-125`.

**If violated** — collateral exits outside agreed term.

## 3. Inferred Invariants (Cross-Contract)

#### X-1

On-chain: **Yes**

> A module may change ETF beneficiary state only while it physically holds that NFT.

**Caller side** — `MandateRegistry.sol:122,131,145` — checks recorded custodian.

**Callee side** — `BeneficialOwnerRegistry.sol:47-58` — entry proves ERC-721 ownership; exit requires same module.

**If violated** — a module can redirect or suspend unrelated holders' rights.

#### X-2

On-chain: **No**

> An allowlisted swap adapter returns an independent fair-market quote.

**Caller side** — `RevenueRouter.sol:203-208` — uses adapter quote as the sole slippage reference.

**Callee side** — production adapter is intentionally out of scope and replaceable by owner allowlist.

**If violated** — execution can satisfy self-reported slippage at an adverse external price.

#### X-3

On-chain: **No**

> A mandate ETF remains transferable and non-rebasing after deployment.

**Caller side** — `ETFRewardVault.sol:55-64,130-153` — indexes received balance and pays claims.

**Callee side** — canonical mainnet assets are external and not yet selected.

**If violated** — claim availability or balance/index parity may change.

## 4. Economic Invariants

#### E-1

On-chain: **Yes**

> No holder joining after an ETF purchase can claim that completed purchase.

**Follows from** — `I-4` + `I-8`.

**If violated** — mandate changes capture historical ETF assets.

#### E-2

On-chain: **Yes**

> A normal first AMM sale does not automatically close the market.

**Follows from** — `I-5`.

**If violated** — later sales and loan liquidations lose their market path.
