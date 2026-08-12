"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { ConnectButton } from "@rainbow-me/rainbowkit";
import { useEffect, useRef, useState, type ReactNode } from "react";
import { useAccount, usePublicClient, useWaitForTransactionReceipt, useWriteContract } from "wagmi";
import { deploymentReady } from "./contracts";

const links = [
  ["/home", "Home"], ["/mint", "Mint"], ["/activate", "Activate"],
  ["/portfolio", "Portfolio"], ["/anvil", "Anvil"], ["/docs", "Docs"],
] as const;

export const mandates = [
  { symbol: "SGOV", name: "Short Treasury", color: "#879b89" },
  { symbol: "SPY", name: "Broad Market", color: "#7f93a3" },
  { symbol: "QQQ", name: "Growth", color: "#9588a0" },
  { symbol: "SOXX", name: "Semiconductors", color: "#aa846c" },
  { symbol: "SLV", name: "Silver", color: "#a9adb2" },
] as const;

export function SiteHeader() {
  const pathname = usePathname();
  const [dark, setDark] = useState(false);
  useEffect(() => {
    const saved = localStorage.getItem("deskfolk-theme");
    const next = saved === "dark" || (!saved && matchMedia("(prefers-color-scheme: dark)").matches);
    setDark(next);
    document.documentElement.dataset.theme = next ? "dark" : "light";
  }, []);
  const toggle = () => {
    const next = !dark;
    setDark(next);
    document.documentElement.dataset.theme = next ? "dark" : "light";
    localStorage.setItem("deskfolk-theme", next ? "dark" : "light");
  };
  return <header className="siteHeader">
    <Link href="/home" className="wordmark">DESKFOLK</Link>
    <nav>{links.map(([href, label]) => <Link className={pathname === href ? "active" : ""} href={href} key={href}>{label}</Link>)}</nav>
    <div className="headerTools"><button className="themeToggle" onClick={toggle} aria-label="Toggle color mode">{dark ? "DAY" : "NIGHT"}</button><ConnectButton accountStatus="avatar" chainStatus="icon" showBalance={false} /></div>
  </header>;
}

export function Page({ eyebrow, title, intro, children }: { eyebrow: string; title: string; intro: string; children: ReactNode }) {
  return <main className="page"><section className="pageHead"><p className="eyebrow">{eyebrow}</p><h1>{title}</h1><p className="intro">{intro}</p></section>{children}<footer>DESKFOLK · ROBINHOOD TESTNET 46630 · MAINNET NOT AUTHORIZED</footer></main>;
}

export type Request = { address: `0x${string}`; abi: readonly unknown[]; functionName: string; args?: readonly unknown[]; value?: bigint };
export function TxButton({ label, request, enabled = true, onConfirmed }: { label: string; request: Request; enabled?: boolean; onConfirmed?: () => void }) {
  const { isConnected, chainId } = useAccount();
  const { data: hash, error, isPending, writeContract } = useWriteContract();
  const receipt = useWaitForTransactionReceipt({ hash });
  const notifiedHash = useRef<string | undefined>(undefined);
  useEffect(() => {
    if (receipt.isSuccess && hash && notifiedHash.current !== hash) {
      notifiedHash.current = hash;
      onConfirmed?.();
    }
  }, [hash, onConfirmed, receipt.isSuccess]);
  const disabled = !enabled || !deploymentReady || !isConnected || chainId !== 46_630 || isPending || receipt.isLoading;
  const text = !deploymentReady ? "DEPLOYMENT PENDING" : error ? "TRY AGAIN" : receipt.isSuccess ? "CONFIRMED" : receipt.isLoading ? "CONFIRMING" : isPending ? "CHECK WALLET" : label;
  const message = error?.message.split("\n")[0].replace("An unknown RPC error occurred.", "The transaction was rejected or failed.");
  return <span className="txControl"><button className="action" disabled={disabled} onClick={() => writeContract(request as never)}>{text}</button>{message && <small title={error?.message}>{message}</small>}</span>;
}

export function TxSequenceButton({ label, requests, enabled = true, onConfirmed }: { label: string; requests: readonly Request[]; enabled?: boolean; onConfirmed?: () => void }) {
  const { isConnected, chainId } = useAccount();
  const client = usePublicClient();
  const { writeContractAsync } = useWriteContract();
  const [running, setRunning] = useState(false);
  const [step, setStep] = useState(0);
  const [status, setStatus] = useState<"idle" | "wallet" | "confirming" | "confirmed" | "error">("idle");
  const [message, setMessage] = useState<string>();
  const disabled = !enabled || !deploymentReady || !isConnected || chainId !== 46_630 || !client || running;
  const text = !deploymentReady
    ? "DEPLOYMENT PENDING"
    : status === "error"
      ? "TRY AGAIN"
      : status === "confirmed"
        ? "CONFIRMED"
        : status === "wallet"
          ? `${step + 1}/${requests.length} · CHECK WALLET`
          : status === "confirming"
            ? `${step + 1}/${requests.length} · CONFIRMING`
            : label;

  async function run() {
    if (!client || running) return;
    setRunning(true);
    setMessage(undefined);
    try {
      for (let index = 0; index < requests.length; index++) {
        setStep(index);
        setStatus("wallet");
        const hash = await writeContractAsync(requests[index] as never);
        setStatus("confirming");
        const receipt = await client.waitForTransactionReceipt({ hash });
        if (receipt.status !== "success") throw new Error(`Transaction ${index + 1} reverted.`);
      }
      setStatus("confirmed");
      onConfirmed?.();
    } catch (error) {
      const detail = error instanceof Error ? error.message : "The transaction was rejected or failed.";
      setMessage(detail.split("\n")[0].replace("An unknown RPC error occurred.", "The transaction was rejected or failed."));
      setStatus("error");
    } finally {
      setRunning(false);
    }
  }

  return <span className="txControl"><button className="action" disabled={disabled} onClick={run}>{text}</button>{message && <small title={message}>{message}</small>}</span>;
}

export function TokenField({ value, onChange }: { value: string; onChange: (value: string) => void }) {
  return <label className="field"><span>Deskfolk ID</span><input aria-label="Deskfolk ID" inputMode="numeric" value={value} onChange={(e) => onChange(e.target.value.replace(/\D/g, ""))} /></label>;
}

export function MandatePicker({ value, onChange }: { value: number; onChange: (value: number) => void }) {
  return <div className="mandates">{mandates.map((item, index) => <button key={item.symbol} onClick={() => onChange(index)} className={value === index ? "selected" : ""}><i style={{ background: item.color }} /><strong>{item.symbol}</strong><span>{item.name}</span></button>)}</div>;
}

export function ManagerPortrait() {
  return <svg className="portrait" viewBox="0 0 32 32" shapeRendering="crispEdges" aria-label="Pixel fund manager portrait">
    <rect width="32" height="32" fill="#d8d2c3"/><rect y="4" width="32" height="1" fill="#bab3a4"/>
    <rect x="1" y="7" width="9" height="9" fill="#353a38"/><rect x="2" y="8" width="7" height="6" fill="#7e9283"/>
    <path d="M2 13h2v-2h2v1h2" fill="none" stroke="#d8d2c3"/>
    <rect x="22" y="6" width="9" height="10" fill="#353a38"/><rect x="23" y="7" width="7" height="7" fill="#878f9b"/>
    <rect x="11" y="7" width="10" height="13" fill="#c98f65"/><rect x="10" y="10" width="2" height="7" fill="#c98f65"/><rect x="20" y="10" width="2" height="7" fill="#c98f65"/>
    <rect x="10" y="6" width="12" height="4" fill="#33231e"/><rect x="10" y="9" width="2" height="4" fill="#33231e"/><rect x="20" y="9" width="2" height="4" fill="#33231e"/>
    <rect x="11" y="12" width="4" height="3" fill="#292c2b"/><rect x="17" y="12" width="4" height="3" fill="#292c2b"/><rect x="15" y="13" width="2" height="1" fill="#292c2b"/>
    <rect x="12" y="13" width="2" height="1" fill="#eee8dc"/><rect x="18" y="13" width="2" height="1" fill="#eee8dc"/>
    <rect x="15" y="16" width="2" height="1" fill="#986247"/><rect x="14" y="18" width="5" height="1" fill="#713f37"/><rect x="18" y="17" width="1" height="1" fill="#713f37"/>
    <rect x="13" y="20" width="6" height="3" fill="#c98f65"/><rect x="8" y="23" width="16" height="9" fill="#4c453d"/><rect x="6" y="26" width="4" height="6" fill="#4c453d"/><rect x="22" y="26" width="4" height="6" fill="#4c453d"/>
    <path d="M12 23h4l-3 5zM20 23h-4l3 5z" fill="#eee8dc"/><rect x="15" y="25" width="2" height="5" fill="#9a7057"/>
    <rect y="29" width="32" height="3" fill="#705945"/>
  </svg>;
}

export function Stats({ items }: { items: Array<[string, string]> }) {
  return <div className="stats">{items.map(([value, label]) => <div key={label}><strong>{value}</strong><span>{label}</span></div>)}</div>;
}
