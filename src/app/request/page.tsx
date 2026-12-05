"use client";

import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { CATEGORY_NAMES } from "@/lib/constants";

export default function RequestPage() {
  const [kind, setKind] = useState<"add" | "fix">("add");
  const [name, setName] = useState("");
  const [category, setCategory] = useState<string>("");
  const [note, setNote] = useState("");
  const [userId, setUserId] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    getSupabase()
      .auth.getSession()
      .then(({ data }) => setUserId(data.session?.user.id ?? null));
  }, []);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setMessage(null);
    setError(null);
    const supabase = getSupabase();
    const { error: err } = await supabase.from("requests").insert({
      kind,
      name: name.trim(),
      category: category || null,
      note: note.trim() || null,
      status: "open",
      user_id: userId,
    });
    if (err) {
      setError(err.message);
    } else {
      setMessage("送信しました。ありがとうございます。");
      setName("");
      setCategory("");
      setNote("");
    }
    setBusy(false);
  }

  return (
    <div>
      <h1>追加リクエスト</h1>
      <p className="note">
        新しい対象の追加や、登録内容の修正リクエストを送れます。
      </p>

      {message && <p className="message ok">{message}</p>}
      {error && <p className="message error">{error}</p>}

      <form onSubmit={handleSubmit}>
        <label htmlFor="kind">種類</label>
        <select
          id="kind"
          value={kind}
          onChange={(e) => setKind(e.target.value as "add" | "fix")}
        >
          <option value="add">追加リクエスト</option>
          <option value="fix">修正リクエスト</option>
        </select>

        <label htmlFor="name">対象の名前</label>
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
          {CATEGORY_NAMES.map((c) => (
            <option key={c} value={c}>
              {c}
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

        <button className="primary-button" type="submit" disabled={busy}>
          {busy ? "送信中…" : "送信する"}
        </button>
      </form>
    </div>
  );
}
