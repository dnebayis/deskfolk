# Contract Addresses

## Robinhood Testnet (46630)

> **Current canonical testnet suite.** Deployed on 2026-08-12 from commit lineage containing the
> random-inventory reservation and corrected 70/20/10 finalization accounting. All 17 contracts are
> source-verified on the Robinhood testnet explorer.

Deployer: [`0x346827F28c5a824CFfBbdEaaed5282AFB8C75361`](https://explorer.testnet.chain.robinhood.com/address/0x346827F28c5a824CFfBbdEaaed5282AFB8C75361)

| Contract | Address |
| --- | --- |
| DESKToken | [`0x71ef16Aa5C7Df86564aA63fBD8dC71Dcb8e03115`](https://explorer.testnet.chain.robinhood.com/address/0x71ef16Aa5C7Df86564aA63fBD8dC71Dcb8e03115) |
| DeskfolkNFT | [`0xdeC8528394Ec1A59Ca158708AbA0008fF9397CB0`](https://explorer.testnet.chain.robinhood.com/address/0xdeC8528394Ec1A59Ca158708AbA0008fF9397CB0) |
| DeskfolkRenderer | [`0xD4F80D3B77B18Ae785FF5abf1b52668945051fCe`](https://explorer.testnet.chain.robinhood.com/address/0xD4F80D3B77B18Ae785FF5abf1b52668945051fCe) |
| BeneficialOwnerRegistry | [`0xb5961bdEa43dD5e4021649BcCe53286206306067`](https://explorer.testnet.chain.robinhood.com/address/0xb5961bdEa43dD5e4021649BcCe53286206306067) |
| MandateRegistry | [`0xfB69724ccA5bAbDe5a85Dbd21487FB49ae6030DC`](https://explorer.testnet.chain.robinhood.com/address/0xfB69724ccA5bAbDe5a85Dbd21487FB49ae6030DC) |
| ETFRewardVault | [`0xC68Ef08b695D440Ac5378307DFA69250Dfcc2749`](https://explorer.testnet.chain.robinhood.com/address/0xC68Ef08b695D440Ac5378307DFA69250Dfcc2749) |
| RevenueRouter | [`0xA7f4C267A7B38F30744E06c73376fd7107f7b8f0`](https://explorer.testnet.chain.robinhood.com/address/0xA7f4C267A7B38F30744E06c73376fd7107f7b8f0) |
| DeskStakingVault | [`0xec0c8E23f17907BCec0370818c05fE433cA827a0`](https://explorer.testnet.chain.robinhood.com/address/0xec0c8E23f17907BCec0370818c05fE433cA827a0) |
| DeskAMM | [`0x40AD52f08eede6FbCa5ebD1EfEAAc2c977eF1f67`](https://explorer.testnet.chain.robinhood.com/address/0x40AD52f08eede6FbCa5ebD1EfEAAc2c977eF1f67) |
| DeskLoanVault | [`0x0c58780e834d9aAC152e578b85B125bc75beedb3`](https://explorer.testnet.chain.robinhood.com/address/0x0c58780e834d9aAC152e578b85B125bc75beedb3) |

| Test-only integration | Address |
| --- | --- |
| Mock USD | [`0x00CC8e42275F67872C543fa20d78c655722a3a6a`](https://explorer.testnet.chain.robinhood.com/address/0x00CC8e42275F67872C543fa20d78c655722a3a6a) |
| Mock SGOV | [`0xd32D240B55b98F1B533230a9d63710609Dd7A32E`](https://explorer.testnet.chain.robinhood.com/address/0xd32D240B55b98F1B533230a9d63710609Dd7A32E) |
| Mock SPY | [`0x6f704a9C574b6C8028594C895dD568956043a894`](https://explorer.testnet.chain.robinhood.com/address/0x6f704a9C574b6C8028594C895dD568956043a894) |
| Mock QQQ | [`0x58eE8e49283B4af58f53C9eA40C96A164aa6cD39`](https://explorer.testnet.chain.robinhood.com/address/0x58eE8e49283B4af58f53C9eA40C96A164aa6cD39) |
| Mock SOXX | [`0x21Ba93ff2c40405B0833CA900D0297aB96663A92`](https://explorer.testnet.chain.robinhood.com/address/0x21Ba93ff2c40405B0833CA900D0297aB96663A92) |
| Mock SLV | [`0xBEC197687F9bA9880b255CfebaE6daCEB0828f10`](https://explorer.testnet.chain.robinhood.com/address/0xBEC197687F9bA9880b255CfebaE6daCEB0828f10) |
| Mock swap adapter | [`0x8dCE9068399055371B0d1Eb9A49536E69a0502bb`](https://explorer.testnet.chain.robinhood.com/address/0x8dCE9068399055371B0d1Eb9A49536E69a0502bb) |

All earlier testnet suites, including the prior `0x078B...65C3` DESK deployment, are superseded and
retained only as test-history artifacts in `docs/DEPLOYMENT_LOG.md`.

## Live manual-test state

State verified at block `99922374` on 2026-08-12:

- Manual tester: [`0xeDD27a2E9ac8358411FFD91Cb0F0947CA59fbdee`](https://explorer.testnet.chain.robinhood.com/address/0xeDD27a2E9ac8358411FFD91Cb0F0947CA59fbdee)
- Deskfolk #1 and #2 are directly owned by the manual tester; both seeds remain pending.
- Manual tester balance: 100,000 DESK; neither NFT is activated or in protocol custody.
- DeskAMM reserve: 1,500,000 DESK, unopened, with zero inventory.
- DeskLoanVault reserve: 500,000 DESK; there are no live loans.
- Active mandate population: zero across SGOV, SPY, QQQ, SOXX and SLV.

## Robinhood Mainnet (4663)

Mainnet deployment is not authorized.
