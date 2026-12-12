"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { getSupabase } from "@/lib/supabase";
import { getAnonId } from "@/lib/anon";
import { MBTI_TYPES } from "@/lib/constants";
import {
  SURVEY_DISCLAIMER,
  surveyDeadlineLabel,
  surveyIsOpen,
} from "@/lib/survey";
import {
  ENNEAGRAM_WINGS,
  FREE_TEXT_NOTICE,
  RELIABILITY_OPTIONS,
  loadGenericStructure,
  type GenericCategory,
  type GenericOption,
  type GenericQuestion,
  type GenericSurvey,
} from "@/lib/genericSurvey";

/**
 * 汎用アンケート回答フォーム。
 * 大カテゴリ→小カテゴリ→選択肢の3階層アコーディオン（階層なし・2階層にも対応）。
 */
export default function GenericSurveyForm({
  survey,
}: {
  survey: GenericSurvey;
}) {
  const router = useRouter();
  const slug = survey.slug;

  const [loading, setLoading] = useState(true);
  const [question, setQuestion] = useState<GenericQuestion | null>(null);
  const [categories, setCategories] = useState<GenericCategory[]>([]);
  const [options, setOptions] = useState<GenericOption[]>([]);

  const [mbti, setMbti] = useState("");
  const [enneagram, setEnneagram] = useState("");
  const [reliability, setReliability] = useState("");
  const [selected, setSelected] = useState<Set<number>>(new Set());
  const [freeText, setFreeText] = useState("");
  const [isEdit, setIsEdit] = useState(false);

  const [openBig, setOpenBig] = useState<Set<number>>(new Set());
  const [openSmall, setOpenSmall] = useState<Set<number>>(new Set());
  const [keyword, setKeyword] = useState("");
  const [confirming, setConfirming] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const structure = await loadGenericStructure(survey.id);
      setQuestion(structure.question);
      setCategories(structure.categories);
      setOptions(structure.options);

      // 既存回答があれば初期選択として読み込む（回答変更モード）
      const { data } = await supabase.rpc("get_my_generic_response", {
        p_survey_id: survey.id,
        p_anon_id: getAnonId(),
      });
      const mine = Array.isArray(data) ? data[0] : null;
      if (mine) {
        setIsEdit(true);
        setMbti(mine.mbti ?? "");
        setEnneagram(mine.enneagram ?? "");
        setReliability(mine.reliability ?? "");
        setSelected(
          new Set((mine.option_ids ?? []).map((x: number) => Number(x)))
        );
        setFreeText(mine.free_text ?? "");
      }
      setLoading(false);
    })();
  }, [survey.id]);

  const publishedCats = useMemo(
    () => categories.filter((c) => c.is_published),
    [categories]
  );
  const bigCats = useMemo(
    () => publishedCats.filter((c) => c.parent_id == null),
    [publishedCats]
  );
  const smallCatsOf = (bigId: number) =>
    publishedCats.filter((c) => c.parent_id === bigId);
  const publishedOptions = useMemo(
    () => options.filter((o) => o.is_published),
    [options]
  );
  const optionsOf = (catId: number | null) =>
    publishedOptions.filter((o) => o.category_id === catId);
  const freeTextOption = publishedOptions.find((o) => o.is_free_text) ?? null;
  const maxChoices =
    question?.qtype === "single" ? 1 : question?.max_choices ?? null;

  const catById = useMemo(
    () => new Map(categories.map((c) => [c.id, c])),
    [categories]
  );
  const optById = useMemo(
    () => new Map(options.map((o) => [o.id, o])),
    [options]
  );

  /** カテゴリ配下（小カテゴリ含む）の選択済み数 */
  function selectedCountIn(cat: GenericCategory): number {
    const ids = new Set<number>([cat.id]);
    for (const c of categories) {
      if (c.parent_id === cat.id) ids.add(c.id);
    }
    let n = 0;
    for (const id of selected) {
      const o = optById.get(id);
      if (o && o.category_id != null && ids.has(o.category_id)) n++;
    }
    return n;
  }

  function toggleOption(opt: GenericOption) {
    setError(null);
    setSelected((prev) => {
      const next = new Set(prev);
      if (next.has(opt.id)) {
        next.delete(opt.id);
        return next;
      }
      if (opt.exclusive) {
        // 「特にない」等は他を全解除
        return new Set([opt.id]);
      }
      // 他を選んだら exclusive を解除
      for (const id of [...next]) {
        if (optById.get(id)?.exclusive) next.delete(id);
      }
      if (maxChoices != null && next.size >= maxChoices) {
        if (maxChoices === 1) {
          return new Set([opt.id]);
        }
        setError(`最大${maxChoices}つまで選択できます`);
        return prev;
      }
      next.add(opt.id);
      return next;
    });
  }

  function toggleOpen(
    set: Set<number>,
    setSet: (s: Set<number>) => void,
    id: number
  ) {
    const next = new Set(set);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    setSet(next);
  }

  const searchResults = useMemo(() => {
    const kw = keyword.trim();
    if (!kw) return null;
    return publishedOptions.filter((o) => o.label.includes(kw));
  }, [keyword, publishedOptions]);

  function categoryPathLabel(opt: GenericOption): string {
    if (opt.category_id == null) return "";
    const cat = catById.get(opt.category_id);
    if (!cat) return "";
    if (cat.parent_id != null) {
      const parent = catById.get(cat.parent_id);
      return parent ? `${parent.label} ＞ ${cat.label}` : cat.label;
    }
    return cat.label;
  }

  async function handleSubmit() {
    if (!mbti) {
      setError("あなたのMBTIを選択してください");
      setConfirming(false);
      return;
    }
    if (!reliability) {
      setError("MBTIの信頼度を選択してください");
      setConfirming(false);
      return;
    }
    if (selected.size === 0) {
      setError("1つ以上選択してください");
      setConfirming(false);
      return;
    }
    setBusy(true);
    setError(null);
    const supabase = getSupabase();
    const { error: err } = await supabase.rpc("submit_generic_survey", {
      p_survey_id: survey.id,
      p_mbti: mbti,
      p_option_ids: [...selected],
      p_free_text:
        freeTextOption && selected.has(freeTextOption.id) ? freeText : null,
      p_anon_id: getAnonId(),
      p_enneagram: enneagram || null,
      p_reliability: reliability || null,
    });
    if (err) {
      setError(err.message);
      setBusy(false);
      return;
    }
    try {
      window.localStorage.setItem(`survey_done_${survey.id}`, "1");
    } catch {
      /* ignore */
    }
    router.push(`/survey/${slug}/results`);
  }

  // 確認画面用: 選択内容をカテゴリ別にまとめる
  const confirmGroups = useMemo(() => {
    const groups: { title: string; items: GenericOption[] }[] = [];
    const used = new Set<number>();
    for (const big of bigCats) {
      const items: GenericOption[] = [];
      for (const small of smallCatsOf(big.id)) {
        for (const o of optionsOf(small.id)) {
          if (selected.has(o.id)) {
            items.push(o);
            used.add(o.id);
          }
        }
      }
      for (const o of optionsOf(big.id)) {
        if (selected.has(o.id)) {
          items.push(o);
          used.add(o.id);
        }
      }
      if (items.length > 0) groups.push({ title: big.label, items });
    }
    const rest = [...selected]
      .filter((id) => !used.has(id))
      .map((id) => optById.get(id))
      .filter((o): o is GenericOption => !!o);
    if (rest.length > 0) groups.push({ title: "その他", items: rest });
    return groups;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [selected, bigCats, categories, options]);


  if (loading) return <p>読み込み中…</p>;

  const open = surveyIsOpen(survey);

  const renderOption = (opt: GenericOption, showPath = false) => {
    const checked = selected.has(opt.id);
    return (
      <div key={opt.id}>
        <label className={checked ? "gs-opt checked" : "gs-opt"}>
          <input
            type="checkbox"
            checked={checked}
            onChange={() => toggleOption(opt)}
          />
          <span>
            {opt.label}
            {showPath && categoryPathLabel(opt) && (
              <span className="gs-opt-cat">{categoryPathLabel(opt)}</span>
            )}
          </span>
        </label>
        {opt.is_free_text && checked && question?.allow_free_text && (
          <div style={{ padding: "0 14px 14px" }}>
            <textarea
              className="gs-free-text"
              rows={3}
              value={freeText}
              onChange={(e) => setFreeText(e.target.value)}
              maxLength={1000}
              placeholder="自由に書いてください（任意）"
            />
            <p className="note">{FREE_TEXT_NOTICE}</p>
          </div>
        )}
      </div>
    );
  };

  return (
    <div style={{ paddingBottom: 88 }}>
      <h1>{survey.title}</h1>
      {survey.description && <p className="note">{survey.description}</p>}
      {surveyDeadlineLabel(survey) && (
        <p className="note">{surveyDeadlineLabel(survey)}</p>
      )}
      <p>
        <Link href={`/survey/${slug}/results`}>ランキングを見る</Link>
      </p>

      {!open ? (
        <p className="message error">このアンケートは受付を終了しています。</p>
      ) : confirming ? (
        <div>
          <h2>選択内容の確認</h2>
          {error && <p className="message error">{error}</p>}
          <p className="note">
            MBTI：{mbti || "未選択"} ／ エニアグラム：
            {enneagram || "未選択"} ／ 信頼度：
            {RELIABILITY_OPTIONS.find((o) => o.value === reliability)
              ?.label ?? "未選択"}{" "}
            ／ 選択中 {selected.size}件
          </p>
          {confirmGroups.length === 0 && (
            <p className="note">まだ何も選択されていません。</p>
          )}
          {confirmGroups.map((g) => (
            <div key={g.title} className="card">
              <strong>{g.title}</strong>
              <ul style={{ margin: "6px 0", paddingLeft: 20 }}>
                {g.items.map((o) => (
                  <li key={o.id}>
                    {o.label}
                    {o.is_free_text && freeText.trim() && (
                      <span className="note">：{freeText.trim()}</span>
                    )}
                  </li>
                ))}
              </ul>
            </div>
          ))}
          <button
            className="primary-button"
            type="button"
            disabled={busy}
            onClick={handleSubmit}
          >
            {busy
              ? "送信中…"
              : isEdit
                ? "この内容に変更する"
                : "この内容で回答する"}
          </button>
          <p>
            <button
              className="secondary-button"
              type="button"
              disabled={busy}
              onClick={() => setConfirming(false)}
            >
              戻って修正する
            </button>
          </p>
        </div>
      ) : (
        <div>
          {error && <p className="message error">{error}</p>}
          {isEdit && (
            <p className="message info">
              回答済みです。内容を変更して再送信できます。
            </p>
          )}

          <h2>あなたのMBTIは？（必須）</h2>
          <select
            value={mbti}
            onChange={(e) => setMbti(e.target.value)}
            required
          >
            <option value="">選択してください</option>
            {MBTI_TYPES.map((t) => (
              <option key={t} value={t}>
                {t}
              </option>
            ))}
            <option value="不明・未診断">不明・未診断</option>
          </select>

          <h2>あなたのエニアグラムは？（任意・ウィングまで）</h2>
          <select
            value={enneagram}
            onChange={(e) => setEnneagram(e.target.value)}
            aria-label="エニアグラム（任意）"
          >
            <option value="">未選択（空欄OK）</option>
            {ENNEAGRAM_WINGS.map((w) => (
              <option key={w} value={w}>
                {w}
              </option>
            ))}
          </select>

          <h2>MBTIの信頼度は？（必須）</h2>
          <div className="gs-cat">
            {RELIABILITY_OPTIONS.map((o) => (
              <label
                key={o.value}
                className={
                  reliability === o.value ? "gs-opt checked" : "gs-opt"
                }
              >
                <input
                  type="radio"
                  name="reliability"
                  value={o.value}
                  checked={reliability === o.value}
                  onChange={() => {
                    setReliability(o.value);
                    setError(null);
                  }}
                />
                <span>{o.label}</span>
              </label>
            ))}
          </div>

          <h2>
            {question?.label ?? survey.title}
            {maxChoices != null
              ? `（最大${maxChoices}つ）`
              : "（複数選択可・上限なし）"}
          </h2>

          <input
            className="gs-search"
            type="search"
            placeholder="キーワードで選択肢を探す"
            value={keyword}
            onChange={(e) => setKeyword(e.target.value)}
            aria-label="選択肢を検索"
          />

          {searchResults ? (
            <div className="gs-cat">
              {searchResults.length === 0 && (
                <p className="note" style={{ padding: 14 }}>
                  一致する選択肢がありません。
                </p>
              )}
              {searchResults.map((o) => renderOption(o, true))}
            </div>
          ) : (
            <>
              {bigCats.map((big) => {
                const smalls = smallCatsOf(big.id);
                const directOpts = optionsOf(big.id);
                const count = selectedCountIn(big);
                const isOpen = openBig.has(big.id);
                return (
                  <div key={big.id} className="gs-cat">
                    <button
                      type="button"
                      className="gs-cat-head"
                      onClick={() => toggleOpen(openBig, setOpenBig, big.id)}
                      aria-expanded={isOpen}
                    >
                      <span>
                        {isOpen ? "▾" : "▸"} {big.label}
                      </span>
                      {count > 0 && (
                        <span className="gs-count">{count}件選択中</span>
                      )}
                    </button>
                    {isOpen &&
                      smalls.map((small) => {
                        const sCount = selectedCountIn(small);
                        const sOpen = openSmall.has(small.id);
                        return (
                          <div key={small.id}>
                            <button
                              type="button"
                              className="gs-sub-head"
                              onClick={() =>
                                toggleOpen(openSmall, setOpenSmall, small.id)
                              }
                              aria-expanded={sOpen}
                            >
                              <span>
                                {sOpen ? "▾" : "▸"} {small.label}
                              </span>
                              {sCount > 0 && (
                                <span className="gs-count">
                                  {sCount}件選択中
                                </span>
                              )}
                            </button>
                            {sOpen &&
                              optionsOf(small.id).map((o) => renderOption(o))}
                          </div>
                        );
                      })}
                    {isOpen && directOpts.map((o) => renderOption(o))}
                  </div>
                );
              })}
              {optionsOf(null).length > 0 && (
                <div className="gs-cat">
                  {optionsOf(null).map((o) => renderOption(o))}
                </div>
              )}
            </>
          )}

          <div className="gs-fixed-bar">
            <div className="gs-fixed-bar-inner">
              <span className="gs-selected-count">
                選択中 {selected.size}件
              </span>
              <button
                className="primary-button"
                type="button"
                onClick={() => {
                  if (!mbti) {
                    setError("あなたのMBTIを選択してください");
                    window.scrollTo({ top: 0, behavior: "smooth" });
                    return;
                  }
                  if (!reliability) {
                    setError("MBTIの信頼度を選択してください");
                    window.scrollTo({ top: 0, behavior: "smooth" });
                    return;
                  }
                  if (selected.size === 0) {
                    setError("1つ以上選択してください");
                    return;
                  }
                  setError(null);
                  setConfirming(true);
                  window.scrollTo({ top: 0 });
                }}
              >
                確認する
              </button>
            </div>
          </div>
        </div>
      )}

      <p className="note" style={{ marginTop: 16 }}>
        {SURVEY_DISCLAIMER}
      </p>
    </div>
  );
}
