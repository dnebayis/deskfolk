import { contracts, deploymentReady } from "../contracts";
import { Page } from "../ui";

const explorer = "https://explorer.testnet.chain.robinhood.com/address/";
export default function DocsPage() {
  const addresses = [["DESK token", contracts.desk], ["Deskfolk NFT", contracts.nft], ["Mandate registry", contracts.mandates], ["Desk AMM", contracts.amm], ["Staking vault", contracts.staking], ["Loan vault", contracts.loans]] as const;
  return <Page eyebrow="DOCUMENTATION" title="The complete mechanism." intro="These are the testnet rules implemented by the contracts. Mock ETF tokens have no financial value; mainnet asset addresses remain intentionally unset.">
    <article className="docsBody"><h2>Mint and activate</h2><p>Supply is capped at 4,444 and each wallet can mint two. A mint costs 0.00055 ETH and is forwarded directly to the deployer. Artwork is finalized permissionlessly from the next block, after payment and supply are committed, preventing free trait rerolls. Activation is one-time: the owner burns 22,500 DESK and selects SGOV, SPY, QQQ, SOXX or SLV.</p>
    <h2>Revenue and ETF claims</h2><p>Only Deskfolk-controlled creator and LP revenue enters the router. It splits 60% to ETF purchases, 25% to the team, 7% to AMM buybacks, 3% to loan buybacks and 5% to operations. All five ETF lanes are purchased and indexed atomically from one active-population snapshot. Revenue received with no eligible NFT goes to operations. Each active NFT then claims the actual ETF token through its lane index.</p>
    <h2>Rebalancing</h2><p>After 30 days, the beneficial owner may burn 5,625 DESK to change lanes. The old lane is settled first. The new lane starts at its current index, so historical rewards cannot be captured.</p>
    <h2>Anvil market</h2><p>Only activated NFTs can enter. The AMM opens once at a 1,500,000 DESK reserve and stays open while each payout remains solvent. Sellers receive 14,400 DESK. Random purchases commit 15,600 DESK before a future-block selection that anyone may finalize; specific purchases cost 16,200 DESK immediately. Inventory stops ETF accrual and resumes at the current index after sale.</p>
    <h2>Staking and loans</h2><p>Stakers retain ETF beneficial ownership and share 70% of AMM fees and loan income. Withdrawal requires a 24-hour cooldown. Active NFTs can borrow 7,500 DESK for 7, 14 or 30 days at 15% APR, with a 0.5% origination fee and three-day grace period. Liquidation sells collateral into the AMM, restores principal, pays a 150 DESK keeper incentive and returns residual equity to the borrower.</p>
    <h2>{deploymentReady ? "Canonical testnet contracts" : "Testnet deployment pending"}</h2>
    {deploymentReady ? <div className="addresses">{addresses.map(([name, address]) => <a href={`${explorer}${address}`} target="_blank" rel="noreferrer" key={name}><span>{name}</span><code>{address}</code></a>)}</div> : <p className="notice">The previous testnet suite is historical. Transaction controls stay disabled until the corrected contracts are redeployed and verified.</p>}
    <p className="notice">TESTNET ONLY · UNAUDITED · TOKENIZED SECURITIES MAY REQUIRE ELIGIBILITY AND KYC ON MAINNET.</p></article>
  </Page>;
}
