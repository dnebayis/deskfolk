# Robinhood Testnet

- Chain ID: `46630`
- RPC: `https://rpc.testnet.chain.robinhood.com`
- Explorer: `https://explorer.testnet.chain.robinhood.com`
- Faucet: `https://faucet.testnet.chain.robinhood.com`

Testnet uses MockETF tokens and MockSwapAdapter. The funded deployer still has an encrypted cast
keystore under `.secrets/`; at the user's direction its key is also exported to the gitignored local
`.env` for non-interactive testnet deployment. Neither the key, keystore password nor `.secrets/`
may be printed, shared or committed.

## Current deployment

> **Current and source-verified.** This suite reserves inventory for paid random requests and
> calculates fee shares from the full random-buy fee. The canonical addresses are in
> `docs/ADDRESSES.md`.

The mock-backed suite was deployed on 2026-08-12 from
`0x346827F28c5a824CFfBbdEaaed5282AFB8C75361`. All 29 deployment and setup receipts succeeded.
Contract addresses and transaction-level records are in `docs/ADDRESSES.md` and
`docs/DEPLOYMENT_LOG.md`. The current 2026-08-12 suite contains the corrected DeskAMM inventory and
fee accounting; all 17 deployed contracts are source-verified on the testnet explorer.

The corrected suite started with no minted NFTs. The manual tester wallet minted #1 and #2 and was
funded with 100,000 testnet DESK. Both portraits currently await their permissionless art reveal.
The prior suites completed mint, future-block art reveal, activation, mock revenue routing, mock ETF
harvest/claim, AMM round-trip, staking and loan repayment; those historical hashes remain in
`docs/DEPLOYMENT_LOG.md` and are explicitly marked superseded.

## Live state snapshot

Read directly from the canonical contracts at block `99922374` on 2026-08-12:

- NFT supply: 2; Deskfolk #1 and #2 belong to the manual tester wallet.
- Both seeds are pending, so the frontend correctly shows `ART PENDING` and `REVEAL ART`.
- DESK supply: 1,000,000,000; the tester holds 100,000 DESK and neither portrait is active.
- AMM reserve: 1,500,000 DESK; it has not opened and inventory is empty.
- Loan reserve: 500,000 DESK; neither portrait is in custody and there are no live loans.
- Every ETF lane population and `totalAccruing` are zero.

## Next public flow

The next manual actions are deliberately user-driven through the frontend:

1. Reveal both portraits. Reveal is permissionless and costs only testnet gas; it does not burn DESK.
2. Activate one or both portraits after approving the 22,500 DESK burn per NFT.
3. Use the deployer-side mock revenue/adapter setup to exercise ETF purchase and holder claim.
4. Exercise AMM sell/buy, staking and a repayable loan with the selected portraits.
5. Leave dedicated positions open for the real-clock 24-hour withdrawal, term-plus-grace
   liquidation, and 30-day rebalance checks.

The new suite still needs its public manual flow and real-clock checks: staking withdrawal after 24
hours, overdue liquidation after the selected term plus three-day grace, and rebalance after 30
days. Local and time-advanced fork tests already cover those boundaries.

The private provider URL and deployer key exist only in ignored local environment files. The tracked
`.env.example` intentionally contains the public RPC and no secret. Browser-side
`NEXT_PUBLIC_RPC_URL` values are visible to users by design, so any provider key placed there must be
domain-restricted and treated as public.
