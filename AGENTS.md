# Deskfolk Agent Rules

1. Never commit private keys, keystore passwords, RPC credentials, or `.secrets/`.
2. Every material contract or frontend change must update `CHANGELOG.md`,
   `docs/PROGRESS.md`, and the relevant document under `docs/`.
3. Every onchain transaction must be appended to `docs/DEPLOYMENT_LOG.md`; every deployed
   address must also update `docs/ADDRESSES.md`.
4. Mainnet writes are forbidden until `docs/MAINNET_CHECKLIST.md` is completely signed off.
5. Core accounting remains non-upgradeable. Adapter changes require the documented timelock.
6. Run `forge test`, `pnpm build`, and `pnpm docs:check` before declaring a phase complete.
7. Use canonical Robinhood registry addresses only and record the source and verification time.
