"use client";

// 管理者専用ダッシュボード（スプレッドシート風）
// 表示は管理者アカウントのみ。データ自体もDB側の権限で保護されている。
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { fetchAllRows, getSupabase } from "@/lib/supabase";
import { OWNER_USER_ID, displaySubjectName } from "@/lib/constants";
import type {
  Category,
  MbtiAxisVote,
  Profile,
  RequestRow,
  Subject,
  WingVote,
} from "@/lib/types";

interface SurveyResponseRow {
  id: number;
  mbti: string;
  created_at: string;
}
interface SurveyAnswerRow {
  response_id: number;
  question_id: number;
  option_id: number | null;
  text_value: string | null;
}

const TABS = [
  { key: "subjects", label: "対象・投票" },
  { key: "survey", label: "アンケート回答" },
  { key: "profiles", label: "プロフィール" },
  { key: "requests", label: "リクエスト" },
] as const;
type TabKey = (typeof TABS)[number]["key"];

const AXES: [string, string, string][] = [
  ["IE", "I", "E"],
  ["NS", "N", "S"],
  ["FT", "F", "T"],
  ["JP", "J", "P"],
];

function fmtDate(s: string) {
  return new Date(s).toLocaleString("ja-JP", {
    month: "numeric",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

export default function DashboardPage() {
  const [state, setState] = useState<"loading" | "denied" | "ok">("loading");
  const [tab, setTab] = useState<TabKey>("subjects");
  const [categories, setCategories] = useState<Category[]>([]);
  const [subjects, setSubjects] = useState<Subject[]>([]);
  const [links, setLinks] = useState<Map<number, number[]>>(new Map());
  const [axisVotes, setAxisVotes] = useState<MbtiAxisVote[]>([]);
  const [wingVotes, setWingVotes] = useState<WingVote[]>([]);
  const [profiles, setProfiles] = useState<Profile[]>([]);
  const [requests, setRequests] = useState<RequestRow[]>([]);
  const [sResponses, setSResponses] = useState<SurveyResponseRow[]>([]);
  const [sAnswers, setSAnswers] = useState<SurveyAnswerRow[]>([]);
  const [optLabels, setOptLabels] = useState<Map<number, string>>(new Map());
  const [qIds, setQIds] = useState<Record<string, number>>({});

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data: sessionData } = await supabase.auth.getSession();
      const user = sessionData.session?.user;
      if (!user || user.id !== OWNER_USER_ID) {
        setState("denied");
        return;
      }
      const [cat, sub, ax, wg, prof, req, sv, linkRows] = await Promise.all([
        supabase.from("categories").select("*").order("sort_order"),
        fetchAllRows<Subject>(() =>
          supabase.from("subjects").select("*").order("id")
        ),
        // 投票は1000行を超えるため全件ページング取得
        fetchAllRows<MbtiAxisVote>(() =>
          supabase.from("votes_mbti_axis").select("*").order("id")
        ),
        fetchAllRows<WingVote>(() =>
          supabase.from("votes_wing").select("*").order("id")
        ),
        supabase.from("profiles").select("*"),
        supabase
          .from("requests")
          .select("*")
          .order("created_at", { ascending: false }),
        supabase.from("surveys").select("*").order("created_at"),
        fetchAllRows<{ subject_id: number; category_id: number }>(() =>
          supabase
            .from("subject_categories")
            .select("subject_id, category_id")
            .order("subject_id")
        ),
      ]);
      setCategories((cat.data ?? []) as Category[]);
      setSubjects(sub);
      const linkMap = new Map<number, number[]>();
      for (const l of linkRows) {
        const arr = linkMap.get(l.subject_id) ?? [];
        arr.push(l.category_id);
        linkMap.set(l.subject_id, arr);
      }
      setLinks(linkMap);
      setAxisVotes(ax);
      setWingVotes(wg);
      setProfiles((prof.data ?? []) as Profile[]);
      setRequests((req.data ?? []) as RequestRow[]);

      const surveyList = (sv.data ?? []) as { id: number }[];
      if (surveyList.length > 0) {
        const sid = surveyList[0].id;
        const [rs, qs, os] = await Promise.all([
          fetchAllRows<SurveyResponseRow>(() =>
            supabase
              .from("survey_responses")
              .select("*")
              .eq("survey_id", sid)
              .order("created_at", { ascending: false })
          ),
          supabase.from("survey_questions").select("*").eq("survey_id", sid),
          supabase.from("survey_options").select("*"),
        ]);
        const respList = rs;
        setSResponses(respList);
        setOptLabels(
          new Map(
            ((os.data ?? []) as { id: number; label: string }[]).map((o) => [
              o.id,
              o.label,
            ])
          )
        );
        const map: Record<string, number> = {};
        for (const q of (qs.data ?? []) as { id: number; qkey: string }[]) {
          map[q.qkey] = q.id;
        }
        setQIds(map);
        if (respList.length > 0) {
          const ans = await fetchAllRows<SurveyAnswerRow>(() =>
            supabase
              .from("survey_answers")
              .select("*")
              .in(
                "response_id",
                respList.map((r) => r.id)
              )
              .order("id")
          );
          setSAnswers(ans);
        }
      }
      setState("ok");
    })();
  }, []);

  const catName = useMemo(() => {
    const m = new Map(categories.map((c) => [c.id, c.name]));
    return (id: number) => m.get(id) ?? "";
  }, [categories]);

  // 所属カテゴリー全部（多対多）を「、」区切りで
  const catNames = useMemo(() => {
    return (s: Subject) => {
      const ids = links.get(s.id);
      if (!ids || ids.length === 0) return catName(s.category_id);
      return ids.map((id) => catName(id)).filter(Boolean).join("、");
    };
  }, [links, catName]);

  const subjectRows = useMemo(() => {
    return subjects.map((s) => {
      const counts: Record<string, number> = {};
      let total = 0;
      for (const v of axisVotes) {
        if (v.subject_id !== s.id) continue;
        counts[v.choice] = (counts[v.choice] ?? 0) + 1;
        total += 1;
      }
      const estimated = AXES.map(([axis, a, b], i) => {
        const ca = counts[a] ?? 0;
        const cb = counts[b] ?? 0;
        if (ca > cb) return a;
        if (cb > ca) return b;
        return s.provisional_mbti?.[i] ?? "-";
      }).join("");
      const wingCounts = new Map<string, number>();
      for (const v of wingVotes) {
        if (v.subject_id !== s.id) continue;
        wingCounts.set(v.wing, (wingCounts.get(v.wing) ?? 0) + 1);
      }
      const topWing = [...wingCounts.entries()].sort((x, y) => y[1] - x[1])[0];
      return { s, counts, total, estimated, topWing };
    });
  }, [subjects, axisVotes, wingVotes]);

  const labelsFor = (responseId: number, qkey: string) =>
    sAnswers
      .filter(
        (a) =>
          a.response_id === responseId &&
          a.question_id === qIds[qkey] &&
          a.option_id != null
      )
      .map((a) => optLabels.get(a.option_id as number) ?? "")
      .join("、");

  const textFor = (responseId: number) =>
    sAnswers.find(
      (a) => a.response_id === responseId && a.question_id === qIds["q5"]
    )?.text_value ?? "";

  if (state === "loading") return <p>読み込み中…</p>;
  if (state === "denied") {
    return (
      <div>
        <h1>ダッシュボード</h1>
        <p className="note">
          管理者アカウントで <Link href="/login">ログイン</Link>{" "}
          してから開いてください。
        </p>
      </div>
    );
  }

  return (
    <div>
      <h1>ダッシュボード</h1>
      <p className="note">
        対象{subjects.length}件／軸投票{axisVotes.length}件／ウィング投票
        {wingVotes.length}件／プロフィール{profiles.length}件／リクエスト
        {requests.length}件／アンケート回答{sResponses.length}件
      </p>
      <div className="chip-row">
        {TABS.map((t) => (
          <button
            key={t.key}
            type="button"
            className={tab === t.key ? "chip selected" : "chip"}
            onClick={() => setTab(t.key)}
          >
            {t.label}
          </button>
        ))}
      </div>

      {tab === "subjects" && (
        <div className="sheet-wrap">
          <table className="sheet">
            <thead>
              <tr>
                <th>対象</th>
                <th>カテゴリー</th>
                <th>暫定</th>
                {AXES.flatMap(([, a, b]) => [
                  <th key={a}>{a}</th>,
                  <th key={b}>{b}</th>,
                ])}
                <th>推定タイプ</th>
                <th>ウィング上位</th>
                <th>軸投票数</th>
              </tr>
            </thead>
            <tbody>
              {subjectRows.map(({ s, counts, total, estimated, topWing }) => (
                <tr key={s.id}>
                  <td>{displaySubjectName(s.name, catName(s.category_id))}</td>
                  <td>{catNames(s)}</td>
                  <td>
                    {s.provisional_mbti ?? "-"}
                    {s.provisional_wing ? ` / ${s.provisional_wing}` : ""}
                  </td>
                  {AXES.flatMap(([, a, b]) => [
                    <td key={a} className="num">
                      {counts[a] ?? 0}
                    </td>,
                    <td key={b} className="num">
                      {counts[b] ?? 0}
                    </td>,
                  ])}
                  <td>
                    <strong>{estimated}</strong>
                  </td>
                  <td>
                    {topWing ? `${topWing[0]}（${topWing[1]}）` : "-"}
                  </td>
                  <td className="num">{total}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {tab === "survey" && (
        <div className="sheet-wrap">
          <table className="sheet">
            <thead>
              <tr>
                <th>日時</th>
                <th>MBTI</th>
                <th>ジャンル</th>
                <th>価値観</th>
                <th>自由記述</th>
              </tr>
            </thead>
            <tbody>
              {sResponses.map((r) => (
                <tr key={r.id}>
                  <td>{fmtDate(r.created_at)}</td>
                  <td>{r.mbti}</td>
                  <td className="wrap">{labelsFor(r.id, "q3")}</td>
                  <td className="wrap">{labelsFor(r.id, "q4")}</td>
                  <td className="wrap">{textFor(r.id)}</td>
                </tr>
              ))}
              {sResponses.length === 0 && (
                <tr>
                  <td colSpan={5}>まだ回答がありません。</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      )}

      {tab === "profiles" && (
        <div className="sheet-wrap">
          <table className="sheet">
            <thead>
              <tr>
                <th>ユーザー</th>
                <th>MBTI</th>
                <th>エニア</th>
                <th>年代</th>
                <th>誕生日</th>
                <th>血液型</th>
                <th>国</th>
                <th>公式</th>
                <th>自己分析</th>
                <th>診断のみ</th>
              </tr>
            </thead>
            <tbody>
              {profiles.map((p) => (
                <tr key={p.user_id}>
                  <td>{p.user_id.slice(0, 8)}…</td>
                  <td>{p.my_mbti ?? "-"}</td>
                  <td>{p.my_enneagram ?? "-"}</td>
                  <td>{p.age_range ?? "-"}</td>
                  <td>{p.birthday ?? "-"}</td>
                  <td>{p.blood_type ?? "-"}</td>
                  <td>{p.country ?? "-"}</td>
                  <td>{p.mbti_official_taken ? "✓" : ""}</td>
                  <td>{p.self_analysis_advanced ? "✓" : ""}</td>
                  <td>{p.diagnosis_only ? "✓" : ""}</td>
                </tr>
              ))}
              {profiles.length === 0 && (
                <tr>
                  <td colSpan={10}>まだプロフィールがありません。</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      )}

      {tab === "requests" && (
        <div className="sheet-wrap">
          <table className="sheet">
            <thead>
              <tr>
                <th>日時</th>
                <th>種類</th>
                <th>名前</th>
                <th>対象タイプ</th>
                <th>内容</th>
                <th>状態</th>
              </tr>
            </thead>
            <tbody>
              {requests.map((r) => (
                <tr key={r.id}>
                  <td>{fmtDate(r.created_at)}</td>
                  <td>
                    {r.kind === "add"
                      ? "追加"
                      : r.kind === "question_type"
                        ? "タイプへ質問"
                        : "みんなへ質問"}
                  </td>
                  <td>{r.name}</td>
                  <td>{r.target_type ?? "-"}</td>
                  <td className="wrap">{r.note ?? ""}</td>
                  <td>{r.status === "done" ? "対応済み" : "未対応"}</td>
                </tr>
              ))}
              {requests.length === 0 && (
                <tr>
                  <td colSpan={6}>まだリクエストがありません。</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      )}

      <p className="note">
        <Link href="/admin">← 管理者画面</Link>
      </p>
    </div>
  );
}
