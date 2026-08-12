"use client";
import { useCallback, useState } from "react";
import { parseEther } from "viem";
import { contracts, erc20Abi, mandateAbi } from "../contracts";
import { DeskfolkPicker } from "../deskfolk-picker";
import { MandatePicker, Page, TxButton } from "../ui";

export default function PortfolioPage() {
  const [token, setToken] = useState(""); const [lane, setLane] = useState(1); const tokenId = BigInt(token || 0);
  const selectToken = useCallback((value: string) => setToken(value), []);
  return <Page eyebrow="PORTFOLIO" title="Claim or move the mandate." intro="Wallet and custodial positions appear together. Select a portrait to claim its ETF or prepare a mandate change.">
    <section className="workArea"><DeskfolkPicker value={token} onChange={selectToken} /><MandatePicker value={lane} onChange={setLane} /><div className="ruleRows"><p><span>Claim</span><b>No custody fee</b></p><p><span>Rebalance lock</span><b>30 days</b></p><p><span>Rebalance burn</span><b>5,625 DESK</b></p></div><div className="buttonRow"><TxButton enabled={Boolean(token)} label="CLAIM SELECTED ETF" request={{ address: contracts.mandates, abi: mandateAbi, functionName: "claim", args: [tokenId] }} /><TxButton enabled={Boolean(token)} label="APPROVE REBALANCE" request={{ address: contracts.desk, abi: erc20Abi, functionName: "approve", args: [contracts.mandates, parseEther("5625")] }} /><TxButton enabled={Boolean(token)} label="CHANGE SELECTED MANDATE" request={{ address: contracts.mandates, abi: mandateAbi, functionName: "rebalance", args: [tokenId, lane] }} /></div></section>
  </Page>;
}
