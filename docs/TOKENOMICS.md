# Tokenomics

| Parameter | Value |
| --- | ---: |
| DESK supply | 1,000,000,000 |
| NFT supply | 4,444 |
| Wallet mint cap | 2 |
| NFT mint price | 0.00055 ETH |
| Mint recipient | Immutable deployer address; direct forwarding |
| Activation burn | 22,500 DESK |
| Rebalance burn | 5,625 DESK |
| Rebalance cooldown | 30 days |
| AMM base | 15,000 DESK |
| Loan principal | 7,500 DESK |
| Liquidator incentive | 150 DESK (2% of principal) |

Creator revenue is split 60/25/7/3/5 between ETF acquisition, creator, AMM buyback, loan buyback,
and operations. These percentages apply after third-party protocol fees.

When no NFT is staked, the 70% staker portion is transferred to the staking vault's explicit
`undistributed` bucket and becomes part of the next staking index update. Overdue collateral is sold into
DeskAMM for 14,400 DESK net: 7,500 restores principal, 150 pays the keeper, and 6,750 returns the
borrower's remaining equity.
