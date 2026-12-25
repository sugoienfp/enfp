"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { fetchAllRows, getSupabase } from "@/lib/supabase";
import { OWNER_USER_ID } from "@/lib/constants";
import { COUNTRY_SLUG, SELF_UNDERSTANDING } from "@/lib/countrySurvey";

interface RespondentRow {
  id: number;
  mbti: string | null;
  self: string;
  countries: string;
  createdAt: string;
}
interface FreeTextRow {
  qkey: string;
  mbti: string | null;
  countries: string;
  text: string;
  createdAt: string;
}

const QKEY_LABEL: Record<string, string> = {
  country1: "第1希望「その他」",
  country2: "第2希望「その他」",
  country3: "第3希望「その他」",
  city_text: "具体的に住みたい都市・地域",
  reasons: "理由「その他」",
  reason_text: "理由（自由記述）",
};

/**
 * 「日本以外で生活するならどこに住みたい？」の管理画面（自由記述の閲覧）。
 * 自由記述の原文はRLSで管理者のみ読める。公開集計には出さない。
 */
export default function AdminCountryPage() {
  const [email, setEmail] = useState<string | null>(null);
  const [isOwner, setIsOwner] = useState(false);
  const [loading, setLoading] = useState(true);
  const [respondents, setRespondents] = useState<RespondentRow[]>([]);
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
        .eq("slug", COUNTRY_SLUG)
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
        fetchAllRows<{
          id: number;
          mbti: string | null;
          reliability: string | null;
          created_at: string;
        }>(() =>
          supabase
            .from("survey_responses")
            .select("id, mbti, reliability, created_at")
            .eq("survey_id", survey.id)
            .order("created_at", { ascending: false })
        ),
      ]);
      const qkeyById = new Map(
        ((questions ?? []) as { id: number; qkey: string }[]).map((q) => [
          q.id,
          q.qkey,
        ])
      );
      const questionIds = [...qkeyById.keys()];
      const respById = new Map(responses.map((r) => [r.id, r]));

      const answers = questionIds.length
        ? await fetchAllRows<{
            response_id: number;
            question_id: number;
            option_id: number | null;
            text_value: string | null;
          }>(() =>
            supabase
              .from("survey_answers")
              .select("response_id, question_id, option_id, text_value")
              .in("question_id", questionIds)
              .order("id")
          )
        : [];
      const optionIds = [
        ...new Set(
          answers.map((a) => a.option_id).filter((x): x is number => x != null)
        ),
      ];
      const labelByOption = new Map<number, string>();
      for (let i = 0; i < optionIds.length; i += 500) {
        const { data: opts } = await supabase
          .from("survey_options")
          .select("id, label")
          .in("id", optionIds.slice(i, i + 500));
        for (const o of (opts ?? []) as { id: number; label: string }[]) {
          labelByOption.set(o.id, o.label);
        }
      }

      const countriesByResp = new Map<number, Record<string, string>>();
      for (const a of answers) {
        const qkey = qkeyById.get(a.question_id) ?? "";
        if (!["country1", "country2", "country3"].includes(qkey)) continue;
        const entry = countriesByResp.get(a.response_id) ?? {};
        const label = a.option_id ? labelByOption.get(a.option_id) : null;
        if (label) {
          entry[qkey] =
            a.text_value && label.startsWith("その他")
              ? `その他（${a.text_value}）`
              : label;
        }
        countriesByResp.set(a.response_id, entry);
      }
      const countriesLabel = (id: number) => {
        const c = countriesByResp.get(id) ?? {};
        return [c.country1, c.country2, c.country3]
          .filter(Boolean)
          .join(" / ");
      };

      setRespondents(
        responses.map((r) => ({
          id: r.id,
          mbti: r.mbti,
          self:
            SELF_UNDERSTANDING.find((o) => o.okey === r.reliability)?.label ??
            "（未回答）",
          countries: countriesLabel(r.id),
          createdAt: r.created_at,
        }))
      );
      setFreeTexts(
        answers
          .filter((a) => a.text_value && a.text_value.trim().length > 0)
          .map((a) => ({
            qkey: qkeyById.get(a.question_id) ?? "",
            mbti: respById.get(a.response_id)?.mbti ?? null,
            countries: countriesLabel(a.response_id),
            text: a.text_value as string,
            createdAt: respById.get(a.response_id)?.created_at ?? "",
          }))
          .sort((x, y) => y.createdAt.localeCompare(x.createdAt))
      );
      setLoading(false);
    })();
  }, []);

  if (loading) return <p>読み込み中…</p>;
  if (!email) {
    return (
      <div>
        <h1>住みたい国調査 管理</h1>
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
      <h1>日本以外で生活するならどこに住みたい？ 管理</h1>
      {!isOwner && (
        <p className="message error">
          このアカウントは管理者アカウントではないため、自由記述は表示されません。
        </p>
      )}
      {error && <p className="message error">{error}</p>}
      <p>
        回答者数：{respondents.length}人　{" "}
        <Link href={`/survey/${COUNTRY_SLUG}`}>回答ページ</Link>
        {"　"}
        <Link href={`/survey/${COUNTRY_SLUG}/results`}>集計ページ</Link>
      </p>

      <h2>回答者一覧（管理者のみ）</h2>
      {respondents.length === 0 && <p className="note">まだいません。</p>}
      {respondents.map((r) => (
        <div key={r.id} className="card">
          <strong>{r.mbti ?? "MBTI不明"}</strong>／自己理解度：{r.self}
          <br />
          希望：{r.countries || "（未回答）"}
          <span className="note">
            {"　"}
            {new Date(r.createdAt).toLocaleString("ja-JP", {
              timeZone: "Asia/Tokyo",
            })}
          </span>
        </div>
      ))}

      <h2>自由記述（管理者のみ・{freeTexts.length}件）</h2>
      {freeTexts.length === 0 && <p className="note">まだありません。</p>}
      {[...grouped.entries()].map(([qkey, rows]) => (
        <div key={qkey}>
          <h3>
            {QKEY_LABEL[qkey] ?? qkey}（{rows.length}件）
          </h3>
          {rows.map((f, i) => (
            <div key={i} className="card">
              <p className="note">
                {f.mbti ?? "MBTI不明"}／希望：{f.countries}
                {f.createdAt &&
                  `／${new Date(f.createdAt).toLocaleString("ja-JP", {
                    timeZone: "Asia/Tokyo",
                  })}`}
              </p>
              <p style={{ whiteSpace: "pre-wrap", margin: 0 }}>{f.text}</p>
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}
