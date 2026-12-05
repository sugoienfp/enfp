"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import type { Profile, RequestRow } from "@/lib/types";

interface Counts {
  subjects: number;
  axisVotes: number;
  wingVotes: number;
  profiles: number;
}

export default function AdminPage() {
  const [email, setEmail] = useState<string | null>(null);
  const [requests, setRequests] = useState<RequestRow[] | null>(null);
  const [profiles, setProfiles] = useState<Profile[]>([]);
  const [counts, setCounts] = useState<Counts | null>(null);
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
      {error && <p className="message error">{error}</p>}

      {counts && (
        <div className="card">
          <div>対象：{counts.subjects}件</div>
          <div>MBTI軸投票：{counts.axisVotes}件</div>
          <div>ウィング投票：{counts.wingVotes}件</div>
          <div>登録プロフィール：{counts.profiles}件</div>
        </div>
      )}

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
            <div>
              年代：{p.age_range ?? "未設定"}／性別：{p.gender ?? "未設定"}
            </div>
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
