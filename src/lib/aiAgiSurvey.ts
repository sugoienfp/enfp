import definition from "./aiAgiSurvey.json";

/** AI・AGI時代に関する意識調査（kind='form'）の設問定義と分岐ロジック。
 *  設問・選択肢の正本は aiAgiSurvey.json（DBシードもここから生成する）。
 *  分岐ルールはこのファイルと supabase/survey_ai_agi.sql の
 *  form_question_applicable() で一致させること。 */

export interface FormOption {
  key: string;
  label: string;
  exclusive?: boolean;
  freeText?: boolean;
}

export interface FormQuestion {
  key: string;
  section: string;
  code: string;
  title: string;
  label: string;
  type: "single" | "multi" | "text" | "slider";
  required: boolean;
  description?: string;
  options: FormOption[];
}

export interface FormSection {
  id: string;
  title: string;
}

export const AI_AGI_SLUG = definition.slug;
export const AI_AGI_TITLE = definition.title;
export const AI_AGI_SECTIONS = definition.sections as FormSection[];
export const AI_AGI_QUESTIONS = definition.questions as FormQuestion[];

export const questionByKey = new Map(AI_AGI_QUESTIONS.map((q) => [q.key, q]));
export const sectionTitle = new Map(AI_AGI_SECTIONS.map((s) => [s.id, s.title]));

/** 回答の持ち方: single/slider未知 は選択肢キー1つ、multi はキー配列、
 *  slider は数値、text は文字列。otherText は「その他」自由記述（B1）。 */
export type FormAnswer =
  | { options: string[]; otherText?: string }
  | { value: number }
  | { text: string };

export type FormAnswers = Record<string, FormAnswer | undefined>;

export function selectedKeys(answers: FormAnswers, qkey: string): string[] {
  const a = answers[qkey];
  return a && "options" in a ? a.options : [];
}

/** 働いている人かどうか（C4'〜C6'職業編の対象判定）。
 *  職業が未回答/非公開のみの場合は判定できないので対象に含め、「該当しない」で答えられるようにする。 */
const NON_WORK_KEYS = new Set(["homemaker", "unemployed", "student", "private"]);
export function isWorker(answers: FormAnswers): boolean {
  const jobs = selectedKeys(answers, "a2");
  if (jobs.length === 0 || jobs.includes("private")) return true;
  return jobs.some((k) => !NON_WORK_KEYS.has(k));
}

/** 学生時代の専攻があるかどうか（C4〜C6の対象判定）。
 *  大学・大学院の在籍経験（現在・卒業・中退）がある人だけが対象。 */
export function hasMajor(answers: FormAnswers): boolean {
  const gate = selectedKeys(answers, "a5_gate")[0];
  return gate === "enrolled" || gate === "graduated" || gate === "dropped_out";
}

/** 条件分岐: その設問が現在の回答で表示対象かどうか */
export function isApplicable(qkey: string, answers: FormAnswers): boolean {
  switch (qkey) {
    case "intro_timing": {
      const degree = selectedKeys(answers, "intro_degree")[0];
      return degree !== "hardly" && degree !== "unknown";
    }
    case "a5": {
      const gate = selectedKeys(answers, "a5_gate")[0];
      return gate === "enrolled" || gate === "graduated" || gate === "dropped_out";
    }
    case "c2":
    case "c3": {
      const c1 = selectedKeys(answers, "c1")[0];
      return c1 !== "no_job" && c1 !== "decline";
    }
    case "c4_job":
      return isWorker(answers);
    case "c5_job": {
      const c4 = selectedKeys(answers, "c4_job")[0];
      return (
        isWorker(answers) &&
        (c4 === "essential" || c4 === "many" || c4 === "some")
      );
    }
    case "c4_student":
    case "c6_student":
      return hasMajor(answers);
    case "c5_student": {
      const c4 = selectedKeys(answers, "c4_student")[0];
      return (
        hasMajor(answers) &&
        (c4 === "essential" || c4 === "many" || c4 === "some")
      );
    }
    case "q21":
      return selectedKeys(answers, "q20")[0] === "yes";
    case "q18_1":
    case "q18_2": {
      const q18 = selectedKeys(answers, "q18")[0];
      return q18 === "changed_greatly" || q18 === "changed_somewhat";
    }
    default:
      return true;
  }
}

export function applicableQuestions(answers: FormAnswers): FormQuestion[] {
  return AI_AGI_QUESTIONS.filter((q) => isApplicable(q.key, answers));
}

export function isAnswered(q: FormQuestion, answers: FormAnswers): boolean {
  const a = answers[q.key];
  if (!a) return false;
  if ("options" in a) return a.options.length > 0;
  if ("value" in a) return typeof a.value === "number";
  return a.text.trim().length > 0;
}

/** 必須設問がすべて回答済みか（分岐で非表示の設問は必須にしない） */
export function missingRequired(answers: FormAnswers): FormQuestion[] {
  return applicableQuestions(answers).filter(
    (q) => q.required && !isAnswered(q, answers)
  );
}

/** 公開集計ページの絞り込みに使う設問（MBTIのみ） */
export const FILTER_QUESTIONS = ["a3"] as const;

/** 属性別集計（内訳表示）に使う設問 */
export const GROUP_QUESTIONS = [
  "a3",
  "a1",
  "a2",
  "a5",
  "a4",
  "b1",
  "b2",
  "b3",
] as const;

/** MBTI表示順（気質グループ NF → NT → SP → SJ） */
export const MBTI_DISPLAY_ORDER = [
  "INFJ", "ENFJ", "INFP", "ENFP",
  "INTP", "ENTP", "INTJ", "ENTJ",
  "ESFP", "ISFP", "ESTP", "ISTP",
  "ISTJ", "ESTJ", "ISFJ", "ESFJ",
  "unknown",
] as const;

/** 英語訳（表示のみ。質問キー・選択肢キーは日本語版と共通で集計は合流する） */
import enDef from "./aiAgiSurveyEn.json";
import type { Lang } from "./i18n";

interface EnQuestion {
  title?: string;
  label?: string;
  description?: string;
  options?: Record<string, string>;
}
const EN = enDef as {
  title: string;
  description: string;
  sections: Record<string, string>;
  questions: Record<string, EnQuestion>;
};

export function aiAgiTitle(lang: Lang): string {
  return lang === "en" ? EN.title : AI_AGI_TITLE;
}
export function aiAgiDescription(lang: Lang): string {
  return lang === "en" ? EN.description : definition.description;
}
export function localizedSectionTitle(id: string, lang: Lang): string {
  if (lang === "en" && EN.sections[id]) return EN.sections[id];
  return sectionTitle.get(id) ?? id;
}
export function localizedQuestion(q: FormQuestion, lang: Lang): FormQuestion {
  if (lang !== "en") return q;
  const e = EN.questions[q.key];
  if (!e) return q;
  return {
    ...q,
    title: e.title ?? q.title,
    label: e.label ?? q.label,
    description: e.description ?? q.description,
    options: q.options.map((o) => ({
      ...o,
      label: e.options?.[o.key] ?? o.label,
    })),
  };
}
export function localizedQuestions(lang: Lang): FormQuestion[] {
  return AI_AGI_QUESTIONS.map((q) => localizedQuestion(q, lang));
}
