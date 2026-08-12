"use client";
import { useCallback, useState } from "react";
import { parseEther } from "viem";
import { contracts, erc20Abi, mandateAbi } from "../contracts";
import { DeskfolkPicker } from "../deskfolk-picker";
import { MandatePicker, Page, TxSequenceButton } from "../ui";

export default function ActivatePage() {
  const [token, setToken] = useState(""); const [lane, setLane] = useState(0); const tokenId = BigInt(token || 0);
  const selectToken = useCallback((value: string) => setToken(value), []);
  return <Page eyebrow="ACTIVATION" title="Give the portrait a mandate." intro="Choose one of your portraits below. Activation permanently burns 22,500 DESK and starts its selected ETF lane.">
    <section className="workArea"><DeskfolkPicker value={token} onChange={selectToken} /><MandatePicker value={lane} onChange={setLane} /><div className="buttonRow"><TxSequenceButton enabled={Boolean(token)} label="APPROVE + ACTIVATE SELECTED" requests={[{ address: contracts.desk, abi: erc20Abi, functionName: "approve", args: [contracts.mandates, parseEther("22500")] }, { address: contracts.mandates, abi: mandateAbi, functionName: "activate", args: [tokenId, lane] }]} /></div></section>
  </Page>;
}
