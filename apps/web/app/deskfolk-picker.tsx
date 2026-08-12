"use client";

import { useEffect, useMemo, useState } from "react";
import { parseAbiItem, type Address } from "viem";
import { useAccount, usePublicClient } from "wagmi";
import { contracts, nftAbi, ownershipAbi } from "./contracts";
import { TxButton } from "./ui";

const deploymentBlock = 99_901_674n;
const transferEvent = parseAbiItem(
  "event Transfer(address indexed from, address indexed to, uint256 indexed tokenId)",
);

type Attribute = { trait_type: string; value: string };
type DeskfolkItem = {
  id: bigint;
  image?: string;
  attributes: Attribute[];
  pending: boolean;
  location: "WALLET" | "STAKED" | "LOAN" | "AMM";
};

function decodeMetadata(uri: string): { image?: string; attributes?: Attribute[] } {
  const prefix = "data:application/json;base64,";
  if (!uri.startsWith(prefix)) return {};
  return JSON.parse(atob(uri.slice(prefix.length))) as {
    image?: string;
    attributes?: Attribute[];
  };
}

function sameAddress(left?: string, right?: string) {
  return Boolean(left && right && left.toLowerCase() === right.toLowerCase());
}

export function DeskfolkPicker({
  value,
  onChange,
  mode = "wallet",
  title = "Your Deskfolk",
  refreshKey = 0,
}: {
  value: string;
  onChange: (value: string) => void;
  mode?: "wallet" | "amm";
  title?: string;
  refreshKey?: number;
}) {
  const { address } = useAccount();
  const client = usePublicClient();
  const [items, setItems] = useState<DeskfolkItem[]>([]);
  const [loading, setLoading] = useState(false);
  const [failed, setFailed] = useState(false);
  const [manualRefresh, setManualRefresh] = useState(0);
  const target = mode === "amm" ? contracts.amm : address;

  useEffect(() => {
    let cancelled = false;
    if (!client || !target || target === "0x0000000000000000000000000000000000000000") {
      setItems([]);
      return;
    }

    async function load() {
      setLoading(true);
      setFailed(false);
      try {
        const latest = await client!.getBlockNumber();
        const logs = [];
        for (let from = deploymentBlock; from <= latest; from += 2_000n) {
          const to = from + 1_999n > latest ? latest : from + 1_999n;
          const chunk = await client!.getLogs({
            address: contracts.nft,
            event: transferEvent,
            args: { to: target as Address },
            fromBlock: from,
            toBlock: to,
          });
          logs.push(...chunk);
        }
        const ids = [...new Set(logs.map((log) => log.args.tokenId).filter((id): id is bigint => id !== undefined))];
        const resolved = await Promise.all(ids.map(async (id): Promise<DeskfolkItem | null> => {
          const [owner, beneficiary, custodian] = await Promise.all([
            client!.readContract({ address: contracts.nft, abi: nftAbi, functionName: "ownerOf", args: [id] }),
            client!.readContract({ address: contracts.ownership, abi: ownershipAbi, functionName: "beneficialOwner", args: [id] }),
            client!.readContract({ address: contracts.ownership, abi: ownershipAbi, functionName: "custodianOf", args: [id] }),
          ]);
          const eligible = mode === "amm"
            ? sameAddress(owner, contracts.amm)
            : sameAddress(owner, address) || sameAddress(beneficiary, address);
          if (!eligible) return null;

          let metadata: { image?: string; attributes?: Attribute[] } = {};
          let pending = false;
          try {
            const uri = await client!.readContract({ address: contracts.nft, abi: nftAbi, functionName: "tokenURI", args: [id] });
            metadata = decodeMetadata(uri);
          } catch {
            pending = true;
          }

          const location = sameAddress(custodian, contracts.staking)
            ? "STAKED"
            : sameAddress(custodian, contracts.loans)
              ? "LOAN"
              : sameAddress(owner, contracts.amm)
                ? "AMM"
                : "WALLET";
          return { id, image: metadata.image, attributes: metadata.attributes ?? [], pending, location };
        }));
        if (!cancelled) {
          const next = resolved.filter((item): item is DeskfolkItem => item !== null).sort((a, b) => Number(a.id - b.id));
          setItems(next);
          if (next.length && !next.some((item) => item.id.toString() === value)) onChange(next[0].id.toString());
        }
      } catch {
        if (!cancelled) setFailed(true);
      } finally {
        if (!cancelled) setLoading(false);
      }
    }
    void load();
    return () => { cancelled = true; };
  }, [address, client, manualRefresh, mode, onChange, refreshKey, target, value]);

  const emptyText = useMemo(() => {
    if (mode === "wallet" && !address) return "Connect your wallet to load your Deskfolk.";
    if (loading) return "Reading Deskfolk from Robinhood testnet…";
    if (failed) return "The NFT list could not be loaded. Check the RPC connection and try again.";
    return mode === "amm" ? "The Desk AMM has no NFT inventory." : "No Deskfolk found in this wallet.";
  }, [address, failed, loading, mode]);

  return <section className="deskfolkShelf" aria-label={title}>
    <div className="shelfHead"><h2>{title}</h2><span>{items.length} FOUND · <button onClick={() => setManualRefresh((value) => value + 1)}>REFRESH</button></span></div>
    {items.length === 0 ? <p className="shelfEmpty">{emptyText}</p> : <div className="deskfolkGrid">
      {items.map((item) => {
        const selected = value === item.id.toString();
        return <article className={`deskfolkItem${selected ? " selected" : ""}`} key={item.id.toString()}>
          <button className="deskfolkSelect" onClick={() => onChange(item.id.toString())} aria-pressed={selected}>
            {item.image ? <img src={item.image} alt={`Deskfolk ${item.id}`} /> : <div className="artPending" aria-label="Artwork waiting for finalization"><i /><i /><i /><i /></div>}
            <span className="deskfolkLine"><strong>#{item.id.toString()}</strong><em>{item.pending ? "ART PENDING" : item.location}</em></span>
            {!item.pending && <span className="traitLine">{item.attributes.slice(0, 3).map((trait) => trait.value).join(" · ")}</span>}
          </button>
          {item.pending && mode === "wallet" && <div className="finalizeRow"><TxButton label="REVEAL ART" onConfirmed={() => setManualRefresh((value) => value + 1)} request={{ address: contracts.nft, abi: nftAbi, functionName: "finalizeSeed", args: [item.id] }} /></div>}
        </article>;
      })}
    </div>}
  </section>;
}
