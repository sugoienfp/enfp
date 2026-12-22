"use client";

import { useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { MBTI_DISPLAY_ORDER, questionByKey } from "@/lib/aiAgiSurvey";
import { AI_AXES, AI_TYPES, aiTypeByCode } from "@/lib/aiType";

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
interface Agg {
  total_all: number;
  total?: number;
  typed?: number;
  blocked_cross?: boolean;
  hidden_attribute?: boolean;
  type_counts?: TypeCount[];
  mbti_type_counts?: MbtiTypeCount[];
  mbti_axis_avg?: MbtiAxisAvg[];
  type_stats?: TypeStats[];
}

function pct(n: number, denom: number): string {
  return denom > 0 ? `${Math.round((n / denom) * 1000) / 10}%` : "—";
}

function Bars({ rows, denom }: { rows: { label: string; count: number }[]; denom: number }) {
  return (
    <div>
      {rows.map((r) => (
        <div key={r.label} className="rank-row">
          <div className="rank-head">
            <span>{r.label}</span>
            <span className="note">{r.count}人（{pct(r.count, denom)}）</span>
          </div>
          <div className="rank-bar-bg">
            <div className="rank-bar" style={{ width: `${denom > 0 ? (r.count / denom) * 100 : 0}%` }} />
          </div>
        </div>
      ))}
    </div>
  );
}

function optionLabel(qkey: string, okey: string): string {
  return questionByKey.get(qkey)?.options.find((o) => o.key === okey)?.label ?? okey;
}

function countsToRows(qkey: string, counts: Record<string, number>) {
  const order = questionByKey.get(qkey)?.options.map((o) => o.key) ?? [];
  return order
    .filter((k) => counts[k])
    .map((k) => ({ label: optionLabel(qkey, k), count: counts[k] }));
}

/** AIタイプ16種類の集計（既存回答者も遡及的に判定して含める） */
export default function AiTypeAggregate({
  surveyId,
  filters,
}: {
  surveyId: number;
  filters: Record<string, string[]>;
}) {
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
    () => new Map((agg?.type_counts ?? []).map((t) => [t.code, t.count])),
    [agg]
  );
  const mbtisPresent = useMemo(() => {
    const present = new Set((agg?.mbti_axis_avg ?? []).map((m) => m.mbti));
    return MBTI_DISPLAY_ORDER.filter((t) => present.has(t));
  }, [agg]);

  if (error) return <p className="message error">AIタイプ集計の取得に失敗しました：{error}</p>;
  if (!agg) return <p>AIタイプ集計を読み込み中…</p>;
  if (agg.blocked_cross)
    return (
      <div className="card">
        <h2>AIへの向き合い方16タイプ集計</h2>
        <p className="note">MBTIと年齢・職業は結び付けて表示しません。絞り込みを解除してください。</p>
      </div>
    );
  if (agg.hidden_attribute)
    return (
      <div className="card">
        <h2>AIへの向き合い方16タイプ集計</h2>
        <p className="note">職業・専攻による絞り込みは、回答が30件集まるまで非公開です。</p>
      </div>
    );

  const mbtiSel = mbtiFocus || mbtisPresent[0] || "";
  const mbtiRows = AI_TYPES.map((t) => ({
    label: `${t.code}／${t.name}`,
    count:
      agg.mbti_type_counts?.find((x) => x.mbti === mbtiSel && x.code === t.code)?.count ?? 0,
  })).filter((r) => r.count > 0);
  const mbtiTyped = mbtiRows.reduce((a, r) => a + r.count, 0);

  const typeSel = typeFocus || agg.type_counts?.[0]?.code || "";
  const typeMbtiRows = MBTI_DISPLAY_ORDER.map((m) => ({
    label: m === "unknown" ? "不明・未診断" : m,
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
        return {
          label: kind === "type"
            ? (x.mbti === "unknown" ? "不明・未診断" : x.mbti)
            : `${x.code}／${aiTypeByCode.get(x.code)?.name ?? ""}`,
          count: x.count,
          lift,
        };
      })
      .sort((a, b) => b.lift - a.lift || b.count - a.count)
      .slice(0, 3);
  };

  return (
    <div>
      <h2>AIへの向き合い方16タイプ集計</h2>
      <p className="note">
        回答内容から判定した分布です（判定可能 {typed}人／対象 {agg.total ?? 0}人
        {agg.total != null && typed < agg.total && `、判定保留 ${agg.total - typed}人`}）。
        下の「属性で絞り込む」の条件がそのまま適用されます。サンプル数が少ないグループは参考程度に見てください。
      </p>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>全体分布（16タイプ）</h3>
        <Bars
          denom={typed}
          rows={AI_TYPES.map((t) => ({
            label: `${t.code}／${t.name}`,
            count: typeCountMap.get(t.code) ?? 0,
          }))}
        />
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>MBTIタイプ別のAIタイプ分布</h3>
        <select className="form-select" value={mbtiSel} onChange={(e) => setMbtiFocus(e.target.value)}>
          {mbtisPresent.map((m) => (
            <option key={m} value={m}>{m === "unknown" ? "不明・未診断" : m}</option>
          ))}
        </select>
        <p className="note">判定可能 {mbtiTyped}人</p>
        {mbtiRows.length > 0 ? <Bars denom={mbtiTyped} rows={mbtiRows} /> : <p className="note">判定可能な回答がありません。</p>}
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>MBTI別の4軸平均スコア</h3>
        <p className="note">
          {AI_AXES.map((a) => `${a.title}：100に近いほど${a.highName}（${a.highCode}）、0に近いほど${a.lowName}（${a.lowCode}）`).join("／")}
        </p>
        <div className="ai-table-wrap">
          <table className="ai-table">
            <thead>
              <tr><th>MBTI</th><th>人数</th><th>未来認識</th><th>技術への態度</th><th>人間観</th><th>行動変容</th></tr>
            </thead>
            <tbody>
              {MBTI_DISPLAY_ORDER.map((m) => {
                const row = agg.mbti_axis_avg?.find((x) => x.mbti === m);
                if (!row) return null;
                const cell = (v: number | null, n: number) =>
                  v == null ? "—" : `${v}（${n}人）`;
                return (
                  <tr key={m}>
                    <td>{m === "unknown" ? "不明・未診断" : m}</td>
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
        <h3 style={{ marginTop: 0 }}>AIタイプ別の内訳</h3>
        <select className="form-select" value={typeSel} onChange={(e) => setTypeFocus(e.target.value)}>
          {AI_TYPES.map((t) => (
            <option key={t.code} value={t.code}>
              {t.code}／{t.name}（{typeCountMap.get(t.code) ?? 0}人）
            </option>
          ))}
        </select>
        {stats ? (
          <div>
            <p className="note">{aiTypeByCode.get(typeSel)?.description}</p>
            <h4>MBTI分布（{typeTyped}人）</h4>
            <Bars denom={typeTyped} rows={typeMbtiRows} />
            <h4>p(doom)</h4>
            <p>
              数値回答 {stats.pdoom_n}人
              {stats.pdoom_n > 0 && <>／平均 {stats.pdoom_mean}％／中央値 {stats.pdoom_median}％</>}
            </p>
            <h4>AGI実現時期の予測</h4>
            <Bars denom={stats.n} rows={countsToRows("q1", stats.q1_counts)} />
            <h4>課金率</h4>
            <p>自己負担で課金している人：{stats.paid_n}人／{stats.paid_denom}人（{pct(stats.paid_n, stats.paid_denom)}）</p>
            <h4>職業代替予測</h4>
            <p>自分の職業がAIに代替されると思う人（強く／ややそう思う）：{stats.c1_agree_n}人／{stats.c1_n}人（{pct(stats.c1_agree_n, stats.c1_n)}）</p>
            <h4>人生設計の変化</h4>
            <Bars denom={stats.n} rows={countsToRows("q18", stats.q18_counts)} />
          </div>
        ) : (
          <p className="note">このタイプの回答者はまだいません。</p>
        )}
      </div>
      <div className="card">
        <h3 style={{ marginTop: 0 }}>MBTIとAIタイプの出現傾向（実際の回答データ）</h3>
        <p className="note">
          単純な人数の多さではなく、回答者全体のMBTI構成比と比較して、そのグループに該当しやすいか（出現倍率）を示しています。
          判定可能 {typed}人の集計で、回答数が少ないため参考値です。
          結果画面の「MBTIで例えると……」はイメージ上の対応であり、こちらの統計とは別物です。
        </p>
        <h4>各AIタイプに該当しやすいMBTI</h4>
        {AI_TYPES.map((t) => {
          const n = typeCountMap.get(t.code) ?? 0;
          if (n === 0) return null;
          const rows = liftRows("type", t.code);
          return (
            <p key={t.code} style={{ margin: "6px 0" }}>
              <strong>{t.code}／{t.name}（{n}人）</strong>：
              {rows.length > 0
                ? rows.map((r) => `${r.label} ${r.count}人・出現倍率${r.lift.toFixed(1)}倍`).join("、")
                : "—"}
            </p>
          );
        })}
        <h4>各MBTIに該当しやすいAIタイプ</h4>
        {MBTI_DISPLAY_ORDER.map((m) => {
          const n = mbtiTotal(m);
          if (n === 0) return null;
          const rows = liftRows("mbti", m);
          return (
            <p key={m} style={{ margin: "6px 0" }}>
              <strong>{m === "unknown" ? "不明・未診断" : m}（{n}人）</strong>：
              {rows.length > 0
                ? rows.map((r) => `${r.label} ${r.count}人・出現倍率${r.lift.toFixed(1)}倍`).join("、")
                : "—"}
            </p>
          );
        })}
      </div>
      <p className="note">
        本診断は既存の回答内容を独自の仮説的な分類体系によって整理するものであり、学術的に妥当性が検証された心理検査ではありません。
      </p>
    </div>
  );
}
