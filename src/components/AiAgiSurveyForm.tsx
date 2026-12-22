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
  aiAgiDescription,
  aiAgiTitle,
  localizedQuestion,
  localizedSectionTitle,
  missingRequired,
  questionByKey,
  selectedKeys,
  type FormAnswers,
  type FormQuestion,
} from "@/lib/aiAgiSurvey";
import type { GenericSurvey } from "@/lib/genericSurvey";
import { LangToggle, langSuffix, t, useSurveyLang } from "@/lib/i18n";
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
const FREE_TEXT_NOTE_EN =
  "Free-response answers may also be published later in the form of introductions. Please do not write anything you would not want to be made public.";

/** エラー表示。言語切替に追従できるよう日英両方持つ（RPCの生メッセージは文字列のまま） */
type FormError = string | { ja: string; en: string };

/**
 * AI・AGI時代に関する意識調査（kind='form'）の回答フォーム。
 * 1画面1設問、条件分岐で対象外の設問は表示せず必須にもしない。
 * 途中経過は端末に自動保存し、送信済みの回答は読み込んで変更できる。
 */
export default function AiAgiSurveyForm({ survey }: { survey: GenericSurvey }) {
  const [lang, setLang] = useSurveyLang();
  const suffix = langSuffix(lang);
  const [loading, setLoading] = useState(true);
  const [answers, setAnswers] = useState<FormAnswers>({});
  const [currentKey, setCurrentKey] = useState<string>(AI_AGI_QUESTIONS[0].key);
  const [confirming, setConfirming] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [missingOnly, setMissingOnly] = useState(false);
  const [isEdit, setIsEdit] = useState(false);
  const [restoredDraft, setRestoredDraft] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<FormError | null>(null);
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
  const currentRaw: FormQuestion =
    applicable.find((q) => q.key === currentKey) ??
    applicable.find(
      (q) =>
        AI_AGI_QUESTIONS.findIndex((x) => x.key === q.key) >=
        AI_AGI_QUESTIONS.findIndex((x) => x.key === currentKey)
    ) ??
    applicable[applicable.length - 1];
  const current: FormQuestion = localizedQuestion(currentRaw, lang);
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
      setError({
        ja: "この設問に回答してください（「分からない」「非公開」でも大丈夫です）",
        en: "Please answer this question (\"I don't know\" or \"Prefer not to say\" is fine)",
      });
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
      setError({
        ja: `未回答の必須設問が${missing.length}件あります`,
        en: `There are ${missing.length} required question(s) left unanswered`,
      });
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

  if (loading)
    return (
      <div className="form-survey">
        <LangToggle lang={lang} setLang={setLang} />
        <p>{t(lang, "読み込み中…", "Loading…")}</p>
      </div>
    );

  if (submitted) {
    return (
      <div className="form-survey">
        <LangToggle lang={lang} setLang={setLang} />
        <h1>
          {t(
            lang,
            "アンケート回答ありがとうございました！",
            "Thank you for completing the survey!"
          )}
        </h1>
        <AiTypeResult
          answers={answers}
          slug={survey.slug}
          lang={lang}
          setLang={setLang}
        />
        <div className="line-invite">
          <p className="line-invite-title">
            {lang === "en" ? (
              <>
                A LINE open chat for talking about
                <br />
                AI and the singularity
              </>
            ) : (
              <>
                AI・シンギュラリティについて話す
                <br />
                LINEオープンチャット
              </>
            )}
          </p>
          <p className="line-invite-text">
            {t(
              lang,
              "匿名参加可です！いつ抜けてもokなので悩んだら入ってね〜",
              "You can join anonymously! You can leave anytime, so if you're on the fence, come on in~"
            )}
          </p>
          <a
            className="line-invite-button"
            href="https://line.me/ti/g2/lXU5_t_KWUfPlG73cdSgV3qi1jCVKews1VsPZA?utm_source=invitation&utm_medium=link_copy&utm_campaign=default"
            target="_blank"
            rel="noopener noreferrer"
          >
            {t(
              lang,
              "オープンチャット「シンギュラリティの話をしたり」に入る",
              'Join the open chat "シンギュラリティの話をしたり" (Talking about the Singularity)'
            )}
          </a>
        </div>
        <p>
          <Link href={`/survey/${survey.slug}/results${suffix}`}>
            {t(lang, "集計を見る", "View the results")}
          </Link>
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
            {t(lang, "回答を変更する", "Change your answers")}
          </button>
        </p>
      </div>
    );
  }

  if (!surveyIsOpen(survey)) {
    return (
      <div>
        <LangToggle lang={lang} setLang={setLang} />
        <h1>{lang === "en" ? aiAgiTitle(lang) : survey.title}</h1>
        <p className="message error">
          {t(
            lang,
            "このアンケートは受付を終了しています。",
            "This survey is no longer accepting responses."
          )}
        </p>
        <Link href={`/survey/${survey.slug}/results${suffix}`}>
          {t(lang, "集計を見る", "View the results")}
        </Link>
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
      <LangToggle lang={lang} setLang={setLang} />
      <h1>{lang === "en" ? aiAgiTitle(lang) : survey.title}</h1>
      {currentIndex === 0 && !confirming && (
        <p className="note">
          {lang === "en" ? aiAgiDescription(lang) : survey.description}
        </p>
      )}
      {isEdit && (
        <p className="message info">
          {t(
            lang,
            "回答済みです。内容を変更して再送信できます。",
            "You have already responded. You can change your answers and resubmit."
          )}{" "}
          <Link href={`/survey/${survey.slug}/ai-type${suffix}`}>
            {t(
              lang,
              "あなたのAIタイプ診断結果を見る",
              "View your AI type result"
            )}
          </Link>
          {"　"}
          <Link href={`/survey/${survey.slug}/results${suffix}`}>
            {t(lang, "集計を見る", "View the results")}
          </Link>
        </p>
      )}
      {missingOnly && !confirming && (
        <p className="message info">
          {t(
            lang,
            `未回答の必須設問だけを表示しています（残り${missing.length}件）。答え終わると確認画面に戻ります。`,
            `Showing only the required questions you haven't answered yet (${missing.length} remaining). You'll return to the review screen when you're done.`
          )}
        </p>
      )}
      {restoredDraft && (
        <p className="message info">
          {t(
            lang,
            "前回途中まで答えた内容を復元しました。答えたところまではこの端末に自動保存されます（送信するまで集計には入りません）。",
            "Your previous in-progress answers have been restored. Your progress is automatically saved on this device (it isn't counted in the results until you submit)."
          )}
        </p>
      )}

      <div
        className="form-progress"
        aria-label={t(lang, `進捗 ${progressPct}%`, `Progress ${progressPct}%`)}
      >
        <div className="form-progress-bar-bg">
          <div
            className="form-progress-bar"
            style={{ width: `${confirming ? 100 : progressPct}%` }}
          />
        </div>
        <span className="note">
          {confirming
            ? t(lang, "確認画面", "Review")
            : t(
                lang,
                `${currentIndex + 1} / ${applicable.length}問（回答済み ${answeredCount}問・${progressPct}%）`,
                `Question ${currentIndex + 1} / ${applicable.length} (${answeredCount} answered · ${progressPct}%)`
              )}
        </span>
      </div>

      {error && (
        <p className="message error">
          {typeof error === "string" ? error : t(lang, error.ja, error.en)}
        </p>
      )}

      {confirming ? (
        <div className="card">
          <h2>{t(lang, "回答の確認", "Review your answers")}</h2>
          {missing.length > 0 ? (
            <>
              <p>
                {t(
                  lang,
                  `未回答の必須設問が${missing.length}件あります。`,
                  `There are ${missing.length} required question(s) left unanswered.`
                )}
              </p>
              <div className="chip-row">
                {missing.map((q) => (
                  <button
                    key={q.key}
                    type="button"
                    className="chip"
                    onClick={() => jumpTo(q.key)}
                  >
                    {q.code}. {localizedQuestion(q, lang).title}
                  </button>
                ))}
              </div>
            </>
          ) : (
            <p>
              {t(
                lang,
                `全${applicable.length}問中${answeredCount}問に回答済みです。この内容で送信しますか？（送信後も変更できます）`,
                `You have answered ${answeredCount} of ${applicable.length} questions. Submit these answers? (You can change them after submitting.)`
              )}
            </p>
          )}
          <p className="note">{t(lang, FREE_TEXT_NOTE, FREE_TEXT_NOTE_EN)}</p>
          <div className="form-nav">
            <button type="button" className="secondary-button" onClick={goBack}>
              {t(lang, "← 前の設問に戻る", "← Back to the previous question")}
            </button>
            <button
              type="button"
              className="primary-button form-nav-main"
              disabled={busy || missing.length > 0}
              onClick={handleSubmit}
            >
              {busy
                ? t(lang, "送信中…", "Submitting…")
                : isEdit
                  ? t(lang, "変更を送信する", "Submit changes")
                  : t(lang, "回答を送信する", "Submit answers")}
            </button>
          </div>
        </div>
      ) : (
        <div className="card">
          <p className="note">
            {localizedSectionTitle(current.section, lang)}
          </p>
          <h2 className="form-question-title">
            {current.code}. {current.title}
            <span className="note">
              {current.required
                ? t(lang, "（必須）", " (required)")
                : t(lang, "（任意）", " (optional)")}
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
                        placeholder={t(
                          lang,
                          "自由に書いてください（任意・改行できます）",
                          "Write freely (optional; line breaks are OK)"
                        )}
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
                  ? (current.options.find((o) => o.key === "unknown")
                      ?.label ?? t(lang, "分からない", "I don't know"))
                  : sliderValue != null
                    ? t(lang, `${sliderValue}％`, `${sliderValue}%`)
                    : t(
                        lang,
                        "未回答（スライダーを動かしてください）",
                        "Not answered yet (please move the slider)"
                      )}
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
                <span>{t(lang, "0％", "0%")}</span>
                <span>{t(lang, "50％", "50%")}</span>
                <span>{t(lang, "100％", "100%")}</span>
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
                {current.options.find((o) => o.key === "unknown")?.label ??
                  t(lang, "分からない", "I don't know")}
              </button>
            </div>
          )}

          {current.type === "text" && (
            <>
              <AutoGrowTextarea
                maxLength={2000}
                minRows={10}
                placeholder={t(
                  lang,
                  "自由に書いてください（任意・改行できます）",
                  "Write freely (optional; line breaks are OK)"
                )}
                value={
                  currentAnswer && "text" in currentAnswer
                    ? currentAnswer.text
                    : ""
                }
                onChange={(v) => update(current.key, { text: v })}
              />
              <p className="note">{t(lang, FREE_TEXT_NOTE, FREE_TEXT_NOTE_EN)}</p>
            </>
          )}

          <div className="form-nav">
            <button
              type="button"
              className="secondary-button"
              disabled={currentIndex === 0}
              onClick={goBack}
            >
              {t(lang, "← 前へ", "← Back")}
            </button>
            <button
              type="button"
              className="primary-button form-nav-main"
              onClick={goNext}
            >
              {currentIndex === applicable.length - 1
                ? t(lang, "確認画面へ →", "Review →")
                : t(lang, "次へ →", "Next →")}
            </button>
          </div>
        </div>
      )}

      <p className="note" style={{ marginTop: 16 }}>
        {t(
          lang,
          `${SURVEY_DISCLAIMER}集計は全体・MBTIタイプ別・属性別に公開されますが、自由記述の内容は公開されません。`,
          "The aggregated results reflect the tendencies of this site's respondents and do not scientifically prove the nature of MBTI types as a whole. Aggregates are published overall, by MBTI type, and by attribute, but the contents of free-response answers are not published."
        )}
      </p>
    </div>
  );
}
