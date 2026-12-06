"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

const TABS = [
  { href: "/", label: "ホーム" },
  { href: "/news", label: "ニュース" },
  { href: "/request", label: "追加リクエスト" },
];

export default function BottomNav() {
  const pathname = usePathname();

  return (
    <>
      <header className="site-header">
        <div>
          <Link href="/" className="site-title">
            性格分析ドットコム
          </Link>
          <div className="site-tagline">
            この世のありとあらゆる人・物・概念をみんなの投票で性格分析するサイト
          </div>
        </div>
      </header>
      <nav className="bottom-nav" aria-label="メインメニュー">
        {TABS.map((tab) => {
          const active =
            tab.href === "/" ? pathname === "/" : pathname.startsWith(tab.href);
          return (
            <Link
              key={tab.href}
              href={tab.href}
              className={active ? "bottom-nav-item active" : "bottom-nav-item"}
            >
              {tab.label}
            </Link>
          );
        })}
      </nav>
    </>
  );
}
