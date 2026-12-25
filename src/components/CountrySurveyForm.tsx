"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useMemo, useRef, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { getAnonId } from "@/lib/anon";
import { MBTI_TYPES } from "@/lib/constants";
import { SURVEY_DISCLAIMER, surveyIsOpen } from "@/lib/survey";
import {
  clearSurveyDraft,
  loadSurveyDraft,
  saveSurveyDraft,
} from "@/lib/surveyDraft";
import {
  COUNTRY_REGIONS,
  ENVIRONMENT_OPTIONS,
  FREE_TEXT_NOTICE,
  REASON_OPTIONS,
  SELF_UNDERSTANDING,
  countryLabel,
} from "@/lib/countrySurvey";

interface SurveyLike {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  status: string;
  ends_at: string | null;
}

interface Draft {
  mbti: string;
  self: string;
  country1: string;
  country1Other: string;
  country2: string;
  country2Other: string;
  country3: string;
  country3Other: string;
  environment: string[];
  cityText: string;
  reasons: string[];
  reasonsOther: string;
  reasonText: string;
}

const EMPTY: Draft = {
  mbti: "",
  self: "",
  country1: "",
  country1Other: "",
  country2: "",
  country2Other: "",
  country3: "",
  country3Other: "",
  environment: [],
  cityText: "",
  reasons: [],
  reasonsOther: "",
  reasonText: "",
};

const ENV_KEYS = ENVIRONMENT_OPTIONS.map((_, i) => `env${i + 1}`);
const REASON_KEYS = REASON_OPTIONS.map((label, i) =>
  label.startsWith("その他") ? "other" : `reason${i + 1}`
);

function CountryPicker({
  value,
  onChange,
  disabledKeys,
  allowClear,
}: {
  value: string;
  onChange: (v: string) => void;
  disabledKeys: Set<string>;
  allowClear: boolean;
}) {
  const [query, setQuery] = useState("");
  const [region, setRegion] = useState("");
  const q = query.trim();
  const groups = useMemo(
    () =>
      COUNTRY_REGIONS.map((r) => ({
        label: r.label,
        countries: r.countries.filter(
          (c) =>
            (!region || region === r.label) &&
            (!q || c.label.includes(q))
        ),
      })).filter((g) => g.countries.length > 0),
    [q, region]
  );
  const showOther =
    (!region || region === "その他") && (!q || "その他".includes(q));

  return (
    <div>
      <input
        type="search"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
        placeholder="国・地域名で検索"
        style={{ width: "100%", marginBottom: 8 }}
        aria-label="国・地域名で検索"
      />
      <div className="chip-row" style={{ marginBottom: 8 }}>
        <button
          type="button"
          className={!region ? "chip selected" : "chip"}
          onClick={() => setRegion("")}
        >
          すべての地域
        </button>
        {[...COUNTRY_REGIONS.map((r) => r.label), "その他"].map((label) => (
          <button
            key={label}
            type="button"
            className={region === label ? "chip selected" : "chip"}
            onClick={() => setRegion(region === label ? "" : label)}
          >
            {label}
          </button>
        ))}
      </div>
      {value && (
        <p className="message info">
          選択中：{countryLabel(value)}
          {allowClear && (
            <button
              type="button"
              className="secondary-button"
              style={{ marginLeft: 8 }}
              onClick={() => onChange("")}
            >
              選択を解除
            </button>
          )}
        </p>
      )}
      <div
        style={{
          maxHeight: 320,
          overflowY: "auto",
          border: "1px solid #ddd",
          borderRadius: 8,
          padding: "8px 12px",
        }}
      >
        {groups.length === 0 && !showOther && (
          <p className="note">該当する国・地域がありません。</p>
        )}
        {groups.map((g) => (
          <div key={g.label}>
            <h3 style={{ margin: "10px 0 6px" }}>{g.label}</h3>
            <div className="chip-row">
              {g.countries.map((c) => {
                const selected = value === c.okey;
                const disabled = !selected && disabledKeys.has(c.okey);
                return (
                  <button
                    key={c.okey}
                    type="button"
                    className={selected ? "chip selected" : "chip"}
                    disabled={disabled}
                    title={disabled ? "他の希望で選択済みです" : undefined}
                    onClick={() => onChange(selected && allowClear ? "" : c.okey)}
                  >
                    {c.label}
                  </button>
                );
              })}
            </div>
          </div>
        ))}
        {showOther && (
          <div>
            <h3 style={{ margin: "10px 0 6px" }}>その他</h3>
            <div className="chip-row">
              <button
                type="button"
                className={value === "other" ? "chip selected" : "chip"}
                onClick={() =>
                  onChange(value === "other" && allowClear ? "" : "other")
                }
              >
                その他（自由記述）
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default function CountrySurveyForm({ survey }: { survey: SurveyLike }) {
  const router = useRouter();
  const [draft, setDraft] = useState<Draft>(EMPTY);
  const [loading, setLoading] = useState(true);
  const [alreadyDone, setAlreadyDone] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [restoredDraft, setRestoredDraft] = useState(false);
  const draftBaseRef = useRef<string | null>(null);

  const set = <K extends keyof Draft>(key: K, value: Draft[K]) =>
    setDraft((d) => ({ ...d, [key]: value }));

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      // 回答済みなら自分の回答を読み込んで変更できるようにする
      const { data: mine } = await supabase.rpc("get_my_form_response", {
        p_survey_id: survey.id,
        p_anon_id: getAnonId(),
      });
      if (mine && typeof mine === "object") {
        const m = mine as Record<
          string,
          { options?: string[]; otherText?: string; text?: string }
        >;
        const initial: Draft = {
          mbti: m.mbti?.options?.[0] ?? "",
          self: m.self_understanding?.options?.[0] ?? "",
          country1: m.country1?.options?.[0] ?? "",
          country1Other: m.country1?.otherText ?? "",
          country2: m.country2?.options?.[0] ?? "",
          country2Other: m.country2?.otherText ?? "",
          country3: m.country3?.options?.[0] ?? "",
          country3Other: m.country3?.otherText ?? "",
          environment: m.environment?.options ?? [],
          cityText: m.city_text?.text ?? "",
          reasons: m.reasons?.options ?? [],
          reasonsOther: m.reasons?.otherText ?? "",
          reasonText: m.reason_text?.text ?? "",
        };
        setDraft(initial);
        setAlreadyDone(true);
        draftBaseRef.current = JSON.stringify(initial);
      } else {
        const saved = loadSurveyDraft<Draft>(survey.id);
        const initial = saved ? { ...EMPTY, ...saved } : EMPTY;
        setDraft(initial);
        if (saved && JSON.stringify(initial) !== JSON.stringify(EMPTY)) {
          setRestoredDraft(true);
        }
        draftBaseRef.current = JSON.stringify(initial);
      }
      setLoading(false);
    })();
  }, [survey.id]);

  // 答えたところまでをこの端末に自動保存する（送信するまで集計には入らない）
  useEffect(() => {
    if (loading || draftBaseRef.current == null) return;
    const snapshot = JSON.stringify(draft);
    if (snapshot === draftBaseRef.current) return;
    draftBaseRef.current = snapshot;
    if (snapshot !== JSON.stringify(EMPTY)) {
      saveSurveyDraft(survey.id, draft);
    } else {
      clearSurveyDraft(survey.id);
      setRestoredDraft(false);
    }
  }, [draft, loading, survey.id]);

  function toggleList(key: "environment" | "reasons", okey: string) {
    setDraft((d) => ({
      ...d,
      [key]: d[key].includes(okey)
        ? d[key].filter((x) => x !== okey)
        : [...d[key], okey],
    }));
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (!draft.mbti) return setError("Q1（あなたのMBTI）を選択してください");
    if (!draft.self)
      return setError("Q1（MBTIの自己理解度）を選択してください");
    if (!draft.country1)
      return setError("Q2（第1希望の国・地域）を選択してください");
    const chosen = [draft.country1, draft.country2, draft.country3].filter(
      (c) => c && c !== "other"
    );
    if (new Set(chosen).size !== chosen.length)
      return setError("第1〜第3希望で同じ国・地域は選択できません");

    const countryEntry = (okey: string, other: string) =>
      okey
        ? {
            options: [okey],
            ...(okey === "other" && other.trim()
              ? { otherText: other.trim() }
              : {}),
          }
        : undefined;
    const answers: Record<string, unknown> = {
      mbti: { options: [draft.mbti] },
      self_understanding: { options: [draft.self] },
      country1: countryEntry(draft.country1, draft.country1Other),
      country2: countryEntry(draft.country2, draft.country2Other),
      country3: countryEntry(draft.country3, draft.country3Other),
      environment: draft.environment.length
        ? { options: draft.environment }
        : undefined,
      city_text: draft.cityText.trim()
        ? { text: draft.cityText.trim() }
        : undefined,
      reasons: draft.reasons.length
        ? {
            options: draft.reasons,
            ...(draft.reasons.includes("other") && draft.reasonsOther.trim()
              ? { otherText: draft.reasonsOther.trim() }
              : {}),
          }
        : undefined,
      reason_text: draft.reasonText.trim()
        ? { text: draft.reasonText.trim() }
        : undefined,
    };
    setBusy(true);
    setError(null);
    const { error: err } = await getSupabase().rpc("submit_country_survey", {
      p_survey_id: survey.id,
      p_answers: answers,
      p_anon_id: getAnonId(),
    });
    if (err) {
      setError(err.message);
      setBusy(false);
      return;
    }
    clearSurveyDraft(survey.id);
    router.push(`/survey/${survey.slug}/results`);
  }

  if (loading) return <p>読み込み中…</p>;

  const disabledFor = (self: string) =>
    new Set(
      [draft.country1, draft.country2, draft.country3].filter(
        (c) => c && c !== "other" && c !== self
      )
    );

  const otherField = (
    value: string,
    onChange: (v: string) => void,
    placeholder: string
  ) => (
    <div style={{ marginTop: 8 }}>
      <input
        type="text"
        value={value}
        maxLength={500}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        style={{ width: "100%" }}
      />
      <p className="note">{FREE_TEXT_NOTICE}</p>
    </div>
  );

  return (
    <div>
      <h1>{survey.title}</h1>
      {survey.description && <p className="note">{survey.description}</p>}
      {!surveyIsOpen(survey) ? (
        <p className="message error">このアンケートは受付を終了しています。</p>
      ) : (
        <form onSubmit={handleSubmit}>
          {error && <p className="message error">{error}</p>}
          {alreadyDone ? (
            <p className="message info">
              このアンケートには回答済みです。内容を変更して再送信できます。{" "}
              <Link href={`/survey/${survey.slug}/results`}>集計を見る</Link>
            </p>
          ) : restoredDraft ? (
            <p className="message info">
              前回途中まで答えた内容を復元しました。答えたところまではこの端末に自動保存されます（送信するまで集計には入りません）。
            </p>
          ) : (
            <p className="note">
              答えたところまではこの端末に自動保存されます。途中で閉じても、開き直せば続きから答えられます（送信するまで集計には入りません）。
            </p>
          )}

          <h2>Q1. あなたのMBTIを教えてください（必須）</h2>
          <div className="chip-row">
            {MBTI_TYPES.map((t) => (
              <button
                key={t}
                type="button"
                className={draft.mbti === t ? "chip selected" : "chip"}
                onClick={() => set("mbti", t)}
              >
                {t}
              </button>
            ))}
          </div>
          <h3>MBTIの自己理解度（必須）</h3>
          <div className="chip-row">
            {SELF_UNDERSTANDING.map((o) => (
              <button
                key={o.okey}
                type="button"
                className={draft.self === o.okey ? "chip selected" : "chip"}
                onClick={() => set("self", o.okey)}
              >
                {o.label}
              </button>
            ))}
          </div>

          <h2>
            Q2. 日本以外で生活するとしたら、どの国・地域に住みたいですか？（第1希望・必須）
          </h2>
          <CountryPicker
            value={draft.country1}
            onChange={(v) => set("country1", v)}
            disabledKeys={disabledFor(draft.country1)}
            allowClear={false}
          />
          {draft.country1 === "other" &&
            otherField(draft.country1Other, (v) => set("country1Other", v), "国・地域名を入力してください")}

          <h2>Q3. 第2希望の国・地域はどこですか？（任意）</h2>
          <CountryPicker
            value={draft.country2}
            onChange={(v) => set("country2", v)}
            disabledKeys={disabledFor(draft.country2)}
            allowClear
          />
          {draft.country2 === "other" &&
            otherField(draft.country2Other, (v) => set("country2Other", v), "国・地域名を入力してください")}

          <h2>Q4. 第3希望の国・地域はどこですか？（任意）</h2>
          <CountryPicker
            value={draft.country3}
            onChange={(v) => set("country3", v)}
            disabledKeys={disabledFor(draft.country3)}
            allowClear
          />
          {draft.country3 === "other" &&
            otherField(draft.country3Other, (v) => set("country3Other", v), "国・地域名を入力してください")}

          <h2>Q5. 希望する居住環境を教えてください（複数選択可・任意）</h2>
          <div className="chip-row">
            {ENVIRONMENT_OPTIONS.map((label, i) => (
              <button
                key={label}
                type="button"
                className={
                  draft.environment.includes(ENV_KEYS[i])
                    ? "chip selected"
                    : "chip"
                }
                onClick={() => toggleList("environment", ENV_KEYS[i])}
              >
                {label}
              </button>
            ))}
          </div>
          <h3>具体的に住みたい都市・地域があれば教えてください。</h3>
          <textarea
            rows={3}
            value={draft.cityText}
            maxLength={2000}
            onChange={(e) => set("cityText", e.target.value)}
            style={{ width: "100%" }}
          />
          <p className="note">{FREE_TEXT_NOTICE}</p>

          <h2>
            Q6. その国・地域を希望する理由は何ですか？（複数選択可・任意）
          </h2>
          <div className="chip-row">
            {REASON_OPTIONS.map((label, i) => (
              <button
                key={label}
                type="button"
                className={
                  draft.reasons.includes(REASON_KEYS[i])
                    ? "chip selected"
                    : "chip"
                }
                onClick={() => toggleList("reasons", REASON_KEYS[i])}
              >
                {label}
              </button>
            ))}
          </div>
          {draft.reasons.includes("other") &&
            otherField(draft.reasonsOther, (v) => set("reasonsOther", v), "その他の理由を入力してください")}
          <h3>理由を自由に記述してください。（任意）</h3>
          <textarea
            rows={4}
            value={draft.reasonText}
            maxLength={2000}
            onChange={(e) => set("reasonText", e.target.value)}
            style={{ width: "100%" }}
          />
          <p className="note">{FREE_TEXT_NOTICE}</p>

          <button className="primary-button" type="submit" disabled={busy}>
            {busy ? "送信中…" : alreadyDone ? "回答を変更する" : "回答を送信する"}
          </button>
        </form>
      )}
      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
      </p>
    </div>
  );
}
