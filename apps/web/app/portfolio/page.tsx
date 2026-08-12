"use client";
import { useState } from "react";
import { parseEther } from "viem";
import { contracts, erc20Abi, mandateAbi } from "../contracts";
import { MandatePicker, Page, TokenField, TxButton } from "../ui";

export default function PortfolioPage() {
  const [token, setToken] = useState("1"); const [lane, setLane] = useState(1); const tokenId = BigInt(token || 0);
  return <Page eyebrow="PORTFOLIO" title="Claim or move the mandate." intro="Claims pay the ETF token directly to the beneficial owner. Rebalancing settles the old lane, burns 5,625 DESK and starts the new lane at its current index after a 30-day lock.">
    <section className="workArea"><TokenField value={token} onChange={setToken} /><MandatePicker value={lane} onChange={setLane} /><div className="ruleRows"><p><span>Claim</span><b>No custody fee</b></p><p><span>Rebalance lock</span><b>30 days</b></p><p><span>Rebalance burn</span><b>5,625 DESK</b></p></div><div className="buttonRow"><TxButton label="CLAIM ETF" request={{ address: contracts.mandates, abi: mandateAbi, functionName: "claim", args: [tokenId] }} /><TxButton label="APPROVE REBALANCE" request={{ address: contracts.desk, abi: erc20Abi, functionName: "approve", args: [contracts.mandates, parseEther("5625")] }} /><TxButton label="CHANGE MANDATE" request={{ address: contracts.mandates, abi: mandateAbi, functionName: "rebalance", args: [tokenId, lane] }} /></div></section>
  </Page>;
}
