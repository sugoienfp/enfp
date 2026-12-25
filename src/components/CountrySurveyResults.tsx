"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { MBTI_TYPES } from "@/lib/constants";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import { SELF_UNDERSTANDING } from "@/lib/countrySurvey";

interface SurveyLike {
  id: number;
  slug: string;
  title: string;
}
interface CountryRow {
  okey: string;
  label: string;
  region: string | null;
  votes: number;
  first?: number;
  second?: number;
  third?: number;
}
interface GroupRow {
  mbti?: string;
  okey?: string;
  country?: string;
  label: string;
  region?: string | null;
  votes: number;
  respondents: number;
}
interface Aggregate {
  total: number;
  mbtiCounts: { mbti: string; votes: number }[];
  selfCounts: { self: string; votes: number }[];
  firstRanking: CountryRow[];
  totalRanking: CountryRow[];
  byMbtiCountry: GroupRow[];
  byMbtiEnvironment: GroupRow[];
  byMbtiReason: GroupRow[];
  environmentRanking: { label: string; votes: number }[];
  reasonRanking: { label: string; votes: number }[];
  byCountryReason: GroupRow[];
}

function Bars({
  rows,
  respondents,
  suffix,
}: {
  rows: { label: string; votes: number; note?: string }[];
  respondents: number;
  suffix: string;
}) {
  if (rows.length === 0) return <p className="note">まだ回答がありません。</p>;
  const max = Math.max(...rows.map((r) => r.votes), 1);
  return (
    <div>
      {rows.map((r, i) => {
        const pct =
          respondents > 0
            ? Math.round((r.votes / respondents) * 1000) / 10
            : 0;
        return (
          <div key={`${r.label}-${i}`} className="rank-row">
            <div className="rank-head">
              <span>
                {i + 1}. {r.label}
                {r.note && <span className="note">（{r.note}）</span>}
              </span>
              <span className="note">
                {r.votes}
                {suffix}（{pct}%）
              </span>
            </div>
            <div className="rank-bar-bg">
              <div
                className="rank-bar"
                style={{ width: `${(r.votes / max) * 100}%` }}
              />
            </div>
          </div>
        );
      })}
    </div>
  );
}

export default function CountrySurveyResults({
  survey,
}: {
  survey: SurveyLike;
}) {
  const [self, setSelf] = useState("");
  const [agg, setAgg] = useState<Aggregate | null>(null);
  const [mbti, setMbti] = useState<string>("INFJ");
  const [country, setCountry] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      setLoading(true);
      const { data, error: err } = await getSupabase().rpc(
        "country_survey_aggregate",
        { p_survey_id: survey.id, p_self: self || null }
      );
      if (err) setError(err.message);
      else setAgg(data as Aggregate);
      setLoading(false);
    })();
  }, [survey.id, self]);

  const countryOptions = useMemo(
    () =>
      agg
        ? [...new Map(agg.byCountryReason.map((r) => [r.okey, r.country]))]
            .map(([okey, label]) => ({ okey: okey as string, label: label as string }))
            .sort((a, b) => a.label.localeCompare(b.label, "ja"))
        : [],
    [agg]
  );
  useEffect(() => {
    if (!country && agg && agg.firstRanking.length > 0) {
      const top = agg.firstRanking.find((r) =>
        agg.byCountryReason.some((x) => x.okey === r.okey)
      );
      if (top) setCountry(top.okey);
    }
  }, [agg, country]);

  const mbtiRespondents =
    agg?.mbtiCounts.find((r) => r.mbti === mbti)?.votes ?? 0;
  const countryRespondents =
    agg?.byCountryReason.find((r) => r.okey === country)?.respondents ?? 0;

  return (
    <div>
      <h1>{survey.title} 集計</h1>
      <p>
        <Link href={`/survey/${survey.slug}`}>回答ページへ</Link>
      </p>
      <h2>MBTIの自己理解度で絞り込む</h2>
      <div className="chip-row">
        <button
          type="button"
          className={!self ? "chip selected" : "chip"}
          onClick={() => setSelf("")}
        >
          全て
        </button>
        {SELF_UNDERSTANDING.map((o) => (
          <button
            key={o.okey}
            type="button"
            className={self === o.okey ? "chip selected" : "chip"}
            onClick={() => setSelf(o.okey)}
          >
            {o.label}
          </button>
        ))}
      </div>
      {error && <p className="message error">{error}</p>}
      {loading || !agg ? (
        <p>読み込み中…</p>
      ) : (
        <>
          <p className="note">対象回答者数：{agg.total}人</p>

          <h2>第1希望の国・地域ランキング</h2>
          <Bars
            respondents={agg.total}
            suffix="票"
            rows={agg.firstRanking.map((r) => ({
              label: r.label,
              votes: r.votes,
              note: r.region ?? undefined,
            }))}
          />

          <h2>第1〜第3希望を含めた国・地域別の総選択数</h2>
          <Bars
            respondents={agg.total}
            suffix="票"
            rows={agg.totalRanking.map((r) => ({
              label: r.label,
              votes: r.votes,
              note: `第1希望${r.first ?? 0}・第2希望${r.second ?? 0}・第3希望${r.third ?? 0}`,
            }))}
          />

          <h2>MBTI別</h2>
          <div className="chip-row">
            {MBTI_TYPES.map((t) => {
              const n = agg.mbtiCounts.find((r) => r.mbti === t)?.votes ?? 0;
              return (
                <button
                  key={t}
                  type="button"
                  className={mbti === t ? "chip selected" : "chip"}
                  onClick={() => setMbti(t)}
                >
                  {t}（{n}人）
                </button>
              );
            })}
          </div>
          <h3>{mbti}の希望国・地域ランキング（第1希望・{mbtiRespondents}人）</h3>
          <Bars
            respondents={mbtiRespondents}
            suffix="票"
            rows={agg.byMbtiCountry
              .filter((r) => r.mbti === mbti)
              .map((r) => ({
                label: r.label,
                votes: r.votes,
                note: r.region ?? undefined,
              }))}
          />
          <h3>{mbti}の希望する居住環境</h3>
          <Bars
            respondents={mbtiRespondents}
            suffix="票"
            rows={agg.byMbtiEnvironment
              .filter((r) => r.mbti === mbti)
              .map((r) => ({ label: r.label, votes: r.votes }))}
          />
          <h3>{mbti}の希望する理由</h3>
          <Bars
            respondents={mbtiRespondents}
            suffix="票"
            rows={agg.byMbtiReason
              .filter((r) => r.mbti === mbti)
              .map((r) => ({ label: r.label, votes: r.votes }))}
          />

          <h2>国・地域別の希望理由（第1希望の国・地域別）</h2>
          {countryOptions.length === 0 ? (
            <p className="note">まだ回答がありません。</p>
          ) : (
            <>
              <select
                value={country}
                onChange={(e) => setCountry(e.target.value)}
                aria-label="国・地域を選択"
              >
                {countryOptions.map((c) => (
                  <option key={c.okey} value={c.okey}>
                    {c.label}
                  </option>
                ))}
              </select>
              <p className="note">
                第1希望にした人：{countryRespondents}人
              </p>
              <Bars
                respondents={countryRespondents}
                suffix="票"
                rows={agg.byCountryReason
                  .filter((r) => r.okey === country)
                  .map((r) => ({ label: r.label, votes: r.votes }))}
              />
            </>
          )}

          <h2>希望する居住環境（全体）</h2>
          <Bars
            respondents={agg.total}
            suffix="票"
            rows={agg.environmentRanking}
          />
          <h2>希望する理由（全体）</h2>
          <Bars respondents={agg.total} suffix="票" rows={agg.reasonRanking} />
        </>
      )}
      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
      </p>
    </div>
  );
}
