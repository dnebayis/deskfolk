# Progress

Last reconciled with the canonical Robinhood testnet contracts at block `99939405` on 2026-08-12.
The manual tester already ran reveal ×2, activate ×2, an AMM sell + specific buy, staking and a
staking-reward claim on #1/#2 (superseding the earlier "pristine" snapshot). This continuation
session then exercised the loan and mock-ETF flows via the deployer on fresh #3/#4. See
`docs/ANALYSIS_QA.md` for the objective economic/logic review.

- [x] Product and economic specification locked.
- [x] Repository documentation foundation created.
- [x] Testnet deployer funded and encrypted locally.
- [x] Core contracts implemented, deployed and submitted for explorer verification.
- [x] Market contracts implemented, deployed and covered by integration tests.
- [x] Pixel frontend implemented with live transaction-state controls and 360px/desktop layouts.
- [x] Local chain deployment rehearsal completed.
- [x] Robinhood testnet contracts deployed in dependency order.
- [x] Robinhood testnet non-time-locked economic flow completed and receipt-verified.
- [x] Validate rebalance, staking exit and overdue liquidation against a time-advanced testnet fork.
- [x] Run stateful invariants across randomized mint, activation and rebalance transitions.
- [x] Make Foundry dependency installation reproducible in a clean CI checkout.
- [x] Implement exact 0.00055 ETH mint forwarding and update payment tests.
- [x] Replace numeric metadata traits and text-bearing SVGs with named, text-free portraits.
- [x] Split the frontend into user-facing routes and integrate RainbowKit plus night mode.
- [x] Apply Pashov review findings for reward timing, AMM liveness, random buys and trait reveals.
- [x] Preserve zero-staker fee accounting and bind module rights to provable NFT custody.
- [x] Complete the security-hardened public flow with delayed seed finalization and atomic ETF harvest.
- [x] Verify all 17 current contracts against source on the Robinhood testnet explorer.
- [x] Re-run route-by-route desktop and 360px mobile browser QA with zero console errors.
- [x] Run Pashov Solidity Auditor/X-Ray review and resolve every confirmed high-impact finding.
- [x] Install Medusa/Echidna and implement the Pashov Fizz harness with 28 economic properties.
- [x] Complete a 500,000-call Medusa pass and correct its single harness-only assertion class.
- [ ] Re-run the full external fuzz campaign outside this Codex task; the app blocks active security-tool sessions.
- [x] Redeploy the locally corrected AMM suite to Robinhood testnet and refresh every public address.
- [x] Add wallet/beneficial-owner NFT galleries, onchain previews and portrait-based action selection.
- [x] Fund the manual-test wallet with 100,000 testnet DESK.
- [x] Reconcile public documentation with the corrected deployment, live wallet state and gallery UX.
- [x] Replace separate approval/action controls with guided two-transaction buttons.
- [x] Identify the wallet warning's protected preview URL and publish the stable production URL.
- [x] Reveal Deskfolk #1 and #2 through the public frontend (tester, on r2).
- [x] Complete the corrected suite's mint-to-loan flow on r2: activation, AMM round-trip and staking
      by the tester on #1/#2; loan borrow→repay, an open loan, and mock ETF route→harvest→claim by
      the deployer on #3/#4. Receipts in `docs/DEPLOYMENT_LOG.md`.
- [ ] Repeat time-gated operations on r2 after their real deadlines: staking withdrawal 24h after
      `startWithdrawal` on #1; liquidate #3 after ~2026-08-22; rebalance #4 (and/or #2) after 30 days.
- [x] Simplify the AMM: remove the random-buy machinery, add an explicit buy-side market-open guard,
      surface reserve/buy-capacity in the UI, and correct the economic narrative (`deskamm-r3` code).
- [x] Deploy the `deskamm-r3` suite to Robinhood testnet, source-verify all 17 contracts, and refresh
      addresses/revision.
- [ ] Define DESK launch liquidity (DESK/WETH vs DESK/USDC) and the POL adapter interface before
      touching base price, loan principal or a POL revenue share.
- [ ] Mainnet readiness approved.
