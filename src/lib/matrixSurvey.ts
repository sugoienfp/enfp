import { getSupabase } from "@/lib/supabase";
import type { GenericSurvey } from "@/lib/genericSurvey";

/** マトリクス型アンケート（kind='matrix'）の型・定数・読み込みヘルパー */

export type MatrixSurvey = GenericSurvey;

export interface MatrixQuestion {
  id: number;
  survey_id: number;
  qkey: string;
  label: string;
}

export interface MatrixItem {
  id: number;
  question_id: number;
  label: string;
  sort_order: number;
  is_published: boolean;
}

/** 4択の値・ラベル・色（すごく嬉しい=濃いピンク / 嬉しい=薄いピンク / ツボじゃない=グレー / むしろ嫌だ=ブルー） */
export const MATRIX_VALUES = [
  { value: 4, label: "すごく嬉しい", bg: "#d81b60", fg: "#ffffff", border: "#d81b60" },
  { value: 3, label: "嬉しい", bg: "#f8bbd0", fg: "#880e4f", border: "#f48fb1" },
  { value: 2, label: "ツボじゃない", bg: "#e0e0e0", fg: "#424242", border: "#bdbdbd" },
  { value: 1, label: "むしろ嫌だ", bg: "#bbdefb", fg: "#0d47a1", border: "#64b5f6" },
] as const;

export function matrixValueMeta(value: number) {
  return MATRIX_VALUES.find((v) => v.value === value) ?? MATRIX_VALUES[1];
}

/** エニアグラム（ウィングまで18択、任意） */
export const MATRIX_ENNEAGRAM_WINGS = [
  "1w9", "1w2", "2w1", "2w3", "3w2", "3w4", "4w3", "4w5", "5w4",
  "5w6", "6w5", "6w7", "7w6", "7w8", "8w7", "8w9", "9w8", "9w1",
] as const;

/** 自己分析の程度（任意・3択） */
export const MATRIX_RELIABILITY_OPTIONS = [
  { value: "casual", label: "① とりあえずネットで診断を受けた程度" },
  { value: "self", label: "② 自己分析が進んでいる（あくまで自己認識でOK）" },
  { value: "official", label: "③ 公式（MBTI®のセッションとフィードバック）を受けた" },
] as const;

export function matrixReliabilityLabel(value: string | null): string {
  return (
    MATRIX_RELIABILITY_OPTIONS.find((o) => o.value === value)?.label ?? ""
  );
}

/**
 * ページ分割（意味のまとまりで14ページ、sort_order の範囲）。
 * ページ見出し（カテゴリ名）は付けず「ページ n/14」と項目番号で表示する。
 */
export const MATRIX_PAGES: readonly (readonly [number, number])[] = [
  [1, 12],
  [13, 22],
  [23, 30],
  [31, 39],
  [40, 46],
  [47, 55],
  [56, 64],
  [65, 74],
  [75, 84],
  [85, 95],
  [96, 106],
  [107, 116],
  [117, 125],
  [126, 136],
] as const;

export interface MatrixPage {
  /** 0始まりのページ番号 */
  index: number;
  /** 項目番号の範囲（sort_order） */
  from: number;
  to: number;
  items: MatrixItem[];
}

/** 項目を MATRIX_PAGES の範囲でページに分ける（範囲外の項目は最終ページに寄せる） */
export function groupMatrixItemsIntoPages(items: MatrixItem[]): MatrixPage[] {
  const pages: MatrixPage[] = MATRIX_PAGES.map(([from, to], index) => ({
    index,
    from,
    to,
    items: items.filter((it) => it.sort_order >= from && it.sort_order <= to),
  })).filter((p) => p.items.length > 0);
  const covered = new Set(pages.flatMap((p) => p.items.map((it) => it.id)));
  const leftover = items.filter((it) => !covered.has(it.id));
  if (leftover.length > 0) {
    if (pages.length === 0) {
      pages.push({
        index: 0,
        from: leftover[0].sort_order,
        to: leftover[leftover.length - 1].sort_order,
        items: leftover,
      });
    } else {
      const last = pages[pages.length - 1];
      last.items = [...last.items, ...leftover].sort(
        (a, b) => a.sort_order - b.sort_order || a.id - b.id
      );
      last.to = Math.max(last.to, ...leftover.map((it) => it.sort_order));
    }
  }
  return pages.map((p, i) => ({ ...p, index: i }));
}

export interface MyMatrixResponse {
  mbti: string | null;
  enneagram: string | null;
  reliability: string | null;
  /** option_id（文字列キー）→ value(1〜4) */
  answers: Record<string, number>;
}

/** 質問（qkey='main'）と公開中項目を読み込む */
export async function loadMatrixStructure(
  surveyId: number
): Promise<{ question: MatrixQuestion | null; items: MatrixItem[] }> {
  const supabase = getSupabase();
  const { data: qs } = await supabase
    .from("survey_questions")
    .select("id, survey_id, qkey, label")
    .eq("survey_id", surveyId)
    .eq("qkey", "main")
    .maybeSingle();
  const question = (qs ?? null) as MatrixQuestion | null;
  if (!question) return { question: null, items: [] };
  const { data: os } = await supabase
    .from("survey_options")
    .select("id, question_id, label, sort_order, is_published")
    .eq("question_id", question.id)
    .eq("is_published", true)
    .order("sort_order")
    .order("id");
  return { question, items: (os ?? []) as MatrixItem[] };
}

/** 自分の既存回答（無ければ null） */
export async function loadMyMatrixResponse(
  surveyId: number,
  anonId: string
): Promise<MyMatrixResponse | null> {
  const supabase = getSupabase();
  const { data } = await supabase.rpc("get_my_matrix_response", {
    p_survey_id: surveyId,
    p_anon_id: anonId,
  });
  const row = Array.isArray(data) ? data[0] : null;
  if (!row) return null;
  return {
    mbti: row.mbti ?? null,
    enneagram: row.enneagram ?? null,
    reliability: row.reliability ?? null,
    answers: (row.answers ?? {}) as Record<string, number>,
  };
}

/** 公開集計（matrix_public_aggregate）の1行: 項目×4択の票数 */
export interface MatrixPublicAggRow {
  group_key: string;
  item_id: number;
  label: string;
  sort_order: number;
  value: number;
  votes: number;
  respondents: number;
}

export type MatrixGroupBy = "all" | "mbti" | "enneagram";

/** タイプ別内訳を表示する最低回答者数（個人の回答推測防止。RPC側でも強制） */
export const MATRIX_MIN_GROUP_RESPONDENTS = 5;

/** 公開集計を取得する（mbti/enneagram は groupKey 指定で1グループ分） */
export async function loadMatrixPublicAggregate(
  surveyId: number,
  groupBy: MatrixGroupBy,
  groupKey: string | null,
  reliabilityScope: string
): Promise<MatrixPublicAggRow[]> {
  const supabase = getSupabase();
  const { data } = await supabase.rpc("matrix_public_aggregate", {
    p_survey_id: surveyId,
    p_group_by: groupBy,
    p_group_key: groupKey,
    p_reliability_scope: reliabilityScope,
  });
  return ((data ?? []) as MatrixPublicAggRow[]).map((r) => ({
    ...r,
    item_id: Number(r.item_id),
    sort_order: Number(r.sort_order),
    value: Number(r.value),
    votes: Number(r.votes),
    respondents: Number(r.respondents),
  }));
}

/** 公開用グループ別回答者数（group_key → 人数） */
export async function loadMatrixPublicGroupCounts(
  surveyId: number,
  groupBy: MatrixGroupBy,
  reliabilityScope: string
): Promise<Map<string, number>> {
  const supabase = getSupabase();
  const { data } = await supabase.rpc("matrix_public_group_counts", {
    p_survey_id: surveyId,
    p_group_by: groupBy,
    p_reliability_scope: reliabilityScope,
  });
  const map = new Map<string, number>();
  for (const r of (data ?? []) as { group_key: string; respondents: number }[]) {
    map.set(r.group_key, Number(r.respondents));
  }
  return map;
}
