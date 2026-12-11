"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import {
  computeSubjectType,
  displaySubjectName,
  ENNEAGRAM_NUMBERS,
  GOJUON_ROWS,
  gojuonIndex,
  MBTI_TYPES,
  timeIndex,
} from "@/lib/constants";
import { surveyDeadlineLabel, surveyIsOpen } from "@/lib/survey";
import type { Category, Subject } from "@/lib/types";

interface Survey {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  status: string;
  ends_at: string | null;
}

export default function HomePage() {
  const [surveys, setSurveys] = useState<Survey[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [subjects, setSubjects] = useState<Subject[]>([]);
  const [typeMap, setTypeMap] = useState<
    Map<number, { type: string; wing: string | null }>
  >(new Map());
  const [selectedCategory, setSelectedCategory] = useState<number | null>(null);
  const [selectedRow, setSelectedRow] = useState<string | null>(null);
  const [query, setQuery] = useState("");
  const [fMbti, setFMbti] = useState("");
  const [fEnnea, setFEnnea] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const [catRes, subRes, surveyRes, axisRes, wingRes] = await Promise.all([
        supabase.from("categories").select("*").order("sort_order"),
        supabase.from("subjects").select("*").order("name"),
        supabase.from("surveys").select("*").order("created_at", { ascending: true }),
        supabase.from("votes_mbti_axis").select("subject_id, axis, choice"),
        supabase.from("votes_wing").select("subject_id, wing"),
      ]);
      setSurveys((surveyRes.data ?? []) as Survey[]);
      if (catRes.error || subRes.error) {
        setError(
          catRes.error?.message ?? subRes.error?.message ?? "読み込みに失敗しました"
        );
      } else {
        setCategories(catRes.data ?? []);
        setSubjects(subRes.data ?? []);
        // 投票から各対象の現在のタイプ（最多の組み合わせ）を組み立てる
        const axisBySubject = new Map<number, { axis: string; choice: string }[]>();
        for (const v of axisRes.data ?? []) {
          const arr = axisBySubject.get(v.subject_id) ?? [];
          arr.push({ axis: v.axis, choice: v.choice });
          axisBySubject.set(v.subject_id, arr);
        }
        const wingBySubject = new Map<number, { wing: string }[]>();
        for (const v of wingRes.data ?? []) {
          const arr = wingBySubject.get(v.subject_id) ?? [];
          arr.push({ wing: v.wing });
          wingBySubject.set(v.subject_id, arr);
        }
        const map = new Map<number, { type: string; wing: string | null }>();
        for (const s of subRes.data ?? []) {
          map.set(
            s.id,
            computeSubjectType(
              axisBySubject.get(s.id) ?? [],
              wingBySubject.get(s.id) ?? []
            )
          );
        }
        setTypeMap(map);
      }
      setLoading(false);
    })();
  }, []);

  const selectedCategoryName = useMemo(
    () => categories.find((c) => c.id === selectedCategory)?.name ?? null,
    [categories, selectedCategory]
  );
  const isMoji = selectedCategoryName === "文字";

  const visible = useMemo(() => {
    let list = subjects;
    if (selectedCategory !== null) {
      list = list.filter((s) => s.category_id === selectedCategory);
    }
    if (isMoji && selectedRow) {
      const row = GOJUON_ROWS.find((r) => r.label === selectedRow);
      if (row) {
        list = list.filter((s) => row.kana.includes(s.name.charAt(0)));
      }
    }
    if (query.trim()) {
      const q = query.trim();
      list = list.filter(
        (s) => s.name.includes(q) || (s.tags ?? []).some((t) => t.includes(q))
      );
    }
    // タイプからの逆引き（現在の最多タイプ／ウィングで絞る。両方指定でMBTI×エニアグラム）
    if (fMbti) {
      list = list.filter((s) => typeMap.get(s.id)?.type === fMbti);
    }
    if (fEnnea) {
      list = list.filter((s) =>
        (typeMap.get(s.id)?.wing ?? "").startsWith(fEnnea)
      );
    }
    // 文字カテゴリーは50音順、数字カテゴリーは数値順、時刻カテゴリーは時刻順、それ以外は名前順
    return [...list].sort((a, b) => {
      const catA = categories.find((c) => c.id === a.category_id)?.name;
      const catB = categories.find((c) => c.id === b.category_id)?.name;
      if (catA === "文字" && catB === "文字") {
        return gojuonIndex(a.name) - gojuonIndex(b.name);
      }
      if (catA === "数字" && catB === "数字") {
        return Number(a.name) - Number(b.name);
      }
      if (catA === "時刻" && catB === "時刻") {
        return timeIndex(a.name) - timeIndex(b.name);
      }
      return a.name.localeCompare(b.name, "ja", { numeric: true });
    });
  }, [subjects, categories, selectedCategory, selectedRow, isMoji, query, fMbti, fEnnea, typeMap]);

  return (
    <div>
      {surveys.map((s) => (
        <div key={s.id} className="survey-frame">
          <div className="news-heading yellow">アンケート：{s.title}</div>
          <div className="card">
            {s.description && <p className="note">{s.description}</p>}
            {surveyDeadlineLabel(s) && (
              <p className="note">{surveyDeadlineLabel(s)}</p>
            )}
            <div>
              {surveyIsOpen(s) ? (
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

      <h1>対象一覧</h1>
      <p className="note">
        この世のありとあらゆる森羅万象を、みんなの投票で性格分析するサイトです。
        表示されているタイプは投票にもとづく推測であり、その対象の公式な診断結果ではありません。
      </p>

      <input
        type="text"
        placeholder="名前・タグで検索"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
        aria-label="検索"
      />

      <div className="type-filter-row">
        <div>
          <label htmlFor="f-mbti">MBTIから逆引き</label>
          <select
            id="f-mbti"
            value={fMbti}
            onChange={(e) => setFMbti(e.target.value)}
          >
            <option value="">すべて</option>
            {MBTI_TYPES.map((t) => (
              <option key={t} value={t}>
                {t}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label htmlFor="f-ennea">エニアグラムから逆引き</label>
          <select
            id="f-ennea"
            value={fEnnea}
            onChange={(e) => setFEnnea(e.target.value)}
          >
            <option value="">すべて</option>
            {ENNEAGRAM_NUMBERS.map((n) => (
              <option key={n} value={String(n)}>
                {n}
              </option>
            ))}
          </select>
        </div>
      </div>
      {(fMbti || fEnnea) && (
        <p className="note">
          {[fMbti, fEnnea ? `エニアグラム${fEnnea}` : ""]
            .filter(Boolean)
            .join(" × ")}
          の対象：{visible.length}件（現在の最多タイプで絞り込み中）
        </p>
      )}

      <div className="chip-row" role="tablist" aria-label="カテゴリー">
        <button
          className={selectedCategory === null ? "chip selected" : "chip"}
          onClick={() => {
            setSelectedCategory(null);
            setSelectedRow(null);
          }}
        >
          すべて
        </button>
        {categories.map((c) => (
          <button
            key={c.id}
            className={selectedCategory === c.id ? "chip selected" : "chip"}
            onClick={() => {
              setSelectedCategory(c.id);
              setSelectedRow(null);
            }}
          >
            {c.name}
          </button>
        ))}
      </div>

      {isMoji && (
        <div className="chip-row" aria-label="50音で行で絞り込む">
          <button
            className={selectedRow === null ? "chip selected" : "chip"}
            onClick={() => setSelectedRow(null)}
          >
            全て
          </button>
          {GOJUON_ROWS.map((row) => (
            <button
              key={row.label}
              className={selectedRow === row.label ? "chip selected" : "chip"}
              onClick={() => setSelectedRow(row.label)}
            >
              {row.label}
            </button>
          ))}
        </div>
      )}

      {loading && <p>読み込み中…</p>}
      {error && <p className="message error">{error}</p>}
      {!loading && !error && visible.length === 0 && (
        <p>対象がまだ登録されていません。</p>
      )}

      <div className="subject-grid">
        {visible.map((s) => {
          const t = typeMap.get(s.id);
          return (
            <Link key={s.id} href={`/subjects/${s.id}`} className="subject-cell">
              <span className="subject-name">
                {displaySubjectName(
                  s.name,
                  categories.find((c) => c.id === s.category_id)?.name
                )}
              </span>
              {t && t.type !== "????" && (
                <span className="subject-type">
                  {t.type}
                  {t.wing ? ` / ${t.wing}` : ""}
                </span>
              )}
            </Link>
          );
        })}
      </div>

      <h2>対象を追加したいとき</h2>
      <p className="note">
        新しい対象の追加は{" "}
        <Link href="/request">追加リクエスト</Link> から送れます。
      </p>
    </div>
  );
}
