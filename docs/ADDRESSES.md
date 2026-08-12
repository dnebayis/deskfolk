# Contract Addresses

## Robinhood Testnet (46630)

> **Current canonical testnet suite (`deskamm-r3`).** Deployed on 2026-08-12 with the random-buy
> path removed and the buy-side market-open guard added. All 17 contracts deployed clean (no NFTs,
> pristine reserves) and are source-verified on the Robinhood testnet explorer (verified 2026-08-12).

Deployer: [`0x346827F28c5a824CFfBbdEaaed5282AFB8C75361`](https://explorer.testnet.chain.robinhood.com/address/0x346827F28c5a824CFfBbdEaaed5282AFB8C75361)

| Contract | Address |
| --- | --- |
| DESKToken | [`0xb6b722797E9E4b7a9d0Ba58ad4f8a5418bE92995`](https://explorer.testnet.chain.robinhood.com/address/0xb6b722797E9E4b7a9d0Ba58ad4f8a5418bE92995) |
| DeskfolkNFT | [`0xbb1df8b7c84edCF061CFf04DE40c1f91a90848F9`](https://explorer.testnet.chain.robinhood.com/address/0xbb1df8b7c84edCF061CFf04DE40c1f91a90848F9) |
| DeskfolkRenderer | [`0x9679D86f104b023A8E7A2069261e33AaD8259E12`](https://explorer.testnet.chain.robinhood.com/address/0x9679D86f104b023A8E7A2069261e33AaD8259E12) |
| BeneficialOwnerRegistry | [`0x583819490A7088D58bF9ECD4E6511571b9Be2159`](https://explorer.testnet.chain.robinhood.com/address/0x583819490A7088D58bF9ECD4E6511571b9Be2159) |
| MandateRegistry | [`0xF7E0C387f77c51Fb6B4ec05399fbBf3BaB49115D`](https://explorer.testnet.chain.robinhood.com/address/0xF7E0C387f77c51Fb6B4ec05399fbBf3BaB49115D) |
| ETFRewardVault | [`0xB7bC8B588679D45537bEE4F7F9E00358996074c5`](https://explorer.testnet.chain.robinhood.com/address/0xB7bC8B588679D45537bEE4F7F9E00358996074c5) |
| RevenueRouter | [`0xFC57Aa136C529b199d61C0a5E02235947EaEC995`](https://explorer.testnet.chain.robinhood.com/address/0xFC57Aa136C529b199d61C0a5E02235947EaEC995) |
| DeskStakingVault | [`0x37935ABd25CbC7Ca8Ff00bB5a27F4eeb745EB48A`](https://explorer.testnet.chain.robinhood.com/address/0x37935ABd25CbC7Ca8Ff00bB5a27F4eeb745EB48A) |
| DeskAMM | [`0xA3b225012E785FEb7C418F31a37Ea1b5a47bf4D0`](https://explorer.testnet.chain.robinhood.com/address/0xA3b225012E785FEb7C418F31a37Ea1b5a47bf4D0) |
| DeskLoanVault | [`0x37Fa9aC4BcEaf1a1c9Dd6852DB8F78111d8c8E39`](https://explorer.testnet.chain.robinhood.com/address/0x37Fa9aC4BcEaf1a1c9Dd6852DB8F78111d8c8E39) |

| Test-only integration | Address |
| --- | --- |
| Mock USD | [`0xefFfBE221643b840124f0D33dd4a754ad3ADF045`](https://explorer.testnet.chain.robinhood.com/address/0xefFfBE221643b840124f0D33dd4a754ad3ADF045) |
| Mock SGOV | [`0x75fcba17184cD7D951d334756b3CC21676dA0BE4`](https://explorer.testnet.chain.robinhood.com/address/0x75fcba17184cD7D951d334756b3CC21676dA0BE4) |
| Mock SPY | [`0xeE2e163169f6A24137Eb886aDFA7852E81Aa4174`](https://explorer.testnet.chain.robinhood.com/address/0xeE2e163169f6A24137Eb886aDFA7852E81Aa4174) |
| Mock QQQ | [`0x614d05ae065278DD6b5224fEeDf9EAf7b539A9E6`](https://explorer.testnet.chain.robinhood.com/address/0x614d05ae065278DD6b5224fEeDf9EAf7b539A9E6) |
| Mock SOXX | [`0x1e947aD4CF8Bcbca24d465a3fd354DA9fD91F609`](https://explorer.testnet.chain.robinhood.com/address/0x1e947aD4CF8Bcbca24d465a3fd354DA9fD91F609) |
| Mock SLV | [`0xA852AdFb60a70D2DC38A1E57EA2537CC7BA91B13`](https://explorer.testnet.chain.robinhood.com/address/0xA852AdFb60a70D2DC38A1E57EA2537CC7BA91B13) |
| Mock swap adapter | [`0xBd8E1b2Bb5F15DEA7C382DC5539eEA1aD5AD560d`](https://explorer.testnet.chain.robinhood.com/address/0xBd8E1b2Bb5F15DEA7C382DC5539eEA1aD5AD560d) |

The prior `deskamm-r2` suite (DESKToken `0x71ef…3115`, DeskAMM `0x40AD…1f67`, …) and all earlier
testnet suites are superseded and retained only as test-history artifacts in
`docs/DEPLOYMENT_LOG.md`. The manual #1–#4 positions from this session live on that superseded r2
suite; `deskamm-r3` starts with zero NFTs.

## Live state — `deskamm-r3` (current)

Verified at deploy blocks `99950753`–`99951024` on 2026-08-12:

- NFT supply 0; the market is closed; no positions or loans exist.
- DESK total supply 1,000,000,000; DeskAMM holds the 1,500,000 DESK opening reserve; DeskLoanVault
  holds 500,000 DESK; the deployer holds the remainder.
- Modules wired (staking/AMM/loan on the registry; AMM/loan on mandates); deployer allowlisted as
  the RevenueRouter fee source. Users re-mint on this suite through the frontend.

## Superseded r2 manual-test state (historical)

The following positions live on the **superseded** `deskamm-r2` suite and are retained only as
history for the real-clock checks that were left open there:

- Manual tester [`0xeDD27a2E9ac8358411FFD91Cb0F0947CA59fbdee`] on r2: #1 → SGOV (staked), #2 → SPY,
  #3 → QQQ (open 7-day loan, due ~2026-08-19), #4 → SOXX (deployer-held). Details in
  `docs/DEPLOYMENT_LOG.md`.

## Robinhood Mainnet (4663)

Mainnet deployment is not authorized.
