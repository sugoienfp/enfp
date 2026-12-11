"use client";

import Link from "next/link";
import { useCallback, useEffect, useMemo, useState } from "react";
import { useParams } from "next/navigation";
import { getSupabase } from "@/lib/supabase";
import { AXES, displaySubjectName, WINGS } from "@/lib/constants";
import type { MbtiAxisVote, Subject, WingVote } from "@/lib/types";
import VotePanel from "./VotePanel";

export default function SubjectDetailPage() {
  const params = useParams();
  const subjectId = Number(params.id);

  const [subject, setSubject] = useState<Subject | null>(null);
  const [categoryName, setCategoryName] = useState<string>("");
  const [categoryNames, setCategoryNames] = useState<string[]>([]);
  const [axisVotes, setAxisVotes] = useState<MbtiAxisVote[]>([]);
  const [wingVotes, setWingVotes] = useState<WingVote[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);

  const load = useCallback(async () => {
    const supabase = getSupabase();

    const [subRes, axisRes, wingRes] = await Promise.all([
      supabase.from("subjects").select("*").eq("id", subjectId).single(),
      supabase.from("votes_mbti_axis").select("*").eq("subject_id", subjectId),
      supabase.from("votes_wing").select("*").eq("subject_id", subjectId),
    ]);
    if (subRes.error) {
      setError("対象が見つかりませんでした");
      setLoading(false);
      return;
    }
    setSubject(subRes.data);
    setAxisVotes(axisRes.data ?? []);
    setWingVotes(wingRes.data ?? []);
    // 所属カテゴリー（多対多）。主カテゴリー名は表示名の判定にも使う
    const { data: links } = await supabase
      .from("subject_categories")
      .select("category_id")
      .eq("subject_id", subjectId);
    const catIds = (links ?? []).map((l) => l.category_id as number);
    if (subRes.data?.category_id && !catIds.includes(subRes.data.category_id)) {
      catIds.unshift(subRes.data.category_id);
    }
    if (catIds.length > 0) {
      const { data: cats } = await supabase
        .from("categories")
        .select("id, name, sort_order, parent_id")
        .in("id", catIds);
      const sorted = (cats ?? []).sort(
        (a, b) => a.sort_order - b.sort_order || a.id - b.id
      );
      setCategoryNames(sorted.map((c) => c.name as string));
      const primary = sorted.find((c) => c.id === subRes.data?.category_id);
      setCategoryName(primary?.name ?? sorted[0]?.name ?? "");
    }
    setLoading(false);
  }, [subjectId]);

  useEffect(() => {
    load();
  }, [load, reloadKey]);

  /** 軸ごとの集計（暫定票も含む全票） */
  const axisStats = useMemo(() => {
    return AXES.map(({ axis, left, right, label }) => {
      const votes = axisVotes.filter((v) => v.axis === axis);
      const leftCount = votes.filter((v) => v.choice === left).length;
      const rightCount = votes.filter((v) => v.choice === right).length;
      const total = leftCount + rightCount;
      const leftPct = total ? Math.round((leftCount / total) * 100) : 0;
      const rightPct = total ? 100 - leftPct : 0;
      const winner = total === 0 ? "?" : leftCount >= rightCount ? left : right;
      return { axis, label, left, right, leftCount, rightCount, total, leftPct, rightPct, winner };
    });
  }, [axisVotes]);

  const combinedType = axisStats.map((s) => s.winner).join("");
  const totalAxisVotes = axisStats.reduce((sum, s) => sum + s.total, 0);

  const wingStats = useMemo(() => {
    return WINGS.map((wing) => ({
      wing,
      count: wingVotes.filter((v) => v.wing === wing).length,
    })).sort((a, b) => b.count - a.count);
  }, [wingVotes]);
  const topWing = wingStats.find((w) => w.count > 0);



  if (loading) return <p>読み込み中…</p>;
  if (error || !subject) return <p className="message error">{error ?? "対象が見つかりませんでした"}</p>;

  return (
    <div>
      <p className="note">
        <Link href="/">← 一覧に戻る</Link>
      </p>
      <h1>{displaySubjectName(subject.name, categoryName)}</h1>
      <p className="note">
        カテゴリー：{categoryNames.join("、") || categoryName}
        {subject.tags && subject.tags.length > 0
          ? ` ／ タグ：${subject.tags.join("、")}`
          : ""}
      </p>

      <div className="card">
        <h2 style={{ marginTop: 0 }}>現在のタイプ（投票の組み合わせ）</h2>
        <div className="combined-type">{combinedType}</div>
        <p className="note" style={{ textAlign: "center" }}>
          {topWing ? `ウィング：${topWing.wing}（${topWing.count}票）` : "ウィング：まだ投票がありません"}
        </p>
        <p className="note">
          ※ タイプは投票にもとづくみんなの推測です。その対象の公式な診断結果ではありません。
        </p>
      </div>

      <h2>MBTI 4軸の集計（全{totalAxisVotes}票）</h2>
      {axisStats.map((s) => (
        <div key={s.axis} className="axis-row">
          <div className="note">
            {s.label}（{s.total}票）
          </div>
          <div className="axis-bar">
            <div className="left" style={{ width: `${Math.max(s.leftPct, 12)}%` }}>
              {s.left} {s.total ? `${s.leftPct}%` : ""}
            </div>
            <div className="right" style={{ flex: 1 }}>
              {s.total ? `${s.rightPct}%` : ""} {s.right}
            </div>
          </div>
        </div>
      ))}

      <h2>ウィングの集計（全{wingVotes.length}票）</h2>
      <div className="wing-grid">
        {wingStats.map(({ wing, count }) => (
          <div key={wing} className="wing-cell">
            {wing}
            <br />
            <span className="note">{count}票</span>
          </div>
        ))}
      </div>

      <VotePanel
        subjectId={subjectId}
        onVoted={() => setReloadKey((k) => k + 1)}
      />
    </div>
  );
}
