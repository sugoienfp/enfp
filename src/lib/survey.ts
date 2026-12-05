/** アンケート用 年齢選択肢（Q2） */
export const SURVEY_AGE_OPTIONS = [
  "17歳以下",
  "18〜22歳",
  "23〜27歳",
  "28〜34歳",
  "35〜44歳",
  "45歳以上",
  "回答しない",
] as const;

/** アンケートの集計はサイト回答者の傾向であり、科学的証明ではない旨の注意書き */
export const SURVEY_DISCLAIMER =
  "集計結果はこのサイトの回答者の傾向であり、MBTIタイプ全体の性質を科学的に証明するものではありません。";

/** 少人数セルの表示抑制ライン */
export const SURVEY_MIN_RESPONDENTS = 1;

// 締切つきアンケートの受付判定と表示
export interface SurveyLike {
  status: string;
  ends_at: string | null;
}

export function surveyIsOpen(s: SurveyLike): boolean {
  if (s.status !== "open") return false;
  if (s.ends_at && Date.now() > new Date(s.ends_at).getTime()) return false;
  return true;
}

export function surveyDeadlineLabel(s: SurveyLike): string | null {
  if (!s.ends_at) return null;
  const label = new Date(s.ends_at).toLocaleDateString("ja-JP", {
    timeZone: "Asia/Tokyo",
    month: "long",
    day: "numeric",
  });
  return surveyIsOpen(s) ? `${label}まで受付中` : `${label}で受付終了`;
}
