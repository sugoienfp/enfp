"use client";

// ゲスト投票パネル（会員登録なし）
// 1人1票はサーバー側で匿名IDのハッシュにより判定される。
// 自分の選択の表示は端末内の記録を使う。
import { useEffect, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { getAnonId } from "@/lib/anon";
import { AXES, WINGS } from "@/lib/constants";
import type { Axis } from "@/lib/types";

interface Props {
  subjectId: number;
  onVoted: () => void;
}

interface MyVotes {
  axis: Partial<Record<Axis, string>>;
  wing: string | null;
}

export default function VotePanel({ subjectId, onVoted }: Props) {
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [my, setMy] = useState<MyVotes>({ axis: {}, wing: null });

  const storageKey = `my_votes_${subjectId}`;

  useEffect(() => {
    try {
      const raw = window.localStorage.getItem(storageKey);
      if (raw) setMy(JSON.parse(raw) as MyVotes);
    } catch {
      // 壊れた記録は無視
    }
  }, [storageKey]);

  function saveMy(next: MyVotes) {
    setMy(next);
    window.localStorage.setItem(storageKey, JSON.stringify(next));
  }

  async function voteAxis(axis: Axis, choice: string) {
    setBusy(true);
    setMessage(null);
    setError(null);
    const supabase = getSupabase();
    const { error: err } = await supabase.rpc("cast_axis_vote", {
      p_subject_id: subjectId,
      p_axis: axis,
      p_choice: choice,
      p_anon_id: getAnonId(),
    });
    if (err) {
      setError(err.message);
    } else {
      saveMy({ ...my, axis: { ...my.axis, [axis]: choice } });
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
    const { error: err } = await supabase.rpc("cast_wing_vote", {
      p_subject_id: subjectId,
      p_wing: wing,
      p_anon_id: getAnonId(),
    });
    if (err) {
      setError(err.message);
    } else {
      saveMy({ ...my, wing });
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
                  my.axis[axis as Axis] === choice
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
              className={my.wing === wing ? "selected" : ""}
              disabled={busy}
              onClick={() => voteWing(wing)}
            >
              {my.wing === wing ? "投票済み" : "投票"}
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}
