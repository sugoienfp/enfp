"use client";

// 管理者専用ログイン（一般向けの会員登録・ログインは廃止済み）
// 画面上どこからもリンクしていない。URL直打ちでのみ到達する。
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [checking, setChecking] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // ログイン済みなら入力させず管理者画面へ直行する
  useEffect(() => {
    getSupabase()
      .auth.getSession()
      .then(({ data }) => {
        if (data.session) {
          router.replace("/admin");
        } else {
          setChecking(false);
        }
      })
      .catch(() => setChecking(false));
  }, [router]);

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

  if (checking) {
    return (
      <div>
        <h1>管理者ログイン</h1>
        <p className="note">ログイン状態を確認中…</p>
      </div>
    );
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
