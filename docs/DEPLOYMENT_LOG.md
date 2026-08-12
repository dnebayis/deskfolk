# Deployment Log

## `deskamm-r3` deployment (current canonical suite)

Deployed by `0x346827F28c5a824CFfBbdEaaed5282AFB8C75361` on Robinhood Chain testnet (`46630`) on
2026-08-12. This suite removes the DeskAMM random-buy path and adds the buy-side market-open guard;
economics (base price, principal, fee splits) are unchanged. All 29 receipts returned status `1`;
the suite starts clean (0 NFTs, 1,500,000 DESK AMM reserve, 500,000 DESK loan reserve). Full receipt
data is in `broadcast/DeployTestnet.s.sol/46630/run-latest.json`. All 17 contracts are
source-verified on the Robinhood testnet Blockscout explorer (verified 2026-08-12).

| Block | Operation | Transaction hash |
| ---: | --- | --- |
| 99950753 | Deploy DESKToken | `0x8fb66d5453e5e908ec4457cf80fdb3a39737e01bcec28bdb072372476e87307f` |
| 99950763 | Deploy DeskfolkNFT | `0x109b550a77bcc2b3c9b0b6332d188adac82a6967735a5bab96cad8dea22c6490` |
| 99950777 | Deploy BeneficialOwnerRegistry | `0x50364c32ad97d0f600ece1dbe2185a2f6ddf127412307201ac52ce2ca4218cbb` |
| 99950785 | Deploy MandateRegistry | `0xa3ea1cdeb88b5838371ba1ba2a4cb37857eda6c773f98f4da1dfedf6afcb1767` |
| 99950793 | Deploy Mock USD | `0x1fb879cae050373098afbc9d95dde3843781f0d3437531502479c2cec303bc66` |
| 99950806 | Deploy Mock SGOV | `0xd998c1d7bd4028f325d59a5c8f7b7a436a3b9e164888eaf7b6d07a0aaf7c311f` |
| 99950810 | Deploy Mock SPY | `0x73ac098f8cde915af52a6631b85a1ed9e141026fd4271ecebd62fdb52649e543` |
| 99950815 | Deploy Mock QQQ | `0x533e81dfd4b66994c5164a3f376d21d4a322604ac308d6e37efc9958be9ddfae` |
| 99950829 | Deploy Mock SOXX | `0x549805d6694e1083a837150017acc2d45397a6c5e81b75ba9e05fb22a9a157ca` |
| 99950840 | Deploy Mock SLV | `0x9569d1cdda8c12f90dc70edf9ffeb672c1d92ffb636b46388c810fa624d4d526` |
| 99950848 | Deploy ETFRewardVault | `0xa28b40b19e2c9587f748e71567e7dab3f574c0be358f41e8f52cf02451a27ae3` |
| 99950858 | Lock reward-vault registry | `0xfc545a324a384c1f2609b2a6a5be69cbf3d407ca26ac8c5e26d49ac0b7e3667b` |
| 99950867 | Lock mandate reward vault | `0x9cb53332db02368c757687341bb16a08d85c95bc298394ab8e0448261272e837` |
| 99950879 | Deploy DeskfolkRenderer | `0x8320bff35048713f36e8eec4661f803adc79983030bf99dfa03d9e0ccb0d4764` |
| 99950889 | Lock NFT renderer | `0xee614a59f320af589ebd59496b5eb639a979d87d6f64badefc83f47a9add178f` |
| 99950902 | Deploy DeskStakingVault | `0x26aea3c103e7a822bc279054be21f204400e89a0b7bd3607bcdd0c97fc1b9531` |
| 99950914 | Deploy DeskAMM | `0x5814e795d10ff5b6eee0e7f70d0dea9b933934b0e738d4e86988c8dbb3f7677f` |
| 99950924 | Deploy DeskLoanVault | `0x6744fddee23cf84b458607b1b1d887a2c95a7963fea70a28cfafa50527ea5ae7` |
| 99950934 | Deploy RevenueRouter | `0x072e32f8bb2eaf4e16fa1b73f9ce3979936cf41a6d0fa5cc8e2f607b382443cc` |
| 99950938 | Deploy MockSwapAdapter | `0x9fc807184be260e55db5e0ad99285abcc1f7a66fa14e943fe6ce958f2443b6de` |
| 99950944 | Authorize staking custody | `0x79067b2988ef861a2f87de9b1a2ce5d9ac50c9bc8f1d625cbb11276f1b6d15a2` |
| 99950955 | Authorize AMM custody | `0x29993746c2cf7bed0d742d4ecdba65867f480bc009a549a961ae854bafddf5ea` |
| 99950960 | Authorize loan custody | `0x82ee8908268db5b157cd500b0f983864146f2153253780ac426ba6d8926770f6` |
| 99950972 | Authorize AMM mandate module | `0x99d82d8f0cd35e7aad44a824809c9220ba21207d0a418b2bea81fc88c4805d9e` |
| 99950980 | Authorize loan mandate module | `0xd79e0ea891fbf074c52bb37531355f0621a8fb75939cf1b2225ceb97d23648d0` |
| 99950993 | Allow mock swap adapter | `0xe7702bf5f38e89720c82745d3fa84b5847038fd008db83cac284fb0edfd5a052` |
| 99951002 | Allow deployer as fee source | `0xef5f852aeca326c7aae73771f80aa93a2b133e6d48b0c7129e6309196da35b53` |
| 99951011 | Fund AMM reserve (1,500,000 DESK) | `0xf844a47c08971c4845197f6df8a6425c2acaeefa2aebb080c3fe97a16c91804c` |
| 99951024 | Fund loan reserve (500,000 DESK) | `0xe56ea8ad6e0d45889a94933712054fb410c1d9fed5e02c71286f0bf8b50a620c` |

Canonical addresses are in `docs/ADDRESSES.md`. The r2 suite and the manual #1–#4 exercise below
are superseded by this deployment.

## Deployer loan + ETF exercise (2026-08-12, continuation session) — on superseded r2

Because the manual-tester key (`0xeDD27a2E9ac8358411FFD91Cb0F0947CA59fbdee`) is not available to
this session, the loan and mock-ETF flows were exercised by the deployer
(`0x346827F28c5a824CFfBbdEaaed5282AFB8C75361`) on fresh Deskfolk #3 and #4 so the tester's #1/#2
positions stay untouched for the real-clock checks. Robinhood Chain testnet (`46630`); every receipt
returned status `1`. Block numbers are the L2 sequence reported by `eth_blockNumber`; the EVM
`block.number` opcode on this chain returns the L1 height (~11.47M), which is why post-mint reveal
waits on L1 progression.

Manual-tester's own reveal ×2, activate ×2, AMM sell + specific buy, stake and staking-claim
transactions were submitted by the user and are intentionally not re-listed here.

| Block (L2) | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99936361 | Deployer mints Deskfolk #3 and #4 | `0x88289ee02bc555b82abbb71928ae4907fdca84d8d8c3cf2fb9ec98f8a0df6ea1` | Success |
| 99936697 | Finalize seed #3 (reveal) | `0xbddf82854277eb94315f2588e3557b43e64de8ecd989604639363cb714df30f6` | Success |
| 99936888 | Finalize seed #4 (reveal) | `0x827d900d71ff82d175ddacc8284c380c79d1ccada48581b843e8ef04b666cb9b` | Success |
| 99936902 | Approve MandateRegistry for 45,000 DESK | `0x622e21d01b2ebd418c571067838f435a9c2f24b31c16dbb1e68baa7d3aa13f89` | Success |
| 99936914 | Activate #3 → mandate 2 (QQQ) | `0x86bd9b45cad92f307c7c1abfbe3a120d62932fc7948102e1afe498dfc7e127cc` | Success |
| 99936934 | Activate #4 → mandate 3 (SOXX) | `0x5dad6f2fbf5f609e064c71e98a88b52f49bd7d1c8cedd9a3062237a8e1d7ae85` | Success |
| 99937117 | Approve loan vault as NFT operator | `0x5b76bb390cf9f71f5f6d1ba6a37f61a7d765e6cc918bf397f1a33946b016494d` | Success |
| 99937138 | Borrow against #4 (7-day term) | `0x033f05e682f931b8e211526f078b5e9c508b495c2a3809351d8f25b302b9da6d` | Success |
| 99937346 | Approve DESK for loan repayment | `0x1928d8469f7d8846b477f2f57926d2a5cc8e9bcefc9c2405c3424c4549add103` | Success |
| 99937365 | Repay #4 loan (full cycle) | `0xa135c21df2fb4617af30c62ce9f045b4a29ed389065b02b2ae9e7df0a2d390a4` | Success |
| 99937375 | Borrow against #3 (7-day term, left open) | `0x70c8e11080addc9a28b9d5169b86214cddd6502da9be8f62e8c842b9593fbde1` | Success |
| 99938410 | Mint 1,000 mock USD to deployer | `0xfffaa06444ee9e301133f27d79d788904b9dc46f2f4aa142ec662fdf3c999711` | Success |
| 99938434 | Approve RevenueRouter for 1,000 USD | `0xa5d787dd917405dcc4069c2165df16b9b9d138bbd7b003ec57dae9f13c76f4e2` | Success |
| 99938453 | Route 1,000 USD (600 to ETF lanes) | `0x1b79f06107f8dc6b35f82d07e4146b5e57c516a8444e63b1dbcd04277552b275` | Success |
| 99938471 | Seed adapter with SGOV inventory | `0x60ccbab2d30a85615addb89becc89ddcee582f644e02c3c87fdc54c682a5b8f0` | Success |
| 99938499 | Seed adapter with SPY inventory | `0xcf080f7ffcf08bb779732ad681f1ed27ca149da779d479b2450de18488507bfd` | Success |
| 99938514 | Seed adapter with QQQ inventory | `0x0dfcbdd8d1a6ad61f4542ed2f3ad06619a55662cbfc112f8e1ad7bf51ddfa3fa` | Success |
| 99938545 | Seed adapter with SOXX inventory | `0x31dece0f8c08e26ec8c52dd7c404977871f23f424e25c97c61324b9dcf0c8505` | Success |
| 99938561 | Set adapter rate QUOTE→SGOV | `0xfa1e91b64dda91dc9df7bab8173b3110bdfa9685bf875ae9ef63756649395115` | Success |
| 99938592 | Set adapter rate QUOTE→SPY | `0xb23ef9f7985592e8a3dc28ef222771b3ec7b21606c27e9b1a313f9ef167240d8` | Success |
| 99938609 | Set adapter rate QUOTE→QQQ | `0x235eda0711af5ff30b4e57ba8016ddb928907861175c3421618f17cdc8ded2cb` | Success |
| 99938615 | Set adapter rate QUOTE→SOXX | `0xd7a37cc4fd470315a5c0a8a1506062394ba65c984e5912f19be524ac6a1f56cc` | Success |
| 99938620 | harvestAll across lanes 0–3 (150 asset each) | `0x8db7e2c53fe431815d1c57940b4dc29e8a44fe3600c74311789418825c80a7b9` | Success |
| 99938841 | Claim #3 ETF reward (150 QQQ) | `0xf180c347179a213eca461b7689de4b1bca62287cae510cd158983ee8f863ff7a` | Success |
| 99938856 | Claim #4 ETF reward (150 SOXX) | `0x5ae1f655eb41a0632447ef574d5d91da7dad31b786bc377dc2f3970f5620ed60` | Success |

Resulting positions left open for real-clock checks:

- **#3** — open 7-day loan held by the loan vault; due `1787126981` (~2026-08-19), liquidatable after
  the 3-day grace (~2026-08-22).
- **#4** — active, deployer-held, free; eligible for the 30-day rebalance (~2026-09-11).
- **#1** — staked by the tester; `startWithdrawal` not yet called (tester-only). Holds 150 SGOV and
  ~67.6 DESK unclaimed rewards.
- **#2** — active, tester-held; eligible for the 30-day rebalance. Holds 150 SPY unclaimed.

## Corrected AMM deployment (current canonical suite)

The locally corrected suite was redeployed by
`0x346827F28c5a824CFfBbdEaaed5282AFB8C75361` on Robinhood Chain testnet (`46630`) on
2026-08-12. This deployment reserves AMM inventory for paid random requests and applies the
documented 70/20/10 fee split to the full random-buy fee. Every receipt returned status `1` and all
17 contracts passed Blockscout source verification.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99901664 | Deploy corrected DESKToken | `0x822bef412283b88db2227feba5b41c4f292c44691f4224d17004ebfdf4929577` | Success |
| 99901674 | Deploy corrected DeskfolkNFT | `0xeb903ea097dfc9f6778315ffec0981569416573b54eb5c80168c3c1e1115a258` | Success |
| 99901687 | Deploy corrected BeneficialOwnerRegistry | `0x87af798ce5158b90e54f0b2b0ee43501f17d0a34a53ee14a0f3824422007712b` | Success |
| 99901702 | Deploy corrected MandateRegistry | `0xa3eb60144de265d8616a269b798bf860b7f0e8a9b425fd63bbc7d3047f3ab3d9` | Success |
| 99901715 | Deploy corrected Mock USD | `0xd02f5293799ef28e0105b55ce8c925384f83b4daea15f7f21519808bd9a0d344` | Success |
| 99903133 | Deploy corrected Mock SGOV | `0x2fa794f7c2394b9386016582d17f193830548aee5743855c18d21eeb963de891` | Success |
| 99903154 | Deploy corrected Mock SPY | `0x27e2bda663a7ae34588ba6231b531081f70c4725333c57dcd073ad942a8ffda3` | Success |
| 99903163 | Deploy corrected Mock QQQ | `0xa4a27c7b7e2807ddafb1858e223a7c70962fb33afdeae50a199ba1d919e71dd9` | Success |
| 99903173 | Deploy corrected Mock SOXX | `0x4b28683d84af2882e691421580879c6c514fe6e35d483a444b8d69345f6e8810` | Success |
| 99903202 | Deploy corrected Mock SLV | `0x70fcc9ccc84195927f9c412b1ad903d00e10327e937516d575e4719c83463b54` | Success |
| 99903214 | Deploy corrected ETFRewardVault | `0xe4e4bf77c5da71f28ec924741e317659735124d6a2a019408397e493fbea51b1` | Success |
| 99903223 | Lock corrected reward-vault registry | `0xe505759160d36ea5d7e13547b3e0e4669e82024e54274aaca426c64d8ce07771` | Success |
| 99903227 | Lock corrected mandate reward vault | `0x60a29a8df9e19d9b46ad36b938aaefea0afa451a5b27001fb0fc66e11220bcd8` | Success |
| 99903234 | Deploy corrected DeskfolkRenderer | `0x7d866b693003c1d8b4580853e6bbd1c837a6b8dde1b114cd62e6a8fe69e9c3a3` | Success |
| 99903238 | Lock corrected NFT renderer | `0x77781e48678300e7df4b29a698cf2cea7a208fcf358224a509a146ede2e97cf1` | Success |
| 99903251 | Deploy corrected DeskStakingVault | `0xe1fe4c67ba12b656f4d5cfbe25be9bf50febdb5a2e05dd0a1bef7f412f90a17b` | Success |
| 99903264 | Deploy corrected DeskAMM | `0xae1e4a16368999d434e568cb41a01bedc6edcf41b0893c4cfc32c599e658f348` | Success |
| 99903288 | Deploy corrected DeskLoanVault | `0xfc0a0ba383e0192f5b762c1514cf82afcc049dec3ae92013f849bc3a4819426d` | Success |
| 99903311 | Deploy corrected RevenueRouter | `0x0919a20e309684a301b6e4696b775b62f7c7cefcd9b75c4b0d9699c268d02008` | Success |
| 99903332 | Deploy corrected MockSwapAdapter | `0xb8c78a92402bb493a6d051cdbe66d1496bf7fbb35cc0e82673e71fca1a73e378` | Success |
| 99903351 | Authorize corrected staking custody | `0x6a38cd418ecda25b41bda08a0eb4d2f3c79700c481e1d7587f9ddba71517dede` | Success |
| 99903360 | Authorize corrected AMM custody | `0xd4bafee8953346be9128121177958cf46e43339a42c322f75f4351a4bcaf7f4f` | Success |
| 99903365 | Authorize corrected loan custody | `0x587f88ab1ac8d8e89840ca65848a0d2677aa0007615c3e1cf75d47ed9d67203f` | Success |
| 99903380 | Authorize corrected AMM accrual transitions | `0xef8d3d3c95205e4c890d1281d4c6a0d1e0ca4619cde943ffd44954cf95cfac89` | Success |
| 99903390 | Authorize corrected loan settlement | `0xbb2796ebb744e50e9f0302ccb04d087344a0a0754b5151c68d90243d114e4029` | Success |
| 99903414 | Allow corrected mock swap adapter | `0x675f3d75aa615feeb1f59d94aa245b186a62950a182ca7ccfc9c95781e1b0d13` | Success |
| 99903425 | Allow deployer as corrected test fee source | `0x318c4579b4ecd61a9f2d709595a2fa7ec3c07cd6b84c58c4b2e93a27d2f3df62` | Success |
| 99903450 | Fund corrected AMM reserve | `0xcf8e052090b18bccf7781af1cb75d1934c1e9d71881611d472d4172e10c676a9` | Success |
| 99903469 | Fund corrected loan reserve | `0x493fce16023c0816a268037f2a1e4f05705ecd2f0577c4fb23b6348c3b8b00a1` | Success |

The public manual-flow began from a clean state. The canonical addresses are recorded in
`docs/ADDRESSES.md` and the frontend environment template.

## Manual-test funding

The live state was read again at block `99922374`: both manual-test NFTs remain unrevealed and
inactive, the tester still holds 100,000 DESK, AMM inventory is empty, and no custody position or
loan exists. This was a read-only verification and therefore has no transaction hash.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99911653 | Manual wallet mints Deskfolk #1 and #2 | `0x38e012fc8a41478411564c25293c3a303665199616c7f1b1e8307ff0703ade55` | Success; both portraits await seed reveal |
| 99914017 | Transfer 100,000 testnet DESK to `0xeDD27a2E9ac8358411FFD91Cb0F0947CA59fbdee` | `0xfe0f6f44f65b0a871a1c6584724de00d4394a5a54e4688b2ba5481fe9ad3436b` | Success; recipient balance 100,000 DESK |

## First deployment and public flow (superseded)

All rows below were executed by `0x346827F28c5a824CFfBbdEaaed5282AFB8C75361` on Robinhood
Chain testnet (`46630`) on 2026-08-12. Every receipt returned status `1`.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99741269 | Deploy DESKToken | `0x794909235495470f701790d618ea9fccd1a327f632ea74e8905344d05e98f29d` | Success |
| 99741293 | Deploy DeskfolkNFT | `0xb8c02613c607a09bcf3739bcea7d4d78560c2c19d6338d07c9ef18f925de9030` | Success |
| 99741304 | Deploy BeneficialOwnerRegistry | `0x4527488a7661c407c102d313905b4dcb28e39d88c96abd625cfe1d0e89036767` | Success |
| 99741324 | Deploy MandateRegistry | `0xf2414a402b795a5e727023aa43cfe128dd8dd088be7584fe04cf97cbccaaa834` | Success |
| 99741345 | Deploy Mock USD | `0x05bcbc9ece635c01075c7e293fc55ef22b5f9ea79eb3c77aa884258bf3151749` | Success |
| 99741366 | Deploy Mock SGOV | `0xfc2bddd7050a8e99e47075709d01748f8872a09b730b98d88be0059227631997` | Success |
| 99741388 | Deploy Mock SPY | `0xc7313038bdc52db6de7ad484164496d3d6b1e8a872b6d24ab00b5e5388a4bec9` | Success |
| 99741408 | Deploy Mock QQQ | `0xa4b85768ebb665563b3a2147e0e2aa7d511cd513a87a8024971dc9bd1b2466d4` | Success |
| 99741426 | Deploy Mock SOXX | `0x33160c098335b953a852fa3f233a87e7fe2ff637c4613cb3496071726d676feb` | Success |
| 99741450 | Deploy Mock SLV | `0x3945c4d4d9df8d5b15dd16997c45a10a4c2046361d4d5e403527dc6b9b445fe4` | Success |
| 99741455 | Deploy ETFRewardVault | `0x33634320a52e634c27bc28ad099508bed8d0728d434f19273a3423dd02eb2e8c` | Success |
| 99741464 | Lock reward-vault registry | `0x17ae8ef59fb39f8761cd306fb81d059a2976edfe1d580c00819e1b1e810d44e9` | Success |
| 99741484 | Lock mandate reward vault | `0x342f6ed20d41b4c838623be07a23750d29d5c5a4fb5c25cdbfb1e1bd9cdf3e91` | Success |
| 99741502 | Deploy DeskfolkRenderer | `0x49f46e9e60f373268a5b0779e2f0bbbfdb540699d8c4eb7430947a7e47d94a9d` | Success |
| 99741510 | Lock NFT renderer | `0xe04672af5c4a2a11b72db3c5e337c78e44d25fc61f317143bc13df33cfbae2f2` | Success |
| 99741526 | Deploy DeskStakingVault | `0x36651c693de25f55c05dfe4f47b1375b25b68f95e1f766db9f51ea53c2eaef01` | Success |
| 99741550 | Deploy DeskAMM | `0x31d13ef7b458596b9d07168ce901a6654b6c08b36457109249fccf2762594cb0` | Success |
| 99741566 | Deploy DeskLoanVault | `0x09de465f85407f0184e4a6a4d41d907672f715adf04b243cf2781f6319dec5b8` | Success |
| 99741572 | Deploy RevenueRouter | `0xd33bf4ee06c858509ea479a7d436be819b9e7195e17efe06c0bc393ea9cafba5` | Success |
| 99741587 | Deploy MockSwapAdapter | `0x28230c89081538de0914b63bc8b204891ada8ce027b29866ccba7f872bc50c77` | Success |
| 99741599 | Authorize staking custody | `0x25779cb6dc85cf26014c88d749a8e5f6c58a729f4730ace70320d3afc2229ae2` | Success |
| 99741614 | Authorize AMM custody | `0x4ea7a53b257b34167b31d244111cfda987b9568116d06a1d42066d4fda744825` | Success |
| 99741626 | Authorize loan custody | `0x97ba7f2eff873c3b4ede3c4a500173712ce20dbb0f4f4bfca715ad65773988a0` | Success |
| 99741642 | Authorize AMM accrual transitions | `0xe044e7445e83f73f58f98e928d2050dd454a45d98d2fd328d9378a69a19bfc21` | Success |
| 99741650 | Authorize loan settlement | `0xfe2729a2d8e0f9a4ca0cb655fea76b178f0336b5abca6f527c4a2264f42e2467` | Success |
| 99741659 | Allow mock swap adapter | `0x926d953ee298be45d2366dfdf710cf2d17f7a0ac3ecffbe69a4ff64f5461ec1e` | Success |
| 99741665 | Allow deployer as test fee source | `0xaa2b212e6cb7295aeb8794e7f1d000c5b805bb9c09acb3d20e6503e65694d592` | Success |
| 99741670 | Fund test AMM reserve | `0x6d8f138f4fc6cbebb441cb4d6fa9f2893dd9cdd64d152a90585a12ad0f9c1417` | Success |
| 99741676 | Fund test loan reserve | `0xc4942bc62a383d09072d3dc1d4200d5ebe3650d600754ac2397ccf0d923c8b0b` | Success |

The raw Foundry broadcast receipts are retained locally under
`broadcast/DeployTestnet.s.sol/46630/run-latest.json`. They are excluded from version control because
Foundry may place sensitive signing metadata in adjacent cache files.

## Public test flow

The same actor executed the following Robinhood testnet (`46630`) operations on 2026-08-12. Every
receipt returned status `1`.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99744679 | Free mint Deskfolk #1 and #2 | `0x1b3f4b00d70ff7563d7f295341b8f7f1b1816e66a725c715b5bfc4ee732ed924` | Success |
| 99744701 | Approve DESK activation burns | `0xcd7611461ec0fcaab69bf1c3ef79206c380a58e94e0bce8eeb1157bf8d8ca89f` | Success |
| 99744706 | Activate #1 with SGOV | `0x1339b97f5f10ec145f352ec9f655b25db3ed1a621a38ff2f691d98437b8d4dc8` | Success |
| 99744728 | Activate #2 with QQQ | `0x1329a2362cb58448a7868b3d3c672a97577e955572c6c1fe3e485b3495138f44` | Success |
| 99744735 | Mint 1,000 mock USD revenue | `0xae382cddda679b54da3d2e4ea90360d108be316e8097bea697965428e2516a78` | Success |
| 99744758 | Approve mock USD router input | `0x16807a5b4474828e534aa943fc9fbdc1cd9fe50175e715adde76556d13c67761` | Success |
| 99744780 | Route mock revenue 60/25/7/3/5 | `0xca91c58dc2afc93132d7a4136f903179a76ae0035ec5753344304056a25b46b5` | Success |
| 99744786 | Seed mock SGOV adapter liquidity | `0x4b1c453bd00c30895da97824599a9eea17aa11a36341ea884e8c4991a754e17f` | Success |
| 99744799 | Seed mock QQQ adapter liquidity | `0x3d78f380e9e32f3a47217ec185f362cf5b04429d49007d45eb7b1c03f5735752` | Success |
| 99744819 | Publish mock SGOV quote | `0x8a8ae2fcb3cc1317920ea3bdfea2397c37486e9c32c89041ab553e3fec415d68` | Success |
| 99744830 | Publish mock QQQ quote | `0x569ddf15896c0fa359845520ee952f34c5adf879e46ea990e80b730fcb596cfb` | Success |
| 99744846 | Harvest 300 mock SGOV | `0xa9b142b78c06c5df827e75aa874d9879d6e5377d5de5a4de6a825edc79de30a1` | Success |
| 99744867 | Harvest 300 mock QQQ | `0x56d8d3da2c2fd63f01132c04997bb0de42310af0a7727f8fec8bd8e784416a6a` | Success |
| 99744890 | Claim 300 mock SGOV for #1 | `0x40abd87a246775728c6d80b399f10add2c2e306d51a42786151964c923696050` | Success |
| 99744914 | Approve #1 to DeskAMM | `0x37471e475957ac89cf37a9034ac89518447828aea658d0ed33989d6ef5a16e34` | Success |
| 99744929 | Sell #1 for 14,400 DESK net | `0x241d459bb5df3243327b49b59c8847e54c7b453b41149b2c574752178891d286` | Success |
| 99744934 | Approve DESK for specific AMM buy | `0x8a33553e59fa788c8ef1e9937664b69a404fb81416ee72615e3530502477f3be` | Success |
| 99744955 | Buy #1 specifically for 16,200 DESK | `0x92fa85722df92ed727e9b5a2f8f727f0c4f6de647867fa5289d2cab64caa2413` | Success |
| 99744979 | Approve #1 to staking | `0xe52e9a8974e647d599c03d59b3ce33bdc36171b04525b48a96aace867abf3dc6` | Success |
| 99744987 | Stake #1, retaining ETF beneficiary | `0x71b4d9adb9be615e9a77573f77b9fd9cc3648822c38fd2abec1b7fd0b4a8fc91` | Success |
| 99744995 | Approve #2 as loan collateral | `0xbaad76cf6c928d60e42f1fb1f30193ab926ae1af47cd3959af450288621f4409` | Success |
| 99745013 | Borrow 7,500 DESK against #2 | `0xbe4a866665dc421c3ec02f124851ea70bccf0934237e1ae89dbe6bbf9998cc3e` | Success |
| 99745036 | Approve DESK loan repayment | `0x5fb75d7fc50096f8e5959dab8da0051fad5f558c3f4abe151b689e1203157a79` | Success |
| 99745054 | Repay #2 loan and recover collateral | `0x581b7f4e68d5616787e6421fab0a924f6036a64d3ec3a56ab9d1d00902faea47` | Success |

## Second deployment (superseded)

The first deployment exposed two test-only economic defects during the public flow: no-staker fee
allocation could become stranded, and liquidation transferred collateral without recovering loan
principal. The second deployment fixed those issues with a temporary 2% liquidation purchase
discount and sampled random AMM inventory; the later alternate-wallet analysis superseded it.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99746937 | Deploy corrected DESKToken | `0xb57814a04ee176bca6522f630efb98f74f40567d19665b89c9c7127060f929cb` | Success |
| 99746946 | Deploy corrected DeskfolkNFT | `0x9375d7ee50ef28d052ba9731c7e743a99b3632b7ae1c0cd04fb01d8640702b34` | Success |
| 99746956 | Deploy corrected ownership registry | `0x589f2fad1e8d9375ed0cb0d189bf8aafbc0f77ce8a58faaef606337b716869d2` | Success |
| 99746971 | Deploy corrected mandate registry | `0x3b12914534e9ea38ef6a38b90abc4559416dd5eea1d52f9a209178ffb515d6f0` | Success |
| 99746995 | Deploy corrected Mock USD | `0xe0673144b9be1b36c0dbae1f728781acbe79d4d53756393dc6302fce5870348f` | Success |
| 99747006 | Deploy corrected Mock SGOV | `0x1243b6c8c026c69df748bfbd87b4637a1acc832d75e3aec1587ec38cc507e342` | Success |
| 99747032 | Deploy corrected Mock SPY | `0x0341a6173bed2a8f2cd1b46ad816edfab6b70d0210e1c56b75cb917bea8f513a` | Success |
| 99747042 | Deploy corrected Mock QQQ | `0x46ac4abaa39c93d54ab626232e473f66a6bf19688bb1e081cc40a3c2439db9b9` | Success |
| 99747062 | Deploy corrected Mock SOXX | `0x11d74c8d1a379525bc5cb45dafc1760b3932563402861c0601ff075b19c7126f` | Success |
| 99747066 | Deploy corrected Mock SLV | `0x07ead412468292407498f5c8e27e06276d89ffe7ad135e55d613035178921213` | Success |
| 99747081 | Deploy corrected ETF reward vault | `0x98ececfa7b75c0fb775dceba792dbe958cb78da1f7d4e2e3946b7c6e0c441502` | Success |
| 99747107 | Lock corrected vault registry | `0x6057fc56297e2f45efe2b269cf151fdd0c649b5cc602b6d631f875592e0e2c4b` | Success |
| 99747115 | Lock corrected mandate vault | `0xe9f6f4599c6a5de00d8140a60a52a477bdd54ace396473dbe1a36c453e867fb9` | Success |
| 99747120 | Deploy corrected renderer | `0xfe61daa6f52762c29926d8f78f34eb5396eaaffcc400809967081996527961a3` | Success |
| 99747131 | Lock corrected NFT renderer | `0xc5abc34392770cce576132f29f5958d87ff0dc8fe0fed5ef99724bb05f0d4b91` | Success |
| 99747134 | Deploy corrected staking vault | `0x45a7abfe01037383a9b75f104f1a37fb8a18b0272e5570e667cdfe3fb35e9121` | Success |
| 99747156 | Deploy corrected DeskAMM | `0x201f1b84bc2632077ed757926bb3af660bdffe14d5d99aef4945d9c29f27adf3` | Success |
| 99747178 | Deploy corrected loan vault | `0x2f7dca85f6269a7271888b91b4829e2bc887d0796da227666a1f7c2923795ad9` | Success |
| 99747200 | Deploy corrected revenue router | `0x35c05bf32614cd942da53eaebf2ec14e0cb683dd34fdfc2843668bfeca6a34c9` | Success |
| 99747217 | Deploy corrected mock adapter | `0x0b1750240480e4899b32698f9aad772e33dff9501c642f0e9c0797e25352a950` | Success |
| 99747226 | Authorize corrected staking custody | `0xdd01d24e1dd89bfe406b70a345c3cbbb68761bdde26188b58b66c2c5a096e049` | Success |
| 99747241 | Authorize corrected AMM custody | `0x230c93bfc753e50877682a326771e84af99492a4de6557f2ebc805faeb03b08f` | Success |
| 99747244 | Authorize corrected loan custody | `0xf488ec7f5022aabdd71d03b9e63a0af04fb2cbc17f29ca716e185499a7fb2683` | Success |
| 99747252 | Authorize corrected AMM accrual | `0xd3e790e44298b66e25dd06b33c7d54f2ecec06e76c5172993e8129a5cc3e7e96` | Success |
| 99747271 | Authorize corrected loan settlement | `0xbb4f4605e8acb87335339e2fc11f45f420bd1f3a933f1314df0c33a28f54b77a` | Success |
| 99747280 | Allow corrected mock adapter | `0x98e05ee47b2a18dd42860366c7effd7e2cefb00ca2238e54cbae76ed43609238` | Success |
| 99747295 | Allow corrected test fee source | `0xcc846c9a17628c28edd90382d1248c7fbdb2a4bff016ef89c516126e5667c9e4` | Success |
| 99747305 | Fund corrected AMM reserve | `0x6e055b29f48d3e5a563bd9da58013d35ec68dd2cbe1df797e31404cc6243b11f` | Success |
| 99747308 | Fund corrected loan reserve | `0xa31eb388ca44cfc83f82b26e19e0e415c3d458f3d8e2d9368f513f6905121493` | Success |

## Second validation flow (superseded)

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99748831 | Mint canonical #1 and #2 | `0x721f024826f5a3d2f74afff4c8c5d5ce1bad57ecefbdb2078ff99e6a8ac383a9` | Success |
| 99748848 | Approve canonical activation burn | `0xf54a6fc75be78eafe8b35eeeed8f041b81ae8db7fc896985a0475ca2a7d32c49` | Success |
| 99748852 | Activate canonical #1 with SGOV | `0x7f0c51ee1e07413b963883a2cfd1389119b8c51e89a06e141dd8dce0c3e0942f` | Success |
| 99748855 | Activate canonical #2 with QQQ | `0x6b30ce5c6247748775b5e76ae987abcbea33023c5f1d8e24bf1012a6bd0c91ad` | Success |
| 99748870 | Mint canonical mock USD revenue | `0x37a6837e2f77c791ccb143d23679c56702e79093b4e0fe554a9c86343510427e` | Success |
| 99748874 | Approve canonical router input | `0xdbe330a9420716b6af675938bb3f9e25837ce84705922ae6506a005c8a5ec48b` | Success |
| 99748885 | Route canonical revenue | `0xf55fd5c9a844da95e72707c8eb72402f677772b53485e7ca1dc73a848de015b3` | Success |
| 99748888 | Seed canonical mock SGOV | `0x1a8bd375bcb93e5f01ecfaa59539b05c7db1651fcc8bb9b51326536ba722e94d` | Success |
| 99748900 | Seed canonical mock QQQ | `0x0a8c1779cc830c61bc3d39b4e4c4359cb0b4d330ae80daf5b3bc68d186556ea0` | Success |
| 99748903 | Set canonical SGOV quote | `0x2581a67fc609098de18181cb3b483d504838316de3e0bb7b6863ae7563d4673f` | Success |
| 99748909 | Set canonical QQQ quote | `0x0317b3b386041429b3fd69202d96622ec376db57584e9a6547dbb54501d70e29` | Success |
| 99748913 | Harvest canonical SGOV | `0x0f99773ef8530fe796e078d07f5f886e4db9693eb510944757bda8532e0cb86b` | Success |
| 99748923 | Harvest canonical QQQ | `0xfb3bbcb374459c508ca65b47f922f5a16049eaa93dd924550a08cc8fdf93ecbb` | Success |
| 99748929 | Claim canonical SGOV | `0x0cc3aec96275c4fe82b8a21da45c0796bfb532609a417c13f37df48a32c6f835` | Success |
| 99748952 | Approve canonical #1 to AMM | `0xd2e34817c403898961fb5cc1c3690c1dc0c2212c73fb4152e22ab2ce772944fd` | Success |
| 99748975 | Sell canonical #1 | `0xbaa5e0676088b10bc38fee0c0b8986733b6984d337494ae46ce9f60fd7ccc4ad` | Success |
| 99748998 | Approve canonical AMM buy | `0x316b3cb65acec07a46ca8688fad1854d08d87e04c3c3f629307bc955848127b8` | Success |
| 99749002 | Buy canonical #1 specifically | `0x1accf6c648c9dfc0ee5d9ea39e78c862e6f09f5704066f6a254f32a73883e308` | Success |
| 99749007 | Approve canonical #1 to staking | `0x84330a41e551e897a7277fb4bab3148e4b61585ed4da7d61c89773d49a501767` | Success |
| 99749015 | Stake canonical #1 | `0x3bb43471b297299c19a8826fed15d804dd33b5767722d696023c02ba7ec469eb` | Success |
| 99749036 | Approve canonical #2 to loans | `0x004d8901b6592fa55b846baa13bed54735ef5004cadfb9db84b1572d1e4357b3` | Success |
| 99749047 | Borrow against canonical #2 | `0x18a6b88f8e926c38696d8c407688cf7ee59f642ed57cb3715573302296fdd983` | Success |
| 99749073 | Approve canonical repayment | `0x6b1a583776e1df538a5eb5887d2b7304a21a1d266f9cbd32e1aaeeffd963ecf5` | Success |
| 99749090 | Repay canonical #2 loan | `0xaf05426824fd388714bb2362200e94b442b7f9bfeca0a2f37ad9d8a998ac1eb2` | Success |

## Third deployment (superseded)

The second validation uncovered an alternate-wallet liquidation arbitrage. The canonical third
deployment sends expired collateral through DeskAMM, restores the full 7,500 DESK principal,
awards 150 DESK to the keeper, and returns the remaining 6,750 DESK equity to the borrower.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99750583 | Deploy canonical DESKToken | `0x4b5457630703fc12b8aade2f54b1fc91a1306da2c1841fd9191e5491160ab7aa` | Success |
| 99750601 | Deploy canonical DeskfolkNFT | `0xe9cfd5bc2948805715150de7ed846766a06250bd30ffed000d5c86103af2ce98` | Success |
| 99750606 | Deploy canonical ownership registry | `0x5a1b68db78e9d2d15d68520a81ef8e8d0687f7dbaa4faa2d4b5fc35c0b26f4cd` | Success |
| 99750625 | Deploy canonical mandate registry | `0x5f629f3af68615ed67ec60c7af230c1364b43a297ae8bc6a80538f2960ab28aa` | Success |
| 99750635 | Deploy canonical Mock USD | `0x70d5c6c5da1941b3a94e6e1e4233e0a86d75409e7a052c37c7366fbba71c94b3` | Success |
| 99750652 | Deploy canonical Mock SGOV | `0xceec4369162f4159642f0d6e93ec45c786369f718a61a27b0ad8687c121a51c3` | Success |
| 99750664 | Deploy canonical Mock SPY | `0x5cd7825e2f022c3f537cfc5e6dfd073ef508a317e6b8c6f845644cd3fb787b99` | Success |
| 99750670 | Deploy canonical Mock QQQ | `0x3712c7be49c3e1df7fced780324ab1e301de32c591999f00b98c1482d05347d5` | Success |
| 99750679 | Deploy canonical Mock SOXX | `0x2921b64469ef5e9068e168cbf491aa7af68cc0b2c4f04cb684df878e1966df9c` | Success |
| 99750692 | Deploy canonical Mock SLV | `0x26138080b9b852852ebb4219f8922b979882f049d4b46aa2534b209beff7e600` | Success |
| 99750709 | Deploy canonical reward vault | `0x30cad90cf18fdc7a5633d5c09e1eba4392d2baf775e9cb68df6f5b1424163589` | Success |
| 99750729 | Lock canonical vault registry | `0x6cf189f05b36c967d30c054633285b123eab34cca95a49a0a7a4c6d764bb29fb` | Success |
| 99750738 | Lock canonical mandate vault | `0xad7eda2e78118fd57090f55df050fafb63e4e7db2466bbb255d4850859e98ce2` | Success |
| 99750752 | Deploy canonical renderer | `0x96be5300cfd1f8773ded321e3d2556754d4ebddd77060b194cfcc59684171afb` | Success |
| 99750771 | Lock canonical NFT renderer | `0xc5633cd2b1cbd22ca62d8f0f45095598dbe523b8a929b64da22188b0821e12f2` | Success |
| 99750787 | Deploy canonical staking vault | `0x1f5836034d30c87aee88b1397b564b0cae89c14478899b52c58518b5f133bc06` | Success |
| 99750798 | Deploy canonical DeskAMM | `0x72178aba82b2ea4ce3cc0cc733637c9515e20bc85aa7bc2b952f82d9c06d1110` | Success |
| 99750816 | Deploy canonical loan vault | `0xdcdda44a5a362bbc88c61a4c93f4af0a74513869c8059d49a1be3af736e93dbb` | Success |
| 99750832 | Deploy canonical revenue router | `0xed6ba825604dd6ef115f9aff56d0d62d4eea29077e2c66c8e4a7d3a606332e4f` | Success |
| 99750860 | Deploy canonical mock adapter | `0x92bc086b470ef047b3d12112e694f1659eca63111972518b92aecdfbd33903ee` | Success |
| 99750882 | Authorize canonical staking custody | `0xb34fdb4c2e921caebfb7a423604b71142d3366294fed27fd80ee438a44cd6805` | Success |
| 99750892 | Authorize canonical AMM custody | `0x014f0563ce14c3a9577e490699436fdb9f3ddda84fa7a34551ccad277fcbd2a4` | Success |
| 99750908 | Authorize canonical loan custody | `0x7f5ddc8f7ca14f614081b02839d8d7308b5f74f06a44ae13ead8ae02745a28eb` | Success |
| 99750916 | Authorize canonical AMM accrual | `0xa334e071ec8f1a13b3268b344f0f482f7cae44acb448db1b96e88499249336f3` | Success |
| 99750922 | Authorize canonical loan settlement | `0xeb44d860759e314607be5d5c36fb09b33e5cd1dc4e9f2b84b4d5cdbeed92e7cb` | Success |
| 99750928 | Allow canonical mock adapter | `0x6b8a6da2fdd5758f13ab7f384218c32479eb5b7669c3d483916bab9e4eaf1666` | Success |
| 99750947 | Allow canonical test fee source | `0x516011c0df96df63930c7b991ac154b4d70c1b5ea7c9070fdc880fc41b3ea2fe` | Success |
| 99750971 | Fund canonical AMM reserve | `0xc8ee14a1ead229b44ded0b95cdabe92145d82ed9b00df8f531115475717fd801` | Success |
| 99750978 | Fund canonical loan reserve | `0x65d506e15da70e3a4e24a563d55d43ece46883d488df65a22649a47691fa29e9` | Success |

## Third-deployment public flow (superseded)

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99751909 | Mint canonical #1 and #2 | `0xc7692cb6fab4355c81f77367d142dc19a015dbf9e31c2b35c5a1fbbf2796e472` | Success |
| 99751921 | Approve activation burn | `0x8c906bf1f390bf6ac5a2386d594eb69557e565632832fa4d181a59def9b56efa` | Success |
| 99751933 | Activate #1 with SGOV | `0xb97abdb25ede1daa73bbcfa6ae57de9c5036830fa77940f801dd0db98d71a27e` | Success |
| 99751951 | Activate #2 with QQQ | `0x6098e43afcf5657fb1d41db5706171746f0817a402c602683e74a9d14320ad31` | Success |
| 99751976 | Mint mock USD revenue | `0x548cf51e0cb30437449859017346cf843434576caa6d0ebeaa1b641920a7d4b7` | Success |
| 99751982 | Approve router input | `0x9087b8c0eaa9332b012ce751185a272c4b1b095c7d1b8792aecb785971460d82` | Success |
| 99751994 | Route revenue | `0x68848bfb1a56496bac5c9f3b012012ebff9b614cc3bf758050d1049425e03a72` | Success |
| 99752013 | Seed mock SGOV | `0x5740ab8c5f58b13eee4525d398152a5f1372656d64b6afae81857f6286f9560d` | Success |
| 99752022 | Seed mock QQQ | `0x5540617074d8155556f579e628979abf77448a030329db65c5718380dea32d9c` | Success |
| 99752035 | Set SGOV quote | `0x106caa9ace4dae59b8cbcc1d90c31ab26094fc1da1abf8ec026377029b8b49c3` | Success |
| 99752045 | Set QQQ quote | `0x6841ea3c96950e0b831239e5b2a909e595978bc952c71222bf8395c3f1fbcacc` | Success |
| 99752059 | Harvest SGOV | `0x2dfb80546b8a871c665d184cf4ab81bb36995061e09f6c1a4e83602b730c0f47` | Success |
| 99752062 | Harvest QQQ | `0x8c3f10d99e378175cb8f756762a445322c95e473f5daa0c3a4718fdcc2604033` | Success |
| 99752072 | Claim SGOV | `0xa742d0e043a975055820a6806e500b42a5996418c97ddc28f96eb04b9b910eaa` | Success |
| 99752083 | Approve #1 to AMM | `0x313c2874afd2e72210943bd1f3da4fb624beaab4be5f5b8d21ab8a47b91e63a6` | Success |
| 99752103 | Sell #1 | `0xfbfa5080a8bc9f4b31be0b9c7bcfa6845194156d7ee3b814ad2701b04fadacb4` | Success |
| 99752121 | Approve AMM buy | `0x1ab4e5fb6d908b93fd1e67ff195ef8c1fe0e1dd7ac209498dc8e66df98bb89d9` | Success |
| 99752126 | Buy #1 specifically | `0x2f65e7ae15d436ee08e17415d660b7f7e65e54679c60dfeafef75b43a3b48bc5` | Success |
| 99752137 | Approve #1 to staking | `0xb77d1dda1c39e2c35282e124477b7726e8340be5270a99f29fd3c0716dfa9ac7` | Success |
| 99752159 | Stake #1 | `0x3b3a5b0e06fcb4acdb9684b889eb595aa6a8b07421f91b582e3b9ab28eefe4d4` | Success |
| 99752182 | Approve #2 to loans | `0xd442417bb560c62888b9f06c1988072081688d2fd52fda90a0f5ee1d41626712` | Success |
| 99752198 | Borrow against #2 | `0xddcfc4cb55effee2edc2ebc9565456b92b538bb641beb93e25172b1eb791265d` | Success |
| 99752206 | Approve repayment | `0x833d9676fc1de0110100d482e42b8ac4bf855815610a6ea91d8d9488985d5364` | Success |
| 99752230 | Repay #2 loan | `0x5f6b9008be0d34865ab088b4b278d995d792e9c0df3b92b9b68e3bed4562ddd6` | Success |

## Security-hardened deployment (superseded)

This deployment includes atomic ETF population snapshots, one-way AMM opening, prepaid delayed
random purchases, delayed NFT seed finalization, received-balance reward accounting and custody-
scoped module permissions. The preceding deployment is superseded. The public RPC under-estimated
Arbitrum L1 intrinsic gas; a 500% broadcast estimate multiplier was required. Failed estimates sent
no transaction. One self-send was used to confirm the RPC's real L1-inclusive gas requirement.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99775604 | Diagnose public-RPC L1 gas with zero-value self-send | `0x136e47dc553222d34029502fbe72029bbda2afdbf38c6e4fe49186848d5a7291` | Success |
| 99776166 | Deploy DESKToken | `0x7d4d20241d42deb3a3c6f7c0ca3fe93186d93f88090c29272327dbf0bd123819` | Success |
| 99776175 | Deploy DeskfolkNFT | `0xa4db69e3657f110123732cc828d33d9998bcd34d72675c31386a0d8b434c6703` | Success |
| 99776188 | Deploy ownership registry | `0x184c00c351983afee1f4fd0744a5fea43ec620f26050ea5b21a5468c547ff20d` | Success |
| 99776214 | Deploy mandate registry | `0x6618840242797d64587b6bf69a529f3f1192bc7dd8d39aad4a9301cd4cf4de53` | Success |
| 99776226 | Deploy Mock USD | `0xb1612e2ef5abf4e61cf02831481c28330efd0a5767d3e8f3379cb980a724f68f` | Success |
| 99776239 | Deploy Mock SGOV | `0xa587173022b8284ac49e7625a0981b4124df615846ce9d8c913c1f6af7729af5` | Success |
| 99776248 | Deploy Mock SPY | `0xc35ded23651de3f70f79eede64fbdc1adf29cc772f4073a9e0eb977ed2f55094` | Success |
| 99776259 | Deploy Mock QQQ | `0x7e1e88f2ef706e51de9676d54295e83f336d786b3cb7476438897dd59751c52a` | Success |
| 99776278 | Deploy Mock SOXX | `0xf012b8e0e473b36de153721632e492da3e6bff376ab35e52dff1834f971f41ac` | Success |
| 99776302 | Deploy Mock SLV | `0x8ee95769893fd7c67d6ed2525f6c67cc88573d7b56951ef127d9ec116f389743` | Success |
| 99776320 | Deploy ETF reward vault | `0x1eb1ea4b6b0afb47d9aae6ef63db2e7796c9c44bd7d3d06844e86f3fd02655f4` | Success |
| 99776328 | Lock vault registry | `0xc81366cb0a10df364c5cdea87cb837ba1c01ae55af30924bac151e34fb32840e` | Success |
| 99776331 | Lock mandate vault | `0x1ec82fbe4e0dfd0dfd89f6f3b17f22295d7f9c0f8688c08d6d2545d255285955` | Success |
| 99776358 | Deploy renderer | `0x1356cd6c63e04566d7d62898c034c8d3d9078702db17aa432d354f24c883894a` | Success |
| 99776380 | Lock NFT renderer | `0xdb434cff6620d9fe60a55772342ec6772e5f0162f57c69638604f34df904dc1b` | Success |
| 99776393 | Deploy staking vault | `0xe1af3617b3be28071f615d4d2d92e59eade072e27fea7ce97a275dc42aa73ffa` | Success |
| 99776401 | Deploy DeskAMM | `0x741b609524c366fecbe46bf186475d1b630d51b1b92304cab5ac55bdb2ad5eb6` | Success |
| 99776406 | Deploy loan vault | `0xa070a15a8079d6bd169be1b3116b6cd66ff8b07322ed84bc39961c14a9d2209c` | Success |
| 99776420 | Deploy revenue router | `0x8219f64950cb833093c7b41ead22b12506424c86a3f02800164806bd25314e45` | Success |
| 99776431 | Deploy mock adapter | `0x2e3174d76026997669e2e4ff9e06dbe60794f3ea09811f900a235349acc374f0` | Success |
| 99776437 | Authorize staking custody | `0xa3416ad2ae8a6bc484d4d5c5162f2f28b9bd0a21bfb155d4722c509d4adc56c1` | Success |
| 99776441 | Authorize AMM custody | `0xdca8dde30991e9e382041fdeb684501da4b3f54961c21ef998ca09af118ee3c2` | Success |
| 99776449 | Authorize loan custody | `0x06d87f72b1993d4b954c2e0103269137756d616e06e495def6bce921e2be07be` | Success |
| 99776451 | Authorize AMM accrual | `0x65661bb0e6dbad4c67fba1c82fdf2aac55392981f7b04f117209663302cd349d` | Success |
| 99776458 | Authorize loan settlement | `0x67cb4c6f8222b1c8c1143fc555e403569c5e6c048838602d3eac200418d5f423` | Success |
| 99776463 | Allow mock adapter | `0xd1fe91225d2bcd844aed77c09527dc07b0120ae03bb3c0814bc9db62500f7fd9` | Success |
| 99776486 | Allow test fee source | `0x206e9717874da0121c8719bdfecd560d24f4ad574c1f61e7336c5c545055597d` | Success |
| 99776495 | Fund AMM reserve | `0x14e2d4e6a667da85559b00cf9a7c2c2c4a93f8687e555c337361342fd57a3229` | Success |
| 99776510 | Fund loan reserve | `0x682202eca30147954b3d296e652303d613e712c122681af97628d34594e11394` | Success |

## Security-hardened public flow (superseded)

The flow was deliberately split across two broadcasts so NFT art seeds were finalized only after
their reveal block. Every receipt below has status `1`.

| Block | Operation | Transaction hash | Result |
| ---: | --- | --- | --- |
| 99778449 | Mint #1 and #2 for 0.0011 ETH | `0xa692899c5ec3da30b477145dfee6a155b432f2baa714c8fcc14550129bfc452c` | Success |
| 99778476 | Approve activation burn | `0xbcc1713f4cdbeadd53e466605559061901674ed9186fd41e422898ed1c2e2ab1` | Success |
| 99778488 | Activate #1 with SGOV | `0x10cb0b91f9542de3ead863453786b52bd75b02d448787f7be336a8c63c2f5cc8` | Success |
| 99778495 | Activate #2 with QQQ | `0x0143b534b39af847f41df55ae8004bda19dd361bb339ef7c451a1ca9edae6759` | Success |
| 99778505 | Mint 1,000 mock USD revenue | `0x1a738af7fba789f51c60558a5a085f99cee761addc28c564686d9b8f54c7c5f4` | Success |
| 99778533 | Approve router input | `0xfa62193ddc5824808722db0601c66c2e8a84b8ee4313c173aebed79ba8563c78` | Success |
| 99778557 | Route revenue | `0x63b6fb2b9b988431271e7999346c1223829247c8622dab546ae6b973f33a501a` | Success |
| 99778570 | Seed mock SGOV liquidity | `0x2851a946f3caa795c8d43a673d833d3230792420c99dbd3227c83ac4773a8f39` | Success |
| 99778583 | Seed mock QQQ liquidity | `0x185ed4963c61e5abcbf9ba48559c8ab1985649750c8e78ac013ef9ecdcc678f9` | Success |
| 99778607 | Set SGOV mock rate | `0x9851e65fe53ce0ae6befecf9a37881ff991c18da8436ddf3ea4bb9d6eae164c2` | Success |
| 99778630 | Set QQQ mock rate | `0xd758c7f2eda690b6be4040eb4e08d637e38a767c29640197790a040414a74ecb` | Success |
| 99778646 | Atomically harvest all five lanes | `0x070aef9885bf0264ec57dfdf3fb0db113de07e66731806e7e0a981c91010588c` | Success |
| 99778883 | Finalize #1 art seed | `0xd683f19c5b5b13051076b3167265160ebc0684a84398f53729803b8f9fc00b9a` | Success |
| 99778892 | Finalize #2 art seed | `0x34cd465cdafde40d93297fa425564c689383dc0fea0afca454f74b2daeef7343` | Success |
| 99778912 | Claim #1 SGOV | `0x945586597c1e3984cb4d8f7814cf727abbc0be80c88716de5dc652fcaace4d11` | Success |
| 99778930 | Approve #1 to AMM | `0x8eb380660f6c3eb2e7273af05caf56d144d4c9a709708ab936f6c625fac6e9f7` | Success |
| 99778950 | Sell #1 to AMM | `0x8111ae100050629d2ff53c657d11f3f576fc8a2eefdf8d17751fce5a0f7d4058` | Success |
| 99778958 | Approve specific AMM buy | `0x0460c0bfc3c9a0eff7e4a9cf4cf2b51d9166119cf2aea855f9225149d7153e66` | Success |
| 99778969 | Buy #1 specifically | `0x8c4a94d14b94f49be6cebdccabb32c09a51ba5e697a95e7732165cd9b9221638` | Success |
| 99778980 | Approve #1 to staking | `0xa9211c40d9b94204d88a122721cb776589be6b9ae18cb2450a7d70d00b737c72` | Success |
| 99778991 | Stake #1 | `0xa7755328ef296035e78d5b0e4853beafb0a0e0c493ce1b32129e5881255ea53e` | Success |
| 99779007 | Approve #2 to loan vault | `0x31708e5e047f4a688a5ea76750fa07b93dc1abccb53f9a4e03860e4a7a8b38bb` | Success |
| 99779016 | Borrow against #2 | `0xaa0c9f8b08416a71781a2587df315f6ec68bb80cd25e4000457098f30bfbc092` | Success |
| 99779033 | Approve loan repayment | `0xcdc517eded8c246afc40bb7634a8748e2914a31ff48ea109e3562299358113a1` | Success |
| 99779056 | Repay #2 loan | `0xdde933b0218034c7f42a4b9d20417e49e20c1cb76c4117ce4f363a1b69dd9f63` | Success |
