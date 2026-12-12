import { fetchAllRows, getSupabase } from "@/lib/supabase";

/** 汎用アンケート（kind='generic'）の型と読み込みヘルパー */

export interface GenericSurvey {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  status: string;
  ends_at: string | null;
  kind?: string;
}

export interface GenericQuestion {
  id: number;
  survey_id: number;
  qkey: string;
  label: string;
  qtype: string; // 'single' | 'multi' | 'text'
  required: boolean;
  max_choices: number | null;
  sort_order: number;
  allow_free_text: boolean;
}

export interface GenericCategory {
  id: number;
  question_id: number;
  parent_id: number | null;
  label: string;
  sort_order: number;
  is_published: boolean;
}

export interface GenericOption {
  id: number;
  question_id: number;
  category_id: number | null;
  label: string;
  sort_order: number;
  is_published: boolean;
  exclusive: boolean;
  is_free_text: boolean;
}

export interface GenericStructure {
  question: GenericQuestion | null;
  categories: GenericCategory[];
  options: GenericOption[];
}

/** 質問（qkey='main'）・カテゴリ・選択肢をまとめて読む */
export async function loadGenericStructure(
  surveyId: number
): Promise<GenericStructure> {
  const supabase = getSupabase();
  const { data: qs } = await supabase
    .from("survey_questions")
    .select("*")
    .eq("survey_id", surveyId)
    .eq("qkey", "main")
    .maybeSingle();
  const question = (qs ?? null) as GenericQuestion | null;
  if (!question) return { question: null, categories: [], options: [] };
  const [categories, options] = await Promise.all([
    fetchAllRows<GenericCategory>(() =>
      supabase
        .from("survey_option_categories")
        .select("*")
        .eq("question_id", question.id)
        .order("sort_order")
        .order("id")
    ),
    fetchAllRows<GenericOption>(() =>
      supabase
        .from("survey_options")
        .select("*")
        .eq("question_id", question.id)
        .order("sort_order")
        .order("id")
    ),
  ]);
  return { question, categories, options };
}

export interface RankRow {
  item_id: number;
  label: string;
  parent_label: string | null;
  votes: number;
  respondents: number;
}

export interface ByMbtiRow extends RankRow {
  mbti: string;
}

export interface ByEnneagramRow extends RankRow {
  enneagram: string;
}

export interface TypeCount {
  mbti: string;
  respondents: number;
}

export interface EnneagramCount {
  enneagram: string;
  respondents: number;
}

/** エニアグラムのウィング（18種、任意回答・空欄可） */
export const ENNEAGRAM_WINGS = [
  "1w9", "1w2", "2w1", "2w3", "3w2", "3w4",
  "4w3", "4w5", "5w4", "5w6", "6w5", "6w7",
  "7w6", "7w8", "8w7", "8w9", "9w8", "9w1",
] as const;

/** MBTIの信頼度（必須・3択） */
export const RELIABILITY_OPTIONS = [
  { value: "casual", label: "ネットで診断したことある程度" },
  { value: "self", label: "自己理解が進んでる（あくまで自己認識でok）" },
  {
    value: "official",
    label: "MBTI公式協会のセッションを受検しベストフィットタイプを決めた",
  },
] as const;

export type Reliability = (typeof RELIABILITY_OPTIONS)[number]["value"];

/** 結果画面の信頼度スコープ切替 */
export const RELIABILITY_SCOPES = [
  { value: "all", label: "全て" },
  { value: "self_official", label: "自己理解が進んでる＋公式" },
  { value: "official", label: "公式のみ" },
] as const;

export type ReliabilityScope = (typeof RELIABILITY_SCOPES)[number]["value"];

/** RPC結果の数値を number に寄せる（bigintは文字列で返る場合がある） */
export function normalizeRankRows<T extends RankRow>(rows: T[] | null): T[] {
  return (rows ?? []).map((r) => ({
    ...r,
    item_id: Number(r.item_id),
    votes: Number(r.votes),
    respondents: Number(r.respondents),
  }));
}

export const FREE_TEXT_NOTICE =
  "集計結果や自由記述を、匿名化したうえでサイトやSNS等で公開する可能性があります。見られても良いことだけ書いてください。個人情報や公開されたくない内容は書かないでください。";

/** タイプ別内訳を表示する最低回答者数（個人の回答推測防止） */
export const GENERIC_MIN_TYPE_RESPONDENTS = 5;
