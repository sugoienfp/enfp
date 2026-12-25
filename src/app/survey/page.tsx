"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { SURVEY_DISCLAIMER } from "@/lib/survey";

interface Survey {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  status: string;
  kind?: string;
}

export default function SurveyListPage() {
  const [surveys, setSurveys] = useState<Survey[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data } = await supabase
        .from("surveys")
        .select("*")
        .order("created_at", { ascending: true });
      setSurveys((data ?? []) as Survey[]);
      setLoading(false);
    })();
  }, []);

  if (loading) return <p>読み込み中…</p>;

  const open = surveys.filter((s) => s.status === "open");
  const archived = surveys.filter((s) => s.status !== "open");
  const renderCard = (s: Survey) => (
          <div key={s.id} className="card">
            <div>
              <strong>{s.title}</strong>
              {s.status !== "open" && <span className="badge">受付終了</span>}
            </div>
            {s.description && <p className="note">{s.description}</p>}
            <div>
              {s.status === "open" && (
                <Link href={`/survey/${s.slug}`}>回答する</Link>
              )}
              {"　"}
              <Link href={`/survey/${s.slug}/results`}>
                {s.kind === "form" || s.kind === "country" ? "集計を見る" : "ランキングを見る"}
              </Link>
            </div>
          </div>
  );
  return (
    <div>
      <h1>アンケート</h1>
      {open.length === 0 ? (
        <p>現在実施中のアンケートはありません。</p>
      ) : (
        open.map(renderCard)
      )}
      {archived.length > 0 && (
        <>
          <h2>アーカイブ</h2>
          {archived.map(renderCard)}
        </>
      )}
      <p className="note">{SURVEY_DISCLAIMER}</p>
    </div>
  );
}
