# Contracts

The core suite is deployed on Robinhood Chain testnet. Addresses live in `docs/ADDRESSES.md`.

## Immutable core

- `DESKToken`: mints exactly 1,000,000,000 DESK in its constructor and exposes ERC-2612 permit,
  `burn`, and `burnFrom`. It has no owner, transfer tax, blacklist, or mint function.
- `DeskfolkNFT`: payable `mint(quantity)` at exactly 0.00055 ETH each, with a 4,444 supply ceiling and
  two-mint lifetime wallet cap. Proceeds are forwarded immediately to an immutable recipient. Each
  token requests a seed that anyone finalizes from the next block after the paid mint is committed,
  preventing contract callers from reverting undesirable traits. Its renderer can be assigned once.
- `DeskfolkRenderer`: returns deterministic base64 JSON and a 32x32 onchain SVG. Activation changes
  only the monitor and restrained accent. SVG images contain no text. Named metadata traits cover
  face, hair, eyes, expression, clothing, desk, monitor, office object and background.
- `MandateRegistry`: burns 22,500 DESK in `activate`; `rebalance` settles the old lane, enforces a
  30-day cooldown, burns 5,625 DESK, and starts at the current destination index.
- `ETFRewardVault`: holds five ETF assets and one cumulative reward index per lane. It credits only
  the measured token balance increase and supports deferred liquidation settlement.
- `BeneficialOwnerRegistry`: makes the original depositor the reward beneficiary while an approved
  staking or loan module holds the ERC-721.

## Revenue and market modules

- `RevenueRouter`: accepts only allowlisted fee sources and applies 60/25/7/3/5 accounting with all
  rounding dust assigned to operations. All five ETF lanes are bought and indexed atomically from
  one population snapshot. Revenue arriving with no eligible NFT goes to operations and cannot be
  captured by a future activator. Stale quotes and slippage over 2% revert.
- `DeskAMM`: accepts activated NFTs only. Its opening condition latches permanently, while each sale
  checks payout solvency. Random buys commit funds before future-block selection and can be finalized
  by anyone. Specific buys remain immediate but cannot consume inventory already reserved for paid
  random requests. Inventory never earns ETF assets. Random-finalization rewards are paid from the
  retained AMM share, so the full 600 DESK fee still routes 420 DESK to stakers and 60 DESK to the
  creator.
- `DeskStakingVault`: distributes 70% of AMM and loan income through an index and enforces a 24-hour
  exit delay without taking the depositor's ETF beneficiary status.
- `DeskLoanVault`: lends 7,500 DESK for 7, 14, or 30 days at 15% APR, with a 0.5% origination fee,
  three-day grace period, and 2% keeper incentive. Liquidation sells the collateral into DeskAMM,
  restores principal, pays the keeper, and returns residual equity; repayment remains available
  when paused.

## Administrative boundary

The core supply, burn amounts, cooldowns, percentages, market prices, fee splits, loan terms, and
slippage ceiling are compile-time constants. Owners can pause new risk, allow or revoke custody
modules, fee sources, and swap adapters. Pausing does not block ETF claims, staking reward claims,
staking exits after cooldown, or loan repayment.
