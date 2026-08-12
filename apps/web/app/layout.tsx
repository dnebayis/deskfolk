import type { Metadata } from "next";
import "@rainbow-me/rainbowkit/styles.css";
import "@fontsource/press-start-2p";
import "./globals.css";
import { Providers } from "./providers";
import { SiteHeader } from "./ui";

export const metadata: Metadata = {
  title: "Deskfolk — Onchain Fund Managers",
  description: "4,444 pixel fund managers with tokenized ETF mandates on Robinhood Chain.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body><Providers><SiteHeader />{children}</Providers></body>
    </html>
  );
}
