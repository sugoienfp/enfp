"use client";

import Link from "next/link";
import { useCallback, useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import {
  AI_AGI_QUESTIONS,
  AI_AGI_SECTIONS,
  FILTER_QUESTIONS,
  MBTI_DISPLAY_ORDER,
  questionByKey,
  type FormQuestion,
} from "@/lib/aiAgiSurvey";
import type { GenericSurvey } from "@/lib/genericSurvey";
import AiTypeAggregate from "@/components/AiTypeAggregate";

interface AggOption {
  key: string;
  label: string;
  count: number;
}
interface AggSlider {
  numeric_n: number;
  mean: number | null;
  median: number | null;
  min: number | null;
  max: number | null;
  bins: { label: string; count: number }[];
}
interface AggQuestion {
  qkey: string;
  suppressed?: boolean;
  suppressed_reason?: string | null;
  applicable: number;
  answered: number;
  unanswered: number;
  not_applicable: number;
  options: AggOption[];
  slider: AggSlider | null;
}
interface AggGroup {
  key: string;
  respondents: number;
  suppressed: boolean;
  questions: AggQuestion[];
}
interface AggResult {
  total_all: number;
  total: number;
  mbti_counts: { key: string; count: number }[];
  job_hidden?: boolean;
  major_hidden?: boolean;
  groups: AggGroup[];
}

type View = "overall" | "mbti" | "attribute";

const GROUP_LABELS: Record<string, string> = {
  a1: "年齢層別",
  a2: "職業別",
  a5: "大学時代の専攻別",
  a4: "MBTI自己理解の程度別",
  b1: "利用AIサービス別",
  b2: "課金状況別",
  b3: "課金額別",
};

function pct(count: number, denom: number): string {
  if (denom <= 0) return "0%";
  return `${Math.round((count / denom) * 1000) / 10}%`;
}

function QuestionAggregate({
  question,
  agg,
  compact = false,
}: {
  question: FormQuestion;
  agg: AggQuestion;
  compact?: boolean;
}) {
  if (agg.suppressed) {
    return (
      <p className="note">
        {agg.suppressed_reason === "cross"
          ? "MBTIと年齢・職業は結び付けて表示しません。"
          : agg.suppressed_reason === "major_hidden"
            ? "大学の進学状況・専攻の内訳は、回答が30件集まるまで非公開です。"
            : "職業の内訳は、回答が30件集まるまで非公開です。"}
      </p>
    );
  }
  const denom = agg.answered;
  return (
    <div>
      {!compact && (
        <p className="note">
          有効回答数：{agg.answered}人（対象{agg.applicable}人中）
          {agg.unanswered > 0 && `／未回答：${agg.unanswered}人`}
          {agg.not_applicable > 0 &&
            `／条件分岐による対象外：${agg.not_applicable}人`}
          {question.type === "multi" &&
            "／複数選択のため割合の合計は100％を超えることがあります"}
        </p>
      )}
      {question.type === "text" ? (
        <p className="note">
          自由記述の回答：{agg.answered}件（内容はここには表示せず、後から紹介の形で公開することがあります）
        </p>
      ) : (
        <>
          {agg.slider && (
            <div>
              <p>
                数値回答：{agg.slider.numeric_n}人
                {agg.slider.numeric_n > 0 && (
                  <>
                    ／平均：{agg.slider.mean}％／中央値：{agg.slider.median}
                    ％／最小：{agg.slider.min}％／最大：{agg.slider.max}％
                  </>
                )}
              </p>
              {agg.slider.bins.map((b) => (
                <div key={b.label} className="rank-row">
                  <div className="rank-head">
                    <span>{b.label}</span>
                    <span className="note">
                      {b.count}人（{pct(b.count, agg.slider!.numeric_n)}）
                    </span>
                  </div>
                  <div className="rank-bar-bg">
                    <div
                      className="rank-bar"
                      style={{
                        width: `${
                          agg.slider!.numeric_n > 0
                            ? (b.count / agg.slider!.numeric_n) * 100
                            : 0
                        }%`,
                      }}
                    />
                  </div>
                </div>
              ))}
            </div>
          )}
          {agg.options.map((o) => (
            <div key={o.key} className="rank-row">
              <div className="rank-head">
                <span>{o.label}</span>
                <span className="note">
                  {o.count}人（{pct(o.count, denom)}）
                </span>
              </div>
              <div className="rank-bar-bg">
                <div
                  className="rank-bar"
                  style={{
                    width: `${denom > 0 ? (o.count / denom) * 100 : 0}%`,
                  }}
                />
              </div>
            </div>
          ))}
        </>
      )}
    </div>
  );
}

/**
 * AI・AGI時代に関する意識調査の集計ページ。
 * 全体 / MBTIタイプ別 / 属性別（年齢・職業・専攻・自己理解・利用サービス・課金）
 * と属性による絞り込みに対応。対象が1人からでも内訳を表示する。
 */
export default function AiAgiSurveyResults({
  survey,
}: {
  survey: GenericSurvey;
}) {
  const [view, setView] = useState<View>("overall");
  const [filters, setFilters] = useState<Record<string, string>>({});
  const [overall, setOverall] = useState<AggResult | null>(null);
  const [groupResult, setGroupResult] = useState<AggResult | null>(null);
  const [groupBy, setGroupBy] = useState<string>("a1");
  const [focusQkey, setFocusQkey] = useState<string>("q1");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const filterPayload = useMemo(() => {
    const out: Record<string, string[]> = {};
    for (const [k, v] of Object.entries(filters)) {
      if (v) out[k] = [v];
    }
    return out;
  }, [filters]);
  const hasFilters = Object.keys(filterPayload).length > 0;

  const fetchAgg = useCallback(
    async (group: string | null, qkey: string | null) => {
      const supabase = getSupabase();
      const { data, error: err } = await supabase.rpc(
        "form_survey_aggregate",
        {
          p_survey_id: survey.id,
          p_filters: filterPayload,
          p_group_by: group,
          p_qkey: qkey,
        }
      );
      if (err) throw new Error(err.message);
      return data as AggResult;
    },
    [survey.id, filterPayload]
  );

  useEffect(() => {
    (async () => {
      setLoading(true);
      setError(null);
      try {
        if (view === "overall") {
          setOverall(await fetchAgg(null, null));
        } else {
          setGroupResult(
            await fetchAgg(view === "mbti" ? "a3" : groupBy, null)
          );
        }
      } catch (e) {
        setError(e instanceof Error ? e.message : "集計の取得に失敗しました");
      }
      setLoading(false);
    })();
  }, [view, groupBy, fetchAgg]);

  const result = view === "overall" ? overall : groupResult;
  const focusQuestion = questionByKey.get(focusQkey)!;

  const orderedGroups = useMemo(() => {
    if (!groupResult || view === "overall") return [];
    const byKey = new Map(groupResult.groups.map((g) => [g.key, g]));
    const order =
      view === "mbti"
        ? [...MBTI_DISPLAY_ORDER]
        : [
            ...(questionByKey.get(groupBy)?.options.map((o) => o.key) ?? []),
            "__none__",
          ];
    return order
      .map((k) => byKey.get(k))
      .filter((g): g is AggGroup => !!g);
  }, [groupResult, view, groupBy]);

  function groupLabel(key: string): string {
    if (key === "__none__") return "対象外・未回答";
    if (key === "__hidden_job__") return "職業別（非公開中）";
    if (key === "__hidden_major__") return "専攻別（非公開中）";
    if (key === "__blocked_cross__") return "表示できません";
    if (view === "mbti") {
      return key === "unknown" ? "不明・未診断" : key;
    }
    return (
      questionByKey.get(groupBy)?.options.find((o) => o.key === key)?.label ??
      key
    );
  }

  const shareUrl = typeof window !== "undefined" ? window.location.href : "";
  const shareText = `${survey.title}の集計 | 性格分析ドットコム`;

  return (
    <div>
      <p className="note">
        <Link href="/survey">← アンケート一覧</Link>
        {"　"}
        <Link href={`/survey/${survey.slug}`}>回答する</Link>
        {"　"}
        <Link href={`/survey/${survey.slug}/ai-type`}>
          あなたのAIタイプ診断結果を見る
        </Link>
      </p>
      <h1>{survey.title}：集計</h1>
      {result && (
        <p className="note">
          回答者数：{result.total_all}人
          {hasFilters && `（絞り込み後：${result.total}人）`}
        </p>
      )}
      <p>
        <a
          href={`https://x.com/intent/tweet?text=${encodeURIComponent(shareText)}&url=${encodeURIComponent(shareUrl)}`}
          target="_blank"
          rel="noopener noreferrer"
        >
          Xで共有する
        </a>
      </p>

      {result && result.total_all > 0 && (
        <>
          <h2>MBTIタイプ別回答者数</h2>
          <div className="chip-row">
            {MBTI_DISPLAY_ORDER.map((t) => {
              const c = result.mbti_counts.find((x) => x.key === t);
              return (
                <span key={t} className="chip">
                  {t === "unknown" ? "不明・未診断" : t}：{c?.count ?? 0}人
                </span>
              );
            })}
          </div>
        </>
      )}

      <AiTypeAggregate surveyId={survey.id} filters={filterPayload} />

      <details className="card">
        <summary>属性で絞り込む</summary>
        <div className="form-filter-grid">
          {FILTER_QUESTIONS.filter(
            (qk) =>
              !(qk === "a2" && result?.job_hidden) &&
              !(qk === "a5" && result?.major_hidden) &&
              !(view === "mbti" && (qk === "a1" || qk === "a2")) &&
              !(filters.a3 && (qk === "a1" || qk === "a2")) &&
              !((filters.a1 || filters.a2) && qk === "a3")
          ).map((qk) => {
            const q = questionByKey.get(qk)!;
            return (
              <label key={qk}>
                {q.code}. {q.title}
                <select
                  value={filters[qk] ?? ""}
                  onChange={(e) =>
                    setFilters((prev) => ({ ...prev, [qk]: e.target.value }))
                  }
                >
                  <option value="">すべて</option>
                  {q.options.map((o) => (
                    <option key={o.key} value={o.key}>
                      {o.label}
                    </option>
                  ))}
                </select>
              </label>
            );
          })}
        </div>
        {hasFilters && (
          <button
            type="button"
            className="secondary-button"
            onClick={() => setFilters({})}
          >
            絞り込みを解除する
          </button>
        )}
        <p className="note">
          複数の属性を選ぶと、すべてに当てはまる回答者だけに絞り込みます。対象が1人でも内訳を表示します。
        </p>
      </details>

      <div className="chip-row">
        {(
          [
            ["overall", "全体の集計"],
            ["mbti", "MBTIタイプ別"],
            ["attribute", "属性別"],
          ] as [View, string][]
        ).map(([v, label]) => (
          <button
            key={v}
            type="button"
            className={view === v ? "chip selected" : "chip"}
            onClick={() => setView(v)}
          >
            {label}
          </button>
        ))}
      </div>

      {view !== "overall" && (
        <div className="form-filter-grid">
          {view === "attribute" && (
            <label>
              集計軸
              <select
                value={groupBy}
                onChange={(e) => setGroupBy(e.target.value)}
              >
                {Object.entries(GROUP_LABELS).filter(([k]) => !(k === "a2" && result?.job_hidden) && !(k === "a5" && result?.major_hidden)).map(([k, label]) => (
                  <option key={k} value={k}>
                    {label}
                  </option>
                ))}
              </select>
            </label>
          )}
          <label>
            設問へジャンプ
            <select
              value={focusQkey}
              onChange={(e) => {
                setFocusQkey(e.target.value);
                document
                  .querySelector(`[id$="-${e.target.value}"]`)
                  ?.scrollIntoView({ behavior: "smooth" });
              }}
            >
              {AI_AGI_QUESTIONS.map((q) => (
                <option key={q.key} value={q.key}>
                  {q.code}. {q.title}
                </option>
              ))}
            </select>
          </label>
        </div>
      )}

      {loading && <p>読み込み中…</p>}
      {error && <p className="message error">{error}</p>}

      {!loading && result && result.total_all === 0 && (
        <p>まだ回答がありません。</p>
      )}

      {!loading && view === "overall" && overall && overall.total_all > 0 && (
        <>
          {overall.total < 30 && (
            <p className="message info">
              回答者数が{overall.total}
              人とまだ少ないため、割合は大きく変動します。参考程度に見てください。
            </p>
          )}
          {overall.groups[0]?.suppressed ? (
            <p className="message info">
              絞り込み後の対象がいないため、内訳を表示していません。
            </p>
          ) : (
            AI_AGI_SECTIONS.map((section) => (
              <div key={section.id}>
                <h2>{section.title}</h2>
                {AI_AGI_QUESTIONS.filter((q) => q.section === section.id).map(
                  (q) => {
                    const agg = overall.groups[0]?.questions.find(
                      (x) => x.qkey === q.key
                    );
                    if (!agg) return null;
                    return (
                      <div key={q.key} className="card">
                        <strong>
                          {q.code}. {q.title}
                        </strong>
                        <p className="note">{q.label}</p>
                        <QuestionAggregate question={q} agg={agg} />
                      </div>
                    );
                  }
                )}
              </div>
            ))
          )}
        </>
      )}

      {!loading && view !== "overall" && groupResult && groupResult.total_all > 0 && (
        <>
          <h2>
            {view === "mbti" ? "MBTIタイプ別" : GROUP_LABELS[groupBy]}
            （スクロールで全設問が見えます）
          </h2>
          {(groupBy === "a2" || groupBy === "a5" || groupBy === "b1" || groupBy === "b2") &&
            view === "attribute" && (
              <p className="note">
                複数選択の属性のため、回答者は複数のグループに重複して数えられます。
              </p>
            )}
          {orderedGroups.length === 0 && <p>まだ回答がありません。</p>}
          {orderedGroups.map((g) => (
            <div key={g.key} className="card">
              <h3 style={{ marginTop: 0 }}>
                {groupLabel(g.key)}（{g.respondents}人）
              </h3>
              {g.suppressed ? (
                <p className="note">
                  {g.key === "__hidden_job__"
                    ? "職業別集計は、回答が30件集まるまで非公開です。"
                    : g.key === "__hidden_major__"
                      ? "専攻別集計は、回答が30件集まるまで非公開です。"
                      : g.key === "__blocked_cross__"
                        ? "MBTIと年齢・職業は結び付けて表示しません。"
                        : "回答者がいないため、内訳を表示していません。"}
                </p>
              ) : (
                <>
                  {g.respondents < 30 && (
                    <p className="note">
                      サンプル数が少ない（{g.respondents}人）ため参考程度に。
                    </p>
                  )}
                  {AI_AGI_SECTIONS.map((section) => (
                    <div key={section.id}>
                      <h4>{section.title}</h4>
                      {AI_AGI_QUESTIONS.filter(
                        (q) => q.section === section.id
                      ).map((q) => {
                        const agg = g.questions.find((x) => x.qkey === q.key);
                        if (!agg) return null;
                        return (
                          <div
                            key={q.key}
                            id={`agg-${g.key}-${q.key}`}
                            style={{ marginBottom: 16 }}
                          >
                            <strong>
                              {q.code}. {q.title}
                            </strong>
                            <p className="note">{q.label}</p>
                            <QuestionAggregate question={q} agg={agg} />
                          </div>
                        );
                      })}
                    </div>
                  ))}
                </>
              )}
            </div>
          ))}
        </>
      )}
    </div>
  );
}
