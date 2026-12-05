"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";

const TABS = [
  { href: "/", label: "ホーム" },
  { href: "/survey", label: "アンケート" },
  { href: "/news", label: "ニュース" },
  { href: "/request", label: "追加リクエスト" },
  { href: "/mypage", label: "マイページ" },
];

export default function BottomNav() {
  const pathname = usePathname();
  const [loggedIn, setLoggedIn] = useState(false);

  useEffect(() => {
    const supabase = getSupabase();
    supabase.auth.getSession().then(({ data }) => {
      setLoggedIn(!!data.session);
    });
    const { data: listener } = supabase.auth.onAuthStateChange((_e, session) => {
      setLoggedIn(!!session);
    });
    return () => listener.subscription.unsubscribe();
  }, []);

  return (
    <>
      <header className="site-header">
        <Link href="/" className="site-title">
          性格分析ドットコム
        </Link>
        <span className="site-header-auth">
          {loggedIn ? (
            <Link href="/mypage">ログイン中</Link>
          ) : (
            <Link href="/login">ログイン</Link>
          )}
        </span>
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
