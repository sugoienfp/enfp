import type { Metadata } from "next";
import type { ReactNode } from "react";
export const metadata: Metadata = {
  title: "やりたいことリスト",
  description: "みんなの「やりたいこと」を集める場所。登録なしで追加・反応できます。",
};
export default function YaritaiLayout({ children }: { children: ReactNode }) {
  return <>{children}</>;
}
