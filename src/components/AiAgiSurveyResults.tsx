"use client";

import Link from "next/link";
import { useCallback, useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import { LangToggle, langSuffix, t, useSurveyLang, type Lang } from "@/lib/i18n";
import {
  AI_AGI_SECTIONS,
  FILTER_QUESTIONS,
  MBTI_DISPLAY_ORDER,
  aiAgiTitle,
  localizedQuestions,
  localizedSectionTitle,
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

const GROUP_LABELS: Record<string, { ja: string; en: string }> = {
  a1: { ja: "年齢層別", en: "By age group" },
  a2: { ja: "職業別", en: "By occupation" },
  a5: { ja: "大学時代の専攻別", en: "By university major" },
  a4: { ja: "MBTI自己理解の程度別", en: "By self-understanding of MBTI" },
  b1: { ja: "利用AIサービス別", en: "By AI services used" },
  b2: { ja: "課金状況別", en: "By paid-plan status" },
  b3: { ja: "課金額別", en: "By amount spent" },
};

function pct(count: number, denom: number): string {
  if (denom <= 0) return "0%";
  return `${Math.round((count / denom) * 1000) / 10}%`;
}

/** 人数表示（日本語：◯人 / 英語：◯ respondent(s)） */
function people(lang: Lang, n: number): string {
  return t(lang, `${n}人`, `${n} respondent${n === 1 ? "" : "s"}`);
}

function unknownLabel(lang: Lang): string {
  return t(lang, "不明・未診断", "Don't know / not tested");
}

function QuestionAggregate({
  question,
  agg,
  lang,
  compact = false,
}: {
  question: FormQuestion;
  agg: AggQuestion;
  lang: Lang;
  compact?: boolean;
}) {
  if (agg.suppressed) {
    return (
      <p className="note">
        {agg.suppressed_reason === "cross"
          ? t(
              lang,
              "MBTIと年齢・職業は結び付けて表示しません。",
              "MBTI is not cross-tabulated with age or occupation."
            )
          : agg.suppressed_reason === "major_hidden"
            ? t(
                lang,
                "大学の進学状況・専攻の内訳は、回答が30件集まるまで非公開です。",
                "Breakdowns by university attendance and major stay hidden until 30 responses are collected."
              )
            : t(
                lang,
                "職業の内訳は、回答が30件集まるまで非公開です。",
                "The occupation breakdown stays hidden until 30 responses are collected."
              )}
      </p>
    );
  }
  const denom = agg.answered;
  // RPCが返す選択肢ラベルは日本語のため、キーで表示言語のラベルに差し替える
  const optionLabel = (o: AggOption) =>
    question.options.find((x) => x.key === o.key)?.label ?? o.label;
  // スライダーの区間ラベル（例「1〜10％」）は数値のみなので記号だけ置換する
  const binLabel = (label: string) =>
    lang === "en" ? label.replace(/％/g, "%").replace(/〜/g, "–") : label;
  return (
    <div>
      {!compact && (
        <p className="note">
          {t(
            lang,
            `有効回答数：${agg.answered}人（対象${agg.applicable}人中）`,
            `Valid responses: ${people(lang, agg.answered)} (of ${people(lang, agg.applicable)} eligible)`
          )}
          {agg.unanswered > 0 &&
            t(
              lang,
              `／未回答：${agg.unanswered}人`,
              ` / No answer: ${people(lang, agg.unanswered)}`
            )}
          {agg.not_applicable > 0 &&
            t(
              lang,
              `／条件分岐による対象外：${agg.not_applicable}人`,
              ` / Not applicable due to branching: ${people(lang, agg.not_applicable)}`
            )}
          {question.type === "multi" &&
            t(
              lang,
              "／複数選択のため割合の合計は100％を超えることがあります",
              " / Multiple selections allowed, so percentages may add up to more than 100%."
            )}
        </p>
      )}
      {question.type === "text" ? (
        <p className="note">
          {t(
            lang,
            `自由記述の回答：${agg.answered}件（内容はここには表示せず、後から紹介の形で公開することがあります）`,
            `Free-text responses: ${agg.answered} (the contents are not shown here; they may be introduced publicly later)`
          )}
        </p>
      ) : (
        <>
          {agg.slider && (
            <div>
              <p>
                {t(
                  lang,
                  `数値回答：${agg.slider.numeric_n}人`,
                  `Numeric responses: ${people(lang, agg.slider.numeric_n)}`
                )}
                {agg.slider.numeric_n > 0 &&
                  t(
                    lang,
                    `／平均：${agg.slider.mean}％／中央値：${agg.slider.median}％／最小：${agg.slider.min}％／最大：${agg.slider.max}％`,
                    ` / Mean: ${agg.slider.mean}% / Median: ${agg.slider.median}% / Min: ${agg.slider.min}% / Max: ${agg.slider.max}%`
                  )}
              </p>
              {agg.slider.bins.map((b) => (
                <div key={b.label} className="rank-row">
                  <div className="rank-head">
                    <span>{binLabel(b.label)}</span>
                    <span className="note">
                      {t(
                        lang,
                        `${b.count}人（${pct(b.count, agg.slider!.numeric_n)}）`,
                        `${people(lang, b.count)} (${pct(b.count, agg.slider!.numeric_n)})`
                      )}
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
                <span>{optionLabel(o)}</span>
                <span className="note">
                  {t(
                    lang,
                    `${o.count}人（${pct(o.count, denom)}）`,
                    `${people(lang, o.count)} (${pct(o.count, denom)})`
                  )}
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
 * 表示言語（日本語/English）は親ページから渡されるか、なければ自身で判定する。
 */
export default function AiAgiSurveyResults({
  survey,
  lang: langProp,
  setLang: setLangProp,
}: {
  survey: GenericSurvey;
  lang?: Lang;
  setLang?: (l: Lang) => void;
}) {
  const [ownLang, ownSetLang] = useSurveyLang();
  const lang = langProp ?? ownLang;
  const setLang = setLangProp ?? ownSetLang;

  const [view, setView] = useState<View>("overall");
  const [filters, setFilters] = useState<Record<string, string>>({});
  const [overall, setOverall] = useState<AggResult | null>(null);
  const [groupResult, setGroupResult] = useState<AggResult | null>(null);
  const [groupBy, setGroupBy] = useState<string>("a1");
  const [focusQkey, setFocusQkey] = useState<string>("q1");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const questions = useMemo(() => localizedQuestions(lang), [lang]);
  const localizedByKey = useMemo(
    () => new Map(questions.map((q) => [q.key, q])),
    [questions]
  );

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
        // 言語切替で再取得しないよう、汎用エラーはセンチネルで保持して表示時に訳す
        setError(e instanceof Error ? e.message : "__fetch_failed__");
      }
      setLoading(false);
    })();
  }, [view, groupBy, fetchAgg]);

  const result = view === "overall" ? overall : groupResult;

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
    if (key === "__none__")
      return t(lang, "対象外・未回答", "Not applicable / no answer");
    if (key === "__hidden_job__")
      return t(lang, "職業別（非公開中）", "By occupation (not yet public)");
    if (key === "__hidden_major__")
      return t(lang, "専攻別（非公開中）", "By major (not yet public)");
    if (key === "__blocked_cross__")
      return t(lang, "表示できません", "Cannot be shown");
    if (view === "mbti") {
      return key === "unknown" ? unknownLabel(lang) : key;
    }
    return (
      localizedByKey.get(groupBy)?.options.find((o) => o.key === key)?.label ??
      key
    );
  }

  const displayTitle = lang === "en" ? aiAgiTitle(lang) : survey.title;
  const shareUrl = typeof window !== "undefined" ? window.location.href : "";
  const shareText = t(
    lang,
    `${survey.title}の集計 | 性格分析ドットコム`,
    `${displayTitle}: Results | Personality Analysis .com`
  );

  return (
    <div>
      <LangToggle lang={lang} setLang={setLang} />
      <p className="note">
        <Link href={`/survey${langSuffix(lang)}`}>
          {t(lang, "← アンケート一覧", "← All surveys")}
        </Link>
        {"　"}
        <Link href={`/survey/${survey.slug}${langSuffix(lang)}`}>
          {t(lang, "回答する", "Take the survey")}
        </Link>
        {"　"}
        <Link href={`/survey/${survey.slug}/ai-type${langSuffix(lang)}`}>
          {t(
            lang,
            "あなたのAIタイプ診断結果を見る",
            "See your AI type result"
          )}
        </Link>
      </p>
      <h1>
        {t(lang, `${displayTitle}：集計`, `${displayTitle}: Results`)}
      </h1>
      {result && (
        <p className="note">
          {t(
            lang,
            `回答者数：${result.total_all}人`,
            `Respondents: ${people(lang, result.total_all)}`
          )}
          {hasFilters &&
            t(
              lang,
              `（絞り込み後：${result.total}人）`,
              ` (after filtering: ${people(lang, result.total)})`
            )}
        </p>
      )}
      <p>
        <a
          href={`https://x.com/intent/tweet?text=${encodeURIComponent(shareText)}&url=${encodeURIComponent(shareUrl)}`}
          target="_blank"
          rel="noopener noreferrer"
        >
          {t(lang, "Xで共有する", "Share on X")}
        </a>
      </p>

      {result && result.total_all > 0 && (
        <>
          <h2>{t(lang, "MBTIタイプ別回答者数", "Respondents by MBTI type")}</h2>
          <div className="chip-row">
            {MBTI_DISPLAY_ORDER.map((mbti) => {
              const c = result.mbti_counts.find((x) => x.key === mbti);
              return (
                <span key={mbti} className="chip">
                  {mbti === "unknown" ? unknownLabel(lang) : mbti}
                  {t(
                    lang,
                    `：${c?.count ?? 0}人`,
                    `: ${people(lang, c?.count ?? 0)}`
                  )}
                </span>
              );
            })}
          </div>
        </>
      )}

      <AiTypeAggregate surveyId={survey.id} filters={filterPayload} lang={lang} />

      <details className="card">
        <summary>{t(lang, "属性で絞り込む", "Filter by attribute")}</summary>
        <div className="form-filter-grid">
          {FILTER_QUESTIONS.filter(
            (qk) =>
              !(qk === "a2" && result?.job_hidden) &&
              !(qk === "a5" && result?.major_hidden) &&
              !(view === "mbti" && (qk === "a1" || qk === "a2")) &&
              !(filters.a3 && (qk === "a1" || qk === "a2")) &&
              !((filters.a1 || filters.a2) && qk === "a3")
          ).map((qk) => {
            const q = localizedByKey.get(qk)!;
            return (
              <label key={qk}>
                {q.code}. {q.title}
                <select
                  value={filters[qk] ?? ""}
                  onChange={(e) =>
                    setFilters((prev) => ({ ...prev, [qk]: e.target.value }))
                  }
                >
                  <option value="">{t(lang, "すべて", "All")}</option>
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
            {t(lang, "絞り込みを解除する", "Clear filters")}
          </button>
        )}
        <p className="note">
          {t(
            lang,
            "複数の属性を選ぶと、すべてに当てはまる回答者だけに絞り込みます。対象が1人でも内訳を表示します。",
            "Selecting multiple attributes narrows the results to respondents matching all of them. Breakdowns are shown even if only one respondent matches."
          )}
        </p>
      </details>

      <div className="chip-row">
        {(
          [
            ["overall", "全体の集計", "Overall results"],
            ["mbti", "MBTIタイプ別", "By MBTI type"],
            ["attribute", "属性別", "By attribute"],
          ] as [View, string, string][]
        ).map(([v, ja, en]) => (
          <button
            key={v}
            type="button"
            className={view === v ? "chip selected" : "chip"}
            onClick={() => setView(v)}
          >
            {t(lang, ja, en)}
          </button>
        ))}
      </div>

      {view !== "overall" && (
        <div className="form-filter-grid">
          {view === "attribute" && (
            <label>
              {t(lang, "集計軸", "Breakdown by")}
              <select
                value={groupBy}
                onChange={(e) => setGroupBy(e.target.value)}
              >
                {Object.entries(GROUP_LABELS).filter(([k]) => !(k === "a2" && result?.job_hidden) && !(k === "a5" && result?.major_hidden)).map(([k, label]) => (
                  <option key={k} value={k}>
                    {t(lang, label.ja, label.en)}
                  </option>
                ))}
              </select>
            </label>
          )}
          <label>
            {t(lang, "設問へジャンプ", "Jump to question")}
            <select
              value={focusQkey}
              onChange={(e) => {
                setFocusQkey(e.target.value);
                document
                  .querySelector(`[id$="-${e.target.value}"]`)
                  ?.scrollIntoView({ behavior: "smooth" });
              }}
            >
              {questions.map((q) => (
                <option key={q.key} value={q.key}>
                  {q.code}. {q.title}
                </option>
              ))}
            </select>
          </label>
        </div>
      )}

      {loading && <p>{t(lang, "読み込み中…", "Loading…")}</p>}
      {error && (
        <p className="message error">
          {error === "__fetch_failed__"
            ? t(lang, "集計の取得に失敗しました", "Failed to load the results.")
            : error}
        </p>
      )}

      {!loading && result && result.total_all === 0 && (
        <p>{t(lang, "まだ回答がありません。", "No responses yet.")}</p>
      )}

      {!loading && view === "overall" && overall && overall.total_all > 0 && (
        <>
          {overall.total < 30 && (
            <p className="message info">
              {t(
                lang,
                `回答者数が${overall.total}人とまだ少ないため、割合は大きく変動します。参考程度に見てください。`,
                `With only ${people(lang, overall.total)} so far, percentages may shift a lot. Please treat them as a rough guide.`
              )}
            </p>
          )}
          {overall.groups[0]?.suppressed ? (
            <p className="message info">
              {t(
                lang,
                "絞り込み後の対象がいないため、内訳を表示していません。",
                "No respondents match the current filters, so no breakdown is shown."
              )}
            </p>
          ) : (
            AI_AGI_SECTIONS.map((section) => (
              <div key={section.id}>
                <h2>{localizedSectionTitle(section.id, lang)}</h2>
                {questions.filter((q) => q.section === section.id).map(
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
                        <QuestionAggregate question={q} agg={agg} lang={lang} />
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
            {view === "mbti"
              ? t(lang, "MBTIタイプ別", "By MBTI type")
              : t(lang, GROUP_LABELS[groupBy].ja, GROUP_LABELS[groupBy].en)}
            {t(
              lang,
              "（スクロールで全設問が見えます）",
              " (scroll to see all questions)"
            )}
          </h2>
          {(groupBy === "a2" || groupBy === "a5" || groupBy === "b1" || groupBy === "b2") &&
            view === "attribute" && (
              <p className="note">
                {t(
                  lang,
                  "複数選択の属性のため、回答者は複数のグループに重複して数えられます。",
                  "This attribute allows multiple selections, so respondents may be counted in more than one group."
                )}
              </p>
            )}
          {orderedGroups.length === 0 && (
            <p>{t(lang, "まだ回答がありません。", "No responses yet.")}</p>
          )}
          {orderedGroups.map((g) => (
            <div key={g.key} className="card">
              <h3 style={{ marginTop: 0 }}>
                {groupLabel(g.key)}
                {t(
                  lang,
                  `（${g.respondents}人）`,
                  ` (${people(lang, g.respondents)})`
                )}
              </h3>
              {g.suppressed ? (
                <p className="note">
                  {g.key === "__hidden_job__"
                    ? t(
                        lang,
                        "職業別集計は、回答が30件集まるまで非公開です。",
                        "The breakdown by occupation stays hidden until 30 responses are collected."
                      )
                    : g.key === "__hidden_major__"
                      ? t(
                          lang,
                          "専攻別集計は、回答が30件集まるまで非公開です。",
                          "The breakdown by major stays hidden until 30 responses are collected."
                        )
                      : g.key === "__blocked_cross__"
                        ? t(
                            lang,
                            "MBTIと年齢・職業は結び付けて表示しません。",
                            "MBTI is not cross-tabulated with age or occupation."
                          )
                        : t(
                            lang,
                            "回答者がいないため、内訳を表示していません。",
                            "There are no respondents in this group, so no breakdown is shown."
                          )}
                </p>
              ) : (
                <>
                  {g.respondents < 30 && (
                    <p className="note">
                      {t(
                        lang,
                        `サンプル数が少ない（${g.respondents}人）ため参考程度に。`,
                        `Small sample (${people(lang, g.respondents)}); please treat this as a rough guide.`
                      )}
                    </p>
                  )}
                  {AI_AGI_SECTIONS.map((section) => (
                    <div key={section.id}>
                      <h4>{localizedSectionTitle(section.id, lang)}</h4>
                      {questions.filter(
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
                            <QuestionAggregate question={q} agg={agg} lang={lang} />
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

      <p className="note" style={{ marginTop: 16 }}>
        {t(
          lang,
          SURVEY_DISCLAIMER,
          "These results reflect the tendencies of respondents on this site and do not scientifically prove properties of MBTI types as a whole."
        )}
      </p>
    </div>
  );
}
