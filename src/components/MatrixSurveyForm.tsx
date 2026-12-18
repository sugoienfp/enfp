"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useMemo, useRef, useState } from "react";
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
import {
  clearSurveyDraft,
  loadSurveyDraft,
  saveSurveyDraft,
} from "@/lib/surveyDraft";

interface MatrixDraft {
  mbti: string;
  enneagram: string;
  reliability: string;
  answers: Record<string, number>;
  page: number;
}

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
  const [restoredDraft, setRestoredDraft] = useState(false);
  const draftBaseRef = useRef<string | null>(null);
  const baseStateRef = useRef<MatrixDraft>({
    mbti: "",
    enneagram: "",
    reliability: "",
    answers: {},
    page: 0,
  });

  useEffect(() => {
    (async () => {
      const structure = await loadMatrixStructure(survey.id);
      setQuestion(structure.question);
      setItems(structure.items);

      // 既存回答があれば初期値として読み込む（回答変更モード）
      const mine = await loadMyMatrixResponse(survey.id, getAnonId());
      const baseAnswers: Record<string, number> = {};
      if (mine) {
        for (const [k, v] of Object.entries(mine.answers)) {
          baseAnswers[String(Number(k))] = Number(v);
        }
      }
      const base: MatrixDraft = {
        mbti: mine?.mbti ?? "",
        enneagram: mine?.enneagram ?? "",
        reliability: mine?.reliability ?? "",
        answers: baseAnswers,
        page: 0,
      };
      if (mine) setIsEdit(true);
      baseStateRef.current = base;

      // 途中保存があれば、送信済みの内容より優先して復元する
      const draft = loadSurveyDraft<MatrixDraft>(survey.id);
      const validIds = new Set(structure.items.map((it) => it.id));
      const draftAnswers: Record<string, number> = {};
      if (draft?.answers) {
        for (const [k, v] of Object.entries(draft.answers)) {
          const id = Number(k);
          const value = Number(v);
          if (validIds.has(id) && value >= 1 && value <= 4) {
            draftAnswers[String(id)] = value;
          }
        }
      }
      const hasDraft = !!(
        draft &&
        (draft.mbti ||
          draft.enneagram ||
          draft.reliability ||
          Object.keys(draftAnswers).length > 0)
      );
      const initial: MatrixDraft = hasDraft
        ? {
            mbti: draft!.mbti ?? "",
            enneagram: draft!.enneagram ?? "",
            reliability: draft!.reliability ?? "",
            answers: draftAnswers,
            page:
              typeof draft!.page === "number" && draft!.page >= 0
                ? Math.floor(draft!.page)
                : 0,
          }
        : base;
      setMbti(initial.mbti);
      setEnneagram(initial.enneagram);
      setReliability(initial.reliability);
      const restored: Record<number, number> = {};
      for (const [k, v] of Object.entries(initial.answers)) {
        restored[Number(k)] = Number(v);
      }
      setAnswers(restored);
      setPage(initial.page);
      if (hasDraft) setRestoredDraft(true);
      draftBaseRef.current = JSON.stringify(initial);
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

  // 答えたところまでをこの端末に自動保存する（送信するまで集計には入らない）
  useEffect(() => {
    if (loading || draftBaseRef.current == null) return;
    const currentAnswers: Record<string, number> = {};
    for (const [k, v] of Object.entries(answers)) {
      currentAnswers[String(Number(k))] = Number(v);
    }
    const current: MatrixDraft = {
      mbti,
      enneagram,
      reliability,
      answers: currentAnswers,
      page,
    };
    const snapshot = JSON.stringify(current);
    if (snapshot === draftBaseRef.current) return;
    draftBaseRef.current = snapshot;
    if (
      mbti ||
      enneagram ||
      reliability ||
      Object.keys(currentAnswers).length > 0
    ) {
      saveSurveyDraft(survey.id, current);
    } else {
      clearSurveyDraft(survey.id);
      setRestoredDraft(false);
    }
  }, [loading, survey.id, mbti, enneagram, reliability, answers, page]);

  function clearDraftAndReset() {
    clearSurveyDraft(survey.id);
    const base = baseStateRef.current;
    draftBaseRef.current = JSON.stringify({ ...base, page: 0 });
    setMbti(base.mbti);
    setEnneagram(base.enneagram);
    setReliability(base.reliability);
    const restored: Record<number, number> = {};
    for (const [k, v] of Object.entries(base.answers)) {
      restored[Number(k)] = Number(v);
    }
    setAnswers(restored);
    setPage(0);
    setRestoredDraft(false);
    setError(null);
    window.scrollTo({ top: 0 });
  }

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
    clearSurveyDraft(survey.id);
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
          {restoredDraft ? (
            <p className="message info">
              前回途中まで答えた内容を復元しました。答えたところまではこの端末に自動保存されます（送信するまで集計には入りません）。
              <button
                type="button"
                className="secondary-button"
                onClick={clearDraftAndReset}
                style={{ marginLeft: 8 }}
              >
                途中保存を消して最初から
              </button>
            </p>
          ) : (
            <p className="note">
              答えたところまではこの端末に自動保存されます。途中で閉じても、開き直せば続きから答えられます（送信するまで集計には入りません）。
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
