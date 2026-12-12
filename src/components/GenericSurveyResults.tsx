"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { MBTI_TYPES } from "@/lib/constants";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import {
  ENNEAGRAM_WINGS,
  GENERIC_MIN_TYPE_RESPONDENTS,
  RELIABILITY_SCOPES,
  normalizeRankRows,
  type ByEnneagramRow,
  type ByMbtiRow,
  type EnneagramCount,
  type GenericSurvey,
  type RankRow,
  type ReliabilityScope,
  type TypeCount,
} from "@/lib/genericSurvey";

type Tab = "big" | "small" | "option" | "mbti" | "enneagram";

const TABS: { key: Tab; label: string }[] = [
  { key: "big", label: "大カテゴリ" },
  { key: "small", label: "小カテゴリ" },
  { key: "option", label: "個別選択肢" },
  { key: "mbti", label: "MBTI別" },
  { key: "enneagram", label: "エニアグラム別" },
];

function pct(votes: number, respondents: number): number {
  return respondents > 0 ? Math.round((votes / respondents) * 1000) / 10 : 0;
}

function RankList({
  rows,
  diffBase,
}: {
  rows: RankRow[];
  /** item_id → 全体選択率(%)。MBTI別で差を表示するときに渡す */
  diffBase?: Map<number, number>;
}) {
  if (rows.length === 0) return <p className="note">まだ回答がありません。</p>;
  const max = Math.max(...rows.map((r) => r.votes), 1);
  return (
    <div>
      {rows.map((r, i) => {
        const p = pct(r.votes, r.respondents);
        const diff = diffBase ? p - (diffBase.get(r.item_id) ?? 0) : null;
        return (
          <div key={r.item_id} className="rank-row">
            <div className="rank-head">
              <span>
                {i + 1}. {r.label}
                {r.parent_label && (
                  <span className="note">（{r.parent_label}）</span>
                )}
              </span>
              <span className="note">
                {r.votes}人（{p}%）
                {diff != null && (
                  <>
                    {" "}
                    <span
                      style={{
                        color: diff > 0 ? "#15803d" : diff < 0 ? "#b91c1c" : "#666",
                        fontWeight: 700,
                      }}
                    >
                      {diff > 0 ? "+" : ""}
                      {Math.round(diff * 10) / 10}pt
                    </span>
                  </>
                )}
              </span>
            </div>
            <div className="rank-bar-bg">
              <div
                className="rank-bar"
                style={{ width: `${(r.votes / max) * 100}%` }}
              />
            </div>
          </div>
        );
      })}
    </div>
  );
}

/** 汎用アンケート集計結果（大/小カテゴリ・個別選択肢・MBTI別・エニアグラム別） */
export default function GenericSurveyResults({
  survey,
}: {
  survey: GenericSurvey;
}) {
  const [loading, setLoading] = useState(true);
  const [reloading, setReloading] = useState(false);
  const [scope, setScope] = useState<ReliabilityScope>("all");
  const [tab, setTab] = useState<Tab>("big");
  const [bigRows, setBigRows] = useState<RankRow[]>([]);
  const [smallRows, setSmallRows] = useState<RankRow[]>([]);
  const [optionRows, setOptionRows] = useState<RankRow[]>([]);
  const [byMbtiCache, setByMbtiCache] = useState<Record<string, ByMbtiRow[]>>(
    {}
  );
  const [typeCounts, setTypeCounts] = useState<TypeCount[]>([]);
  const [selectedType, setSelectedType] = useState<string>("");
  const [byEnneaCache, setByEnneaCache] = useState<
    Record<string, ByEnneagramRow[]>
  >({});
  const [enneaCounts, setEnneaCounts] = useState<EnneagramCount[]>([]);
  const [selectedWing, setSelectedWing] = useState<string>("");
  const [keyword, setKeyword] = useState("");
  const [showAllOptions, setShowAllOptions] = useState(false);

  useEffect(() => {
    (async () => {
      setReloading(true);
      // スコープが変わったらタイプ別キャッシュは無効
      setByMbtiCache({});
      setByEnneaCache({});
      const supabase = getSupabase();
      const [big, small, option, counts, ennea] = await Promise.all([
        supabase.rpc("generic_ranking", {
          p_survey_id: survey.id,
          p_level: "big",
          p_reliability_scope: scope,
        }),
        supabase.rpc("generic_ranking", {
          p_survey_id: survey.id,
          p_level: "small",
          p_reliability_scope: scope,
        }),
        supabase.rpc("generic_ranking", {
          p_survey_id: survey.id,
          p_level: "option",
          p_reliability_scope: scope,
        }),
        supabase.rpc("generic_type_counts", {
          p_survey_id: survey.id,
          p_reliability_scope: scope,
        }),
        supabase.rpc("generic_enneagram_counts", {
          p_survey_id: survey.id,
          p_reliability_scope: scope,
        }),
      ]);
      setBigRows(normalizeRankRows(big.data as RankRow[] | null));
      setSmallRows(normalizeRankRows(small.data as RankRow[] | null));
      setOptionRows(normalizeRankRows(option.data as RankRow[] | null));
      setTypeCounts(
        ((counts.data ?? []) as TypeCount[]).map((c) => ({
          mbti: c.mbti,
          respondents: Number(c.respondents),
        }))
      );
      setEnneaCounts(
        ((ennea.data ?? []) as EnneagramCount[]).map((c) => ({
          enneagram: c.enneagram,
          respondents: Number(c.respondents),
        }))
      );
      setLoading(false);
      setReloading(false);
    })();
  }, [survey.id, scope]);

  const total = useMemo(
    () => typeCounts.reduce((sum, c) => sum + c.respondents, 0),
    [typeCounts]
  );
  const countOf = (t: string) =>
    typeCounts.find((c) => c.mbti === t)?.respondents ?? 0;
  const countOfWing = (w: string) =>
    enneaCounts.find((c) => c.enneagram === w)?.respondents ?? 0;

  const overallPct = useMemo(() => {
    const map = new Map<number, number>();
    for (const r of optionRows) map.set(r.item_id, pct(r.votes, r.respondents));
    return map;
  }, [optionRows]);

  const filteredOptions = useMemo(() => {
    const kw = keyword.trim();
    const rows = kw
      ? optionRows.filter(
          (r) =>
            r.label.includes(kw) || (r.parent_label ?? "").includes(kw)
        )
      : optionRows;
    return showAllOptions || kw ? rows : rows.slice(0, 50);
  }, [optionRows, keyword, showAllOptions]);

  // タイプ別は選択時にそのタイプ分だけ取得する（全タイプ一括は1000行上限にかかる）
  useEffect(() => {
    if (!selectedType || byMbtiCache[selectedType]) return;
    (async () => {
      const supabase = getSupabase();
      const { data } = await supabase.rpc("generic_by_mbti", {
        p_survey_id: survey.id,
        p_level: "option",
        p_mbti: selectedType,
        p_reliability_scope: scope,
      });
      setByMbtiCache((cache) => ({
        ...cache,
        [selectedType]: normalizeRankRows(data as ByMbtiRow[] | null),
      }));
    })();
  }, [selectedType, byMbtiCache, survey.id, scope]);

  const typeRows = useMemo(
    () => (selectedType ? byMbtiCache[selectedType] ?? [] : []),
    [byMbtiCache, selectedType]
  );
  const typeRespondents = selectedType ? countOf(selectedType) : 0;
  const typeHidden =
    !!selectedType && typeRespondents < GENERIC_MIN_TYPE_RESPONDENTS;

  /** 全体平均より特に選ばれやすい項目（差の大きい順・上位10件） */
  const standoutRows = useMemo(() => {
    if (!selectedType || typeHidden) return [];
    return [...typeRows]
      .map((r) => ({
        row: r,
        diff: pct(r.votes, r.respondents) - (overallPct.get(r.item_id) ?? 0),
      }))
      .filter((x) => x.diff > 0)
      .sort((a, b) => b.diff - a.diff)
      .slice(0, 10)
      .map((x) => x.row);
  }, [typeRows, overallPct, selectedType, typeHidden]);

  // ウィング別も選択時にそのウィング分だけ取得する
  useEffect(() => {
    if (!selectedWing || byEnneaCache[selectedWing]) return;
    (async () => {
      const supabase = getSupabase();
      const { data } = await supabase.rpc("generic_by_enneagram", {
        p_survey_id: survey.id,
        p_level: "option",
        p_enneagram: selectedWing,
        p_reliability_scope: scope,
      });
      setByEnneaCache((cache) => ({
        ...cache,
        [selectedWing]: normalizeRankRows(data as ByEnneagramRow[] | null),
      }));
    })();
  }, [selectedWing, byEnneaCache, survey.id, scope]);

  const wingRows = useMemo(
    () => (selectedWing ? byEnneaCache[selectedWing] ?? [] : []),
    [byEnneaCache, selectedWing]
  );
  const wingRespondents = selectedWing ? countOfWing(selectedWing) : 0;
  const wingHidden =
    !!selectedWing && wingRespondents < GENERIC_MIN_TYPE_RESPONDENTS;

  /** 全体平均より特に選ばれやすい項目（ウィング別・差の大きい順・上位10件） */
  const wingStandoutRows = useMemo(() => {
    if (!selectedWing || wingHidden) return [];
    return [...wingRows]
      .map((r) => ({
        row: r,
        diff: pct(r.votes, r.respondents) - (overallPct.get(r.item_id) ?? 0),
      }))
      .filter((x) => x.diff > 0)
      .sort((a, b) => b.diff - a.diff)
      .slice(0, 10)
      .map((x) => x.row);
  }, [wingRows, overallPct, selectedWing, wingHidden]);

  if (loading) return <p>読み込み中…</p>;

  const shareUrl = typeof window !== "undefined" ? window.location.href : "";
  const shareText = `${survey.title}のランキング | 性格分析ドットコム`;

  return (
    <div>
      <p className="note">
        <Link href="/survey">← アンケート一覧</Link>
      </p>
      <h1>{survey.title}：ランキング</h1>
      <p className="note">回答者数：{total}人</p>
      <p>
        <a
          href={`https://x.com/intent/tweet?text=${encodeURIComponent(shareText)}&url=${encodeURIComponent(shareUrl)}`}
          target="_blank"
          rel="noopener noreferrer"
        >
          Xでシェア
        </a>
        {"　"}
        <Link href={`/survey/${survey.slug}`}>回答する・変更する</Link>
      </p>
      <p className="note">
        複数回答のため、選択率の合計は100%を超えます。大カテゴリ・小カテゴリの人数は、配下の選択肢を1つ以上選んだ人の数です。
      </p>

      <p className="note" style={{ marginBottom: 4 }}>
        信頼度で絞り込む{reloading ? "（集計中…）" : ""}：
      </p>
      <div className="chip-row" aria-label="信頼度スコープ選択">
        {RELIABILITY_SCOPES.map((s) => (
          <button
            key={s.value}
            type="button"
            className={scope === s.value ? "chip selected" : "chip"}
            onClick={() => setScope(s.value)}
          >
            {s.label}
          </button>
        ))}
      </div>
      {scope !== "all" && (
        <p className="note">
          回答者数・選択率は、信頼度で絞り込んだ{total}人の中での集計です。
        </p>
      )}

      <div className="chip-row" role="tablist" aria-label="集計の切り替え">
        {TABS.map((t) => (
          <button
            key={t.key}
            type="button"
            className={tab === t.key ? "chip selected" : "chip"}
            onClick={() => setTab(t.key)}
          >
            {t.label}
          </button>
        ))}
      </div>

      {tab === "big" && <RankList rows={bigRows} />}
      {tab === "small" && <RankList rows={smallRows} />}
      {tab === "option" && (
        <div>
          <input
            className="gs-search"
            type="search"
            placeholder="キーワードで絞り込む"
            value={keyword}
            onChange={(e) => setKeyword(e.target.value)}
            aria-label="選択肢を検索"
          />
          <RankList rows={filteredOptions} />
          {!keyword.trim() && optionRows.length > 50 && (
            <p>
              <button
                className="secondary-button"
                type="button"
                onClick={() => setShowAllOptions((v) => !v)}
              >
                {showAllOptions
                  ? "上位50件だけ表示"
                  : `全${optionRows.length}件を表示`}
              </button>
            </p>
          )}
        </div>
      )}
      {tab === "mbti" && (
        <div>
          <div className="chip-row" aria-label="MBTIタイプ選択">
            {MBTI_TYPES.map((t) => (
              <button
                key={t}
                type="button"
                className={selectedType === t ? "chip selected" : "chip"}
                onClick={() => setSelectedType(t)}
              >
                {t}（{countOf(t)}人）
              </button>
            ))}
          </div>
          {!selectedType && (
            <p className="note">タイプを選ぶと、そのタイプ内のランキングを表示します。</p>
          )}
          {selectedType && typeHidden && (
            <p className="message info">
              {selectedType}は回答者が{typeRespondents}
              人と少ないため、内訳は非表示にしています（{GENERIC_MIN_TYPE_RESPONDENTS}
              人以上で表示）。
            </p>
          )}
          {selectedType && !typeHidden && (
            <div>
              <h2>
                {selectedType}（{typeRespondents}人）で全体平均より特に選ばれやすい項目
              </h2>
              {standoutRows.length === 0 ? (
                <p className="note">全体平均を上回る項目がありません。</p>
              ) : (
                <RankList rows={standoutRows} diffBase={overallPct} />
              )}
              <h2>{selectedType}内の個別選択肢ランキング</h2>
              <p className="note">
                %の右のptは全体平均との差です。
              </p>
              <RankList rows={typeRows} diffBase={overallPct} />
            </div>
          )}
        </div>
      )}
      {tab === "enneagram" && (
        <div>
          <div className="chip-row" aria-label="エニアグラムのウィング選択">
            {ENNEAGRAM_WINGS.map((w) => (
              <button
                key={w}
                type="button"
                className={selectedWing === w ? "chip selected" : "chip"}
                onClick={() => setSelectedWing(w)}
              >
                {w}（{countOfWing(w)}人）
              </button>
            ))}
          </div>
          <p className="note">
            エニアグラムは任意回答のため、未回答の人はこの集計に含まれません。
          </p>
          {!selectedWing && (
            <p className="note">
              ウィングを選ぶと、そのウィング内のランキングを表示します。
            </p>
          )}
          {selectedWing && wingHidden && (
            <p className="message info">
              {selectedWing}は回答者が{wingRespondents}
              人と少ないため、内訳は非表示にしています（
              {GENERIC_MIN_TYPE_RESPONDENTS}
              人以上で表示）。
            </p>
          )}
          {selectedWing && !wingHidden && (
            <div>
              <h2>
                {selectedWing}（{wingRespondents}
                人）で全体平均より特に選ばれやすい項目
              </h2>
              {wingStandoutRows.length === 0 ? (
                <p className="note">全体平均を上回る項目がありません。</p>
              ) : (
                <RankList rows={wingStandoutRows} diffBase={overallPct} />
              )}
              <h2>{selectedWing}内の個別選択肢ランキング</h2>
              <p className="note">%の右のptは全体平均との差です。</p>
              <RankList rows={wingRows} diffBase={overallPct} />
            </div>
          )}
        </div>
      )}

      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
      </p>
    </div>
  );
}
