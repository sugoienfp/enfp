"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { getAnonId } from "@/lib/anon";
import type { FormAnswers } from "@/lib/aiAgiSurvey";
import AiTypeResult from "@/components/AiTypeResult";

/**
 * AIタイプ診断結果ページ。
 * ログイン・登録は使わず、この端末の匿名識別子で保存済みの回答を特定できた場合だけ
 * その回答から診断結果を表示する（既存回答者も再回答不要）。
 */
export default function AiTypePage() {
  const params = useParams();
  const slug = String(params.slug);
  const [loading, setLoading] = useState(true);
  const [answers, setAnswers] = useState<FormAnswers | null>(null);
  const [notFound, setNotFound] = useState(false);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data: s } = await supabase
        .from("surveys")
        .select("id, slug, kind")
        .eq("slug", slug)
        .maybeSingle();
      if (!s || s.kind !== "form") {
        setNotFound(true);
        setLoading(false);
        return;
      }
      const { data: mine } = await supabase.rpc("get_my_form_response", {
        p_survey_id: s.id,
        p_anon_id: getAnonId(),
      });
      setAnswers((mine as FormAnswers) ?? null);
      setLoading(false);
    })();
  }, [slug]);

  if (loading) return <p>読み込み中…</p>;
  if (notFound) return <p className="message error">アンケートが見つかりませんでした</p>;

  return (
    <div>
      <p className="note">
        <Link href={`/survey/${slug}`}>← アンケートに戻る</Link>
        {"　"}
        <Link href={`/survey/${slug}/results`}>集計を見る</Link>
      </p>
      <h1>あなたのAIタイプ診断結果</h1>
      {answers ? (
        <AiTypeResult answers={answers} slug={slug} />
      ) : (
        <div className="card">
          <p>
            この端末では、あなたの回答が見つかりませんでした。
            回答したときと同じ端末・ブラウザで開くと、保存済みの回答から診断結果を表示できます（再回答は不要です）。
          </p>
          <p>
            まだ回答していない場合は、こちらからどうぞ。
          </p>
          <p>
            <Link href={`/survey/${slug}`}>アンケートに回答する</Link>
          </p>
        </div>
      )}
    </div>
  );
}
