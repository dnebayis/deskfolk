# Deskfolk Whitepaper

## Abstract

Deskfolk turns a fixed-supply NFT into a transferable mandate over recurring, externally backed
ETF acquisitions. The NFT costs 0.00055 ETH to mint and is initially inert. The full mint payment
is forwarded to the immutable deployer recipient; the NFT contract keeps no proceeds. Activation
destroys a fixed amount of the collection token and permanently selects an initial risk lane. Creator-controlled market revenue
is conserved through an onchain waterfall, converted into tokenized ETFs, and attributed to
active NFTs without mass airdrops. Ownership of the NFT controls both future accrual and any
unclaimed balance.

Deskfolk is not an ETF issuer. It integrates existing tokenized instruments and does not promise
yield, principal protection, liquidity, or appreciation.

## Primitive

The primitive is a **transferable capital mandate** with four coupled state transitions:

1. `Dormant -> Active`: burn 22,500 DESK and select one mandate.
2. `Active -> Rebalanced`: after 30 days, settle the old lane, burn 5,625 DESK, and select another.
3. `Revenue -> External Asset`: route only creator-controlled fees through an immutable waterfall.
4. `Ownership -> Beneficial Ownership`: transfer the NFT and its unclaimed/future entitlement,
   while preserving the beneficiary during staking or a live collateralized loan.

Unlike a wallet screenshot or metadata badge, the state controls a real claim against assets held
by a contract. Unlike a fungible fund, each NFT carries an independently transferable mandate and
history. Unlike a simple fee dividend, holders select which external market exposure receives
their equal share of incoming capital.

## Assets and mandates

Version one supports five Robinhood Chain ETF tokens: SGOV (defensive cash-equivalent exposure),
SPY (broad US equities), QQQ (growth), SOXX (semiconductors), and SLV (silver). Mainnet addresses
must be read from Robinhood's canonical registry immediately before deployment. Testnet uses
plain mock ERC-20s.

Every revenue epoch allocates equal quote value per active NFT. If `E` is the ETF budget, `A` the
active supply, and `A_l` a lane's active count, lane `l` receives `E * A_l / A`. Market performance
then causes outcomes to diverge. A halted lane keeps its quote allocation pending.

## Token and activation

DESK has a fixed supply of one billion tokens and no transfer tax or privileged mint. At most
99,990,000 DESK can be destroyed by initial activation of all 4,444 NFTs. Rebalancing creates
additional demand but is voluntary and rate-limited. Token price is market determined; the USD
cost of activation is therefore variable.

## Revenue conservation

Only revenue controlled by Deskfolk is routed: 60% ETF acquisition, 25% creator treasury, 7% AMM
reserve buyback, 3% loan reserve buyback, and 5% automation/insurance. Protocol fees retained by
Uniswap or another venue never enter this calculation. Top-level routing dust is assigned to
operations; lane-allocation dust is assigned to the final active lane so every input unit is conserved.

## NFT liquidity

DeskAMM uses an external DESK token and accepts active Deskfolk only. It is a reserve-limited
secondary market for the NFT, not a guaranteed price and not a refund of the activation burn. Its
base ratio is 15,000 DESK. Sells charge 4%; buys charge 8%. Buyers pick a portrait directly from
inventory; the earlier random-draw path was removed in `deskamm-r3`. Inventory stops ETF accrual,
eliminating hidden reward differences. Staking receives 70% of market fees whenever a staker exists;
otherwise that share remains in the market reserve. Loans offer 7,500 DESK for 7, 14, or 30 days at
15% APR with a 3-day grace period. After grace, default is effectively a forced, discounted sale:
collateral is sold into DeskAMM for 14,400 DESK net — the reserve recovers the full 7,500 principal,
the keeper receives 150 DESK, and the remaining 6,750 DESK equity is returned to the borrower.

## Art and metadata

Each Deskfolk is a text-free 32x32 pixel portrait assembled by a deterministic onchain SVG renderer.
The immutable base seed selects named face, hair, eyes, expression, clothing, desk, monitor, office
object, and background traits. Activation changes the monitor and a restrained clothing accent
without replacing the base identity.

## Security model

Core ownership, burn, lane accounting, and claims are non-upgradeable. Purchases, new AMM trades,
staking deposits, and new loans may be paused; claims, repayments, and withdrawals may not. Asset
and router adapters are allowlisted behind a future 2-of-3 Safe and 48-hour timelock. All swaps
carry minimum-output protection. Mainnet requires an external audit and legal review.

## Risks

Risks include total loss, DESK volatility, insufficient creator revenue, thin ETF liquidity,
issuer default, transfer restrictions, regulatory change, failed or censored redemption,
contract exploits, admin compromise, sequencer failure, inaccurate external data, and AMM or loan
reserve insolvency. ETF tokens generally provide contractual economic exposure rather than direct
legal ownership of the underlying securities.

## Roadmap

1. Local implementation and invariant testing.
2. Robinhood testnet deployment with mock assets.
3. Public testnet rehearsal and economic observation.
4. Independent audit, legal review, adapter verification, and mainnet go/no-go.
5. Mainnet launch only after explicit approval.
