"use client";

import { useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { AXES, WINGS } from "@/lib/constants";
import type { Axis } from "@/lib/types";

interface Props {
  subjectId: number;
  userId: string;
  myAxisVotes: Partial<Record<Axis, string>>;
  myWing: string | null;
  onVoted: () => void;
}

export default function VotePanel({
  subjectId,
  userId,
  myAxisVotes,
  myWing,
  onVoted,
}: Props) {
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  async function voteAxis(axis: Axis, choice: string) {
    setBusy(true);
    setMessage(null);
    setError(null);
    const supabase = getSupabase();
    // 既存の自分の票を消してから入れ直す（1軸につき1票）
    const { error: delError } = await supabase
      .from("votes_mbti_axis")
      .delete()
      .eq("subject_id", subjectId)
      .eq("axis", axis)
      .eq("user_id", userId);
    if (delError) {
      setError(delError.message);
      setBusy(false);
      return;
    }
    const { error: insError } = await supabase.from("votes_mbti_axis").insert({
      subject_id: subjectId,
      axis,
      choice,
      user_id: userId,
      is_provisional: false,
    });
    if (insError) {
      setError(insError.message);
    } else {
      setMessage("投票しました");
      onVoted();
    }
    setBusy(false);
  }

  async function voteWing(wing: string) {
    setBusy(true);
    setMessage(null);
    setError(null);
    const supabase = getSupabase();
    const { error: delError } = await supabase
      .from("votes_wing")
      .delete()
      .eq("subject_id", subjectId)
      .eq("user_id", userId);
    if (delError) {
      setError(delError.message);
      setBusy(false);
      return;
    }
    const { error: insError } = await supabase.from("votes_wing").insert({
      subject_id: subjectId,
      wing,
      user_id: userId,
      is_provisional: false,
    });
    if (insError) {
      setError(insError.message);
    } else {
      setMessage("投票しました");
      onVoted();
    }
    setBusy(false);
  }

  return (
    <div>
      {message && <p className="message ok">{message}</p>}
      {error && <p className="message error">{error}</p>}

      <h2>MBTIに投票する（4軸）</h2>
      {AXES.map(({ axis, left, right }) => (
        <div key={axis} className="axis-row">
          <div className="vote-buttons">
            {[left, right].map((choice) => (
              <button
                key={choice}
                className={
                  myAxisVotes[axis as Axis] === choice
                    ? "vote-button selected"
                    : "vote-button"
                }
                disabled={busy}
                onClick={() => voteAxis(axis as Axis, choice)}
              >
                {choice}
              </button>
            ))}
          </div>
        </div>
      ))}

      <h2>ウィングに投票する</h2>
      <div className="wing-grid">
        {WINGS.map((wing) => (
          <div key={wing} className="wing-cell">
            {wing}
            <button
              className={myWing === wing ? "selected" : ""}
              disabled={busy}
              onClick={() => voteWing(wing)}
            >
              {myWing === wing ? "投票済み" : "投票"}
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}
