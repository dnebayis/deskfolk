# Frontend

Visual thesis: a quiet, hand-built pixel investment office populated by eccentric fund managers.

The application uses real routes: `/home`, `/mint`, `/activate`, `/portfolio`, `/anvil`, and `/docs`.
Market, staking, and loan controls share `/anvil`; unrelated flows are not stacked into a single
dashboard. The persistent top navigation uses RainbowKit for wallet and chain state. The default
palette is faded off-white with an optional night mode.

Typography uses a locally bundled pixel face for brand and headings and a readable monospace for
transactions. No gradients, glassmorphism, AI imagery, generic card mosaics, bright green terminal
theme, or decorative dashboard chrome are permitted. Acceptance remains 360px mobile and standard
desktop widths.

Transaction controls require both nonzero addresses and the matching
`NEXT_PUBLIC_DEPLOYMENT_REVISION=deskamm-r2` marker. The canonical 2026-08-12 redeployment now carries
that marker and the current addresses in `.env.example`; buttons are enabled when the application is
built with those values. If local bytecode moves ahead again, clear or change the marker so buttons
show `DEPLOYMENT PENDING` and `/docs` does not present historical addresses as canonical.

Final browser QA exercised every top-level route at desktop size and repeated `/home` and `/mint`
at a 360×800 viewport. Navigation, active states, transaction controls, canonical-address links and
responsive layout rendered without browser-console errors. Evidence is stored under
`output/playwright/`.

After guided transactions were introduced, `/activate` and `/anvil` were rechecked at desktop and
360×800 sizes. The combined action labels fit their layouts and the browser console remained clean;
the matching `*-guided-*` screenshots are stored beside the earlier QA evidence.

Wallet-owned Deskfolk are discovered from onchain ERC-721 transfer logs starting at the canonical
deployment block. The reader resolves current owner plus beneficial owner so directly held, staked
and loan-custodied positions appear in one portrait shelf. Metadata data URIs are decoded locally;
no NFT indexer or server API is required. RPC log reads are split into 2,000-block windows for
provider compatibility.

Pending seeds appear as `ART PENDING` rather than a broken image. The card exposes `REVEAL ART`,
which finalizes the immutable portrait after its future block has passed. Activation, portfolio,
staking, loan and sell actions use the selected portrait instead of requiring a typed token ID.
Desk AMM inventory has an independent portrait selector for specific purchases.

Production RPC is configured only through `NEXT_PUBLIC_RPC_URL`. Provider-key URLs belong in the
Vercel environment or ignored local files and must not be committed.

## Deployment environment

The frontend requires chain ID `46630`, revision marker `deskamm-r2`, a WalletConnect project ID,
and the current DESK, NFT, beneficial-owner registry, mandate registry, reward vault, AMM, staking
and loan addresses from `.env.example`. Vercel values must match `docs/ADDRESSES.md`; the application
intentionally disables writes if the address set is incomplete or the revision marker differs.

The gallery scans from NFT deployment block `99901674`. It discovers transfers in 2,000-block
windows, then checks direct and beneficial ownership before showing a portrait. After mint or reveal,
the calling page increments its refresh key so the shelf reloads without asking the user for an ID.

Current manual-test acceptance state: wallet
`0xeDD27a2E9ac8358411FFD91Cb0F0947CA59fbdee` owns #1 and #2. Until each seed is finalized, both cards
must show a pending-art state; after reveal they must display the decoded onchain SVG and named
traits. This is expected behavior, not a missing-image error.

## Guided transactions

Approval-dependent actions are presented as one product action instead of separate approval and
execution buttons. The button submits the approval, waits for its receipt, then automatically opens
the wallet for the actual activation, rebalance, sell, random request, specific buy, stake, borrow or
repay transaction. Its label reports `1/2` and `2/2` progress. These are still two onchain
transactions and therefore normally require two wallet confirmations; the current immutable
contracts do not expose permit-and-call entry points.

Random purchase finalization remains separate because selection must use a future block after the
paid request. Claim, withdrawal, liquidation, mint and art reveal need no token approval and remain
single transactions.

## Canonical public URL

Use `https://deskfolk.vercel.app/home`, which serves the public production deployment directly. Do
not share the generated `deskfolk-<deployment>-brokers3.vercel.app` URL: that deployment URL is
protected by Vercel SSO and redirects to a login domain. The reported warning also occurs on the
stable URL, so it is an external wallet/domain-classification false positive rather than a failed
Deskfolk deployment. The root layout declares the stable origin as canonical application and Open
Graph metadata. Report the classification through the affected wallet's warning details; for
MetaMask/Blockaid the official false-positive portal is linked in the project handoff.

Loan repayment approves only the selected loan's exact 7,500 DESK principal plus the immutable
duration-based interest read from `interestDue(tokenId)`. No frontend action requests unlimited DESK
approval.
