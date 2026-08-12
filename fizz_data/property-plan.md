# Property Plan

> Synthesized from five Fizz discovery perspectives. 28 properties: 11 global and 17 specific.
> Priority: 26 HIGH, 2 MEDIUM. Guarantee: 27 SHOULD-HOLD, 1 EXPLORATORY.

## Global Properties

| Spec ID | Function | Assertion | Category | Guarantee | Priority |
| --- | --- | --- | --- | --- | --- |
| GL-01 | `property_deskSupplyConserved` | supply + successful fixed burns = initial supply | HIGH_LEVEL | SHOULD-HOLD | HIGH |
| GL-02 | `property_nftMintAccounting` | actor mint counters sum to NFT supply | HIGH_LEVEL | SHOULD-HOLD | HIGH |
| GL-03 | `property_nftRetainsNoETH` | NFT native balance is zero | HIGH_LEVEL | SHOULD-HOLD | HIGH |
| GL-04 | `property_lanePopulationConsistent` | lane aggregates equal eligible positions | HIGH_LEVEL | SHOULD-HOLD | HIGH |
| GL-05 | `property_routerQuoteSolvent` | router quote covers retained buckets | HIGH_LEVEL | SHOULD-HOLD | HIGH |
| GL-06 | `property_etfVaultSolvent` | ETF balances cover fuzz-visible liabilities | HIGH_LEVEL | EXPLORATORY | HIGH |
| GL-07 | `property_stakingAccounting` | stake count and DESK obligations reconcile | HIGH_LEVEL | SHOULD-HOLD | HIGH |
| GL-08 | `property_custodySynchronized` | physical ownership, module records and beneficiaries agree | VALID_STATE | SHOULD-HOLD | HIGH |
| GL-09 | `property_randomRequestsBacked` | request records/count/payment are backed by inventory | VALID_STATE | SHOULD-HOLD | HIGH |
| GL-10 | `property_rewardDebtBounded` | active debt <= current lane index | VALID_STATE | SHOULD-HOLD | MEDIUM |
| GL-11 | `property_marketOpeningMonotonic` | observed-open implies still open | VARIABLE_TRANSITION | SHOULD-HOLD | HIGH |

## Specific Properties

| Spec ID | Function | Assertion | Category | Called after | Priority |
| --- | --- | --- | --- | --- | --- |
| SP-01 | `property_mintTransition` | mint counters, ownership, seed block and ETH forwarding | STATE_TRANSITION | `deskfolkNFT_mint` | HIGH |
| SP-02 | `property_activationTransition` | exact burn, population and debt initialization | STATE_TRANSITION | `mandateRegistry_activate` | HIGH |
| SP-03 | `property_rebalanceTransition` | exact burn, lane move and no destination history | STATE_TRANSITION | `mandateRegistry_rebalance` | HIGH |
| SP-04 | `property_claimTransition` | debt sync, credit clear and no double claim | STATE_TRANSITION | `mandateRegistry_claim` | HIGH |
| SP-05 | `property_sellTransition` | inventory/custody/suspension and payout | STATE_TRANSITION | `deskAMM_sellNFT` | HIGH |
| SP-06 | `property_randomRequestTransition` | fixed escrow and future-block record | STATE_TRANSITION | `deskAMM_requestRandomNFT` | HIGH |
| SP-07 | `property_randomFinalizeTransition` | delivery, accounting and exact gross fee shares | STATE_TRANSITION | `deskAMM_finalizeRandomNFT` | HIGH |
| SP-08 | `property_specificBuyTransition` | committed inventory preserved and accrual resumes | STATE_TRANSITION | `deskAMM_buySpecificNFT` | HIGH |
| SP-09 | `property_stakeTransition` | stake custody and beneficiary | STATE_TRANSITION | `deskStakingVault_stake` | HIGH |
| SP-10 | `property_withdrawTransition` | stake deletion, custody return, mandate unchanged | STATE_TRANSITION | `deskStakingVault_withdraw` | HIGH |
| SP-11 | `property_borrowTransition` | fixed loan record and net principal | STATE_TRANSITION | `deskLoanVault_borrow` | HIGH |
| SP-12 | `property_repayTransition` | exact repayment and collateral return | STATE_TRANSITION | `deskLoanVault_repay` | HIGH |
| SP-13 | `property_liquidationTransition` | custody transition and exact proceeds decomposition | HIGH_LEVEL | `deskLoanVault_liquidate` | HIGH |
| SP-14 | `property_routeConservation` | complete revenue waterfall and zero-active branch | HIGH_LEVEL | `revenueRouter_route` | HIGH |
| SP-15 | `property_harvestTransition` | pending cleared and lane indexes updated atomically | STATE_TRANSITION | `revenueRouter_harvestAll` | HIGH |
| SP-16 | `property_stakeRoundTripNoProfit` | repeated custody cycles cannot create DESK | HIGH_LEVEL | dedicated round-trip handler | HIGH |
| SP-17 | `property_ammRoundTripNoProfit` | sell/specific-buy loses exact fees | HIGH_LEVEL | dedicated round-trip handler | HIGH |

## Ghost Variable Plan

| Ghost | Type | Updated in | Used by |
| --- | --- | --- | --- |
| `activationBurns` | `uint256` | successful activation handler | GL-01 |
| `rebalanceBurns` | `uint256` | successful rebalance handler | GL-01 |
| `seenAMMOpened` | `bool` | successful sell handler | GL-11 |

## Snapshot State Plan

Use operation-local before values where a token ID, lane, recipient or duration is required. The
shared `State` snapshot stores actor DESK/ETH, NFT supply/mint count, router buckets, AMM inventory
and request count, staking totals/index, lane counts/indexes, and creator/staking/loan/AMM balances.
This keeps all loops bounded to the three actors and at most six fuzz-minted NFTs.

## Handler Wiring Plan

| Handler | Snapshot | Ghost update | Specific checks |
| --- | --- | --- | --- |
| NFT mint | before/after | — | SP-01 |
| activate | before/after | `activationBurns += 22_500e18` | SP-02 |
| rebalance | before/after | `rebalanceBurns += 5_625e18` | SP-03 |
| claim | before/after | — | SP-04 |
| AMM sell | before/after | `seenAMMOpened = true` | SP-05 |
| random request/finalize/specific buy | before/after | — | SP-06–SP-08 |
| stake/withdraw | before/after | — | SP-09–SP-10 |
| borrow/repay/liquidate | before/after | — | SP-11–SP-13 |
| route/harvest | before/after | — | SP-14–SP-15 |
| dedicated stake and AMM round trips | operation-local balances | — | SP-16–SP-17 |
