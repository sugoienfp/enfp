"use client";

import Link from "next/link";
import { useParams, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { MBTI_TYPES } from "@/lib/constants";
import {
  SURVEY_AGE_OPTIONS,
  SURVEY_DISCLAIMER,
  surveyDeadlineLabel,
  surveyIsOpen,
} from "@/lib/survey";

interface Survey {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  status: string;
  ends_at: string | null;
}
interface Question {
  id: number;
  qkey: string;
  label: string;
  qtype: string;
  required: boolean;
  max_choices: number | null;
  sort_order: number;
}
interface Option {
  id: number;
  question_id: number;
  label: string;
  sort_order: number;
}

export default function SurveyAnswerPage() {
  const params = useParams();
  const slug = String(params.slug);
  const router = useRouter();

  const [survey, setSurvey] = useState<Survey | null>(null);
  const [questions, setQuestions] = useState<Question[]>([]);
  const [options, setOptions] = useState<Option[]>([]);
  const [loading, setLoading] = useState(true);
  const [notFound, setNotFound] = useState(false);

  const [mbti, setMbti] = useState("");
  const [age, setAge] = useState("");
  const [q3, setQ3] = useState<number[]>([]);
  const [q4, setQ4] = useState<number[]>([]);
  const [q5, setQ5] = useState("");
  const [alreadyDone, setAlreadyDone] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data: s } = await supabase
        .from("surveys")
        .select("*")
        .eq("slug", slug)
        .maybeSingle();
      if (!s) {
        setNotFound(true);
        setLoading(false);
        return;
      }
      setSurvey(s as Survey);
      const [{ data: qs }, { data: os }, { data: sessionData }] =
        await Promise.all([
          supabase
            .from("survey_questions")
            .select("*")
            .eq("survey_id", s.id)
            .order("sort_order"),
          supabase
            .from("survey_options")
            .select("*")
            .order("sort_order"),
          supabase.auth.getSession(),
        ]);
      const qList = (qs ?? []) as Question[];
      setQuestions(qList);
      const qIds = new Set(qList.map((q) => q.id));
      setOptions(((os ?? []) as Option[]).filter((o) => qIds.has(o.question_id)));

      const user = sessionData.session?.user;
      if (user) {
        const { data: prof } = await supabase
          .from("profiles")
          .select("my_mbti")
          .eq("user_id", user.id)
          .maybeSingle();
        if (prof?.my_mbti) setMbti(prof.my_mbti);
        const { data: mine } = await supabase
          .from("survey_responses")
          .select("id")
          .eq("survey_id", s.id)
          .eq("user_id", user.id)
          .maybeSingle();
        if (mine) setAlreadyDone(true);
      } else if (
        typeof window !== "undefined" &&
        window.localStorage.getItem(`survey_done_${s.id}`)
      ) {
        setAlreadyDone(true);
      }
      setLoading(false);
    })();
  }, [slug]);

  function toggle(list: number[], setList: (v: number[]) => void, id: number, max: number) {
    if (list.includes(id)) {
      setList(list.filter((x) => x !== id));
    } else if (list.length < max) {
      setList([...list, id]);
    }
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (!survey) return;
    if (!mbti) {
      setError("Q1（あなたのMBTI）を選択してください");
      return;
    }
    setBusy(true);
    setError(null);
    const supabase = getSupabase();
    const { error: err } = await supabase.rpc("submit_survey_response", {
      p_survey_id: survey.id,
      p_mbti: mbti,
      p_age: age || null,
      p_answers: { q3, q4, q5 },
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
  if (notFound || !survey)
    return <p className="message error">アンケートが見つかりませんでした</p>;

  const optsFor = (qkey: string) => {
    const q = questions.find((x) => x.qkey === qkey);
    return q ? options.filter((o) => o.question_id === q.id) : [];
  };
  const labelFor = (qkey: string) =>
    questions.find((x) => x.qkey === qkey)?.label ?? "";

  return (
    <div>
      <h1>{survey.title}</h1>
      {survey.description && <p className="note">{survey.description}</p>}
      {surveyDeadlineLabel(survey) && (
        <p className="note">{surveyDeadlineLabel(survey)}</p>
      )}

      {!surveyIsOpen(survey) ? (
        <p className="message error">このアンケートは受付を終了しています。</p>
      ) : alreadyDone ? (
        <div className="card">
          <p>このアンケートには回答済みです。ありがとうございました。</p>
          <Link href={`/survey/${slug}/results`}>ランキングを見る</Link>
        </div>
      ) : (
        <form onSubmit={handleSubmit}>
          {error && <p className="message error">{error}</p>}

          <h2>Q1. {labelFor("q1")}（必須）</h2>
          <select value={mbti} onChange={(e) => setMbti(e.target.value)} required>
            <option value="">選択してください</option>
            {MBTI_TYPES.map((t) => (
              <option key={t} value={t}>
                {t}
              </option>
            ))}
            <option value="不明・未診断">不明・未診断</option>
          </select>

          <h2>Q2. {labelFor("q2")}（任意）</h2>
          <select value={age} onChange={(e) => setAge(e.target.value)}>
            <option value="">未回答</option>
            {SURVEY_AGE_OPTIONS.map((a) => (
              <option key={a} value={a}>
                {a}
              </option>
            ))}
          </select>

          {(
            [
              ["q3", q3, setQ3],
              ["q4", q4, setQ4],
            ] as const
          ).map(([qkey, list, setList]) => (
            <div key={qkey}>
              <h2>
                {qkey === "q3" ? "Q3" : "Q4"}. {labelFor(qkey)}（最大5つ・選択中{" "}
                {list.length}/5）
              </h2>
              <div className="chip-row">
                {optsFor(qkey).map((o) => {
                  const selected = list.includes(o.id);
                  const disabled = !selected && list.length >= 5;
                  return (
                    <button
                      key={o.id}
                      type="button"
                      className={selected ? "chip selected" : "chip"}
                      disabled={disabled}
                      onClick={() => toggle(list, setList, o.id, 5)}
                    >
                      {o.label}
                    </button>
                  );
                })}
              </div>
            </div>
          ))}

          <h2>Q5. {labelFor("q5")}（任意）</h2>
          <p className="note">
            （SNSにて集計の結果を出すことがあります。個人情報や公開されたくないことは書かないでください。）
          </p>
          <textarea
            rows={3}
            value={q5}
            onChange={(e) => setQ5(e.target.value)}
            maxLength={1000}
          />

          <button className="primary-button" type="submit" disabled={busy}>
            {busy ? "送信中…" : "回答を送信する"}
          </button>
        </form>
      )}

      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
      </p>
    </div>
  );
}
