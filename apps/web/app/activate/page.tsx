"use client";
import { useState } from "react";
import { parseEther } from "viem";
import { contracts, erc20Abi, mandateAbi } from "../contracts";
import { MandatePicker, Page, TokenField, TxButton } from "../ui";

export default function ActivatePage() {
  const [token, setToken] = useState("1"); const [lane, setLane] = useState(0); const tokenId = BigInt(token || 0);
  return <Page eyebrow="ACTIVATION" title="Give the portrait a mandate." intro="Activation permanently burns 22,500 DESK. The selected lane determines which ETF asset the portrait accrues from that point forward.">
    <section className="workArea"><TokenField value={token} onChange={setToken} /><MandatePicker value={lane} onChange={setLane} /><div className="buttonRow"><TxButton label="1 · APPROVE DESK" request={{ address: contracts.desk, abi: erc20Abi, functionName: "approve", args: [contracts.mandates, parseEther("22500")] }} /><TxButton label="2 · ACTIVATE" request={{ address: contracts.mandates, abi: mandateAbi, functionName: "activate", args: [tokenId, lane] }} /></div></section>
  </Page>;
}
