"use client";
import { useState } from "react";
import { parseEther } from "viem";
import { contracts, nftAbi } from "../contracts";
import { Page, Stats, TokenField, TxButton } from "../ui";

export default function MintPage() {
  const [quantity, setQuantity] = useState(1);
  const [token, setToken] = useState("1");
  return <Page eyebrow="PUBLIC MINT" title="Pick up a key to the office." intro="Each wallet can mint two Deskfolk. Mint fees go directly to the testnet deployer; the NFT contract retains no ETH. Artwork is finalized permissionlessly after the next block, preventing trait rerolls.">
    <section className="workArea"><Stats items={[["4,444", "MAX SUPPLY"], ["2", "PER WALLET"], ["0.00055 ETH", "EACH"]]} /><div className="quantity"><button onClick={() => setQuantity(1)} className={quantity === 1 ? "selected" : ""}>ONE</button><button onClick={() => setQuantity(2)} className={quantity === 2 ? "selected" : ""}>TWO</button></div><div className="buttonRow"><TxButton label={`MINT ${quantity} DESKFOLK`} request={{ address: contracts.nft, abi: nftAbi, functionName: "mint", args: [BigInt(quantity)], value: parseEther((0.00055 * quantity).toString()) }} /><TokenField value={token} onChange={setToken} /><TxButton label="FINALIZE ART" request={{ address: contracts.nft, abi: nftAbi, functionName: "finalizeSeed", args: [BigInt(token || 0)] }} /></div></section>
  </Page>;
}
