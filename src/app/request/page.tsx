"use client";

import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { MBTI_TYPES } from "@/lib/constants";
import { ENNEAGRAM_WINGS } from "@/lib/genericSurvey";
import type { Category } from "@/lib/types";

type Kind = "add" | "question_type" | "question_all";

export default function RequestPage() {
  const [kind, setKind] = useState<Kind>("add");
  const [name, setName] = useState("");
  const [category, setCategory] = useState<string>("");
  const [mbtiGuess, setMbtiGuess] = useState<string>("");
  const [enneagramGuess, setEnneagramGuess] = useState<string>("");
  const [targetType, setTargetType] = useState<string>("INFJ");
  const [note, setNote] = useState("");
  const [userId, setUserId] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [categories, setCategories] = useState<Category[]>([]);

  useEffect(() => {
    getSupabase()
      .auth.getSession()
      .then(({ data }) => setUserId(data.session?.user.id ?? null));
    getSupabase()
      .from("categories")
      .select("*")
      .order("sort_order")
      .then(({ data }) => setCategories((data ?? []) as Category[]));
  }, []);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setMessage(null);
    setError(null);
    const supabase = getSupabase();
    const payload = {
      kind,
      name:
        kind === "add"
          ? name.trim()
          : kind === "question_type"
            ? targetType
            : "みんな",
      category: kind === "add" ? category || null : null,
      target_type: kind === "question_type" ? targetType : null,
      mbti_guess: kind === "add" ? mbtiGuess || null : null,
      enneagram_guess: kind === "add" ? enneagramGuess || null : null,
      note: note.trim() || null,
      status: "open",
      user_id: userId,
    };
    const { error: err } = await supabase.from("requests").insert(payload);
    if (err) {
      setError(err.message);
    } else {
      setMessage("送信しました。ありがとうございます。");
      setName("");
      setCategory("");
      setMbtiGuess("");
      setEnneagramGuess("");
      setNote("");
    }
    setBusy(false);
  }

  return (
    <div>
      <h1>リクエスト</h1>
      <p className="note">
        「これはこのタイプだろ！」ってのがあったら教えてください。物や概念の名前と、あなたのタイプ予想を送れます。聞いてみたい質問のリクエストも送れます。
      </p>

      {message && <p className="message ok">{message}</p>}
      {error && <p className="message error">{error}</p>}

      <form onSubmit={handleSubmit}>
        <label htmlFor="kind">種類</label>
        <select
          id="kind"
          value={kind}
          onChange={(e) => setKind(e.target.value as Kind)}
        >
          <option value="add">追加リクエスト</option>
          <option value="question_type">特定のタイプに質問してみたいこと</option>
          <option value="question_all">みんなに質問してみたいこと</option>
        </select>

        {kind === "add" ? (
          <>
            <p className="note">
              これはこのタイプだろ！ってのがあったら教えてください。タイプ予想は任意です。
            </p>
            <label htmlFor="name">物や概念の名前</label>
            <input
              id="name"
              type="text"
              required
              value={name}
              onChange={(e) => setName(e.target.value)}
            />

            <label htmlFor="category">カテゴリー</label>
            <select
              id="category"
              value={category}
              onChange={(e) => setCategory(e.target.value)}
            >
              <option value="">未選択</option>
              {(() => {
                const out: { id: number; name: string; label: string }[] = [];
                const walk = (c: Category, prefix: string) => {
                  const label = prefix ? `${prefix} ＞ ${c.name}` : c.name;
                  out.push({ id: c.id, name: c.name, label });
                  categories
                    .filter((x) => x.parent_id === c.id)
                    .forEach((x) => walk(x, label));
                };
                categories
                  .filter((c) => !c.parent_id)
                  .forEach((c) => walk(c, ""));
                return out.map((o) => (
                  <option key={o.id} value={o.name}>
                    {o.label}
                  </option>
                ));
              })()}
            </select>

            <label htmlFor="mbtiGuess">MBTI予想（任意）</label>
            <select
              id="mbtiGuess"
              value={mbtiGuess}
              onChange={(e) => setMbtiGuess(e.target.value)}
            >
              <option value="">未選択</option>
              {MBTI_TYPES.map((t) => (
                <option key={t} value={t}>
                  {t}
                </option>
              ))}
            </select>

            <label htmlFor="enneagramGuess">エニアグラム予想（任意）</label>
            <select
              id="enneagramGuess"
              value={enneagramGuess}
              onChange={(e) => setEnneagramGuess(e.target.value)}
            >
              <option value="">未選択</option>
              {ENNEAGRAM_WINGS.map((w) => (
                <option key={w} value={w}>
                  {w}
                </option>
              ))}
            </select>

            <label htmlFor="note">備考</label>
            <textarea
              id="note"
              rows={4}
              value={note}
              onChange={(e) => setNote(e.target.value)}
            />
          </>
        ) : (
          <>
            {kind === "question_type" && (
              <>
                <label htmlFor="targetType">質問したいタイプ</label>
                <select
                  id="targetType"
                  value={targetType}
                  onChange={(e) => setTargetType(e.target.value)}
                >
                  {MBTI_TYPES.map((t) => (
                    <option key={t} value={t}>
                      {t}
                    </option>
                  ))}
                </select>
              </>
            )}

            <label htmlFor="note">質問してみたいこと</label>
            <textarea
              id="note"
              rows={4}
              required
              value={note}
              onChange={(e) => setNote(e.target.value)}
            />
          </>
        )}

        <button className="primary-button" type="submit" disabled={busy}>
          {busy ? "送信中…" : "送信する"}
        </button>
      </form>
    </div>
  );
}
