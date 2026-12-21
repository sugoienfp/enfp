"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { fetchAllRows, getSupabase } from "@/lib/supabase";
import { OWNER_USER_ID } from "@/lib/constants";
import { AI_AGI_SLUG, questionByKey } from "@/lib/aiAgiSurvey";

interface FreeTextRow {
  qkey: string;
  mbti: string | null;
  text: string;
  createdAt: string;
}

/**
 * AI・AGI時代に関する意識調査の管理画面（自由記述の閲覧）。
 * 自由記述の原文はRLSで管理者のみ読める。公開集計には出さない。
 */
export default function AdminAiAgiPage() {
  const [email, setEmail] = useState<string | null>(null);
  const [isOwner, setIsOwner] = useState(false);
  const [loading, setLoading] = useState(true);
  const [respondents, setRespondents] = useState(0);
  const [freeTexts, setFreeTexts] = useState<FreeTextRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data: sessionData } = await supabase.auth.getSession();
      const user = sessionData.session?.user;
      if (!user) {
        setLoading(false);
        return;
      }
      setEmail(user.email ?? "");
      setIsOwner(user.id === OWNER_USER_ID);

      const { data: survey } = await supabase
        .from("surveys")
        .select("id")
        .eq("slug", AI_AGI_SLUG)
        .maybeSingle();
      if (!survey) {
        setError("アンケートが見つかりませんでした");
        setLoading(false);
        return;
      }
      const [{ data: questions }, responses] = await Promise.all([
        supabase
          .from("survey_questions")
          .select("id, qkey")
          .eq("survey_id", survey.id),
        fetchAllRows<{ id: number; mbti: string | null; created_at: string }>(
          () =>
            supabase
              .from("survey_responses")
              .select("id, mbti, created_at")
              .eq("survey_id", survey.id)
              .order("created_at", { ascending: false })
        ),
      ]);
      setRespondents(responses.length);
      const qkeyById = new Map(
        ((questions ?? []) as { id: number; qkey: string }[]).map((q) => [
          q.id,
          q.qkey,
        ])
      );
      const respById = new Map(responses.map((r) => [r.id, r]));
      const questionIds = [...qkeyById.keys()];
      if (questionIds.length > 0) {
        const answers = await fetchAllRows<{
          response_id: number;
          question_id: number;
          text_value: string | null;
        }>(() =>
          supabase
            .from("survey_answers")
            .select("response_id, question_id, text_value")
            .in("question_id", questionIds)
            .not("text_value", "is", null)
            .order("id")
        );
        setFreeTexts(
          answers
            .filter((a) => a.text_value && a.text_value.trim().length > 0)
            .map((a) => ({
              qkey: qkeyById.get(a.question_id) ?? "",
              mbti: respById.get(a.response_id)?.mbti ?? null,
              text: a.text_value as string,
              createdAt: respById.get(a.response_id)?.created_at ?? "",
            }))
            .sort((x, y) => y.createdAt.localeCompare(x.createdAt))
        );
      }
      setLoading(false);
    })();
  }, []);

  if (loading) return <p>読み込み中…</p>;
  if (!email) {
    return (
      <div>
        <h1>AI・AGI調査 管理</h1>
        <p>
          管理者アカウントで <Link href="/login">ログイン</Link>{" "}
          してから開いてください。
        </p>
      </div>
    );
  }

  const grouped = new Map<string, FreeTextRow[]>();
  for (const f of freeTexts) {
    const list = grouped.get(f.qkey) ?? [];
    list.push(f);
    grouped.set(f.qkey, list);
  }

  return (
    <div>
      <p className="note">
        <Link href="/admin">← 管理者画面</Link>　ログイン中：{email}
      </p>
      <h1>AI・AGI時代に関する意識調査 管理</h1>
      {!isOwner && (
        <p className="message error">
          このアカウントは管理者アカウントではないため、自由記述は表示されません。
        </p>
      )}
      {error && <p className="message error">{error}</p>}
      <p>
        回答者数：{respondents}人　{" "}
        <Link href={`/survey/${AI_AGI_SLUG}`}>回答ページ</Link>
        {"　"}
        <Link href={`/survey/${AI_AGI_SLUG}/results`}>集計ページ</Link>
      </p>

      <h2>自由記述（管理者のみ・{freeTexts.length}件）</h2>
      {freeTexts.length === 0 && <p className="note">まだありません。</p>}
      {[...grouped.entries()].map(([qkey, rows]) => {
        const q = questionByKey.get(qkey);
        return (
          <div key={qkey}>
            <h3>
              {q ? `${q.code}. ${q.title}` : qkey}（{rows.length}件）
            </h3>
            {rows.map((f, i) => (
              <div key={i} className="card">
                <p className="note">
                  {f.mbti ?? "MBTI不明"}
                  {f.createdAt &&
                    `／${new Date(f.createdAt).toLocaleString("ja-JP", {
                      timeZone: "Asia/Tokyo",
                    })}`}
                </p>
                <p style={{ whiteSpace: "pre-wrap", margin: 0 }}>{f.text}</p>
              </div>
            ))}
          </div>
        );
      })}
    </div>
  );
}
