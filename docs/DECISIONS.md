# Decisions

- Brand: Deskfolk; token: DESK.
- Collection supply: 4,444; public mint at 0.00055 ETH; maximum two per wallet. Exact mint proceeds
  are forwarded directly to the immutable deployer recipient and never retained by the NFT contract.
- Art: handcrafted onchain SVG renderer; paid mint and future-block seed finalization are separate
  transactions so contracts cannot freely reroll undesirable traits.
- Holder selects one of five ETF mandates and may rebalance with burn/cooldown.
- Shared claim vaults replace per-wallet airdrops.
- Custom external-token AMM replaces a second Anvil collection token.
- ETF lane purchase and indexing use one atomic population snapshot. Revenue routed with no accruing
  Deskfolk goes to operations rather than a future-holder backlog.
- AMM opening is one-way. Random purchase payment is committed before a future-block selection that
  any caller can finalize; the buyer cannot reject the selected NFT through a receiver callback.
- Product routes are `/home`, `/mint`, `/activate`, `/portfolio`, `/anvil`, and `/docs`; market,
  staking, and loans share `/anvil` because they use the same custody boundary.
