"use client";

import { useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { t, useSurveyLang, type Lang } from "@/lib/i18n";
import {
  MBTI_DISPLAY_ORDER,
  localizedQuestion,
  questionByKey,
} from "@/lib/aiAgiSurvey";
import { AI_AXES, AI_TYPES, aiTypeByCode, localizedAxis, localizedType, type AiTypeDef } from "@/lib/aiType";

interface TypeCount { code: string; count: number }
interface MbtiTypeCount { mbti: string; code: string; count: number }
interface MbtiAxisAvg {
  mbti: string; n: number;
  axis1: number | null; axis1_n: number;
  axis2: number | null; axis2_n: number;
  axis3: number | null; axis3_n: number;
  axis4: number | null; axis4_n: number;
}
interface TypeStats {
  code: string; n: number;
  pdoom_n: number; pdoom_mean: number | null; pdoom_median: number | null;
  paid_n: number; paid_denom: number;
  c1_agree_n: number; c1_n: number;
  q1_counts: Record<string, number>;
  q18_counts: Record<string, number>;
}
interface AxisStats {
  axis: number; high: number; low: number;
  neutral: number; unknown: number; missing: number;
}
interface Agg {
  total_all: number;
  total?: number;
  typed?: number;
  blocked_cross?: boolean;
  hidden_attribute?: boolean;
  type_counts?: TypeCount[];
  mbti_type_counts?: MbtiTypeCount[];
  mbti_axis_avg?: MbtiAxisAvg[];
  axis_stats?: AxisStats[];
  type_stats?: TypeStats[];
}

function typeName(type: AiTypeDef, lang: Lang): string {
  return localizedType(type, lang).name;
}
function typeDescription(type: AiTypeDef | undefined, lang: Lang): string {
  return type ? localizedType(type, lang).description : "";
}
function axisTitle(axis: (typeof AI_AXES)[number], lang: Lang): string {
  return localizedAxis(axis, lang).title;
}
function axisHighName(axis: (typeof AI_AXES)[number], lang: Lang): string {
  return localizedAxis(axis, lang).highName;
}
function axisLowName(axis: (typeof AI_AXES)[number], lang: Lang): string {
  return localizedAxis(axis, lang).lowName;
}

/** 人数表示（日本語：◯人 / 英語：◯ respondent(s)） */
function people(lang: Lang, n: number): string {
  return t(lang, `${n}人`, `${n} respondent${n === 1 ? "" : "s"}`);
}

function unknownLabel(lang: Lang): string {
  return t(lang, "不明・未診断", "Don't know / not tested");
}

function pct(n: number, denom: number): string {
  return denom > 0 ? `${Math.round((n / denom) * 1000) / 10}%` : "—";
}

function Bars({ rows, denom, lang }: { rows: { label: string; count: number }[]; denom: number; lang: Lang }) {
  return (
    <div>
      {rows.map((r) => (
        <div key={r.label} className="rank-row">
          <div className="rank-head">
            <span>{r.label}</span>
            <span className="note">
              {t(lang, `${r.count}人（${pct(r.count, denom)}）`, `${people(lang, r.count)} (${pct(r.count, denom)})`)}
            </span>
          </div>
          <div className="rank-bar-bg">
            <div className="rank-bar" style={{ width: `${denom > 0 ? (r.count / denom) * 100 : 0}%` }} />
          </div>
        </div>
      ))}
    </div>
  );
}

function optionLabel(qkey: string, okey: string, lang: Lang): string {
  const q = questionByKey.get(qkey);
  if (!q) return okey;
  return localizedQuestion(q, lang).options.find((o) => o.key === okey)?.label ?? okey;
}

function countsToRows(qkey: string, counts: Record<string, number>, lang: Lang) {
  const order = questionByKey.get(qkey)?.options.map((o) => o.key) ?? [];
  return order
    .filter((k) => counts[k])
    .map((k) => ({ label: optionLabel(qkey, k, lang), count: counts[k] }));
}

/** AIタイプ17種類の集計（既存回答者も遡及的に判定して含める）。
 *  表示言語は親から渡されるか、なければ自身で判定する。 */
export default function AiTypeAggregate({
  surveyId,
  filters,
  lang: langProp,
}: {
  surveyId: number;
  filters: Record<string, string[]>;
  lang?: Lang;
}) {
  const [ownLang] = useSurveyLang();
  const lang = langProp ?? ownLang;
  const [agg, setAgg] = useState<Agg | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [mbtiFocus, setMbtiFocus] = useState<string>("");
  const [typeFocus, setTypeFocus] = useState<string>("");
  const filterKey = JSON.stringify(filters);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data, error: err } = await supabase.rpc("ai_type_aggregate", {
        p_survey_id: surveyId,
        p_filters: JSON.parse(filterKey),
      });
      if (err) {
        setError(err.message);
        return;
      }
      setError(null);
      setAgg(data as Agg);
    })();
  }, [surveyId, filterKey]);

  const typed = agg?.typed ?? 0;
  const typeCountMap = useMemo(
    () => new Map((agg?.type_counts ?? []).map((tp) => [tp.code, tp.count])),
    [agg]
  );
  const mbtisPresent = useMemo(() => {
    const present = new Set((agg?.mbti_axis_avg ?? []).map((m) => m.mbti));
    return MBTI_DISPLAY_ORDER.filter((tp) => present.has(tp));
  }, [agg]);

  const heading = t(lang, "AIへの向き合い方17タイプ集計", "Orientation Toward AI: 17-Type Results");

  if (error)
    return (
      <p className="message error">
        {t(lang, `AIタイプ集計の取得に失敗しました：${error}`, `Failed to load the AI type results: ${error}`)}
      </p>
    );
  if (!agg) return <p>{t(lang, "AIタイプ集計を読み込み中…", "Loading AI type results…")}</p>;
  if (agg.blocked_cross)
    return (
      <div className="card">
        <h2>{heading}</h2>
        <p className="note">
          {t(
            lang,
            "MBTIと年齢・職業は結び付けて表示しません。絞り込みを解除してください。",
            "MBTI is not cross-tabulated with age or occupation. Please clear the filters."
          )}
        </p>
      </div>
    );
  if (agg.hidden_attribute)
    return (
      <div className="card">
        <h2>{heading}</h2>
        <p className="note">
          {t(
            lang,
            "職業・専攻による絞り込みは、回答が30件集まるまで非公開です。",
            "Filtering by occupation or major stays hidden until 30 responses are collected."
          )}
        </p>
      </div>
    );

  const mbtiSel = mbtiFocus || mbtisPresent[0] || "";
  const mbtiRows = AI_TYPES.map((tp) => ({
    label: `${tp.code}／${typeName(tp, lang)}`,
    count:
      agg.mbti_type_counts?.find((x) => x.mbti === mbtiSel && x.code === tp.code)?.count ?? 0,
  })).filter((r) => r.count > 0);
  const mbtiTyped = mbtiRows.reduce((a, r) => a + r.count, 0);

  const typeSel = typeFocus || agg.type_counts?.[0]?.code || "";
  const typeMbtiRows = MBTI_DISPLAY_ORDER.map((m) => ({
    label: m === "unknown" ? unknownLabel(lang) : m,
    count:
      agg.mbti_type_counts?.find((x) => x.code === typeSel && x.mbti === m)?.count ?? 0,
  })).filter((r) => r.count > 0);
  const typeTyped = typeMbtiRows.reduce((a, r) => a + r.count, 0);
  const stats = agg.type_stats?.find((s) => s.code === typeSel);

  // 出現傾向：グループ内の構成比 ÷ 全体の構成比（1.0で全体並み）
  const cross = agg.mbti_type_counts ?? [];
  const mbtiTotal = (m: string) =>
    cross.filter((x) => x.mbti === m).reduce((a, x) => a + x.count, 0);
  const liftRows = (kind: "type" | "mbti", key: string) => {
    if (typed === 0) return [];
    const groupN = kind === "type" ? (typeCountMap.get(key) ?? 0) : mbtiTotal(key);
    if (groupN === 0) return [];
    return cross
      .filter((x) => (kind === "type" ? x.code === key : x.mbti === key) && x.count > 0)
      .map((x) => {
        const otherTotal = kind === "type" ? mbtiTotal(x.mbti) : (typeCountMap.get(x.code) ?? 0);
        const lift = otherTotal > 0 ? (x.count / groupN) / (otherTotal / typed) : 0;
        const otherType = aiTypeByCode.get(x.code);
        return {
          label: kind === "type"
            ? (x.mbti === "unknown" ? unknownLabel(lang) : x.mbti)
            : `${x.code}／${otherType ? typeName(otherType, lang) : ""}`,
          count: x.count,
          lift,
        };
      })
      .sort((a, b) => b.lift - a.lift || b.count - a.count)
      .slice(0, 3);
  };

  const liftText = (rows: ReturnType<typeof liftRows>) =>
    rows.length > 0
      ? rows
          .map((r) =>
            t(
              lang,
              `${r.label} ${r.count}人・出現倍率${r.lift.toFixed(1)}倍`,
              `${r.label}: ${people(lang, r.count)}, lift ${r.lift.toFixed(1)}×`
            )
          )
          .join(t(lang, "、", "; "))
      : "—";

  return (
    <div>
      <h2>{heading}</h2>
      <p className="note">
        {t(
          lang,
          `回答内容から判定した分布です（判定可能 ${typed}人／対象 ${agg.total ?? 0}人${agg.total != null && typed < agg.total ? `、判定保留 ${agg.total - typed}人` : ""}）。下の「属性で絞り込む」の条件がそのまま適用されます。サンプル数が少ないグループは参考程度に見てください。`,
          `This distribution is classified from the survey answers (${people(lang, typed)} classifiable of ${people(lang, agg.total ?? 0)} in scope${agg.total != null && typed < agg.total ? `; ${people(lang, agg.total - typed)} pending classification` : ""}). The "Filter by attribute" conditions below apply as-is. Please treat groups with small samples as a rough guide.`
        )}
      </p>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>{t(lang, "全体分布（17タイプ）", "Overall distribution (17 types)")}</h3>
        <Bars
          lang={lang}
          denom={typed}
          rows={AI_TYPES.map((tp) => ({
            label: `${tp.code}／${typeName(tp, lang)}`,
            count: typeCountMap.get(tp.code) ?? 0,
          }))}
        />
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>{t(lang, "四軸別の内訳", "Breakdown by axis")}</h3>
        <p className="note">
          {t(
            lang,
            "両極・中庸（50点）・判断保留（「分からない」等で判定できない軸）・未回答等を区別しています。中庸は分類上、低側（E・S・H・O）のコードとして数えています。判断保留の軸が3軸以上の人はU（未形成型）、2軸以下の人はその軸を便宜的にE・S・H・O側として16タイプに分類しています。",
            "Each axis distinguishes the two poles, neutral (50 points), judgment on hold (axes that could not be judged due to \"don't know\" answers), and unanswered/insufficient. Neutral counts as the low-side code (E/S/H/O) for classification. People with judgment on hold on 3 or more axes are U (Undefined); with 2 or fewer, those axes count as E/S/H/O for classification into the 16 types."
          )}
        </p>
        {AI_AXES.map((axis, i) => {
          const st = agg.axis_stats?.find((x) => x.axis === i + 1);
          if (!st) return null;
          const la = localizedAxis(axis, lang);
          return (
            <div key={axis.id}>
              <h4>{la.title}</h4>
              <Bars
                lang={lang}
                denom={agg.total ?? 0}
                rows={[
                  { label: `${axis.highCode}／${la.highName}`, count: st.high },
                  { label: `${axis.lowCode}／${la.lowName}`, count: st.low },
                  { label: t(lang, "中庸（50点）", "Neutral (50 points)"), count: st.neutral },
                  { label: t(lang, "判断保留", "Judgment on hold"), count: st.unknown },
                  { label: t(lang, "未回答・判定保留", "Unanswered / not judged"), count: st.missing },
                ]}
              />
            </div>
          );
        })}
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>{t(lang, "MBTIタイプ別のAIタイプ分布", "AI type distribution by MBTI type")}</h3>
        <select className="form-select" value={mbtiSel} onChange={(e) => setMbtiFocus(e.target.value)}>
          {mbtisPresent.map((m) => (
            <option key={m} value={m}>{m === "unknown" ? unknownLabel(lang) : m}</option>
          ))}
        </select>
        <p className="note">
          {t(lang, `判定可能 ${mbtiTyped}人`, `${people(lang, mbtiTyped)} classifiable`)}
        </p>
        {mbtiRows.length > 0 ? (
          <Bars lang={lang} denom={mbtiTyped} rows={mbtiRows} />
        ) : (
          <p className="note">{t(lang, "判定可能な回答がありません。", "No classifiable responses.")}</p>
        )}
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>{t(lang, "MBTI別の4軸平均スコア", "Average scores on the four axes by MBTI")}</h3>
        <p className="note">
          {AI_AXES.map((a) =>
            t(
              lang,
              `${a.title}：100に近いほど${a.highName}（${a.highCode}）、0に近いほど${a.lowName}（${a.lowCode}）`,
              `${axisTitle(a, lang)}: closer to 100 = ${axisHighName(a, lang)} (${a.highCode}), closer to 0 = ${axisLowName(a, lang)} (${a.lowCode})`
            )
          ).join(t(lang, "／", "; "))}
        </p>
        <div className="ai-table-wrap">
          <table className="ai-table">
            <thead>
              <tr>
                <th>MBTI</th>
                <th>{t(lang, "人数", "Respondents")}</th>
                {AI_AXES.map((a) => (
                  <th key={a.id}>{axisTitle(a, lang)}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {MBTI_DISPLAY_ORDER.map((m) => {
                const row = agg.mbti_axis_avg?.find((x) => x.mbti === m);
                if (!row) return null;
                const cell = (v: number | null, n: number) =>
                  v == null
                    ? "—"
                    : t(lang, `${v}（${n}人）`, `${v} (${people(lang, n)})`);
                return (
                  <tr key={m}>
                    <td>{m === "unknown" ? unknownLabel(lang) : m}</td>
                    <td>{row.n}</td>
                    <td>{cell(row.axis1, row.axis1_n)}</td>
                    <td>{cell(row.axis2, row.axis2_n)}</td>
                    <td>{cell(row.axis3, row.axis3_n)}</td>
                    <td>{cell(row.axis4, row.axis4_n)}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>{t(lang, "AIタイプ別の内訳", "Breakdown by AI type")}</h3>
        <select className="form-select" value={typeSel} onChange={(e) => setTypeFocus(e.target.value)}>
          {AI_TYPES.map((tp) => (
            <option key={tp.code} value={tp.code}>
              {tp.code}／{typeName(tp, lang)}
              {t(
                lang,
                `（${typeCountMap.get(tp.code) ?? 0}人）`,
                ` (${people(lang, typeCountMap.get(tp.code) ?? 0)})`
              )}
            </option>
          ))}
        </select>
        {stats ? (
          <div>
            <p className="note">{typeDescription(aiTypeByCode.get(typeSel), lang)}</p>
            <h4>
              {t(
                lang,
                `MBTI分布（${typeTyped}人）`,
                `MBTI distribution (${people(lang, typeTyped)})`
              )}
            </h4>
            <Bars lang={lang} denom={typeTyped} rows={typeMbtiRows} />
            <h4>p(doom)</h4>
            <p>
              {t(
                lang,
                `数値回答 ${stats.pdoom_n}人${stats.pdoom_n > 0 ? `／平均 ${stats.pdoom_mean}％／中央値 ${stats.pdoom_median}％` : ""}`,
                `Numeric responses: ${people(lang, stats.pdoom_n)}${stats.pdoom_n > 0 ? ` / Mean ${stats.pdoom_mean}% / Median ${stats.pdoom_median}%` : ""}`
              )}
            </p>
            <h4>{t(lang, "AGI実現時期の予測", "Predicted timing of AGI")}</h4>
            <Bars lang={lang} denom={stats.n} rows={countsToRows("q1", stats.q1_counts, lang)} />
            <h4>{t(lang, "課金率", "Paid-plan rate")}</h4>
            <p>
              {t(
                lang,
                `自己負担で課金している人：${stats.paid_n}人／${stats.paid_denom}人（${pct(stats.paid_n, stats.paid_denom)}）`,
                `Paying out of pocket: ${people(lang, stats.paid_n)} of ${people(lang, stats.paid_denom)} (${pct(stats.paid_n, stats.paid_denom)})`
              )}
            </p>
            <h4>{t(lang, "職業代替予測", "Expected job replacement")}</h4>
            <p>
              {t(
                lang,
                `自分の職業がAIに代替されると思う人（強く／ややそう思う）：${stats.c1_agree_n}人／${stats.c1_n}人（${pct(stats.c1_agree_n, stats.c1_n)}）`,
                `Think their own job will be replaced by AI (strongly / somewhat agree): ${people(lang, stats.c1_agree_n)} of ${people(lang, stats.c1_n)} (${pct(stats.c1_agree_n, stats.c1_n)})`
              )}
            </p>
            <h4>{t(lang, "人生設計の変化", "Changes to life plans")}</h4>
            <Bars lang={lang} denom={stats.n} rows={countsToRows("q18", stats.q18_counts, lang)} />
          </div>
        ) : (
          <p className="note">
            {t(lang, "このタイプの回答者はまだいません。", "No respondents of this type yet.")}
          </p>
        )}
      </div>
      <div className="card">
        <h3 style={{ marginTop: 0 }}>
          {t(
            lang,
            "MBTIとAIタイプの出現傾向（実際の回答データ）",
            "How MBTI and AI types co-occur (actual response data)"
          )}
        </h3>
        <p className="note">
          {t(
            lang,
            `単純な人数の多さではなく、回答者全体のMBTI構成比と比較して、そのグループに該当しやすいか（出現倍率）を示しています。判定可能 ${typed}人の集計で、回答数が少ないため参考値です。結果画面の「MBTIで例えると……」はイメージ上の対応であり、こちらの統計とは別物です。`,
            `Rather than raw counts, this shows how likely each group is to fall into a category compared with the overall MBTI composition of respondents (lift). Based on ${people(lang, typed)} classifiable; with so few responses, treat these as reference values. The "If compared to MBTI…" correspondence on the result screen is impression-based and separate from these statistics.`
          )}
        </p>
        <h4>{t(lang, "各AIタイプに該当しやすいMBTI", "MBTI types most over-represented in each AI type")}</h4>
        {AI_TYPES.map((tp) => {
          const n = typeCountMap.get(tp.code) ?? 0;
          if (n === 0) return null;
          const rows = liftRows("type", tp.code);
          return (
            <p key={tp.code} style={{ margin: "6px 0" }}>
              <strong>
                {tp.code}／{typeName(tp, lang)}
                {t(lang, `（${n}人）`, ` (${people(lang, n)})`)}
              </strong>
              {t(lang, "：", ": ")}
              {liftText(rows)}
            </p>
          );
        })}
        <h4>{t(lang, "各MBTIに該当しやすいAIタイプ", "AI types most over-represented in each MBTI type")}</h4>
        {MBTI_DISPLAY_ORDER.map((m) => {
          const n = mbtiTotal(m);
          if (n === 0) return null;
          const rows = liftRows("mbti", m);
          return (
            <p key={m} style={{ margin: "6px 0" }}>
              <strong>
                {m === "unknown" ? unknownLabel(lang) : m}
                {t(lang, `（${n}人）`, ` (${people(lang, n)})`)}
              </strong>
              {t(lang, "：", ": ")}
              {liftText(rows)}
            </p>
          );
        })}
      </div>
      <p className="note">
        {t(
          lang,
          "本診断は既存の回答内容を独自の仮説的な分類体系によって整理するものであり、学術的に妥当性が検証された心理検査ではありません。",
          "This classification organizes existing responses using an original, hypothetical typology; it is not a psychological test whose academic validity has been established."
        )}
      </p>
    </div>
  );
}
