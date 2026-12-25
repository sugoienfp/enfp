"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { fetchAllRows, getSupabase } from "@/lib/supabase";
import { OWNER_USER_ID } from "@/lib/constants";
import type { Profile, RequestRow } from "@/lib/types";
import CategoryEditor from "./CategoryEditor";

interface Counts {
  subjects: number;
  axisVotes: number;
  wingVotes: number;
  profiles: number;
}

interface SurveyRow {
  id: number;
  slug: string;
  title: string;
  status: string;
  version: number;
}
interface SurveyResponseRow {
  id: number;
  survey_id: number;
  mbti: string;
  age_range: string | null;
  created_at: string;
}
interface SurveyAnswerRow {
  response_id: number;
  question_id: number;
  option_id: number | null;
  text_value: string | null;
}

export default function AdminPage() {
  const [email, setEmail] = useState<string | null>(null);
  const [isOwner, setIsOwner] = useState(false);
  const [requests, setRequests] = useState<RequestRow[] | null>(null);
  const [profiles, setProfiles] = useState<Profile[]>([]);
  const [counts, setCounts] = useState<Counts | null>(null);
  const [surveys, setSurveys] = useState<SurveyRow[]>([]);
  const [yaritai, setYaritai] = useState<{id:number;title:string;category:string;hidden:boolean}[]>([]);
  const [sResponses, setSResponses] = useState<SurveyResponseRow[]>([]);
  const [sAnswers, setSAnswers] = useState<SurveyAnswerRow[]>([]);
  const [optLabels, setOptLabels] = useState<Map<number, string>>(new Map());
  const [q3Id, setQ3Id] = useState<number | null>(null);
  const [q4Id, setQ4Id] = useState<number | null>(null);
  const [q5Id, setQ5Id] = useState<number | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  async function load() {
    const supabase = getSupabase();
    const { data: sessionData } = await supabase.auth.getSession();
    const user = sessionData.session?.user;
    if (!user) {
      setLoading(false);
      return;
    }
    setEmail(user.email ?? "");
    setIsOwner(user.id === OWNER_USER_ID);

    const [reqRes, profRes, subjRes, axisRes, wingRes] = await Promise.all([
      supabase
        .from("requests")
        .select("*")
        .order("created_at", { ascending: false }),
      supabase.from("profiles").select("*"),
      supabase.from("subjects").select("id", { count: "exact", head: true }),
      supabase
        .from("votes_mbti_axis")
        .select("id", { count: "exact", head: true }),
      supabase.from("votes_wing").select("id", { count: "exact", head: true }),
    ]);
    if (reqRes.error) {
      setError(
        "リクエストを読み込めませんでした（管理者アカウントでログインしている場合のみ表示されます）"
      );
    } else {
      setRequests((reqRes.data ?? []) as RequestRow[]);
    }
    setProfiles((profRes.data ?? []) as Profile[]);
    setCounts({
      subjects: subjRes.count ?? 0,
      axisVotes: axisRes.count ?? 0,
      wingVotes: wingRes.count ?? 0,
      profiles: (profRes.data ?? []).length,
    });

    const { data: sv } = await supabase.from("surveys").select("*");
    const { data: yt } = await supabase.from("yaritai_items").select("id,title,category,hidden").order("created_at",{ascending:false});
    setYaritai(yt ?? []);
    const surveyList = (sv ?? []) as SurveyRow[];
    setSurveys(surveyList);
    if (surveyList.length > 0) {
      const sid = surveyList[0].id;
      const [{ data: qs }, { data: os }, rs] = await Promise.all([
        supabase.from("survey_questions").select("*").eq("survey_id", sid),
        supabase.from("survey_options").select("*"),
        // 回答は1000行を超えうるため全件ページング取得
        fetchAllRows<SurveyResponseRow>(() =>
          supabase
            .from("survey_responses")
            .select("*")
            .eq("survey_id", sid)
            .order("created_at", { ascending: false })
        ),
      ]);
      const respList = rs;
      setSResponses(respList);
      setOptLabels(
        new Map(
          ((os ?? []) as { id: number; label: string }[]).map((o) => [
            o.id,
            o.label,
          ])
        )
      );
      const qList = (qs ?? []) as { id: number; qkey: string }[];
      setQ3Id(qList.find((q) => q.qkey === "q3")?.id ?? null);
      setQ4Id(qList.find((q) => q.qkey === "q4")?.id ?? null);
      setQ5Id(qList.find((q) => q.qkey === "q5")?.id ?? null);
      if (respList.length > 0) {
        const ans = await fetchAllRows<SurveyAnswerRow>(() =>
          supabase
            .from("survey_answers")
            .select("*")
            .in(
              "response_id",
              respList.map((r) => r.id)
            )
            .order("id")
        );
        setSAnswers(ans);
      }
    }
    setLoading(false);
  }

  useEffect(() => {
    load();
  }, []);

  async function toggleStatus(r: RequestRow) {
    const supabase = getSupabase();
    const next = r.status === "open" ? "done" : "open";
    const { error: err } = await supabase
      .from("requests")
      .update({ status: next })
      .eq("id", r.id);
    if (!err) {
      setRequests((prev) =>
        (prev ?? []).map((x) => (x.id === r.id ? { ...x, status: next } : x))
      );
    }
  }

  async function toggleSurveyStatus(s: SurveyRow) {
    const supabase = getSupabase();
    const next = s.status === "open" ? "closed" : "open";
    const { error: err } = await supabase
      .from("surveys")
      .update({ status: next })
      .eq("id", s.id);
    if (!err) {
      setSurveys((prev) =>
        prev.map((x) => (x.id === s.id ? { ...x, status: next } : x))
      );
    }
  }

  async function deleteResponse(id: number) {
    const supabase = getSupabase();
    const { error: err } = await supabase
      .from("survey_responses")
      .delete()
      .eq("id", id);
    if (!err) {
      setSResponses((prev) => prev.filter((r) => r.id !== id));
      setSAnswers((prev) => prev.filter((a) => a.response_id !== id));
    }
  }

  function exportCsv() {
    const esc = (v: string) => `"${v.replace(/"/g, '""')}"`;
    const lines = [
      ["回答ID", "日時", "MBTI", "年齢", "Q3ジャンル", "Q4価値観", "Q5自由記述"].join(","),
    ];
    for (const r of sResponses) {
      const ans = sAnswers.filter((a) => a.response_id === r.id);
      const labelsFor = (qid: number | null) =>
        ans
          .filter((a) => a.question_id === qid && a.option_id != null)
          .map((a) => optLabels.get(a.option_id as number) ?? "")
          .filter(Boolean)
          .join("、");
      const q5 = ans.find((a) => a.question_id === q5Id)?.text_value ?? "";
      lines.push(
        [
          String(r.id),
          new Date(r.created_at).toLocaleString("ja-JP"),
          r.mbti,
          r.age_range ?? "",
          labelsFor(q3Id),
          labelsFor(q4Id),
          q5,
        ]
          .map(esc)
          .join(",")
      );
    }
    const blob = new Blob(["\uFEFF" + lines.join("\n")], {
      type: "text/csv;charset=utf-8",
    });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "survey_responses.csv";
    a.click();
    URL.revokeObjectURL(url);
  }

  if (loading) return <p>読み込み中…</p>;

  if (!email) {
    return (
      <div>
        <h1>管理者画面</h1>
        <p className="note">
          管理者アカウントで <Link href="/login">ログイン</Link>{" "}
          してから開いてください。
        </p>
      </div>
    );
  }

  return (
    <div>
      <h1>管理者画面</h1>
      <p className="note">ログイン中：{email}</p>
      <p>
        <Link href="/admin/dashboard">ダッシュボード（表形式）</Link>
        {"　"}
        <Link href="/admin/surveys">アンケート管理（汎用）</Link>
        {"　"}
        <Link href="/admin/matrix">アンケート管理（マトリクス型）</Link>
        {"　"}
        <Link href="/admin/ai-agi">AI・AGI調査（自由記述）</Link>
        {"　"}
        <Link href="/admin/country">住みたい国調査（自由記述）</Link>
      </p>
      {!isOwner && (
        <p className="message error">
          このアカウントは管理者アカウントではないため、管理データは表示されません。
        </p>
      )}
      {error && <p className="message error">{error}</p>}

      {counts && (
        <div className="card">
          <div>対象：{counts.subjects}件</div>
          <div>MBTI軸投票：{counts.axisVotes}件</div>
          <div>ウィング投票：{counts.wingVotes}件</div>
          <div>登録プロフィール：{counts.profiles}件</div>
        </div>
      )}

      {isOwner && <CategoryEditor />}

      <h2>リクエスト</h2>
      {requests === null ? (
        <p className="note">（表示できません）</p>
      ) : requests.length === 0 ? (
        <p className="note">まだリクエストはありません。</p>
      ) : (
        requests.map((r) => (
          <div key={r.id} className="card">
            <div>
              <strong>
                {r.kind === "add"
                  ? "追加リクエスト"
                  : r.kind === "question_type"
                    ? "特定のタイプへの質問"
                    : "みんなへの質問"}
              </strong>
              {r.status === "done" ? "（対応済み）" : "（未対応）"}
            </div>
            {r.kind === "add" ? (
              <div>
                対象：{r.name}
                {r.category ? `／カテゴリー：${r.category}` : ""}
                {r.mbti_guess ? `／MBTI予想：${r.mbti_guess}` : ""}
                {r.enneagram_guess
                  ? `／エニアグラム予想：${r.enneagram_guess}`
                  : ""}
              </div>
            ) : r.kind === "question_type" ? (
              <div>タイプ：{r.target_type ?? r.name}</div>
            ) : null}
            {r.note && <div>{r.note}</div>}
            <div className="note">
              {new Date(r.created_at).toLocaleString("ja-JP")}
            </div>
            <button
              className="secondary-button"
              onClick={() => toggleStatus(r)}
            >
              {r.status === "open" ? "対応済みにする" : "未対応に戻す"}
            </button>
          </div>
        ))
      )}

      <h2>やりたいことリスト管理</h2>
      {yaritai.length===0?<p className="note">項目はありません。</p>:yaritai.map(y=>(
        <div key={y.id} className="card"><strong>{y.title}</strong>（{y.category}）{y.hidden?" 非表示中":""}
          <div>
            <button className="secondary-button" onClick={async()=>{await getSupabase().from("yaritai_items").update({hidden:!y.hidden}).eq("id",y.id);setYaritai(yaritai.map(x=>x.id===y.id?{...x,hidden:!x.hidden}:x));}}>{y.hidden?"再表示する":"非表示にする"}</button>{" "}
            <button className="secondary-button" onClick={async()=>{if(!confirm("削除しますか？"))return;await getSupabase().from("yaritai_items").delete().eq("id",y.id);setYaritai(yaritai.filter(x=>x.id!==y.id));}}>削除</button>
          </div>
        </div>))}
      <h2>アンケート管理</h2>
      {surveys.length === 0 ? (
        <p className="note">アンケートはありません。</p>
      ) : (
        surveys.map((s) => (
          <div key={s.id} className="card">
            <div>
              <strong>{s.title}</strong>（{s.status === "open" ? "受付中" : "受付終了"}
              ／ v{s.version}）
            </div>
            <div>回答数：{sResponses.filter((r) => r.survey_id === s.id).length}件</div>
            <button
              className="secondary-button"
              onClick={() => toggleSurveyStatus(s)}
            >
              {s.status === "open" ? "受付を終了する" : "受付を再開する"}
            </button>{" "}
            <button className="secondary-button" onClick={exportCsv}>
              CSVエクスポート
            </button>
          </div>
        ))
      )}

      <h3>自由記述の回答（管理者のみ）</h3>
      {sAnswers.filter((a) => a.question_id === q5Id && a.text_value).length ===
      0 ? (
        <p className="note">自由記述の回答はまだありません。</p>
      ) : (
        sAnswers
          .filter((a) => a.question_id === q5Id && a.text_value)
          .map((a) => {
            const r = sResponses.find((x) => x.id === a.response_id);
            return (
              <div key={a.response_id} className="card">
                <div>{a.text_value}</div>
                <div className="note">
                  {r ? `${r.mbti}／${r.age_range ?? "年齢未回答"}／` : ""}
                  {r ? new Date(r.created_at).toLocaleString("ja-JP") : ""}
                </div>
                <button
                  className="secondary-button"
                  onClick={() => deleteResponse(a.response_id)}
                >
                  この回答を削除
                </button>
              </div>
            );
          })
      )}

      <h2>登録プロフィール</h2>
      {profiles.length === 0 ? (
        <p className="note">まだプロフィール登録はありません。</p>
      ) : (
        profiles.map((p) => (
          <div key={p.user_id} className="card">
            <div>
              MBTI：{p.my_mbti ?? "未設定"}／エニアグラム：
              {p.my_enneagram ?? "未設定"}
            </div>
            <div>年代：{p.age_range ?? "未設定"}</div>
            <div>
              誕生日：{p.birthday ?? "未設定"}／血液型：
              {p.blood_type ?? "未設定"}／国：{p.country ?? "未設定"}
            </div>
          </div>
        ))
      )}
    </div>
  );
}
