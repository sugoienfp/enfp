import type { Metadata, Viewport } from "next";
import type { ReactNode } from "react";
import BottomNav from "@/components/BottomNav";
import "./globals.css";

export const metadata: Metadata = {
  title: "性格分析ドットコム",
  description:
    "この世のありとあらゆる森羅万象を性格分析するサイト。MBTI（4軸）とエニアグラムのウィングで、みんなの投票によりタイプを集計します。",
  openGraph: {
    title: "性格分析ドットコム",
    description:
      "この世のありとあらゆる森羅万象を性格分析するサイト。MBTI（4軸）とエニアグラムのウィングで、みんなの投票によりタイプを集計します。",
    url: "https://enfp-puce.vercel.app",
    siteName: "性格分析ドットコム",
    locale: "ja_JP",
    type: "website",
  },
  twitter: {
    card: "summary",
    title: "性格分析ドットコム",
    description:
      "この世のありとあらゆる森羅万象を性格分析するサイト。MBTI（4軸）とエニアグラムのウィングで、みんなの投票によりタイプを集計します。",
  },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="ja">
      <body>
        <BottomNav />
        <main className="container">{children}</main>
      </body>
    </html>
  );
}
