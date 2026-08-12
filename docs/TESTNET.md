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
The prior suites completed mint,
future-block art reveal, activation, mock revenue routing, mock ETF harvest/claim, AMM round-trip,
staking and loan repayment; those historical hashes remain in `docs/DEPLOYMENT_LOG.md`.

Current starting state:

- NFT supply: 2; Deskfolk #1 and #2 belong to the manual tester wallet.
- DESK supply: 1,000,000,000; neither portrait has been activated yet.
- AMM reserve: 1,500,000 DESK; loan reserve: 500,000 DESK.
- AMM inventory and every ETF lane population are empty.

The new suite still needs its public manual flow and real-clock checks: staking withdrawal after 24
hours, overdue liquidation after the selected term plus three-day grace, and rebalance after 30
days. Local and time-advanced fork tests already cover those boundaries.
