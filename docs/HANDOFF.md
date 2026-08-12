# Deskfolk Handoff

This file is the continuity source for a new Codex conversation. Read `AGENTS.md` first, then this
file, `docs/PROGRESS.md`, `docs/TESTNET.md`, `docs/ADDRESSES.md`, and the latest Git diff before making
changes.

## Repository state

- Workspace: `/Users/mehmet/Desktop/Primitive`
- Repository: `https://github.com/dnebayis/deskfolk.git`
- Working branch: `main`
- Network scope: Robinhood Chain testnet `46630` only; mainnet `4663` writes are forbidden.
- Canonical frontend/deployment revision: `deskamm-r2`
- Canonical public frontend: `https://deskfolk.vercel.app/home`; generated Vercel deployment URLs are
  SSO-protected and must not be shared with wallet users.
- Private RPC and deployer credentials are already in ignored local environment files. Never print,
  copy into Markdown, or commit them. The encrypted keystore under `.secrets/` is recovery material.

## Product state

Deskfolk is a 4,444-supply, 0.00055 ETH onchain portrait collection paired with fixed-supply DESK.
A holder reveals the portrait after mint, burns 22,500 DESK to activate one of five mock ETF mandates,
and may rebalance after 30 days by burning 5,625 DESK. Creator-controlled revenue routes 60/25/7/3/5
to ETF purchases, creator, AMM reserve, loan reserve and operations. The suite also contains a
fixed-price activation-aware NFT market, custody-preserving staking and fixed-principal loans.

The frontend has `/home`, `/mint`, `/activate`, `/portfolio`, `/anvil`, and `/docs`. It uses
RainbowKit, an off-white pixel aesthetic with night mode, onchain portrait previews and NFT shelves.
Users select portraits; they are not asked to type token IDs. `REVEAL ART` is the permissionless
post-mint seed finalization transaction, not an art-editing or payment step.

Approval-dependent operations use one guided button. It sends the approval, waits for confirmation
and automatically prompts the action. The wallet can still request two confirmations because there
are two onchain transactions. Random finalization necessarily remains separate until a future block.
Repayment uses an exact principal-plus-interest approval rather than `maxUint256`.

The stable public URL currently triggers a malicious-site warning in the user's wallet. The URL is
public and responds normally, and a GoPlus domain check returned `phishing_site: 0`; treat this only
as evidence of a likely false positive, not as a security guarantee. Use the warning's own `Report an
issue` action or the official MetaMask/Blockaid portal if MetaMask is the affected wallet:
`https://blockaid-false-positive-portal.metamask.io/`. WalletConnect Verify can also surface threat
states from its partner scanners, so identify the exact wallet before escalating elsewhere. Do not
instruct users to bypass the warning as a permanent solution.

## Canonical testnet addresses

| Component | Address |
| --- | --- |
| Deployer | `0x346827F28c5a824CFfBbdEaaed5282AFB8C75361` |
| DESKToken | `0x71ef16Aa5C7Df86564aA63fBD8dC71Dcb8e03115` |
| DeskfolkNFT | `0xdeC8528394Ec1A59Ca158708AbA0008fF9397CB0` |
| DeskfolkRenderer | `0xD4F80D3B77B18Ae785FF5abf1b52668945051fCe` |
| BeneficialOwnerRegistry | `0xb5961bdEa43dD5e4021649BcCe53286206306067` |
| MandateRegistry | `0xfB69724ccA5bAbDe5a85Dbd21487FB49ae6030DC` |
| ETFRewardVault | `0xC68Ef08b695D440Ac5378307DFA69250Dfcc2749` |
| RevenueRouter | `0xA7f4C267A7B38F30744E06c73376fd7107f7b8f0` |
| DeskStakingVault | `0xec0c8E23f17907BCec0370818c05fE433cA827a0` |
| DeskAMM | `0x40AD52f08eede6FbCa5ebD1EfEAAc2c977eF1f67` |
| DeskLoanVault | `0x0c58780e834d9aAC152e578b85B125bc75beedb3` |

Mock asset and adapter addresses are intentionally not duplicated here; use `docs/ADDRESSES.md` as
their canonical source. All 17 current contracts are source-verified.

## Verified live state

Read from block `99922374` on 2026-08-12:

- Manual wallet `0xeDD27a2E9ac8358411FFD91Cb0F0947CA59fbdee` owns Deskfolk #1 and #2.
- Both portrait seeds are pending; both positions are inactive and outside protocol custody.
- The manual wallet holds 100,000 testnet DESK.
- Total NFT supply is 2; DESK total supply remains 1,000,000,000.
- DeskAMM holds 1,500,000 DESK, is unopened, and has zero inventory.
- DeskLoanVault holds 500,000 DESK and has no loan for #1 or #2.
- All five mandate populations and total accruing supply are zero.

The mint receipt is
`0x38e012fc8a41478411564c25293c3a303665199616c7f1b1e8307ff0703ade55`; the 100,000 DESK funding
receipt is `0xfe0f6f44f65b0a871a1c6584724de00d4394a5a54e4688b2ba5481fe9ad3436b`.

## Validation already completed

- All 17 canonical contracts deployed and source-verified.
- Foundry suite: 23 tests passing, including three stateful invariants at 128,000 calls each.
- Fizz harness: 11 global and 17 operation-specific properties; a prior 500,000-call Medusa run
  completed after correcting one harness-only assertion.
- Next.js production build, typecheck and documentation sync check pass.
- Desktop and 360px browser QA passes with no console errors; evidence is under
  `output/playwright/`.
- Previous deployments completed the full economic flow, but they are superseded and their hashes
  are historical evidence only.

## Immediate next work

1. Confirm the Git worktree and read live state again; do not assume this snapshot is still current.
2. Let the user test the deployed frontend. Diagnose any missing gallery item from RPC/log behavior
   before changing contracts.
3. Reveal #1 and #2 through the frontend, then record both transaction hashes in
   `docs/DEPLOYMENT_LOG.md` and update the live-state sections.
4. Complete activation, mock ETF harvest/claim, AMM, staking and loan flows on the corrected suite.
   Every write needs network, block, hash, actor and result in the deployment log.
5. Preserve positions for the real 24-hour withdrawal, loan-term plus three-day grace, and 30-day
   rebalance checks.
6. Run the uninterrupted external Medusa/Echidna campaign outside the Codex application if the
   application's security-content guard still blocks the session.
7. Keep mainnet blocked until every item in `docs/MAINNET_CHECKLIST.md` is complete and the user gives
   explicit authorization.

## Required working discipline

- Preserve the locked economics unless the user explicitly changes them.
- Never expose the local deployer key, keystore password or private provider credential.
- Update `CHANGELOG.md`, `docs/PROGRESS.md` and the relevant document with every material code change.
- Update `docs/DEPLOYMENT_LOG.md` and `docs/ADDRESSES.md` after deployments or address changes.
- Run `forge test`, `pnpm build`, and `pnpm docs:check` before declaring a phase complete.
- Contract changes require a new testnet deployment and a new revision marker before frontend writes
  are re-enabled. Testnet redeployment is allowed; mainnet deployment is not.
