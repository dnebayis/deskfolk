# Changelog

## Unreleased

- Removed the DeskAMM random-buy path entirely (`requestRandomNFT`, `finalizeRandomNFT`,
  `RandomRequest`, `FINALIZER_REWARD`, `outstandingRandomRequests`, inventory reservation) as the
  first `deskamm-r3` simplification. The AMM is now sell-selected / buy-selected only, with an
  explicit market-open guard on buys. Updated tests, Fizz properties (dropped GL-09/SP-06/SP-07),
  frontend controls and economic narrative (no "floor"; Anvil framed as reserve-limited secondary
  market, activation as transferable ETF membership, loan default as forced discounted AMM sale).
  Added an AMM reserve + approximate buy-capacity indicator to `/anvil`. Frontend revision gate
  advanced to `deskamm-r3`. Economic numbers (base price, principal, POL share) intentionally
  unchanged pending the three-scenario model.
- Deployed the `deskamm-r3` suite to Robinhood testnet (17 contracts, all source-verified; clean
  state, pristine reserves) and refreshed every address in `docs/ADDRESSES.md`, `.env.example` and
  the frontend. The prior `deskamm-r2` suite and its manual #1–#4 positions are superseded.

- Reconciled documentation with live testnet state after the tester completed reveal/activate/AMM/
  staking on #1/#2; exercised the remaining loan and mock-ETF flows via the deployer on fresh #3/#4
  (borrow→repay, an open loan for the liquidation check, and route→harvest→claim). Left #3 (open
  loan), #4 (active) and #1 (staked) open for the real-clock liquidation, rebalance and withdrawal
  checks. Receipts in `docs/DEPLOYMENT_LOG.md`.
- Added `docs/ANALYSIS_QA.md`: an objective economic/logic review (underwater AMM floor vs activation
  cost, missing DESK price source, over-engineered ETF/random-buy machinery) and a viability Q&A.

- Established the Deskfolk specification, repository policy, testnet workflow, and documentation.
- Implemented the fixed-supply token, NFT, renderer, mandate, ETF index, routing, AMM, staking and loan contracts.
- Added unit, integration and fuzz coverage plus local and Robinhood testnet deployment workflows.
- Built the responsive pixel-office frontend with wallet, network and transaction-state handling.
- Deployed the mock-backed suite to Robinhood Chain testnet and submitted explorer verification.
- Replaced the first test deployment after finding no-staker fee lockup and underfunded liquidation;
  the next iteration retained unallocated fees at source and removed free collateral transfer.
- Replaced the second deployment after alternate-wallet liquidation analysis; canonical liquidation
  now routes collateral through DeskAMM, restores full principal, pays the keeper, and returns equity.
- Added stateful invariant coverage for burn conservation, lane population, collection supply and
  per-wallet mint limits across randomized activation and rebalance sequences.
- Made clean-clone CI reproducible by installing pinned Foundry dependencies instead of relying on
  an untracked local library directory.
- Added reentrancy protection to every mandate state transition and zero-address validation for
  immutable distribution recipients after the static-analysis review.
- Changed minting to exactly 0.00055 ETH per NFT with immediate forwarding to the immutable deployer
  recipient and explicit wrong-value tests.
- Rebuilt metadata and SVG portraits with named traits, symmetric face/shoulder geometry, centered
  heads, playful office objects and no image text.
- Replaced the single dashboard frontend with six linked routes, RainbowKit wallet connection,
  faded off-white styling and an optional night mode.
- Fixed temporal reward capture by making ETF purchase and five-lane reward indexing one atomic
  population snapshot; zero-holder revenue can no longer be captured by a first activator.
- Latched AMM opening, added per-sale reserve checks, and replaced revertible random buys with a
  prepaid future-block request/finalize flow.
- Replaced same-transaction NFT seeds with permissionless post-mint finalization; ETF vaults now use
  received-balance accounting and deferred liquidation credits.
- Preserved 70/20/10 accounting with zero stakers and bound every module action to provable custody.
- Redeployed the security-hardened suite and completed the full two-phase Robinhood testnet flow,
  including delayed seed finalization, atomic ETF harvest, AMM round-trip, staking and loan repayment.
- Updated Pashov security skills, completed a twelve-perspective review plus X-Ray and Slither, and
  recorded Medusa/Echidna Fizz completion as a remaining mainnet gate.
- Split the public exercise script into explicit phases so future-block seed entropy is tested rather
  than bypassed by a same-block script simulation.
- Verified all 17 contracts in the current canonical suite on the Robinhood testnet Blockscout.
- Completed final browser QA across all six product routes and captured updated 360px home/mint
  screenshots with zero browser-console errors.
- Added a 28-property Fizz harness covering supply, lane, custody, reward, market, staking and loan
  accounting; its first 500,000-call run exposed and corrected a harness-only mint-balance assertion.
- Reserved AMM inventory against already-paid random requests so an immediate specific purchase
  cannot make a committed random purchase impossible to finalize.
- Corrected random-finalization fee accounting so 70% of the full 600 DESK fee reaches stakers,
  10% reaches the creator, and the 10 DESK finalizer reward comes from the retained AMM share.
- Marked the published testnet addresses as superseded by these local contract changes; a fresh
  testnet deployment is required before public testing resumes.
- Added a frontend deployment-revision guard that disables transactions and canonical-address links
  until the corrected testnet bytecode is deployed and verified.
- Redeployed the complete corrected suite on Robinhood testnet, source-verified all 17 contracts,
  refreshed the frontend environment template and restored the `deskamm-r2` transaction guard.
- Stored the testnet deployer key only in the local gitignored `.env`, while retaining the encrypted
  keystore as recovery material; no credential or broadcast cache is tracked by Git.
- Added an indexer-free Deskfolk gallery that discovers wallet and beneficial-owner positions from
  transfer logs, renders onchain portrait previews and replaces typed IDs across product actions.
- Replaced `FINALIZE ART` with an explained per-portrait `REVEAL ART` flow and changed mint quantity
  labels from words to `1` and `2`.
- Expanded `/docs` into a complete operational guide with economics, lifecycle, custody, random-buy,
  liquidation, risk and all canonical/test-only contract addresses.
- Funded the designated manual-test wallet with 100,000 testnet DESK and recorded the receipt.
- Reconciled every operational Markdown document against live Robinhood testnet state at block
  `99922374`, clarified which historical deployments are superseded, and added a self-contained
  continuation handoff without committing RPC credentials.
- Collapsed every approval-dependent frontend action into one guided button that confirms approval
  and automatically advances to activation, rebalance, sell, buy, stake, borrow or repay.
- Declared `https://deskfolk.vercel.app` as the canonical public application URL after identifying
  that generated Vercel deployment URLs are SSO-protected and must not be shared with wallet users.
- Replaced unlimited DESK loan-repayment approval with the exact principal-plus-interest amount read
  from the selected live loan.
