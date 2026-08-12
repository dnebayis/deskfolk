import type { Metadata } from "next";
import "@rainbow-me/rainbowkit/styles.css";
import "@fontsource/press-start-2p";
import "./globals.css";
import { Providers } from "./providers";
import { SiteHeader } from "./ui";
import { Analytics } from "@vercel/analytics/next";

export const metadata: Metadata = {
  metadataBase: new URL("https://deskfolk.vercel.app"),
  title: "Deskfolk — Onchain Fund Managers",
  description: "4,444 pixel fund managers with tokenized ETF mandates on Robinhood Chain.",
  applicationName: "Deskfolk",
  icons: { icon: "/icon.svg" },
  alternates: { canonical: "/home" },
  openGraph: {
    title: "Deskfolk — Onchain Fund Managers",
    description: "4,444 pixel fund managers with tokenized ETF mandates on Robinhood Chain.",
    url: "/home",
    siteName: "Deskfolk",
    type: "website",
  },
  robots: { index: true, follow: true },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>
        <Providers>
          <SiteHeader />
          {children}
        </Providers>
        <Analytics />
      </body>
    </html>
  );
}
