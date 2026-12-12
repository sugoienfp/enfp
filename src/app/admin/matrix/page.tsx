"use client";

import Link from "next/link";
import { useCallback, useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { OWNER_USER_ID } from "@/lib/constants";
import type { GenericSurvey } from "@/lib/genericSurvey";
import {
  MATRIX_VALUES,
  loadMatrixStructure,
  matrixReliabilityLabel,
  matrixValueMeta,
  type MatrixItem,
} from "@/lib/matrixSurvey";

interface AggregateRow {
  group_key: string;
  item_id: number;
  label: string;
  value: number;
  votes: number;
  respondents: number;
}

interface AdminResponseRow {
  id: number;
  mbti: string | null;
  enneagram: string | null;
  reliability: string | null;
  created_at: string;
  answers: Record<string, number>;
}

const GROUP_OPTIONS = [
  { key: "all", label: "回答者全体" },
  { key: "mbti", label: "MBTI別" },
  { key: "enneagram", label: "エニアグラム別" },
  { key: "reliability", label: "自己分析の程度別" },
  { key: "mbti_enneagram", label: "MBTI×エニアグラム別" },
] as const;

function groupLabel(groupBy: string, key: string): string {
  if (groupBy === "all") return "回答者全体";
  if (groupBy === "enneagram") return `タイプ${key}`;
  if (groupBy === "reliability") return matrixReliabilityLabel(key) || key;
  if (groupBy === "mbti_enneagram") {
    const [mbti, ennea] = key.split("×");
    return `${mbti} × タイプ${ennea}`;
  }
  return key;
}

/**
 * マトリクス型アンケート管理画面（管理者のみ）。
 * 総回答数・項目×4択の集計（全体／属性別）・回答日時一覧・CSV出力。
 */
export default function AdminMatrixPage() {
  const [loading, setLoading] = useState(true);
  const [isOwner, setIsOwner] = useState(false);
  const [email, setEmail] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const [surveys, setSurveys] = useState<GenericSurvey[]>([]);
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [items, setItems] = useState<MatrixItem[]>([]);
  const [groupBy, setGroupBy] = useState<string>("all");
  const [aggregate, setAggregate] = useState<AggregateRow[]>([]);
  const [responses, setResponses] = useState<AdminResponseRow[]>([]);

  const loadAggregate = useCallback(
    async (surveyId: number, gb: string) => {
      const supabase = getSupabase();
      // 136項目×4択×グループ数でPostgRESTの1000行上限を超えるためページングして全件取得
      const PAGE = 1000;
      const rows: AggregateRow[] = [];
      for (let from = 0; ; from += PAGE) {
        const { data, error: err } = await supabase
          .rpc("matrix_aggregate", {
            p_survey_id: surveyId,
            p_group_by: gb,
          })
          .range(from, from + PAGE - 1);
        if (err) {
          setError(err.message);
          setAggregate([]);
          return;
        }
        const batch = (data ?? []) as AggregateRow[];
        rows.push(...batch);
        if (batch.length < PAGE) break;
      }
      setAggregate(
        rows.map((r) => ({
          ...r,
          item_id: Number(r.item_id),
          value: Number(r.value),
          votes: Number(r.votes),
          respondents: Number(r.respondents),
        }))
      );
    },
    []
  );

  const loadSurveyData = useCallback(
    async (surveyId: number, gb: string) => {
      const supabase = getSupabase();
      const [structure, respRes] = await Promise.all([
        loadMatrixStructure(surveyId),
        supabase.rpc("matrix_responses_admin", { p_survey_id: surveyId }),
      ]);
      setItems(structure.items);
      if (respRes.error) {
        setError(respRes.error.message);
        setResponses([]);
      } else {
        setResponses((respRes.data ?? []) as AdminResponseRow[]);
      }
      await loadAggregate(surveyId, gb);
    },
    [loadAggregate]
  );

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data } = await supabase.auth.getSession();
      const user = data.session?.user;
      if (!user) {
        setLoading(false);
        return;
      }
      setEmail(user.email ?? "");
      const owner = user.id === OWNER_USER_ID;
      setIsOwner(owner);
      if (owner) {
        const { data: list } = await supabase
          .from("surveys")
          .select("*")
          .eq("kind", "matrix")
          .order("created_at", { ascending: true });
        const surveysList = (list ?? []) as GenericSurvey[];
        setSurveys(surveysList);
        if (surveysList.length > 0) {
          setSelectedId(surveysList[0].id);
          await loadSurveyData(surveysList[0].id, "all");
        }
      }
      setLoading(false);
    })();
  }, [loadSurveyData]);

  const groups = useMemo(() => {
    const map = new Map<string, { respondents: number; rows: AggregateRow[] }>();
    for (const r of aggregate) {
      const g = map.get(r.group_key) ?? { respondents: r.respondents, rows: [] };
      g.rows.push(r);
      map.set(r.group_key, g);
    }
    return [...map.entries()].sort((a, b) =>
      a[0].localeCompare(b[0], "ja", { numeric: true })
    );
  }, [aggregate]);

  function downloadCsv() {
    const esc = (v: string) => `"${v.replace(/"/g, '""')}"`;
    const header = [
      "回答ID",
      "回答日時",
      "MBTI",
      "エニアグラム",
      "自己分析の程度",
      ...items.map((it) => `${it.sort_order}. ${it.label}`),
    ];
    const lines = [header.map(esc).join(",")];
    for (const r of responses) {
      lines.push(
        [
          String(r.id),
          new Date(r.created_at).toLocaleString("ja-JP", {
            timeZone: "Asia/Tokyo",
          }),
          r.mbti ?? "",
          r.enneagram ? `タイプ${r.enneagram}` : "",
          matrixReliabilityLabel(r.reliability),
          ...items.map((it) => {
            const v = r.answers[String(it.id)];
            return v != null ? matrixValueMeta(Number(v)).label : "";
          }),
        ]
          .map(esc)
          .join(",")
      );
    }
    const blob = new Blob(["\uFEFF" + lines.join("\r\n")], {
      type: "text/csv;charset=utf-8",
    });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "ureshii-koto-responses.csv";
    a.click();
    URL.revokeObjectURL(url);
  }

  if (loading) return <p>読み込み中…</p>;
  if (!email) {
    return (
      <div>
        <h1>マトリクス型アンケート管理</h1>
        <p className="note">
          管理者アカウントで <Link href="/login">ログイン</Link>{" "}
          してから開いてください。
        </p>
      </div>
    );
  }
  if (!isOwner) {
    return (
      <div>
        <h1>マトリクス型アンケート管理</h1>
        <p className="message error">
          このアカウントは管理者アカウントではないため、管理データは表示されません。
        </p>
      </div>
    );
  }

  return (
    <div>
      <h1>マトリクス型アンケート管理</h1>
      <p className="note">ログイン中：{email}</p>
      <p>
        <Link href="/admin">← 管理者画面</Link>
      </p>
      {error && <p className="message error">{error}</p>}

      {surveys.length === 0 ? (
        <p className="note">マトリクス型アンケートがありません。</p>
      ) : (
        <div>
          <label>
            アンケート：
            <select
              value={selectedId ?? ""}
              onChange={async (e) => {
                const id = Number(e.target.value);
                setSelectedId(id);
                await loadSurveyData(id, groupBy);
              }}
            >
              {surveys.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.title}
                </option>
              ))}
            </select>
          </label>

          <div className="card" style={{ marginTop: 12 }}>
            <div>総回答数：{responses.length}件</div>
          </div>

          <h2>集計</h2>
          <div className="chip-row">
            {GROUP_OPTIONS.map((g) => (
              <button
                key={g.key}
                type="button"
                className={groupBy === g.key ? "chip selected" : "chip"}
                onClick={async () => {
                  setGroupBy(g.key);
                  if (selectedId != null) await loadAggregate(selectedId, g.key);
                }}
              >
                {g.label}
              </button>
            ))}
          </div>

          {groups.length === 0 && (
            <p className="note">この条件の回答はまだありません。</p>
          )}
          {groups.map(([key, g]) => (
            <div key={key}>
              <h3>
                {groupLabel(groupBy, key)}（母数 {g.respondents}人）
              </h3>
              <div className="mx-table-wrap">
                <table className="mx-admin-table">
                  <thead>
                    <tr>
                      <th>項目</th>
                      {MATRIX_VALUES.map((v) => (
                        <th key={v.value}>{v.label}</th>
                      ))}
                    </tr>
                  </thead>
                  <tbody>
                    {items.map((it) => (
                      <tr key={it.id}>
                        <td>
                          {it.sort_order}. {it.label}
                        </td>
                        {MATRIX_VALUES.map((v) => {
                          const row = g.rows.find(
                            (r) => r.item_id === it.id && r.value === v.value
                          );
                          const votes = row?.votes ?? 0;
                          const pct =
                            g.respondents > 0
                              ? Math.round((votes / g.respondents) * 1000) / 10
                              : 0;
                          return (
                            <td key={v.value}>
                              {votes}人（{pct}%）
                            </td>
                          );
                        })}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          ))}

          <h2>回答一覧（新しい順）</h2>
          <button
            type="button"
            className="secondary-button"
            onClick={downloadCsv}
            disabled={responses.length === 0}
          >
            CSVエクスポート
          </button>
          {responses.length === 0 ? (
            <p className="note">まだ回答がありません。</p>
          ) : (
            <div className="mx-table-wrap">
              <table className="mx-admin-table">
                <thead>
                  <tr>
                    <th>回答ID</th>
                    <th>回答日時</th>
                    <th>MBTI</th>
                    <th>エニアグラム</th>
                    <th>自己分析の程度</th>
                  </tr>
                </thead>
                <tbody>
                  {responses.map((r) => (
                    <tr key={r.id}>
                      <td>{r.id}</td>
                      <td>
                        {new Date(r.created_at).toLocaleString("ja-JP", {
                          timeZone: "Asia/Tokyo",
                        })}
                      </td>
                      <td>{r.mbti ?? "—"}</td>
                      <td>{r.enneagram ? `タイプ${r.enneagram}` : "—"}</td>
                      <td>{matrixReliabilityLabel(r.reliability) || "—"}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
