"use client";

import Link from "next/link";
import { useParams, useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { getAnonId } from "@/lib/anon";
import { MBTI_TYPES } from "@/lib/constants";
import {
  SURVEY_DISCLAIMER,
  surveyDeadlineLabel,
  surveyIsOpen,
} from "@/lib/survey";
import {
  clearSurveyDraft,
  loadSurveyDraft,
  saveSurveyDraft,
} from "@/lib/surveyDraft";
import GenericSurveyForm from "@/components/GenericSurveyForm";
import MatrixSurveyForm from "@/components/MatrixSurveyForm";
import AiAgiSurveyForm from "@/components/AiAgiSurveyForm";
import CountrySurveyForm from "@/components/CountrySurveyForm";

interface Survey {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  status: string;
  ends_at: string | null;
  kind?: string;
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
interface ClassicDraft {
  mbti: string;
  q2: number | null;
  q3: number[];
  q4: number[];
  q5: string;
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
  const [q3, setQ3] = useState<number[]>([]);
  const [q4, setQ4] = useState<number[]>([]);
  const [q2, setQ2] = useState<number | null>(null);
  const [q5, setQ5] = useState("");
  const [alreadyDone, setAlreadyDone] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [restoredDraft, setRestoredDraft] = useState(false);
  const draftBaseRef = useRef<string | null>(null);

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
      if ((s as Survey).kind === "generic" || (s as Survey).kind === "matrix" || (s as Survey).kind === "form" || (s as Survey).kind === "country") {
        // 汎用・マトリクス型アンケートは専用コンポーネント側で読み込む
        setLoading(false);
        return;
      }
      const [{ data: qs }, { data: os }] = await Promise.all([
        supabase
          .from("survey_questions")
          .select("*")
          .eq("survey_id", s.id)
          .order("sort_order"),
        supabase.from("survey_options").select("*").order("sort_order"),
      ]);
      const qList = (qs ?? []) as Question[];
      setQuestions(qList);
      const qIds = new Set(qList.map((q) => q.id));
      setOptions(((os ?? []) as Option[]).filter((o) => qIds.has(o.question_id)));

      const done =
        typeof window !== "undefined" &&
        !!window.localStorage.getItem(`survey_done_${s.id}`);
      if (done) {
        setAlreadyDone(true);
        draftBaseRef.current = JSON.stringify({
          mbti: "",
          q2: null,
          q3: [],
          q4: [],
          q5: "",
        } satisfies ClassicDraft);
      } else {
        // 途中保存があれば復元する（選択肢が消えていたらその分は除く）
        const draft = loadSurveyDraft<ClassicDraft>(s.id);
        const validIds = new Set(
          ((os ?? []) as Option[]).map((o) => o.id)
        );
        const initial: ClassicDraft = draft
          ? {
              mbti:
                draft.mbti === "不明・未診断" ||
                (MBTI_TYPES as readonly string[]).includes(draft.mbti)
                  ? draft.mbti
                  : "",
              q2:
                draft.q2 != null && validIds.has(draft.q2)
                  ? draft.q2
                  : null,
              q3: (draft.q3 ?? []).filter((id) => validIds.has(id)),
              q4: (draft.q4 ?? []).filter((id) => validIds.has(id)),
              q5: typeof draft.q5 === "string" ? draft.q5 : "",
            }
          : { mbti: "", q2: null, q3: [], q4: [], q5: "" };
        setMbti(initial.mbti);
        setQ2(initial.q2);
        setQ3(initial.q3);
        setQ4(initial.q4);
        setQ5(initial.q5);
        if (
          draft &&
          (initial.mbti ||
            initial.q2 != null ||
            initial.q3.length > 0 ||
            initial.q4.length > 0 ||
            initial.q5)
        ) {
          setRestoredDraft(true);
        }
        draftBaseRef.current = JSON.stringify(initial);
      }
      setLoading(false);
    })();
  }, [slug]);

  // 答えたところまでをこの端末に自動保存する（送信するまで集計には入らない）
  useEffect(() => {
    if (!survey || loading || alreadyDone || draftBaseRef.current == null)
      return;
    const current: ClassicDraft = { mbti, q2, q3, q4, q5 };
    const snapshot = JSON.stringify(current);
    if (snapshot === draftBaseRef.current) return;
    draftBaseRef.current = snapshot;
    if (mbti || q2 != null || q3.length > 0 || q4.length > 0 || q5) {
      saveSurveyDraft(survey.id, current);
    } else {
      clearSurveyDraft(survey.id);
      setRestoredDraft(false);
    }
  }, [survey, loading, alreadyDone, mbti, q2, q3, q4, q5]);

  function clearDraftAndReset() {
    if (!survey) return;
    clearSurveyDraft(survey.id);
    draftBaseRef.current = JSON.stringify({
      mbti: "",
      q2: null,
      q3: [],
      q4: [],
      q5: "",
    } satisfies ClassicDraft);
    setMbti("");
    setQ2(null);
    setQ3([]);
    setQ4([]);
    setQ5("");
    setRestoredDraft(false);
    setError(null);
  }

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
      p_age: null,
      p_answers: { q2: q2 ? String(q2) : null, q3, q4, q5 },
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
  if (notFound || !survey)
    return <p className="message error">アンケートが見つかりませんでした</p>;
  if (survey.kind === "generic") return <GenericSurveyForm survey={survey} />;
  if (survey.kind === "matrix") return <MatrixSurveyForm survey={survey} />;
  if (survey.kind === "form") return <AiAgiSurveyForm survey={survey} />;
  if (survey.kind === "country") return <CountrySurveyForm survey={survey} />;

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
          <select
            value={q2 ?? ""}
            onChange={(e) =>
              setQ2(e.target.value ? Number(e.target.value) : null)
            }
          >
            <option value="">選択してください</option>
            {optsFor("q2").map((o) => (
              <option key={o.id} value={o.id}>
                {o.label}
              </option>
            ))}
          </select>
          <p className="note">
            ※公式とはネットの診断ではなく一般社団法人
            日本MBTI協会が認定した有資格者（認定ユーザー）のもとで検査と自己理解のワークを行う有料プログラムを指します。{" "}
            <a
              href="https://www.jppjapan.com/session/"
              target="_blank"
              rel="noopener noreferrer"
            >
              🔗https://www.jppjapan.com/session/
            </a>
          </p>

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
