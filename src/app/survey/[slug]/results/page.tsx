"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useCallback, useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { MBTI_TYPES } from "@/lib/constants";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import GenericSurveyResults from "@/components/GenericSurveyResults";
import MatrixSurveyResult from "@/components/MatrixSurveyResult";
import AiAgiSurveyResults from "@/components/AiAgiSurveyResults";
import CountrySurveyResults from "@/components/CountrySurveyResults";
import { useSurveyLang } from "@/lib/i18n";
import type { GenericSurvey } from "@/lib/genericSurvey";

interface RankRow {
  option_label: string;
  votes: number;
  respondents: number;
}
interface GroupRow {
  group_label: string;
  option_label: string;
  votes: number;
  respondents: number;
}
interface CrossRow {
  genre_label: string;
  value_label: string;
  votes: number;
  respondents: number;
}

function Bars({ rows }: { rows: RankRow[] }) {
  if (rows.length === 0)
    return (
      <p className="note">
        まだ回答がありません。
      </p>
    );
  const respondents = rows[0].respondents;
  const max = Math.max(...rows.map((r) => Number(r.votes)), 1);
  return (
    <div>
      <p className="note">対象回答者数：{respondents}人</p>
      {rows.map((r, i) => {
        const votes = Number(r.votes);
        const pct = respondents > 0 ? Math.round((votes / respondents) * 1000) / 10 : 0;
        return (
          <div key={r.option_label} className="rank-row">
            <div className="rank-head">
              <span>
                {i + 1}. {r.option_label}
              </span>
              <span className="note">
                {votes}票（{pct}%）
              </span>
            </div>
            <div className="rank-bar-bg">
              <div
                className="rank-bar"
                style={{ width: `${(votes / max) * 100}%` }}
              />
            </div>
          </div>
        );
      })}
    </div>
  );
}

const GROUP_OPTIONS = [
  { key: "mbti", label: "MBTIタイプ別" },
  { key: "IE", label: "E / I 別" },
  { key: "NS", label: "S / N 別" },
  { key: "FT", label: "T / F 別" },
  { key: "JP", label: "J / P 別" },
] as const;

export default function SurveyResultsPage() {
  const params = useParams();
  const slug = String(params.slug);
  // 表示言語は kind='form'（AI・AGI）の集計にだけ渡す。他のアンケートの表示・挙動は変えない
  const [lang, setLang] = useSurveyLang();

  const [surveyId, setSurveyId] = useState<number | null>(null);
  const [genericSurvey, setGenericSurvey] = useState<GenericSurvey | null>(null);
  const [matrixSurvey, setMatrixSurvey] = useState<GenericSurvey | null>(null);
  const [formSurvey, setFormSurvey] = useState<GenericSurvey | null>(null);
  const [countrySurvey, setCountrySurvey] = useState<GenericSurvey | null>(null);
  const [title, setTitle] = useState("");
  const [total, setTotal] = useState(0);
  const [q3All, setQ3All] = useState<RankRow[]>([]);
  const [q4All, setQ4All] = useState<RankRow[]>([]);
  const [cross, setCross] = useState<CrossRow[]>([]);
  const [fMbti, setFMbti] = useState("");
  const [q3F, setQ3F] = useState<RankRow[]>([]);
  const [q4F, setQ4F] = useState<RankRow[]>([]);
  const [fCount, setFCount] = useState(0);
  const [groupBy, setGroupBy] = useState<string>("mbti");
  const [groupRowsQ3, setGroupRowsQ3] = useState<GroupRow[]>([]);
  const [groupRowsQ4, setGroupRowsQ4] = useState<GroupRow[]>([]);
  const [q2Scope, setQ2Scope] = useState<string>("official");
  const [q3Scope, setQ3Scope] = useState<RankRow[]>([]);
  const [q4Scope, setQ4Scope] = useState<RankRow[]>([]);
  const [scopeCount, setScopeCount] = useState(0);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data: s } = await supabase
        .from("surveys")
        .select("*")
        .eq("slug", slug)
        .maybeSingle();
      if (!s) {
        setLoading(false);
        return;
      }
      if ((s as GenericSurvey).kind === "generic") {
        // 汎用アンケートは専用コンポーネント側で集計する
        setGenericSurvey(s as GenericSurvey);
        setLoading(false);
        return;
      }
      if ((s as GenericSurvey).kind === "form") {
        setFormSurvey(s as GenericSurvey);
        setLoading(false);
        return;
      }
      if ((s as GenericSurvey).kind === "country") {
        setCountrySurvey(s as GenericSurvey);
        setLoading(false);
        return;
      }
      if ((s as GenericSurvey).kind === "matrix") {
        // マトリクス型は専用コンポーネント側で本人のリストを表示する
        setMatrixSurvey(s as GenericSurvey);
        setLoading(false);
        return;
      }
      setSurveyId(s.id);
      setTitle(s.title);
      const [c, r3, r4, cr] = await Promise.all([
        supabase.rpc("survey_respondent_count", { p_survey_id: s.id }),
        supabase.rpc("survey_ranking", { p_survey_id: s.id, p_qkey: "q3" }),
        supabase.rpc("survey_ranking", { p_survey_id: s.id, p_qkey: "q4" }),
        supabase.rpc("survey_cross_ranking", { p_survey_id: s.id }),
      ]);
      setTotal(Number(c.data ?? 0));
      setQ3All((r3.data ?? []) as RankRow[]);
      setQ4All((r4.data ?? []) as RankRow[]);
      setCross((cr.data ?? []) as CrossRow[]);
      setLoading(false);
    })();
  }, [slug]);

  const loadFiltered = useCallback(async () => {
    if (surveyId == null) return;
    const supabase = getSupabase();
    const args = {
      p_survey_id: surveyId,
      p_mbti: fMbti || null,
      p_age: null,
    };
    const [c, r3, r4] = await Promise.all([
      supabase.rpc("survey_respondent_count", args),
      supabase.rpc("survey_ranking", { ...args, p_qkey: "q3" }),
      supabase.rpc("survey_ranking", { ...args, p_qkey: "q4" }),
    ]);
    setFCount(Number(c.data ?? 0));
    setQ3F((r3.data ?? []) as RankRow[]);
    setQ4F((r4.data ?? []) as RankRow[]);
  }, [surveyId, fMbti]);

  useEffect(() => {
    if (surveyId != null && fMbti) loadFiltered();
  }, [surveyId, fMbti, loadFiltered]);

  const loadScope = useCallback(async () => {
    if (surveyId == null) return;
    const supabase = getSupabase();
    const args = {
      p_survey_id: surveyId,
      p_mbti: null,
      p_age: null,
      p_q2_scope: q2Scope,
    };
    const [c, r3, r4] = await Promise.all([
      supabase.rpc("survey_respondent_count", args),
      supabase.rpc("survey_ranking", { ...args, p_qkey: "q3" }),
      supabase.rpc("survey_ranking", { ...args, p_qkey: "q4" }),
    ]);
    setScopeCount(Number(c.data ?? 0));
    setQ3Scope((r3.data ?? []) as RankRow[]);
    setQ4Scope((r4.data ?? []) as RankRow[]);
  }, [surveyId, q2Scope]);

  useEffect(() => {
    if (surveyId != null) loadScope();
  }, [surveyId, loadScope]);

  useEffect(() => {
    if (surveyId == null) return;
    (async () => {
      const supabase = getSupabase();
      const [r3, r4] = await Promise.all([
        supabase.rpc("survey_group_ranking", {
          p_survey_id: surveyId,
          p_qkey: "q3",
          p_group_by: groupBy,
        }),
        supabase.rpc("survey_group_ranking", {
          p_survey_id: surveyId,
          p_qkey: "q4",
          p_group_by: groupBy,
        }),
      ]);
      setGroupRowsQ3((r3.data ?? []) as GroupRow[]);
      setGroupRowsQ4((r4.data ?? []) as GroupRow[]);
    })();
  }, [surveyId, groupBy]);

  const groups = useMemo(() => {
    const map = new Map<string, { q3: GroupRow[]; q4: GroupRow[] }>();
    for (const r of groupRowsQ3) {
      const entry = map.get(r.group_label) ?? { q3: [], q4: [] };
      entry.q3.push(r);
      map.set(r.group_label, entry);
    }
    for (const r of groupRowsQ4) {
      const entry = map.get(r.group_label) ?? { q3: [], q4: [] };
      entry.q4.push(r);
      map.set(r.group_label, entry);
    }
    return [...map.entries()];
  }, [groupRowsQ3, groupRowsQ4]);

  if (loading) return <p>読み込み中…</p>;
  if (genericSurvey) return <GenericSurveyResults survey={genericSurvey} />;
  if (matrixSurvey) return <MatrixSurveyResult survey={matrixSurvey} />;
  if (formSurvey)
    return <AiAgiSurveyResults survey={formSurvey} lang={lang} setLang={setLang} />;
  if (countrySurvey) return <CountrySurveyResults survey={countrySurvey} />;
  if (surveyId == null)
    return <p className="message error">アンケートが見つかりませんでした</p>;

  const shareUrl =
    typeof window !== "undefined" ? window.location.href : "";
  const shareText = `${title}のランキング | 性格分析ドットコム`;

  return (
    <div>
      <p className="note">
        <Link href="/survey">← アンケート一覧</Link>
      </p>
      <h1>{title}：ランキング</h1>
      <p className="note">回答者数：{total}人</p>
      <p>
        <a
          href={`https://x.com/intent/tweet?text=${encodeURIComponent(shareText)}&url=${encodeURIComponent(shareUrl)}`}
          target="_blank"
          rel="noopener noreferrer"
        >
          Xで共有する
        </a>
      </p>

      <h2>絞り込み（MBTI）</h2>
      <label htmlFor="f-mbti">MBTI</label>
      <select id="f-mbti" value={fMbti} onChange={(e) => setFMbti(e.target.value)}>
        <option value="">すべて</option>
        {MBTI_TYPES.map((t) => (
          <option key={t} value={t}>
            {t}
          </option>
        ))}
        <option value="不明・未診断">不明・未診断</option>
      </select>
      {fMbti ? (
        <>
          <p className="note">絞り込み中の回答者数：{fCount}人</p>
          <h3>ジャンル</h3>
          <Bars rows={q3F} />
          <h3>価値観</h3>
          <Bars rows={q4F} />
        </>
      ) : (
        <p className="note">MBTIを選ぶと、そのタイプのランキングを表示します。</p>
      )}

      <h2>自己認識で絞り込む</h2>
      <p className="note">
        Q2「MBTIの自己認識について」の回答で絞り込んだランキングを表示します。
      </p>
      <div className="chip-row">
        {[
          ["official", "公式受検者のみ"],
          ["official_self", "公式＋自己分析が進んでいる人"],
          ["all", "全て"],
        ].map(([k, label]) => (
          <button
            key={k}
            type="button"
            className={q2Scope === k ? "chip selected" : "chip"}
            onClick={() => setQ2Scope(k)}
          >
            {label}
          </button>
        ))}
      </div>
      <p className="note">対象回答者数：{scopeCount}人</p>
      <h3>ジャンル</h3>
      <Bars rows={q3Scope} />
      <h3>価値観</h3>
      <Bars rows={q4Scope} />

      <h2>全体の欲しいプレゼントランキング（ジャンル）</h2>
      <Bars rows={q3All} />

      <h2>全体のプレゼントに求める価値ランキング</h2>
      <Bars rows={q4All} />

      <h2>グループ別ランキング</h2>
      <div className="chip-row">
        {GROUP_OPTIONS.map((g) => (
          <button
            key={g.key}
            type="button"
            className={groupBy === g.key ? "chip selected" : "chip"}
            onClick={() => setGroupBy(g.key)}
          >
            {g.label}
          </button>
        ))}
      </div>
      {groups.length === 0 ? (
        <p className="note">
          まだ回答がありません。
        </p>
      ) : (
        groups.map(([g, rows]) => (
          <div key={g} className="card">
            <strong>
              {g}（{(rows.q3[0] ?? rows.q4[0])?.respondents ?? 0}人）
            </strong>
            <h3>ジャンル（物理的なカテゴリ）</h3>
            <Bars rows={rows.q3.slice(0, 5)} />
            <h3>価値観</h3>
            <Bars rows={rows.q4.slice(0, 5)} />
          </div>
        ))
      )}

      <h2>ジャンル×価値観の組み合わせ（上位）</h2>
      {cross.length === 0 ? (
        <p className="note">まだ回答がありません。</p>
      ) : (
        cross.map((c, i) => (
          <div key={i} className="rank-row">
            <div className="rank-head">
              <span>
                {i + 1}. {c.genre_label} × {c.value_label}
              </span>
              <span className="note">{Number(c.votes)}票</span>
            </div>
          </div>
        ))
      )}

      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
      </p>
    </div>
  );
}
