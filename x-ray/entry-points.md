# Entry Point Map

> Deskfolk | 41 state-changing entry points | 22 permissionless | 10 role-gated | 9 admin-only

---

## Protocol Flow Paths

### Setup (Owner)

`deploy()` → `ETFRewardVault.setRegistry()` → `MandateRegistry.setRewardVault()` → `DeskfolkNFT.setRenderer()` → module/adapter/fee-source allowlists

### Holder

`DeskfolkNFT.mint()` → [one block passes] → `finalizeSeed()` → DESK approval → `MandateRegistry.activate()`

`[activation above]` → [30 days pass] → `rebalance()`

`[activation above]` → `claim()`

### Revenue Executor

`RevenueRouter.route()` → [minimum and interval] → `harvestAll()` → `ETFRewardVault.notifyReward()`

### Anvil User

`[activation above]` → NFT approval → `DeskAMM.sellNFT()` → `requestRandomNFT()` → [future block] → `finalizeRandomNFT()`

`[activation above]` → NFT approval → `DeskStakingVault.stake()` → `startWithdrawal()` → [24 hours] → `withdraw()`

`[activation above]` → NFT approval → `DeskLoanVault.borrow()` → `repay()`

`[borrow above]` → [term + 3 days] → `liquidate()`

## Permissionless

| Contract | Entry points | State / value flow | Guard |
|---|---|---|---|
| DeskfolkNFT | `mint`, `finalizeSeed` | ETH to recipient; supply, seed request/finalization | exact price, caps, future block, reentrancy |
| MandateRegistry | `activate`, `rebalance`, `claim` | DESK burn; lane counts; ETF payout | beneficiary, cooldown, pause/reentrancy |
| RevenueRouter | `harvestAll`, `executeBuyback` | quote to ETFs/DESK; reward indexes | allowlist, threshold, interval, fresh quote, slippage |
| DeskAMM | `sellNFT`, `requestRandomNFT`, `finalizeRandomNFT`, `buySpecificNFT` | NFT custody and DESK settlement | active NFT, reserve, committed payment, inventory |
| DeskStakingVault | `stake`, `notifyReward`, `claim`, `startWithdrawal`, `withdraw` | NFT custody; DESK reward index | depositor, cooldown, reentrancy |
| DeskLoanVault | `borrow`, `repay`, `liquidate` | NFT collateral; DESK principal/income | duration, reserve, borrower, maturity |
| ETFRewardVault | `notifyReward`, `claimCredit` | ETF balance/index and deferred credit | population snapshot, received delta, recipient |

## Role-Gated

| Role | Contract | Entry points | State / value flow |
|---|---|---|---|
| Fee source | RevenueRouter | `route` | quote in; 60/25/7/3/5 buckets |
| Custody module | BeneficialOwnerRegistry | `enterCustody`, `exitCustody` | beneficiary record; physical custody required |
| Custody module | MandateRegistry | `settle`, `suspendAccrual`, `resumeAccrual` | ETF debt and lane counts; caller must be custodian |
| Registry | ETFRewardVault | `activateToken`, `moveToken`, `suspendToken`, `resumeToken`, `settleToken`, `creditToken` | per-token debt and payout/credit |

## Admin-Only

| Contract | Function | Parameters | State Modified |
|---|---|---|---|
| DeskfolkNFT | `setRenderer` | renderer | one-time renderer |
| ETFRewardVault | `setRegistry` | registry | one-time registry |
| BeneficialOwnerRegistry | `setModule` | module, allowed | custody allowlist |
| MandateRegistry | `setRewardVault` | vault | one-time vault |
| MandateRegistry | `setModule` | module, allowed | module allowlist |
| MandateRegistry | `pause`, `unpause` | none | activation/rebalance pause |
| RevenueRouter | `setFeeSource`, `setAdapter` | address, allowed | integration allowlists |
| RevenueRouter | `pause`, `unpause` | none | execution pause |
| DeskAMM | `pause`, `unpause` | none | market pause |
| DeskLoanVault | `pause`, `unpause` | none | borrow/liquidation pause |
