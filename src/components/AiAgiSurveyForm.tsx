"use client";

import Link from "next/link";
import { useEffect, useMemo, useRef, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { getAnonId } from "@/lib/anon";
import { SURVEY_DISCLAIMER, surveyIsOpen } from "@/lib/survey";
import {
  clearSurveyDraft,
  loadSurveyDraft,
  saveSurveyDraft,
} from "@/lib/surveyDraft";
import {
  AI_AGI_QUESTIONS,
  applicableQuestions,
  isAnswered,
  isApplicable,
  missingRequired,
  questionByKey,
  sectionTitle,
  selectedKeys,
  type FormAnswers,
  type FormQuestion,
} from "@/lib/aiAgiSurvey";
import type { GenericSurvey } from "@/lib/genericSurvey";
import AiTypeResult from "@/components/AiTypeResult";

interface FormDraft {
  answers: FormAnswers;
  currentKey: string;
}


/** 自由記述欄。書いた分だけ高さが伸び、改行もそのまま見える。 */
function AutoGrowTextarea({
  value,
  onChange,
  placeholder,
  maxLength,
  minRows = 3,
}: {
  value: string;
  onChange: (v: string) => void;
  placeholder?: string;
  maxLength?: number;
  minRows?: number;
}) {
  const ref = useRef<HTMLTextAreaElement>(null);
  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    el.style.height = "auto";
    el.style.height = `${el.scrollHeight}px`;
  }, [value]);
  return (
    <textarea
      ref={ref}
      className="form-textarea"
      rows={minRows}
      value={value}
      placeholder={placeholder}
      maxLength={maxLength}
      onChange={(e) => onChange(e.target.value)}
    />
  );
}

const FREE_TEXT_NOTE =
  "自由記述も後から紹介の形で公開することがあります。公開されたくないことは書かないでください。";

/**
 * AI・AGI時代に関する意識調査（kind='form'）の回答フォーム。
 * 1画面1設問、条件分岐で対象外の設問は表示せず必須にもしない。
 * 途中経過は端末に自動保存し、送信済みの回答は読み込んで変更できる。
 */
export default function AiAgiSurveyForm({ survey }: { survey: GenericSurvey }) {
  const [loading, setLoading] = useState(true);
  const [answers, setAnswers] = useState<FormAnswers>({});
  const [currentKey, setCurrentKey] = useState<string>(AI_AGI_QUESTIONS[0].key);
  const [confirming, setConfirming] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [missingOnly, setMissingOnly] = useState(false);
  const [isEdit, setIsEdit] = useState(false);
  const [restoredDraft, setRestoredDraft] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const draftReadyRef = useRef(false);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data: mine } = await supabase.rpc("get_my_form_response", {
        p_survey_id: survey.id,
        p_anon_id: getAnonId(),
      });
      const draft = loadSurveyDraft<FormDraft>(survey.id);
      if (draft && draft.answers && Object.keys(draft.answers).length > 0) {
        setAnswers(draft.answers);
        if (questionByKey.has(draft.currentKey)) setCurrentKey(draft.currentKey);
        setRestoredDraft(true);
        setIsEdit(!!mine);
      } else if (mine) {
        setAnswers(mine as FormAnswers);
        setIsEdit(true);
      }
      draftReadyRef.current = true;
      setLoading(false);
    })();
  }, [survey.id]);

  // 途中保存（送信するまで集計には入らない）
  useEffect(() => {
    if (!draftReadyRef.current || loading) return;
    if (Object.keys(answers).length > 0) {
      saveSurveyDraft<FormDraft>(survey.id, { answers, currentKey });
    } else {
      clearSurveyDraft(survey.id);
    }
  }, [answers, currentKey, loading, survey.id]);

  const applicable = useMemo(() => applicableQuestions(answers), [answers]);
  // 分岐の変更で現在の設問が対象外になったら、次に対象になる設問へ進む
  const current: FormQuestion =
    applicable.find((q) => q.key === currentKey) ??
    applicable.find(
      (q) =>
        AI_AGI_QUESTIONS.findIndex((x) => x.key === q.key) >=
        AI_AGI_QUESTIONS.findIndex((x) => x.key === currentKey)
    ) ??
    applicable[applicable.length - 1];
  const currentIndex = applicable.findIndex((q) => q.key === current.key);
  const answeredCount = applicable.filter((q) => isAnswered(q, answers)).length;
  const requiredApplicable = applicable.filter((q) => q.required);
  const requiredAnswered = requiredApplicable.filter((q) =>
    isAnswered(q, answers)
  ).length;
  const progressPct =
    requiredApplicable.length > 0
      ? Math.round((requiredAnswered / requiredApplicable.length) * 100)
      : 0;
  const missing = useMemo(() => missingRequired(answers), [answers]);

  function update(qkey: string, value: FormAnswers[string]) {
    setError(null);
    setAnswers((prev) => ({ ...prev, [qkey]: value }));
  }

  function toggleOption(q: FormQuestion, key: string) {
    const selected = selectedKeys(answers, q.key);
    const opt = q.options.find((o) => o.key === key);
    if (q.type === "single" || q.type === "slider") {
      update(q.key, { options: [key] });
      return;
    }
    // multi: 排他選択肢（「AIは利用していない」「非公開」など）は単独選択
    let next: string[];
    if (selected.includes(key)) {
      next = selected.filter((k) => k !== key);
    } else if (opt?.exclusive) {
      next = [key];
    } else {
      const exclusiveKeys = new Set(
        q.options.filter((o) => o.exclusive).map((o) => o.key)
      );
      next = [...selected.filter((k) => !exclusiveKeys.has(k)), key];
    }
    const prev = answers[q.key];
    const otherText =
      prev && "options" in prev && next.some((k) =>
        q.options.find((o) => o.key === k)?.freeText
      )
        ? prev.otherText
        : undefined;
    update(q.key, { options: next, otherText });
  }

  function goNext() {
    if (current.required && !isAnswered(current, answers)) {
      setError("この設問に回答してください（「分からない」「非公開」でも大丈夫です）");
      return;
    }
    setError(null);
    if (missingOnly) {
      // 未回答の必須設問だけを順に巡回し、全部埋まったら確認画面へ
      const rest = missing.filter((q) => q.key !== current.key);
      if (rest.length > 0) {
        setCurrentKey(rest[0].key);
      } else {
        setMissingOnly(false);
        setConfirming(true);
      }
      window.scrollTo({ top: 0 });
      return;
    }
    const next = applicable[currentIndex + 1];
    if (next) {
      setCurrentKey(next.key);
    } else if (missing.length > 0) {
      // 最後まで来て未回答が残っていたら、未回答の設問だけに戻る
      setMissingOnly(true);
      setCurrentKey(missing[0].key);
    } else {
      setConfirming(true);
    }
    window.scrollTo({ top: 0 });
  }

  function goBack() {
    setError(null);
    if (missingOnly) {
      setMissingOnly(false);
      setConfirming(true);
    } else if (confirming) {
      setConfirming(false);
      setCurrentKey(applicable[applicable.length - 1].key);
    } else if (currentIndex > 0) {
      setCurrentKey(applicable[currentIndex - 1].key);
    }
    window.scrollTo({ top: 0 });
  }

  function jumpTo(qkey: string) {
    setConfirming(false);
    setMissingOnly(true);
    setCurrentKey(qkey);
    setError(null);
    window.scrollTo({ top: 0 });
  }

  async function handleSubmit() {
    if (missing.length > 0) {
      setError(`未回答の必須設問が${missing.length}件あります`);
      jumpTo(missing[0].key);
      return;
    }
    setBusy(true);
    setError(null);
    // 分岐で対象外になった設問の回答は送らない
    const payload: FormAnswers = {};
    for (const q of AI_AGI_QUESTIONS) {
      if (isApplicable(q.key, answers) && answers[q.key]) {
        payload[q.key] = answers[q.key];
      }
    }
    const supabase = getSupabase();
    const { error: err } = await supabase.rpc("submit_form_survey", {
      p_survey_id: survey.id,
      p_answers: payload,
      p_anon_id: getAnonId(),
    });
    if (err) {
      setError(err.message);
      setBusy(false);
      return;
    }
    clearSurveyDraft(survey.id);
    setSubmitted(true);
    window.scrollTo({ top: 0 });
  }

  if (loading) return <p>読み込み中…</p>;

  if (submitted) {
    return (
      <div className="form-survey">
        <h1>アンケート回答ありがとうございました！</h1>
        <AiTypeResult answers={answers} slug={survey.slug} />
        <div className="line-invite">
          <p className="line-invite-title">
            AI・シンギュラリティについて話す
            <br />
            LINEオープンチャット
          </p>
          <p className="line-invite-text">
            匿名参加可です！いつ抜けてもokなので悩んだら入ってね〜
          </p>
          <a
            className="line-invite-button"
            href="https://line.me/ti/g2/lXU5_t_KWUfPlG73cdSgV3qi1jCVKews1VsPZA?utm_source=invitation&utm_medium=link_copy&utm_campaign=default"
            target="_blank"
            rel="noopener noreferrer"
          >
            オープンチャット「シンギュラリティの話をしたり」に入る
          </a>
        </div>
        <p>
          <Link href={`/survey/${survey.slug}/results`}>集計を見る</Link>
        </p>
        <p>
          <button
            type="button"
            onClick={() => {
              setSubmitted(false);
              setConfirming(false);
              setCurrentKey(applicable[0].key);
            }}
          >
            回答を変更する
          </button>
        </p>
      </div>
    );
  }

  if (!surveyIsOpen(survey)) {
    return (
      <div>
        <h1>{survey.title}</h1>
        <p className="message error">このアンケートは受付を終了しています。</p>
        <Link href={`/survey/${survey.slug}/results`}>集計を見る</Link>
      </div>
    );
  }

  const selected = selectedKeys(answers, current.key);
  const currentAnswer = answers[current.key];
  const sliderValue =
    currentAnswer && "value" in currentAnswer ? currentAnswer.value : null;
  const sliderUnknown = selected.includes("unknown");

  return (
    <div className="form-survey">
      <h1>{survey.title}</h1>
      {currentIndex === 0 && !confirming && (
        <p className="note">{survey.description}</p>
      )}
      {isEdit && (
        <p className="message info">
          回答済みです。内容を変更して再送信できます。{" "}
          <Link href={`/survey/${survey.slug}/ai-type`}>
            あなたのAIタイプ診断結果を見る
          </Link>
          {"　"}
          <Link href={`/survey/${survey.slug}/results`}>集計を見る</Link>
        </p>
      )}
      {missingOnly && !confirming && (
        <p className="message info">
          未回答の必須設問だけを表示しています（残り{missing.length}件）。
          答え終わると確認画面に戻ります。
        </p>
      )}
      {restoredDraft && (
        <p className="message info">
          前回途中まで答えた内容を復元しました。答えたところまではこの端末に自動保存されます（送信するまで集計には入りません）。
        </p>
      )}

      <div className="form-progress" aria-label={`進捗 ${progressPct}%`}>
        <div className="form-progress-bar-bg">
          <div
            className="form-progress-bar"
            style={{ width: `${confirming ? 100 : progressPct}%` }}
          />
        </div>
        <span className="note">
          {confirming
            ? "確認画面"
            : `${currentIndex + 1} / ${applicable.length}問（回答済み ${answeredCount}問・${progressPct}%）`}
        </span>
      </div>

      {error && <p className="message error">{error}</p>}

      {confirming ? (
        <div className="card">
          <h2>回答の確認</h2>
          {missing.length > 0 ? (
            <>
              <p>未回答の必須設問が{missing.length}件あります。</p>
              <div className="chip-row">
                {missing.map((q) => (
                  <button
                    key={q.key}
                    type="button"
                    className="chip"
                    onClick={() => jumpTo(q.key)}
                  >
                    {q.code}. {q.title}
                  </button>
                ))}
              </div>
            </>
          ) : (
            <p>
              全{applicable.length}問中{answeredCount}問に回答済みです。
              この内容で送信しますか？（送信後も変更できます）
            </p>
          )}
          <p className="note">{FREE_TEXT_NOTE}</p>
          <div className="form-nav">
            <button type="button" className="secondary-button" onClick={goBack}>
              ← 前の設問に戻る
            </button>
            <button
              type="button"
              className="primary-button form-nav-main"
              disabled={busy || missing.length > 0}
              onClick={handleSubmit}
            >
              {busy ? "送信中…" : isEdit ? "変更を送信する" : "回答を送信する"}
            </button>
          </div>
        </div>
      ) : (
        <div className="card">
          <p className="note">{sectionTitle.get(current.section)}</p>
          <h2 className="form-question-title">
            {current.code}. {current.title}
            <span className="note">
              {current.required ? "（必須）" : "（任意）"}
            </span>
          </h2>
          {current.description && (
            <div className="form-description">{current.description}</div>
          )}
          <p className="form-question-label">{current.label}</p>

          {(current.type === "single" || current.type === "multi") && (
            <div className="form-options">
              {current.options.map((o) => {
                const isSel = selected.includes(o.key);
                return (
                  <div key={o.key}>
                    <button
                      type="button"
                      className={isSel ? "form-option selected" : "form-option"}
                      aria-pressed={isSel}
                      onClick={() => toggleOption(current, o.key)}
                    >
                      <span className="form-option-mark">
                        {current.type === "multi"
                          ? isSel
                            ? "☑"
                            : "☐"
                          : isSel
                            ? "◉"
                            : "○"}
                      </span>
                      {o.label}
                    </button>
                    {o.freeText && isSel && (
                      <AutoGrowTextarea
                        placeholder="自由に書いてください（任意・改行できます）"
                        maxLength={500}
                        minRows={3}
                        value={
                          currentAnswer && "options" in currentAnswer
                            ? (currentAnswer.otherText ?? "")
                            : ""
                        }
                        onChange={(v) =>
                          update(current.key, {
                            options: selected,
                            otherText: v,
                          })
                        }
                      />
                    )}
                  </div>
                );
              })}
            </div>
          )}

          {current.type === "slider" && (
            <div className="form-slider">
              <p className="form-slider-value">
                {sliderUnknown
                  ? "分からない"
                  : sliderValue != null
                    ? `${sliderValue}％`
                    : "未回答（スライダーを動かしてください）"}
              </p>
              <input
                type="range"
                min={0}
                max={100}
                step={1}
                value={sliderValue ?? 50}
                aria-label={current.label}
                onChange={(e) =>
                  update(current.key, { value: Number(e.target.value) })
                }
              />
              <div className="form-slider-scale">
                <span>0％</span>
                <span>50％</span>
                <span>100％</span>
              </div>
              <button
                type="button"
                className={
                  sliderUnknown ? "form-option selected" : "form-option"
                }
                aria-pressed={sliderUnknown}
                onClick={() => toggleOption(current, "unknown")}
              >
                <span className="form-option-mark">
                  {sliderUnknown ? "◉" : "○"}
                </span>
                分からない
              </button>
            </div>
          )}

          {current.type === "text" && (
            <>
              <AutoGrowTextarea
                maxLength={2000}
                minRows={10}
                placeholder="自由に書いてください（任意・改行できます）"
                value={
                  currentAnswer && "text" in currentAnswer
                    ? currentAnswer.text
                    : ""
                }
                onChange={(v) => update(current.key, { text: v })}
              />
              <p className="note">{FREE_TEXT_NOTE}</p>
            </>
          )}

          <div className="form-nav">
            <button
              type="button"
              className="secondary-button"
              disabled={currentIndex === 0}
              onClick={goBack}
            >
              ← 前へ
            </button>
            <button
              type="button"
              className="primary-button form-nav-main"
              onClick={goNext}
            >
              {currentIndex === applicable.length - 1
                ? "確認画面へ →"
                : "次へ →"}
            </button>
          </div>
        </div>
      )}

      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
        集計は全体・MBTIタイプ別・属性別に公開されますが、自由記述の内容は公開されません。
      </p>
    </div>
  );
}
