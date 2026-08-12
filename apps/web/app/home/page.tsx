import Link from "next/link";
import { ManagerPortrait, Page, Stats } from "../ui";

export default function HomePage() {
  return <Page eyebrow="ONCHAIN FUND MANAGERS" title="A desk that holds more than a picture." intro="Mint a portrait, burn DESK to choose an ETF mandate, then claim, trade, stake or borrow through one shared accounting system.">
    <section className="homeGrid"><div><Stats items={[["4,444", "PORTRAITS"], ["0.00055", "ETH / MINT"], ["22,500", "DESK / ACTIVATE"]]} /><div className="buttonRow"><Link className="action" href="/mint">OPEN MINT</Link><Link className="quietAction" href="/docs">HOW IT WORKS</Link></div></div><div className="portraitFrame"><ManagerPortrait /><p>HANDCRAFTED · 32 × 32 · ONCHAIN SVG</p></div></section>
    <section className="plainRows"><p><b>01</b><span>Choose one of five tokenized ETF mandates.</span></p><p><b>02</b><span>Creator revenue buys assets for active portraits.</span></p><p><b>03</b><span>The NFT carries claim accounting through transfers and custody.</span></p></section>
  </Page>;
}
