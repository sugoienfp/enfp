import type { Metadata, Viewport } from "next";
import type { ReactNode } from "react";
import BottomNav from "@/components/BottomNav";
import "./globals.css";

export const metadata: Metadata = {
  title: "性格分析ドットコム",
  description:
    "物・動物などを対象に、MBTI（4軸）とエニアグラムのウィングでタイプを投票・集計するサイトです。",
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
