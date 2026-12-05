"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import {
  AGE_RANGES,
  BLOOD_TYPES,
  ENNEAGRAM_NUMBERS,
  MBTI_TYPES,
  OWNER_USER_ID,
} from "@/lib/constants";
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
  const [history, setHistory] = useState<
    { id: number; created_at: string; title: string; slug: string }[]
  >([]);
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
      const { data: hist } = await supabase
        .from("survey_responses")
        .select("id, created_at, surveys(title, slug)")
        .eq("user_id", user.id)
        .order("created_at", { ascending: false });
      setHistory(
        ((hist ?? []) as unknown as {
          id: number;
          created_at: string;
          surveys: { title: string; slug: string } | null;
        }[]).map((h) => ({
          id: h.id,
          created_at: h.created_at,
          title: h.surveys?.title ?? "アンケート",
          slug: h.surveys?.slug ?? "",
        }))
      );
      setProfile(
        row ?? {
          user_id: user.id,
          my_mbti: null,
          my_enneagram: null,
          age_range: null,
          birthday: null,
          blood_type: null,
          country: null,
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
      age_range: profile.age_range,
      birthday: profile.birthday,
      blood_type: profile.blood_type,
      country: profile.country,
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

      {userId === OWNER_USER_ID && (
        <div className="card">
          <Link href="/admin">管理者画面を開く</Link>
          {"　"}
          <Link href="/admin/dashboard">ダッシュボードを開く</Link>
        </div>
      )}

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

        <h2>年代</h2>
        <label htmlFor="age_range">年代</label>
        <select
          id="age_range"
          value={profile.age_range ?? ""}
          onChange={(e) =>
            setProfile({ ...profile, age_range: e.target.value || null })
          }
        >
          <option value="">未設定</option>
          {AGE_RANGES.map((a) => (
            <option key={a} value={a}>
              {a}
            </option>
          ))}
        </select>

        <h2>プロフィール（任意）</h2>
        <label htmlFor="birthday">誕生日</label>
        <input
          id="birthday"
          type="date"
          value={profile.birthday ?? ""}
          onChange={(e) =>
            setProfile({ ...profile, birthday: e.target.value || null })
          }
        />

        <label htmlFor="blood_type">血液型</label>
        <select
          id="blood_type"
          value={profile.blood_type ?? ""}
          onChange={(e) =>
            setProfile({ ...profile, blood_type: e.target.value || null })
          }
        >
          <option value="">未設定</option>
          {BLOOD_TYPES.map((b) => (
            <option key={b} value={b}>
              {b}
            </option>
          ))}
        </select>

        <label htmlFor="country">住んでる国</label>
        <input
          id="country"
          type="text"
          placeholder="日本"
          value={profile.country ?? ""}
          onChange={(e) =>
            setProfile({ ...profile, country: e.target.value || null })
          }
        />

        <h2>MBTIの自己認識について</h2>
        {SELF_CHECKS.map(({ key, label }) => (
          <div key={key}>
            <label className="checkbox">
              <input
                type="checkbox"
                checked={profile[key]}
                onChange={(e) => setProfile({ ...profile, [key]: e.target.checked })}
              />
              <span>{label}</span>
            </label>
            {key === "mbti_official_taken" && (
              <p className="note">
                ※公式とはネットの診断ではなく一般社団法人
                日本MBTI協会が認定した有資格者（認定ユーザー）のもとで検査と自己理解のワークを行う有料プログラムを指します。
                <br />
                🔗
                <a
                  href="https://www.jppjapan.com/session/"
                  target="_blank"
                  rel="noopener noreferrer"
                >
                  https://www.jppjapan.com/session/
                </a>
              </p>
            )}
          </div>
        ))}

        <button className="primary-button" type="submit" disabled={busy}>
          {busy ? "保存中…" : "保存する"}
        </button>
      </form>

      <h2>アンケート回答履歴</h2>
      {history.length === 0 ? (
        <p className="note">まだアンケートに回答していません。</p>
      ) : (
        history.map((h) => (
          <div key={h.id} className="card">
            <div>{h.title}</div>
            <div className="note">
              {new Date(h.created_at).toLocaleString("ja-JP")} 回答済み
              {h.slug && (
                <>
                  　<Link href={`/survey/${h.slug}/results`}>
                    ランキングを見る
                  </Link>
                </>
              )}
            </div>
          </div>
        ))
      )}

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
