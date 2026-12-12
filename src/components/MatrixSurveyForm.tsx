"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { getAnonId } from "@/lib/anon";
import { MBTI_TYPES } from "@/lib/constants";
import {
  SURVEY_DISCLAIMER,
  surveyDeadlineLabel,
  surveyIsOpen,
} from "@/lib/survey";
import {
  MATRIX_ENNEAGRAM_WINGS,
  MATRIX_RELIABILITY_OPTIONS,
  MATRIX_VALUES,
  groupMatrixItemsIntoPages,
  loadMatrixStructure,
  loadMyMatrixResponse,
  type MatrixItem,
  type MatrixQuestion,
  type MatrixSurvey,
} from "@/lib/matrixSurvey";

/**
 * マトリクス型アンケート回答フォーム。
 * 全136項目 × 4択（すごく嬉しい／嬉しい／ツボじゃない／むしろ嫌だ）を14ページに分割。
 * 属性はすべて任意。未回答があってもページ移動は自由で、全項目回答で送信できる。
 */
export default function MatrixSurveyForm({ survey }: { survey: MatrixSurvey }) {
  const router = useRouter();
  const slug = survey.slug;

  const [loading, setLoading] = useState(true);
  const [question, setQuestion] = useState<MatrixQuestion | null>(null);
  const [items, setItems] = useState<MatrixItem[]>([]);
  const [page, setPage] = useState(0);

  const [mbti, setMbti] = useState("");
  const [enneagram, setEnneagram] = useState("");
  const [reliability, setReliability] = useState("");
  const [answers, setAnswers] = useState<Record<number, number>>({});
  const [isEdit, setIsEdit] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      const structure = await loadMatrixStructure(survey.id);
      setQuestion(structure.question);
      setItems(structure.items);

      // 既存回答があれば初期値として読み込む（回答変更モード）
      const mine = await loadMyMatrixResponse(survey.id, getAnonId());
      if (mine) {
        setIsEdit(true);
        setMbti(mine.mbti ?? "");
        setEnneagram(mine.enneagram ?? "");
        setReliability(mine.reliability ?? "");
        const restored: Record<number, number> = {};
        for (const [k, v] of Object.entries(mine.answers)) {
          restored[Number(k)] = Number(v);
        }
        setAnswers(restored);
      }
      setLoading(false);
    })();
  }, [survey.id]);

  const pages = useMemo(() => groupMatrixItemsIntoPages(items), [items]);
  const pageCount = pages.length;
  const currentPage = pages[Math.min(page, Math.max(pageCount - 1, 0))];
  const isLastPage = pageCount > 0 && page >= pageCount - 1;

  const answeredCount = useMemo(
    () => items.filter((it) => answers[it.id] != null).length,
    [items, answers]
  );
  const allAnswered = items.length > 0 && answeredCount === items.length;
  const remaining = items.length - answeredCount;

  /** 未回答項目がある最初のページ（無ければ -1） */
  const firstIncompletePage = useMemo(
    () =>
      pages.findIndex((p) => p.items.some((it) => answers[it.id] == null)),
    [pages, answers]
  );

  function goToPage(next: number) {
    setPage(Math.max(0, Math.min(next, pageCount - 1)));
    window.scrollTo({ top: 0, behavior: "auto" });
  }

  async function handleSubmit() {
    if (!allAnswered || busy) return;
    setBusy(true);
    setError(null);
    const supabase = getSupabase();
    const payload: Record<string, number> = {};
    for (const it of items) payload[String(it.id)] = answers[it.id];
    const { error: err } = await supabase.rpc("submit_matrix_survey", {
      p_survey_id: survey.id,
      p_mbti: mbti || null,
      p_enneagram: enneagram || null,
      p_reliability: reliability || null,
      p_answers: payload,
      p_anon_id: getAnonId(),
    });
    if (err) {
      setError(err.message);
      setBusy(false);
      return;
    }
    try {
      window.localStorage.setItem(`survey_done_${survey.id}`, "1");
    } catch {
      /* ignore */
    }
    router.push(`/survey/${slug}/results`);
  }

  if (loading) return <p>読み込み中…</p>;

  const open = surveyIsOpen(survey);
  const showSubmit = isLastPage || allAnswered;

  return (
    <div style={{ paddingBottom: 168 }}>
      <h1>{survey.title}</h1>
      {survey.description && <p className="note">{survey.description}</p>}
      {surveyDeadlineLabel(survey) && (
        <p className="note">{surveyDeadlineLabel(survey)}</p>
      )}

      {!open ? (
        <div>
          <p className="message error">このアンケートは受付を終了しています。</p>
          <p>
            <Link href={`/survey/${slug}/results`}>私の嬉しいことリストを見る</Link>
          </p>
        </div>
      ) : (
        <div>
          {error && <p className="message error">{error}</p>}
          {isEdit && (
            <p className="note">
              回答済みです。内容を変更して送信すると上書きされます。
            </p>
          )}

          {page === 0 && (
            <div>
              <h2>あなたのMBTIは？（任意）</h2>
              <select value={mbti} onChange={(e) => setMbti(e.target.value)}>
                <option value="">未選択（わからない場合は空欄でOK）</option>
                {MBTI_TYPES.map((t) => (
                  <option key={t} value={t}>
                    {t}
                  </option>
                ))}
              </select>

              <h2>エニアグラム（任意・ウィングまで）</h2>
              <select
                value={enneagram}
                onChange={(e) => setEnneagram(e.target.value)}
              >
                <option value="">未選択（わからない場合は空欄でOK）</option>
                {MATRIX_ENNEAGRAM_WINGS.map((t) => (
                  <option key={t} value={t}>
                    {t}
                  </option>
                ))}
              </select>

              <h2>自己分析の程度は？（任意）</h2>
              <div className="mx-reliability">
                {MATRIX_RELIABILITY_OPTIONS.map((o) => (
                  <label key={o.value} className="mx-reliability-opt">
                    <input
                      type="radio"
                      name="matrix-reliability"
                      value={o.value}
                      checked={reliability === o.value}
                      onChange={() => setReliability(o.value)}
                    />
                    <span>{o.label}</span>
                  </label>
                ))}
              </div>

              <h2>{question?.label ?? survey.title}</h2>
            </div>
          )}

          {currentPage && (
            <div>
              <p className="mx-page-head">
                ページ {page + 1}/{pageCount}（項目{currentPage.from}〜
                {currentPage.to}）
              </p>
              {currentPage.items.map((it) => (
                <div key={it.id} className="mx-item">
                  <div className="mx-item-label">
                    {it.sort_order}. {it.label}
                  </div>
                  <div className="mx-choices">
                    {MATRIX_VALUES.map((v) => {
                      const selected = answers[it.id] === v.value;
                      return (
                        <button
                          key={v.value}
                          type="button"
                          className={selected ? "mx-choice selected" : "mx-choice"}
                          style={
                            selected
                              ? {
                                  background: v.bg,
                                  color: v.fg,
                                  borderColor: v.border,
                                }
                              : undefined
                          }
                          aria-pressed={selected}
                          onClick={() =>
                            setAnswers((prev) => ({ ...prev, [it.id]: v.value }))
                          }
                        >
                          {v.label}
                        </button>
                      );
                    })}
                  </div>
                </div>
              ))}
            </div>
          )}

          <p className="note" style={{ marginTop: 16 }}>
            匿名化・集計した回答結果をサイトやSNS等で公開する場合があります。
          </p>
          <p className="note">{SURVEY_DISCLAIMER}</p>

          <div className="gs-fixed-bar">
            <div className="gs-fixed-bar-inner mx-fixed-bar-inner">
              <div className="mx-fixed-bar-row">
                <button
                  type="button"
                  className="secondary-button mx-nav-button"
                  disabled={page <= 0}
                  onClick={() => goToPage(page - 1)}
                >
                  ← 前へ
                </button>
                <span className="mx-progress">
                  {answeredCount}/{items.length}
                  <span className="mx-progress-page">
                    ページ {page + 1}/{pageCount}
                  </span>
                </span>
                <button
                  type="button"
                  className="secondary-button mx-nav-button"
                  disabled={isLastPage}
                  onClick={() => goToPage(page + 1)}
                >
                  次へ →
                </button>
              </div>
              {showSubmit && (
                <div className="mx-fixed-bar-row">
                  {allAnswered ? (
                    <button
                      type="button"
                      className="primary-button mx-submit-button"
                      disabled={busy}
                      onClick={handleSubmit}
                    >
                      {busy
                        ? "送信中…"
                        : isEdit
                          ? "回答を変更する"
                          : "回答を送信する"}
                    </button>
                  ) : (
                    <>
                      <button
                        type="button"
                        className="primary-button mx-submit-button"
                        disabled
                      >
                        あと{remaining}項目
                      </button>
                      {firstIncompletePage >= 0 && (
                        <button
                          type="button"
                          className="secondary-button mx-nav-button"
                          onClick={() => goToPage(firstIncompletePage)}
                        >
                          未回答のページへ
                        </button>
                      )}
                    </>
                  )}
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
