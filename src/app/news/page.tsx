"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { NEWS_LINKS } from "@/lib/newsLinks";
import { getSupabase } from "@/lib/supabase";

// ニュース（お知らせ・リンク集＋アンケート）
// 静的リンクは src/lib/newsLinks.ts の NEWS_LINKS、アンケートは DB から取得する。
interface Survey {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  status: string;
}

export default function NewsPage() {
  const [surveys, setSurveys] = useState<Survey[]>([]);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data } = await supabase
        .from("surveys")
        .select("*")
        .order("created_at", { ascending: true });
      setSurveys((data ?? []) as Survey[]);
    })();
  }, []);

  return (
    <div>
      <h1>ニュース</h1>
      <p className="note">お知らせ・アンケートなどのリンク集です。</p>

      {NEWS_LINKS.map((link, i) => (
        <div key={i}>
          {link.heading && <div className="news-heading">{link.heading}</div>}
          <div className="card">
            {link.url ? (
              <a href={link.url} target="_blank" rel="noopener noreferrer">
                {link.title}
              </a>
            ) : (
              <div>
                <strong>{link.title}</strong>
              </div>
            )}
            {link.body &&
              link.body.split("\n").map((line, j) => <div key={j}>{line}</div>)}
            {link.links &&
              link.links.map((l) => (
                <div key={l.url}>
                  <a href={l.url} target="_blank" rel="noopener noreferrer">
                    {l.label}
                  </a>
                </div>
              ))}
            {link.note && <p className="note">{link.note}</p>}
          </div>
        </div>
      ))}

      {surveys.map((s) => (
        <div key={s.id}>
          <div className="news-heading yellow">アンケート：{s.title}</div>
          <div className="card">
            {s.description && <p className="note">{s.description}</p>}
            <div>
              {s.status === "open" ? (
                <Link href={`/survey/${s.slug}`}>回答する</Link>
              ) : (
                <span className="badge">受付終了</span>
              )}
              {"　"}
              <Link href={`/survey/${s.slug}/results`}>ランキングを見る</Link>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}
