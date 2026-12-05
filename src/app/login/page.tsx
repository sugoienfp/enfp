"use client";

// 管理者専用ログイン（一般向けの会員登録・ログインは廃止済み）
// 画面上どこからもリンクしていない。URL直打ちでのみ到達する。
import { useRouter } from "next/navigation";
import { useState } from "react";
import { getSupabase } from "@/lib/supabase";

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    const supabase = getSupabase();
    const { error: err } = await supabase.auth.signInWithPassword({
      email,
      password,
    });
    if (err) {
      setError(err.message);
      setBusy(false);
    } else {
      router.push("/admin");
    }
  }

  return (
    <div>
      <h1>管理者ログイン</h1>

      {error && <p className="message error">{error}</p>}

      <form onSubmit={handleSubmit}>
        <label htmlFor="email">メールアドレス</label>
        <input
          id="email"
          type="email"
          autoComplete="email"
          required
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
        <label htmlFor="password">パスワード</label>
        <input
          id="password"
          type="password"
          autoComplete="current-password"
          required
          value={password}
          onChange={(e) => setPassword(e.target.value)}
        />
        <button className="primary-button" type="submit" disabled={busy}>
          {busy ? "処理中…" : "ログインする"}
        </button>
      </form>
    </div>
  );
}
