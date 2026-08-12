"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { connectorsForWallets, RainbowKitProvider, lightTheme, darkTheme } from "@rainbow-me/rainbowkit";
import { injectedWallet } from "@rainbow-me/rainbowkit/wallets";
import { createConfig, http, WagmiProvider } from "wagmi";
import { useState } from "react";

export const robinhoodTestnet = {
  id: 46_630,
  name: "Robinhood Chain Testnet",
  nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 },
  rpcUrls: { default: { http: [process.env.NEXT_PUBLIC_RPC_URL || "https://rpc.testnet.chain.robinhood.com"] } },
  blockExplorers: { default: { name: "Robinhood Explorer", url: "https://explorer.testnet.chain.robinhood.com" } },
  testnet: true,
} as const;

const connectors = connectorsForWallets([{ groupName: "Browser", wallets: [injectedWallet] }], {
  appName: "Deskfolk",
  projectId: process.env.NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID || "deskfolk-robinhood-testnet",
});

const config = createConfig({
  chains: [robinhoodTestnet],
  connectors,
  transports: { [robinhoodTestnet.id]: http(process.env.NEXT_PUBLIC_RPC_URL) },
  ssr: true,
});

export function Providers({ children }: { children: React.ReactNode }) {
  const [queryClient] = useState(() => new QueryClient());
  return <WagmiProvider config={config}><QueryClientProvider client={queryClient}><RainbowKitProvider theme={{ lightMode: lightTheme({ accentColor: "#3f4b46", borderRadius: "none" }), darkMode: darkTheme({ accentColor: "#d7d0c0", borderRadius: "none" }) }}>{children}</RainbowKitProvider></QueryClientProvider></WagmiProvider>;
}
