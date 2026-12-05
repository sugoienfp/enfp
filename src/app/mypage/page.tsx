"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { ENNEAGRAM_NUMBERS, MBTI_TYPES } from "@/lib/constants";
import type { Profile } from "@/lib/types";

const SELF_CHECKS: {
  key: "mbti_official_taken" | "self_analysis_advanced" | "diagnosis_only";
  label: string;
}[] = [
  { key: "mbti_official_taken", label: "MBTI®公式を受検したことがある" },
  { key: "self_analysis_advanced", label: "自己分析が進んでいる（あくまで自己認識でok）" },
  { key: "diagnosis_only", label: "とりあえず診断をしたくらい" },
];

export default function MyPage() {
  const router = useRouter();
  const [userId, setUserId] = useState<string | null>(null);
  const [email, setEmail] = useState<string>("");
  const [profile, setProfile] = useState<Profile | null>(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data } = await supabase.auth.getSession();
      const user = data.session?.user;
      if (!user) {
        router.replace("/login");
        return;
      }
      setUserId(user.id);
      setEmail(user.email ?? "");
      const { data: row } = await supabase
        .from("profiles")
        .select("*")
        .eq("user_id", user.id)
        .maybeSingle();
      setProfile(
        row ?? {
          user_id: user.id,
          my_mbti: null,
          my_enneagram: null,
          mbti_official_taken: false,
          self_analysis_advanced: false,
          diagnosis_only: false,
        }
      );
      setLoading(false);
    })();
  }, [router]);

  async function handleSave(e: React.FormEvent) {
    e.preventDefault();
    if (!userId || !profile) return;
    setBusy(true);
    setMessage(null);
    setError(null);
    const supabase = getSupabase();
    // フォーム全体を1回で保存するので、チェックだけ編集してもタイプが消えない
    const { error: err } = await supabase.from("profiles").upsert({
      user_id: userId,
      my_mbti: profile.my_mbti,
      my_enneagram: profile.my_enneagram,
      mbti_official_taken: profile.mbti_official_taken,
      self_analysis_advanced: profile.self_analysis_advanced,
      diagnosis_only: profile.diagnosis_only,
      updated_at: new Date().toISOString(),
    });
    if (err) {
      setError(err.message);
    } else {
      setMessage("保存しました");
    }
    setBusy(false);
  }

  async function handleLogout() {
    const supabase = getSupabase();
    await supabase.auth.signOut();
    router.push("/");
  }

  if (loading) return <p>読み込み中…</p>;
  if (!profile) return null;

  const activeBadges = SELF_CHECKS.filter((c) => profile[c.key]);

  return (
    <div>
      <h1>マイページ</h1>
      <p className="note">ログイン中：{email}</p>

      {activeBadges.length > 0 && (
        <div className="card">
          {activeBadges.map((c) => (
            <div key={c.key}>✓ {c.label}</div>
          ))}
        </div>
      )}

      {message && <p className="message ok">{message}</p>}
      {error && <p className="message error">{error}</p>}

      <form onSubmit={handleSave}>
        <h2>自分のタイプ</h2>
        <label htmlFor="my_mbti">MBTI</label>
        <select
          id="my_mbti"
          value={profile.my_mbti ?? ""}
          onChange={(e) =>
            setProfile({ ...profile, my_mbti: e.target.value || null })
          }
        >
          <option value="">未設定</option>
          {MBTI_TYPES.map((t) => (
            <option key={t} value={t}>
              {t}
            </option>
          ))}
        </select>

        <label htmlFor="my_enneagram">エニアグラム</label>
        <select
          id="my_enneagram"
          value={profile.my_enneagram ?? ""}
          onChange={(e) =>
            setProfile({
              ...profile,
              my_enneagram: e.target.value ? Number(e.target.value) : null,
            })
          }
        >
          <option value="">未設定</option>
          {ENNEAGRAM_NUMBERS.map((n) => (
            <option key={n} value={n}>
              {n}
            </option>
          ))}
        </select>

        <h2>MBTIの自己認識について</h2>
        {SELF_CHECKS.map(({ key, label }) => (
          <label key={key} className="checkbox">
            <input
              type="checkbox"
              checked={profile[key]}
              onChange={(e) => setProfile({ ...profile, [key]: e.target.checked })}
            />
            <span>{label}</span>
          </label>
        ))}

        <button className="primary-button" type="submit" disabled={busy}>
          {busy ? "保存中…" : "保存する"}
        </button>
      </form>

      <h2>対象の追加</h2>
      <p className="note">
        新しい対象は <Link href="/request">追加リクエスト</Link> から送れます。
      </p>

      <p style={{ marginTop: 24 }}>
        <button className="secondary-button" onClick={handleLogout}>
          ログアウト
        </button>
      </p>
    </div>
  );
}
