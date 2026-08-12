"use client";
import { useCallback, useState } from "react";
import { parseEther } from "viem";
import { contracts, nftAbi } from "../contracts";
import { DeskfolkPicker } from "../deskfolk-picker";
import { Page, Stats, TxButton } from "../ui";

export default function MintPage() {
  const [quantity, setQuantity] = useState(1);
  const [token, setToken] = useState("");
  const [galleryVersion, setGalleryVersion] = useState(0);
  const selectToken = useCallback((value: string) => setToken(value), []);
  return <Page eyebrow="PUBLIC MINT" title="Pick up a key to the office." intro="Mint one or two Deskfolk, then reveal each portrait after a later block. Your wallet gallery refreshes from onchain ownership and lets you select portraits directly.">
    <section className="workArea">
      <Stats items={[["4,444", "MAX SUPPLY"], ["2", "PER WALLET"], ["0.00055 ETH", "EACH"]]} />
      <div className="quantity"><button onClick={() => setQuantity(1)} className={quantity === 1 ? "selected" : ""}>1</button><button onClick={() => setQuantity(2)} className={quantity === 2 ? "selected" : ""}>2</button></div>
      <div className="buttonRow"><TxButton label={`MINT ${quantity} DESKFOLK`} onConfirmed={() => setGalleryVersion((value) => value + 1)} request={{ address: contracts.nft, abi: nftAbi, functionName: "mint", args: [BigInt(quantity)], value: parseEther((0.00055 * quantity).toString()) }} /></div>
      <DeskfolkPicker value={token} onChange={selectToken} refreshKey={galleryVersion} title="Minted to this wallet" />
      <div className="actionGroup"><h3>Why reveal art?</h3><p>Mint fixes ownership and supply first. After a later block, REVEAL ART uses that block’s hash to lock the portrait traits forever. This prevents free rerolls and anyone may finalize it.</p></div>
    </section>
  </Page>;
}
