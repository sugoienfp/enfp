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

export interface TypeCount {
  mbti: string;
  respondents: number;
}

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
  "SNS等で集計結果を公開することがあります。個人情報や公開されたくない内容は記載しないでください。";

/** タイプ別内訳を表示する最低回答者数（個人の回答推測防止） */
export const GENERIC_MIN_TYPE_RESPONDENTS = 5;
