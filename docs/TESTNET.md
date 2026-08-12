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

> **Superseded — do not use for new testing.** Local DeskAMM bytecode now reserves inventory for
> paid random requests and calculates the 70/10 fee shares from the full random-buy fee. Redeploy the
> suite and replace every address before resuming public flows.

The mock-backed suite was deployed on 2026-08-12 from
`0x346827F28c5a824CFfBbdEaaed5282AFB8C75361`. All 29 deployment and setup receipts succeeded.
Contract addresses and transaction-level records are in `docs/ADDRESSES.md` and
`docs/DEPLOYMENT_LOG.md`. The current 2026-08-12 suite contains the corrected DeskAMM inventory and
fee accounting; all 17 deployed contracts are source-verified on the testnet explorer.

The current security-hardened public flow has minted and activated SGOV and QQQ managers, routed 1,000 mock USD, purchased
and distributed 300 units of each selected mock ETF, claimed SGOV, round-tripped a manager through
the AMM, staked it while retaining beneficial ownership, and borrowed/repaid against the second NFT.
It ran in two phases so each NFT seed was finalized only after its future reveal block. All 25 flow
transactions succeeded; hashes and blocks are recorded in `docs/DEPLOYMENT_LOG.md`.

Observed post-flow state:

- NFT supply: 2; DESK supply: 999,955,000 after two 22,500 burns.
- Accruing lane counts: one SGOV and one QQQ.
- Deskfolk #1 is held by the staking vault with the deployer recorded as beneficiary.
- Deskfolk #2 is back in the deployer's wallet after repayment.
- AMM inventory is empty and the deployer received 300 mock SGOV.

Remaining time-gated public checks are rebalance after 30 days, staking withdrawal after 24 hours,
and overdue loan liquidation after term plus grace. A Robinhood-state fork advanced those clocks
and verified all three against the canonical deployed bytecode: #1 returned from staking after 24
hours, #2 rebalanced from QQQ to SPY without historical capture, and an overdue #2 was sold into the
AMM while the keeper received exactly 150 DESK. The same boundaries are covered by local tests.
