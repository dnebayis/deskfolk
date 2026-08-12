import { contracts, deploymentReady } from "../contracts";
import { Page } from "../ui";

const explorer = "https://explorer.testnet.chain.robinhood.com/address/";
const coreAddresses = [
  ["DESK token", contracts.desk], ["Deskfolk NFT", contracts.nft],
  ["Beneficial owner registry", contracts.ownership], ["Mandate registry", contracts.mandates],
  ["ETF reward vault", "0xC68Ef08b695D440Ac5378307DFA69250Dfcc2749"],
  ["Onchain renderer", "0xD4F80D3B77B18Ae785FF5abf1b52668945051fCe"],
  ["Revenue router", "0xA7f4C267A7B38F30744E06c73376fd7107f7b8f0"],
  ["Desk AMM", contracts.amm], ["Staking vault", contracts.staking], ["Loan vault", contracts.loans],
] as const;
const mockAddresses = [
  ["Mock USD", "0x00CC8e42275F67872C543fa20d78c655722a3a6a"],
  ["Mock SGOV", "0xd32D240B55b98F1B533230a9d63710609Dd7A32E"],
  ["Mock SPY", "0x6f704a9C574b6C8028594C895dD568956043a894"],
  ["Mock QQQ", "0x58eE8e49283B4af58f53C9eA40C96A164aa6cD39"],
  ["Mock SOXX", "0x21Ba93ff2c40405B0833CA900D0297aB96663A92"],
  ["Mock SLV", "0xBEC197687F9bA9880b255CfebaE6daCEB0828f10"],
  ["Mock swap adapter", "0x8dCE9068399055371B0d1Eb9A49536E69a0502bb"],
] as const;

export default function DocsPage() {
  return <Page eyebrow="DOCUMENTATION" title="How Deskfolk works." intro="A complete testnet guide: what each action does, where value moves, which delays apply and which contracts are canonical.">
    <article className="docsBody">
      <nav className="docsIndex" aria-label="Documentation sections"><a href="#start">Start</a><a href="#art">Art reveal</a><a href="#activate">Activation</a><a href="#revenue">Revenue</a><a href="#market">AMM</a><a href="#staking">Staking</a><a href="#loans">Loans</a><a href="#contracts">Contracts</a></nav>

      <section id="start"><h2>Start here</h2><ol><li>Connect a wallet on Robinhood Chain testnet, chain ID 46630.</li><li>Mint 1 or 2 Deskfolk at 0.00055 testnet ETH each.</li><li>Wait until the reveal block has passed, then press REVEAL ART on each pending portrait.</li><li>Select the portrait on /activate, approve 22,500 DESK, then choose and activate a mandate.</li><li>Use /portfolio for ETF claims and rebalancing. Use /anvil for sales, purchases, staking and loans.</li></ol><p>Testnet DESK and mock ETF tokens have no financial value. The current collection is unaudited and mainnet writes are not authorized.</p></section>

      <section id="art"><h2>Mint and art reveal</h2><p>Supply is capped at 4,444. Each address can mint at most two across the collection lifetime. The exact mint fee is forwarded immediately to the immutable mint recipient; the NFT contract does not retain ETH.</p><p>Minting deliberately does not know the final portrait. It stores a future reveal block for the new token. Once that block has passed, REVEAL ART calls <code>finalizeSeed(tokenId)</code>, mixes that historical block hash with the token ID and contract address, and permanently stores the resulting seed. The renderer then produces the 32×32 portrait and named traits entirely onchain. Finalization is permissionless: the holder does not need to be the caller, and repeating it cannot reroll the art.</p><p>If the reveal waits more than 256 blocks and the block hash is unavailable, the contract uses a deterministic fallback. Before finalization the gallery shows ART PENDING because <code>tokenURI</code> intentionally reverts.</p></section>

      <section id="activate"><h2>DESK and activation</h2><p>DESK has a fixed 1,000,000,000 supply, 18 decimals, permit support and public burn functions. It has no transfer tax and no future mint function. Testnet reserves begin with 1,500,000 DESK in the AMM and 500,000 DESK in the loan vault.</p><p>Activation is permanent and can happen only once per NFT. The beneficial owner approves and burns exactly 22,500 DESK, then selects SGOV, SPY, QQQ, SOXX or SLV. This adds the NFT to that lane’s active population at the current reward index; it cannot claim rewards created before activation.</p><p>After 30 days, an active and unsuspended NFT may change mandate. Rebalancing first settles its old lane, burns 5,625 DESK, moves it to the new lane at the current index and restarts the 30-day cooldown. Choosing the same mandate is rejected.</p></section>

      <section id="revenue"><h2>Revenue routing and ETF claims</h2><p>Only allowlisted Deskfolk fee sources can send revenue into the router. It does not tax every DESK transfer. Each routed amount is conserved with this split:</p><div className="docTable"><p><b>60%</b><span>ETF purchases for active Deskfolk</span></p><p><b>25%</b><span>Creator/team treasury</span></p><p><b>7%</b><span>DESK buyback for AMM reserve</span></p><p><b>3%</b><span>DESK buyback for loan reserve</span></p><p><b>5%</b><span>Operations, automation and insurance reserve</span></p></div><p>If no Deskfolk is accruing when revenue arrives, the 60% ETF share goes to operations instead of becoming a backlog that a future activator could capture.</p><p>ETF execution is permissionless after a minimum balance and 24-hour interval. All populated lanes are purchased and indexed atomically from one active-population snapshot. The immutable slippage ceiling is 2%; quotes older than 15 minutes are rejected. A claim sends the actual lane token to the current beneficial owner. On this testnet those assets are mocks, not real tokenized ETFs.</p></section>

      <section id="market"><h2>Desk AMM</h2><p>Only activated NFTs can be sold. The AMM opens once its DESK reserve reaches 1,500,000 and remains logically open, while every payout still checks reserve solvency. Before custody, pending ETF rewards settle to the seller. Inventory stops ETF accrual and resumes at the current lane index when purchased.</p><div className="docTable"><p><b>Sell</b><span>15,000 gross · 600 fee · 14,400 DESK to seller</span></p><p><b>Random buy</b><span>15,600 DESK prepaid · future-block selection · two transactions</span></p><p><b>Specific buy</b><span>16,200 DESK total · chosen inventory portrait</span></p></div><p>A random request reserves one inventory slot as soon as payment is taken. After its selection block passes, anyone may finalize it; the NFT goes to the original buyer and the finalizer receives 10 DESK. Specific purchases cannot consume inventory already reserved for paid random requests.</p><p>AMM fees send 70% to stakers, 20% back to the AMM reserve and 10% to the creator. The random finalizer reward comes from the AMM-retained share.</p></section>

      <section id="staking"><h2>Staking</h2><p>Staking transfers the NFT into the staking vault while the depositor remains its beneficial owner for ETF accrual and claims. Each staked NFT participates in 70% of AMM fees and loan income through indexed DESK rewards. Fees received while no NFT is staked remain unallocated until a valid distribution state exists.</p><p>Exiting has two steps: START EXIT records the request, then WITHDRAW becomes available after 24 hours. Emergency pauses do not block existing reward claims or completed withdrawals.</p></section>

      <section id="loans"><h2>Loans and liquidation</h2><p>An activated NFT held directly by its beneficial owner can secure a fixed 7,500 DESK loan for 7, 14 or 30 days. APR is 15%, the origination fee is 0.5%, and repayment remains available while paused. The borrower keeps ETF accrual while the loan is healthy.</p><p>After maturity plus the three-day grace period, anyone may liquidate. Pending ETF rewards settle before custody changes. The collateral is sold into Desk AMM for 14,400 DESK: 7,500 restores principal, 150 DESK rewards the keeper and 6,750 DESK residual equity is credited to the borrower. Liquidation requires an active, solvent AMM path.</p><p>Loan interest is split 70% to stakers, 20% to the loan reserve and 10% to the creator.</p></section>

      <section><h2>Beneficial ownership and custody</h2><p>The NFT owner is normally the beneficial owner. When staking, AMM or loan custody begins, the BeneficialOwnerRegistry records the authorized module and beneficiary. This prevents the custodian contract from claiming holder rewards and prevents the same NFT from being counted twice. AMM inventory is the exception: its ETF accrual is suspended until purchase.</p></section>

      <section id="contracts"><h2>{deploymentReady ? "Canonical testnet contracts" : "Frontend configuration incomplete"}</h2>{deploymentReady ? <><div className="addresses">{coreAddresses.map(([name, address]) => <a href={`${explorer}${address}`} target="_blank" rel="noreferrer" key={name}><span>{name}</span><code>{address}</code></a>)}</div><h2>Test-only integrations</h2><div className="addresses">{mockAddresses.map(([name, address]) => <a href={`${explorer}${address}`} target="_blank" rel="noreferrer" key={name}><span>{name}</span><code>{address}</code></a>)}</div></> : <p className="notice">One or more required Vercel environment addresses are missing. Transaction controls remain disabled until the canonical configuration is restored.</p>}</section>

      <section><h2>Important limitations</h2><ul><li>Mock ETF balances do not prove that a regulated mainnet asset can be held, transferred, bought or redeemed by these contracts.</li><li>DESK price, NFT price, ETF performance and reserve solvency can all move independently.</li><li>Paused market actions, stale quotes, halted assets, insufficient reserves or unavailable liquidity can delay operations.</li><li>Mainnet requires an independent audit, legal review, canonical Robinhood asset verification, Safe/timelock administration and explicit approval.</li></ul><p className="notice">TESTNET ONLY · UNAUDITED · NOT INVESTMENT ADVICE · TOKENIZED SECURITIES MAY REQUIRE ELIGIBILITY OR KYC.</p></section>
    </article>
  </Page>;
}
