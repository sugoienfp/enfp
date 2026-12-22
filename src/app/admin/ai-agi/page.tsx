"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { fetchAllRows, getSupabase } from "@/lib/supabase";
import { OWNER_USER_ID } from "@/lib/constants";
import { AI_AGI_SLUG, questionByKey } from "@/lib/aiAgiSurvey";
import { AI_TYPES } from "@/lib/aiType";

interface FreeTextRow {
  qkey: string;
  mbti: string | null;
  job: string;
  age: string;
  text: string;
  createdAt: string;
}

interface RespondentRow {
  id: number;
  mbti: string | null;
  job: string;
  age: string;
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
  const [respondentRows, setRespondentRows] = useState<RespondentRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [contents, setContents] = useState<Record<string, { aruaru: string[]; mbti: string }>>({});
  const [saveMsg, setSaveMsg] = useState<string | null>(null);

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
      // 管理画面ではMBTI・職業・年齢を結び付けて表示する（公開集計では結び付けない）
      const attrQids = (questions ?? [])
        .filter((q) => q.qkey === "a1" || q.qkey === "a2")
        .map((q) => q.id);
      const attrByResp = new Map<number, { job: string[]; age: string }>();
      if (attrQids.length > 0) {
        const [{ data: attrOptions }, attrAnswers] = await Promise.all([
          supabase
            .from("survey_options")
            .select("id, label")
            .in("question_id", attrQids),
          fetchAllRows<{
            response_id: number;
            question_id: number;
            option_id: number | null;
          }>(() =>
            supabase
              .from("survey_answers")
              .select("response_id, question_id, option_id")
              .in("question_id", attrQids)
              .not("option_id", "is", null)
              .order("id")
          ),
        ]);
        const labelByOption = new Map(
          ((attrOptions ?? []) as { id: number; label: string }[]).map(
            (o) => [o.id, o.label]
          )
        );
        for (const a of attrAnswers) {
          const entry = attrByResp.get(a.response_id) ?? { job: [], age: "" };
          const label = a.option_id ? labelByOption.get(a.option_id) : null;
          if (label) {
            if (qkeyById.get(a.question_id) === "a2") entry.job.push(label);
            else entry.age = label;
          }
          attrByResp.set(a.response_id, entry);
        }
      }
      setRespondentRows(
        responses.map((r) => ({
          id: r.id,
          mbti: r.mbti,
          job: attrByResp.get(r.id)?.job.join("、") || "（未回答）",
          age: attrByResp.get(r.id)?.age || "（未回答）",
          createdAt: r.created_at,
        }))
      );
      {
        const { data: contentRows } = await supabase
          .from("ai_type_contents")
          .select("code, aruaru, mbti_image");
        const byCode = new Map(
          ((contentRows ?? []) as { code: string; aruaru: string[]; mbti_image: string[] }[])
            .map((r) => [r.code, r])
        );
        setContents(Object.fromEntries(AI_TYPES.map((t) => {
          const r = byCode.get(t.code);
          return [t.code, {
            aruaru: [...(r?.aruaru ?? t.aruaru), "", "", ""].slice(0, 3),
            mbti: (r?.mbti_image ?? t.mbtiImage).join("・"),
          }];
        })));
      }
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
              job: attrByResp.get(a.response_id)?.job.join("、") || "（未回答）",
              age: attrByResp.get(a.response_id)?.age || "（未回答）",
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

      <h2>回答者一覧（管理者のみ・MBTIと職業・年齢を結び付けて表示）</h2>
      {respondentRows.length === 0 && <p className="note">まだいません。</p>}
      {respondentRows.map((r) => (
        <div key={r.id} className="card">
          <strong>{r.mbti ?? "MBTI不明"}</strong>／職業：{r.job}／年齢：{r.age}
          <span className="note">
            {"　"}
            {new Date(r.createdAt).toLocaleString("ja-JP", {
              timeZone: "Asia/Tokyo",
            })}
          </span>
        </div>
      ))}

      <h2>AIタイプ あるある・MBTIイメージ編集</h2>
      <p className="note">
        診断結果画面と共有画像に表示される固定コンテンツです。診断の採点には使いません。
        MBTIは「ENTP・ENTJ」のように区切って入力してください。
      </p>
      {saveMsg && <p className="message info">{saveMsg}</p>}
      {AI_TYPES.map((t) => {
        const c = contents[t.code] ?? { aruaru: t.aruaru, mbti: t.mbtiImage.join("・") };
        return (
          <div key={t.code} className="card">
            <strong>{t.code}／{t.name}</strong>
            {[0, 1, 2].map((i) => (
              <p key={i} style={{ margin: "8px 0" }}>
                <input
                  type="text"
                  style={{ width: "100%" }}
                  value={c.aruaru[i] ?? ""}
                  placeholder={`あるある${i + 1}`}
                  onChange={(e) => setContents((prev) => {
                    const cur = prev[t.code] ?? c;
                    const aruaru = [...cur.aruaru];
                    aruaru[i] = e.target.value;
                    return { ...prev, [t.code]: { ...cur, aruaru } };
                  })}
                />
              </p>
            ))}
            <p style={{ margin: "8px 0" }}>
              <input
                type="text"
                style={{ width: "100%" }}
                value={c.mbti}
                placeholder="MBTIで例えると（例：ENTP・ENTJ）"
                onChange={(e) => setContents((prev) => ({
                  ...prev,
                  [t.code]: { ...(prev[t.code] ?? c), mbti: e.target.value },
                }))}
              />
            </p>
            <button
              type="button"
              className="secondary-button"
              onClick={async () => {
                const supabase = getSupabase();
                const { error: err } = await supabase
                  .from("ai_type_contents")
                  .upsert({
                    code: t.code,
                    aruaru: c.aruaru.map((a) => a.trim()).filter(Boolean),
                    mbti_image: c.mbti.split(/[・,、\s]+/).map((m) => m.trim().toUpperCase()).filter(Boolean),
                    updated_at: new Date().toISOString(),
                  });
                setSaveMsg(err ? `保存に失敗しました：${err.message}` : `${t.code}／${t.name} を保存しました`);
              }}
            >
              保存する
            </button>
          </div>
        );
      })}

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
                  {f.mbti ?? "MBTI不明"}／職業：{f.job}／年齢：{f.age}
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
