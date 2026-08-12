# Architecture

Deskfolk separates immutable accounting from replaceable integrations. `DeskfolkNFT` owns token
identity; `MandateRegistry` owns activation and lane state; `ETFRewardVault` owns ETF balances and
cumulative indexes; `RevenueRouter` conserves and routes creator revenue. `BeneficialOwnerRegistry`
resolves custody in staking and loans. `DeskAMM` pauses accrual while an NFT is inventory.

`DeskfolkNFT` accepts only the exact native mint payment and forwards it directly to an immutable
recipient after minting. The NFT contract is not a treasury and should retain no native balance.
Portrait entropy is finalized permissionlessly after the next block, after payment and supply state
are irreversible, so a contract minter cannot inspect and reject unwanted traits in one transaction.

The ETF share stays unassigned until a permissionless atomic five-lane purchase. One execution
snapshots populations, swaps and advances reward indexes. If no NFT is accruing when revenue arrives,
that ETF share goes to operations rather than becoming a backlog for future holders.

All asset movement follows checks-effects-interactions and `SafeERC20`. Core contracts use no
proxy. Testnet deploys mock assets and a mock swap adapter behind the same production interfaces.
