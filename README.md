# Deskfolk

Deskfolk is a 4,444-piece onchain pixel fund-manager collection for Robinhood Chain. A 0.00055 ETH
mint becomes economically active when its holder burns 22,500 `$DESK` and selects one of five ETF
mandates: SGOV, SPY, QQQ, SOXX, or SLV. Creator-controlled launch revenue purchases real
tokenized ETF exposure for active NFTs through shared, claim-based vaults.

Mint proceeds are forwarded directly to the configured deployer recipient; the NFT contract retains
no ETH. The repository contains immutable Solidity accounting, an activation-aware NFT AMM, staking and
fixed-ratio loans, a deterministic SVG renderer, deployment scripts, and a restrained pixel UI.

## Local development

```bash
cp .env.example .env
forge install OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge install foundry-rs/forge-std@v1.9.4 --no-git
forge test
pnpm install
pnpm dev
```

Robinhood testnet uses chain ID `46630`. Testnet ETF contracts are mocks; no testnet token has
financial value. See [WHITEPAPER.md](WHITEPAPER.md) and [docs/TESTNET.md](docs/TESTNET.md).
Canonical testnet addresses are maintained in [docs/ADDRESSES.md](docs/ADDRESSES.md).

## Current testnet status

The corrected `deskamm-r2` suite is deployed and all 17 contracts are source-verified. The manual
tester owns Deskfolk #1 and #2 plus 100,000 testnet DESK; both portraits are still awaiting their
permissionless `REVEAL ART` transaction and neither is activated. The frontend discovers positions
from onchain transfer logs, renders their onchain previews, and uses portrait selection instead of
typed token IDs. See [docs/PROGRESS.md](docs/PROGRESS.md) for remaining work and
[docs/HANDOFF.md](docs/HANDOFF.md) for the continuation state.

## Safety

This software is unaudited and not ready for mainnet. Tokenized securities introduce issuer,
eligibility, liquidity, oracle, regulatory, and custody risks. Nothing in this repository is
investment advice.
