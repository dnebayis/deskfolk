# Robinhood Testnet

- Chain ID: `46630`
- RPC: `https://rpc.testnet.chain.robinhood.com`
- Explorer: `https://explorer.testnet.chain.robinhood.com`
- Faucet: `https://faucet.testnet.chain.robinhood.com`

Testnet uses MockETF tokens and MockSwapAdapter. The funded deployer still has an encrypted cast
keystore under `.secrets/`; at the user's direction its key is also exported to the gitignored local
`.env` for non-interactive testnet deployment. Neither the key, keystore password nor `.secrets/`
may be printed, shared or committed.

## Current deployment (`deskamm-r3`)

> **Current suite.** The random-buy path is removed and buys carry an explicit market-open guard;
> economics are unchanged. Canonical addresses are in `docs/ADDRESSES.md`. All 17 contracts are
> source-verified on the testnet explorer.

The `deskamm-r3` suite was deployed on 2026-08-12 from
`0x346827F28c5a824CFfBbdEaaed5282AFB8C75361`. All 29 deployment and setup receipts succeeded
(blocks `99950753`–`99951024`). It starts clean: 0 NFTs, market closed, 1,500,000 DESK AMM reserve
and 500,000 DESK loan reserve, modules wired and the deployer allowlisted as fee source. Users
re-mint on this suite through the frontend.

The earlier `deskamm-r2` suite already completed the full economic loop — reveal, activation, AMM
sell/buy, staking + claim, loan borrow→repay, an open loan, and mock ETF route→harvest→claim — with
manual #1–#4 positions left open for the real-clock checks. Those hashes and positions remain in
`docs/DEPLOYMENT_LOG.md` and `docs/ADDRESSES.md`, explicitly marked **superseded**.

## Live state snapshot

`deskamm-r3` is pristine (verified at deploy blocks `99950753`–`99951024`, 2026-08-12): NFT supply 0,
market closed, no positions or loans, reserves at their opening amounts. The prior r2 four-NFT
manual state is retained as history in `docs/ADDRESSES.md`.

## Next public flow

The full economic loop was already proven on r2. On `deskamm-r3` the next actions are user-driven
through the frontend (mint → reveal → activate → market/staking/loan), plus the real-clock checks
that remain open **on r2**:

1. **Staking withdrawal (24h):** the tester calls `startWithdrawal(1)` from the frontend, then
   `withdraw(1)` after 24 hours. `#1` also has 150 SGOV + ~67.6 DESK claimable first.
2. **Overdue liquidation (term + 3-day grace):** `liquidate(3)` becomes callable ~2026-08-22. Any
   wallet can call it; it routes the collateral through DeskAMM and returns equity.
3. **Rebalance (30 days):** `rebalance(4, …)` (deployer) and/or `rebalance(2, …)` (tester) become
   callable ~2026-09-11 after burning 5,625 DESK.

Local and time-advanced fork tests already cover these boundaries; the above are the live-clock
confirmations.

The private provider URL and deployer key exist only in ignored local environment files. The tracked
`.env.example` intentionally contains the public RPC and no secret. Browser-side
`NEXT_PUBLIC_RPC_URL` values are visible to users by design, so any provider key placed there must be
domain-restricted and treated as public.
