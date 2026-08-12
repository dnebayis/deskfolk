# X-Ray Report

> Deskfolk | 1,552 in-scope lines | uncommitted (`main`) | Foundry | 12/08/26

---

## 1. Protocol Overview

**What it does:** Deskfolk couples activated ERC-721 identities to ETF reward lanes, a fixed-price NFT market, staking and fixed-term DESK loans.

- **Users**: minters, ETF mandate holders, NFT traders, stakers and DESK borrowers.
- **Core flow**: pay mint → finalize portrait → burn DESK to activate → claim ETF or use Anvil custody.
- **Key mechanism**: atomic five-lane ETF indexes plus custody-aware fixed-price market and credit.
- **Token model**: fixed 1B DESK, 4,444 Deskfolk, five external ETF assets and one quote asset.
- **Admin model**: testnet EOA; mainnet requires 2-of-3 Safe and 48-hour adapter timelock.

For a visual overview, see the [architecture diagram](architecture.svg).

### Contracts in Scope

| Subsystem | Key Contracts | Lines | Role |
|---|---|---:|---|
| Identity | DESKToken, DeskfolkNFT, DeskfolkRenderer | 470 | supply, mint, onchain art |
| Mandates | MandateRegistry, ETFRewardVault | 320 | activation and ETF indexes |
| Revenue | RevenueRouter | 210 | revenue split, swaps, buybacks |
| Custody | BeneficialOwnerRegistry, DeskStakingVault | 175 | beneficiary and DESK rewards |
| Market/Credit | DeskAMM, DeskLoanVault | 377 | NFT liquidity and loans |

### How It Fits Together

The core trick: ETF value follows an active NFT through explicit beneficiary state rather than the ERC-721 custodian.

### Mint and activate

```text
DeskfolkNFT.mint() ── ETH → immutable recipient
  └─ finalizeSeed() ── future block entropy
       └─ MandateRegistry.activate() ── burn 22,500 DESK
```

### Revenue and claims

```text
RevenueRouter.route() ── 60/25/7/3/5 buckets
  └─ harvestAll() ── five swaps in one population snapshot
       └─ ETFRewardVault.notifyReward() ── received-balance index
```

### Market and credit

```text
DeskAMM.sellNFT() ── custody + accrual suspension + 14,400 DESK
  ├─ requestRandomNFT() ── future block ── finalizeRandomNFT()
  └─ buySpecificNFT() ── immediate selection

DeskLoanVault.borrow() ── NFT custody + 7,500 DESK principal
  ├─ repay()
  └─ liquidate() ── deferred ETF credit + DeskAMM sale
```

## 2. Threat & Trust Model

### Protocol Threat Profile

> Protocol classified as: **Lending/Borrowing** with **DEX/AMM and reward-vault** characteristics

Fixed collateral loans, liquidation into a protocol market, asset swaps and cumulative reward indexes create a hybrid custody/accounting surface.

### Actors & Adversary Model

| Actor | Trust Level | Capabilities |
|---|---|---|
| Owner | Trusted on testnet | instant pause and integration allowlists; mainnet not authorized |
| Fee source | Bounded | can contribute quote revenue only |
| Custody module | Bounded by possession | can change beneficiary state only for NFTs it holds |
| Swap adapter | Trusted integration | quotes and executes ETF/DESK swaps |

**Adversary Ranking**

1. **Economic timing attacker** — watches public ETF, AMM and liquidation state for profitable ordering.
2. **Compromised adapter/admin** — controls the only external price and execution boundary.
3. **Malicious token issuer** — can pause, blacklist, rebase or upgrade an ETF asset.
4. **Malicious contract user** — probes receiver callbacks, delayed randomness and custody seams.

See [entry-points.md](entry-points.md) for the full entry point map.

### Trust Boundaries

- **Adapter allowlist** — quotes and execution share one trusted adapter boundary at `RevenueRouter.sol:126-208`.

- **ETF issuers** — assets are immutable in the vault but their external transfer behavior is not controlled at `ETFRewardVault.sol:35-40`.

- **Custody modules** — module permissions are narrowed by physical ERC-721 ownership and recorded custodian checks at `BeneficialOwnerRegistry.sol:47-58` and `MandateRegistry.sol:120-152`.

### Key Attack Surfaces

- **Self-certified swap pricing** &nbsp;&#91;[X-2](invariants.md#x-2)&#93; — `RevenueRouter._validateSlippage:196-209` deserves an independent-oracle review for every production adapter.

- **External ETF behavior** &nbsp;&#91;[X-3](invariants.md#x-3)&#93; — `ETFRewardVault` measures inbound deltas and defers liquidation payouts, but rebases and issuer controls remain integration-specific.

- **Random request expiry** &nbsp;&#91;[I-6](invariants.md#i-6)&#93; — `DeskAMM.finalizeRandomNFT:143-167` has a 256-block settlement window worth monitoring operationally.

- **Fixed-ratio collateral liquidation** &nbsp;&#91;[I-5](invariants.md#i-5)&#93; — `DeskLoanVault.liquidate:121-135` depends on a solvent fixed-price DeskAMM under market stress.

- **Rounding dust across indexes** &nbsp;&#91;[I-7](invariants.md#i-7), [I-8](invariants.md#i-8)&#93; — revenue routing conserves top-level dust while per-holder index division can leave token dust in reward vaults.

### Protocol-Type Concerns

**As a Lending/Borrowing protocol:**

- `interestDue:137-141` fixes interest at origination duration rather than elapsed delinquency; confirm this is the intended overdue policy.

- `liquidate:121-135` uses fixed DESK proceeds without an oracle; reserve solvency replaces price discovery.

**As a DEX/AMM-like market:**

- `DeskAMM` is a fixed-price inventory desk rather than a curve, so reserve exhaustion and inventory composition are its principal stress variables.

### Temporal Risk Profile

**Deployment & Initialization:**

- One-time renderer, registry and reward-vault setters require strict deployment ordering; `DeployTestnet.s.sol` performs these before user flows.

**Market Stress:**

- Fixed 14,400 DESK liquidation proceeds depend on AMM liquidity; the irreversible open latch does not guarantee indefinite solvency.

### Composability & Dependency Risks

**Dependency Risk Map:**

> **Swap adapter** — via `RevenueRouter.harvestAll/executeBuyback`
> - Assumes: fair expected quote and `minOut` enforcement
> - Validates: allowlist, freshness, 2% ceiling
> - Mutability: replaceable by owner; future mainnet timelock required
> - On failure: reverts atomically

> **ETF assets** — via `ETFRewardVault`
> - Assumes: transferable, stable balance semantics
> - Validates: inbound balance delta and SafeERC20 success
> - Mutability: issuer-dependent
> - On failure: user claim reverts; liquidation credit remains recorded

## 3. Invariants

> ### Full invariant map: **[invariants.md](invariants.md)**
>
> - **24 Enforced Guards** (`G-1` … `G-24`)
> - **10 Single-Contract Invariants** (`I-1` … `I-10`)
> - **3 Cross-Contract Invariants** (`X-1` … `X-3`)
> - **2 Economic Invariants** (`E-1` … `E-2`)

## 4. Documentation Quality

| Aspect | Status | Notes |
|---|---|---|
| README | Present | `README.md` |
| NatSpec | Sparse | critical delayed-randomness and settlement paths documented |
| Spec/Whitepaper | Present | `WHITEPAPER.md` plus detailed `docs/` |
| Inline Comments | Adequate | unusual economic branches explained |

## 5. Test Analysis

| Metric | Value | Source |
|---|---:|---|
| Test files | 4 | file scan |
| Test functions | 21 | function scan |
| Line coverage | Pending | final coverage run |
| Branch coverage | Pending | final coverage run |

### Test Depth

| Category | Count | Contracts Covered |
|---|---:|---|
| Unit/integration | 17 | broad system and router |
| Stateless fuzz | 1 | DESK burn |
| Stateful fuzz (Foundry) | 3 | mint, burn and lane state |
| Formal verification | 0 | none |

### Gaps

- No formal verification and no production ETF/adapter fork because canonical mainnet integrations are not selected.

## 6. Developer & Git History

> Repo shape: squashed_import — working tree has no commits, so development-history scoring is unavailable.

### Review & Process Signals

| Signal | Value | Assessment |
|---|---:|---|
| Unique contributors | unavailable | uncommitted initial build |
| Merge commits | 0 | no repository review evidence |
| Test co-change rate | unavailable | no commit history |

### Security Observations

- **Independent review** — 12 Pashov auditor perspectives produced four repeated core findings and one distinct custody finding before this report.
- **Regression coverage** — reward timing, market liveness, committed randomness and custody proof now have explicit tests.
- **External boundary** — production adapter and canonical ETF behavior remain mainnet gates.

### Cross-Reference Synthesis

- **Adapter trust aligns with X-2** — allowlisting constrains identity, while price independence remains outside core accounting.
- **ETF issuer trust aligns with X-3** — received-delta accounting prevents one class of insolvency but not issuer-side blocking.

## X-Ray Verdict

**ADEQUATE** — unit, fuzz and stateful invariant tests plus a whitepaper exist; production admin timelock and external integrations remain unimplemented mainnet gates.

**Structural facts:**

1. 1,552 source lines across 10 in-scope contracts.
2. 21 tests include stateless fuzz and three stateful invariants.
3. Core accounting is non-upgradeable; nine owner configuration/pause entry points remain.
4. Five ETF assets and swap adapters form the external dependency boundary.
