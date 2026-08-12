"use client";
import { useCallback, useState } from "react";
import { parseEther } from "viem";
import { contracts, erc20Abi, mandateAbi } from "../contracts";
import { DeskfolkPicker } from "../deskfolk-picker";
import { MandatePicker, Page, TxButton } from "../ui";

export default function ActivatePage() {
  const [token, setToken] = useState(""); const [lane, setLane] = useState(0); const tokenId = BigInt(token || 0);
  const selectToken = useCallback((value: string) => setToken(value), []);
  return <Page eyebrow="ACTIVATION" title="Give the portrait a mandate." intro="Choose one of your portraits below. Activation permanently burns 22,500 DESK and starts its selected ETF lane.">
    <section className="workArea"><DeskfolkPicker value={token} onChange={selectToken} /><MandatePicker value={lane} onChange={setLane} /><div className="buttonRow"><TxButton enabled={Boolean(token)} label="1 · APPROVE DESK" request={{ address: contracts.desk, abi: erc20Abi, functionName: "approve", args: [contracts.mandates, parseEther("22500")] }} /><TxButton enabled={Boolean(token)} label="2 · ACTIVATE SELECTED" request={{ address: contracts.mandates, abi: mandateAbi, functionName: "activate", args: [tokenId, lane] }} /></div></section>
  </Page>;
}
