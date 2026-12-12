"use client";

import { useEffect, useMemo, useState } from "react";
import { MBTI_TYPES } from "@/lib/constants";
import { RELIABILITY_SCOPES, type ReliabilityScope } from "@/lib/genericSurvey";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import {
  MATRIX_ENNEAGRAM_WINGS,
  MATRIX_MIN_GROUP_RESPONDENTS,
  MATRIX_VALUES,
  loadMatrixPublicAggregate,
  loadMatrixPublicGroupCounts,
  type MatrixGroupBy,
  type MatrixPublicAggRow,
} from "@/lib/matrixSurvey";

const MODES: { key: MatrixGroupBy; label: string }[] = [
  { key: "all", label: "全体" },
  { key: "mbti", label: "MBTI別" },
  { key: "enneagram", label: "エニアグラム別" },
];

interface AggItem {
  itemId: number;
  label: string;
  sortOrder: number;
  /** value(1〜4) → 票数 */
  votes: Record<number, number>;
  respondents: number;
}

function pct(votes: number, respondents: number): number {
  return respondents > 0 ? Math.round((votes / respondents) * 1000) / 10 : 0;
}

/**
 * 「みんなの集計」: 全回答者の集計を一般公開する。
 * 全体／MBTI別／エニアグラム別 × 信頼度スコープ。
 * タイプ別は回答者5人未満の内訳を表示しない（RPC側でも返さない）。
 */
export default function MatrixPublicAggregate({
  surveyId,
}: {
  surveyId: number;
}) {
  const [mode, setMode] = useState<MatrixGroupBy>("all");
  const [scope, setScope] = useState<ReliabilityScope>("all");
  const [sort, setSort] = useState<"item" | "top">("item");
  const [keyword, setKeyword] = useState("");
  const [selectedMbti, setSelectedMbti] = useState("");
  const [selectedWing, setSelectedWing] = useState("");
  const [counts, setCounts] = useState<Record<MatrixGroupBy, Map<string, number>>>({
    all: new Map(),
    mbti: new Map(),
    enneagram: new Map(),
  });
  const [rowsCache, setRowsCache] = useState<Record<string, MatrixPublicAggRow[]>>({});
  const [loadingCounts, setLoadingCounts] = useState(true);
  const [loadingRows, setLoadingRows] = useState(false);

  // グループ別回答者数（スコープ変更で再取得）
  useEffect(() => {
    let cancelled = false;
    setLoadingCounts(true);
    (async () => {
      const [all, mbti, enneagram] = await Promise.all([
        loadMatrixPublicGroupCounts(surveyId, "all", scope),
        loadMatrixPublicGroupCounts(surveyId, "mbti", scope),
        loadMatrixPublicGroupCounts(surveyId, "enneagram", scope),
      ]);
      if (cancelled) return;
      setCounts({ all, mbti, enneagram });
      setLoadingCounts(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [surveyId, scope]);

  const totalRespondents = counts.all.get("all") ?? 0;
  const selectedKey =
    mode === "all" ? "all" : mode === "mbti" ? selectedMbti : selectedWing;
  const selectedRespondents =
    mode === "all" ? totalRespondents : counts[mode].get(selectedKey) ?? 0;
  const groupHidden =
    mode !== "all" &&
    selectedKey !== "" &&
    selectedRespondents < MATRIX_MIN_GROUP_RESPONDENTS;

  // 集計行の取得（キャッシュ付き）
  const cacheKey = `${mode}:${selectedKey}:${scope}`;
  useEffect(() => {
    if (loadingCounts) return;
    if (mode !== "all" && !selectedKey) return;
    if (groupHidden) return;
    if (rowsCache[cacheKey]) return;
    let cancelled = false;
    setLoadingRows(true);
    (async () => {
      const rows = await loadMatrixPublicAggregate(
        surveyId,
        mode,
        mode === "all" ? null : selectedKey,
        scope
      );
      if (cancelled) return;
      setRowsCache((prev) => ({ ...prev, [cacheKey]: rows }));
      setLoadingRows(false);
    })();
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [surveyId, mode, selectedKey, scope, loadingCounts, groupHidden]);

  const items = useMemo<AggItem[]>(() => {
    const rows = rowsCache[cacheKey] ?? [];
    const byItem = new Map<number, AggItem>();
    for (const r of rows) {
      let it = byItem.get(r.item_id);
      if (!it) {
        it = {
          itemId: r.item_id,
          label: r.label,
          sortOrder: r.sort_order,
          votes: { 4: 0, 3: 0, 2: 0, 1: 0 },
          respondents: r.respondents,
        };
        byItem.set(r.item_id, it);
      }
      it.votes[r.value] = r.votes;
    }
    const list = [...byItem.values()];
    if (sort === "top") {
      list.sort(
        (a, b) =>
          pct(b.votes[4], b.respondents) - pct(a.votes[4], a.respondents) ||
          a.sortOrder - b.sortOrder
      );
    } else {
      list.sort((a, b) => a.sortOrder - b.sortOrder);
    }
    const kw = keyword.trim();
    return kw ? list.filter((it) => it.label.includes(kw)) : list;
  }, [rowsCache, cacheKey, sort, keyword]);

  const typeOptions: readonly string[] =
    mode === "mbti" ? MBTI_TYPES : MATRIX_ENNEAGRAM_WINGS;

  return (
    <div>
      <p className="note">
        回答者数：{totalRespondents}人
        {scope !== "all" && "（信頼度で絞り込んだ中での集計です）"}
      </p>

      <p className="note" style={{ marginBottom: 4 }}>
        信頼度で絞り込む：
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

      <div className="chip-row" role="tablist" aria-label="集計の切り替え">
        {MODES.map((m) => (
          <button
            key={m.key}
            type="button"
            className={mode === m.key ? "chip selected" : "chip"}
            onClick={() => setMode(m.key)}
          >
            {m.label}
          </button>
        ))}
      </div>

      {mode !== "all" && (
        <div
          className="chip-row"
          aria-label={mode === "mbti" ? "MBTIタイプ選択" : "エニアグラムのウィング選択"}
        >
          {typeOptions.map((t) => {
            const n = counts[mode].get(t) ?? 0;
            return (
              <button
                key={t}
                type="button"
                className={selectedKey === t ? "chip selected" : "chip"}
                onClick={() =>
                  mode === "mbti" ? setSelectedMbti(t) : setSelectedWing(t)
                }
              >
                {t}（{n}人）
              </button>
            );
          })}
        </div>
      )}

      <div className="mx-summary" aria-label="4択の色凡例">
        {MATRIX_VALUES.map((v) => (
          <span
            key={v.value}
            className="mx-badge"
            style={{ background: v.bg, color: v.fg }}
          >
            {v.label}
          </span>
        ))}
      </div>

      <div className="chip-row" aria-label="並び替え">
        <button
          type="button"
          className={sort === "item" ? "chip selected" : "chip"}
          onClick={() => setSort("item")}
        >
          項目順
        </button>
        <button
          type="button"
          className={sort === "top" ? "chip selected" : "chip"}
          onClick={() => setSort("top")}
        >
          すごく嬉しい率順
        </button>
      </div>

      <input
        type="search"
        value={keyword}
        onChange={(e) => setKeyword(e.target.value)}
        placeholder="キーワードで項目を探す"
        aria-label="キーワードで項目を探す"
        style={{
          width: "100%",
          padding: "10px 12px",
          border: "1px solid #ccc",
          borderRadius: 10,
          fontSize: 16,
          marginBottom: 12,
          boxSizing: "border-box",
        }}
      />

      {loadingCounts || loadingRows ? (
        <p>集計中…</p>
      ) : mode !== "all" && !selectedKey ? (
        <p className="note">タイプを選んでください。</p>
      ) : groupHidden ? (
        <p className="note">
          {selectedKey} は回答者が少ないため（{selectedRespondents}人）、
          内訳は非表示です。{MATRIX_MIN_GROUP_RESPONDENTS}人以上集まると表示されます。
        </p>
      ) : totalRespondents === 0 && mode === "all" ? (
        <p className="note">まだ回答がありません。</p>
      ) : items.length === 0 ? (
        <p className="note">該当する項目がありません。</p>
      ) : (
        <div className="card mx-agg-list">
          {items.map((it) => (
            <div key={it.itemId} className="mx-agg-row">
              <div className="mx-agg-label">
                {it.sortOrder}. {it.label}
              </div>
              <div
                className="mx-agg-bar"
                role="img"
                aria-label={MATRIX_VALUES.map(
                  (v) => `${v.label} ${pct(it.votes[v.value], it.respondents)}%`
                ).join("、")}
              >
                {MATRIX_VALUES.map((v) => {
                  const p = pct(it.votes[v.value], it.respondents);
                  return p > 0 ? (
                    <span
                      key={v.value}
                      style={{ width: `${p}%`, background: v.bg }}
                    />
                  ) : null;
                })}
              </div>
              <div className="mx-agg-pcts">
                {MATRIX_VALUES.map((v) => (
                  <span key={v.value}>
                    <span
                      className="mx-agg-dot"
                      style={{ background: v.bg, borderColor: v.border }}
                    />
                    {v.label} {pct(it.votes[v.value], it.respondents)}%
                  </span>
                ))}
              </div>
            </div>
          ))}
        </div>
      )}

      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
      </p>
    </div>
  );
}
