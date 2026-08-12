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
