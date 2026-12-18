/**
 * アンケートの途中保存（下書き）。
 * 答えたところまでをこの端末のブラウザ（localStorage）に自動保存し、
 * ページを閉じて開き直しても続きから答えられるようにする。
 * 送信するまでサーバーには送られず、集計にも入らない。
 * 送信が成功したら下書きは消す。
 */

export interface SurveyDraft<T> {
  version: 1;
  savedAt: string;
  data: T;
}

function draftKey(surveyId: number): string {
  return `survey_draft_${surveyId}`;
}

export function loadSurveyDraft<T>(surveyId: number): T | null {
  try {
    const raw = window.localStorage.getItem(draftKey(surveyId));
    if (!raw) return null;
    const parsed = JSON.parse(raw) as SurveyDraft<T>;
    if (!parsed || parsed.version !== 1 || parsed.data == null) return null;
    return parsed.data;
  } catch {
    return null;
  }
}

export function saveSurveyDraft<T>(surveyId: number, data: T): void {
  try {
    const draft: SurveyDraft<T> = {
      version: 1,
      savedAt: new Date().toISOString(),
      data,
    };
    window.localStorage.setItem(draftKey(surveyId), JSON.stringify(draft));
  } catch {
    /* 保存できない環境では途中保存なしで続行 */
  }
}

export function clearSurveyDraft(surveyId: number): void {
  try {
    window.localStorage.removeItem(draftKey(surveyId));
  } catch {
    /* ignore */
  }
}
