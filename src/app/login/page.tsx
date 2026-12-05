"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { getSupabase } from "@/lib/supabase";

export default function LoginPage() {
  const router = useRouter();
  const [mode, setMode] = useState<"login" | "signup">("login");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setMessage(null);
    setError(null);
    const supabase = getSupabase();

    if (mode === "signup") {
      const { data, error: err } = await supabase.auth.signUp({ email, password });
      if (err) {
        setError(err.message);
      } else if (data.session) {
        router.push("/mypage");
        return;
      } else {
        // メール確認が有効なプロジェクトではセッションが即時発行されない
        setMessage(
          "登録を受け付けました。確認メールが届いたら、メール内のリンクから認証を完了させてからログインしてください。"
        );
        setMode("login");
      }
    } else {
      const { error: err } = await supabase.auth.signInWithPassword({
        email,
        password,
      });
      if (err) {
        setError(err.message);
      } else {
        router.push("/mypage");
        return;
      }
    }
    setBusy(false);
  }

  return (
    <div>
      <h1>{mode === "login" ? "ログイン" : "新規登録"}</h1>
      <p className="note">
        投票とマイページの利用にはログインが必要です（メールアドレス＋パスワード）。
      </p>

      <div className="chip-row">
        <button
          className={mode === "login" ? "chip selected" : "chip"}
          onClick={() => setMode("login")}
        >
          ログイン
        </button>
        <button
          className={mode === "signup" ? "chip selected" : "chip"}
          onClick={() => setMode("signup")}
        >
          新規登録
        </button>
      </div>

      {message && <p className="message ok">{message}</p>}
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
          autoComplete={mode === "login" ? "current-password" : "new-password"}
          required
          minLength={6}
          value={password}
          onChange={(e) => setPassword(e.target.value)}
        />
        <button className="primary-button" type="submit" disabled={busy}>
          {busy ? "処理中…" : mode === "login" ? "ログインする" : "登録する"}
        </button>
      </form>
    </div>
  );
}
