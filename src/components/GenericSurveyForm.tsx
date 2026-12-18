"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useMemo, useRef, useState } from "react";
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
import {
  clearSurveyDraft,
  loadSurveyDraft,
  saveSurveyDraft,
} from "@/lib/surveyDraft";

interface GenericDraft {
  mbti: string;
  enneagram: string;
  reliability: string;
  selected: number[];
  freeText: string;
  page: number;
}

/**
 * 汎用アンケート回答フォーム。
 * 大カテゴリごとにページを分け、ジャンルごとに当てはまるものへ
 * チェックしていく方式（小カテゴリは見出し、選択肢は開閉なしで全表示）。
 * カテゴリなし選択肢は最後のページにまとめる。
 */

interface FormPage {
  key: string;
  title: string;
  big: GenericCategory | null;
  smalls: GenericCategory[];
  directOpts: GenericOption[];
}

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

  const [page, setPage] = useState(0);
  const [keyword, setKeyword] = useState("");
  const [confirming, setConfirming] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [restoredDraft, setRestoredDraft] = useState(false);
  const draftBaseRef = useRef<string | null>(null);
  const baseStateRef = useRef<GenericDraft>({
    mbti: "",
    enneagram: "",
    reliability: "",
    selected: [],
    freeText: "",
    page: 0,
  });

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
      const base: GenericDraft = mine
        ? {
            mbti: mine.mbti ?? "",
            enneagram: mine.enneagram ?? "",
            reliability: mine.reliability ?? "",
            selected: (mine.option_ids ?? []).map((x: number) =>
              Number(x)
            ),
            freeText: mine.free_text ?? "",
            page: 0,
          }
        : {
            mbti: "",
            enneagram: "",
            reliability: "",
            selected: [],
            freeText: "",
            page: 0,
          };
      if (mine) setIsEdit(true);
      baseStateRef.current = base;

      // 途中保存があれば、送信済みの内容より優先して復元する
      const draft = loadSurveyDraft<GenericDraft>(survey.id);
      const validIds = new Set(
        structure.options.filter((o) => o.is_published).map((o) => o.id)
      );
      const draftSelected = draft
        ? (draft.selected ?? []).filter((id) => validIds.has(id))
        : [];
      const hasDraft = !!(
        draft &&
        (draft.mbti ||
          draft.enneagram ||
          draft.reliability ||
          draftSelected.length > 0 ||
          draft.freeText)
      );
      const initial: GenericDraft = hasDraft
        ? {
            mbti: draft!.mbti ?? "",
            enneagram: draft!.enneagram ?? "",
            reliability: draft!.reliability ?? "",
            selected: draftSelected,
            freeText:
              typeof draft!.freeText === "string" ? draft!.freeText : "",
            page:
              typeof draft!.page === "number" && draft!.page >= 0
                ? Math.floor(draft!.page)
                : 0,
          }
        : base;
      setMbti(initial.mbti);
      setEnneagram(initial.enneagram);
      setReliability(initial.reliability);
      setSelected(new Set(initial.selected));
      setFreeText(initial.freeText);
      setPage(initial.page);
      if (hasDraft) setRestoredDraft(true);
      draftBaseRef.current = JSON.stringify({
        ...initial,
        selected: [...initial.selected].sort((a, b) => a - b),
      });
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

  /** 大カテゴリごとに1ページ。カテゴリなし選択肢は最後のページへ */
  const pages = useMemo<FormPage[]>(() => {
    const list: FormPage[] = bigCats.map((big) => ({
      key: `big-${big.id}`,
      title: big.label,
      big,
      smalls: publishedCats.filter((c) => c.parent_id === big.id),
      directOpts: publishedOptions.filter((o) => o.category_id === big.id),
    }));
    const noCatOpts = publishedOptions.filter((o) => o.category_id == null);
    if (noCatOpts.length > 0) {
      list.push({
        key: "no-category",
        title: list.length > 0 ? "その他" : "選択肢",
        big: null,
        smalls: [],
        directOpts: noCatOpts,
      });
    }
    return list;
  }, [bigCats, publishedCats, publishedOptions]);

  const pageCount = Math.max(pages.length, 1);
  const currentPage = Math.min(page, pageCount - 1);
  const pageData = pages[currentPage] ?? null;
  const isLastPage = currentPage >= pageCount - 1;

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

  /** ページ内の選択済み数 */
  function selectedCountInPage(p: FormPage): number {
    if (p.big) return selectedCountIn(p.big);
    return p.directOpts.filter((o) => selected.has(o.id)).length;
  }

  // 答えたところまでをこの端末に自動保存する（送信するまで集計には入らない）
  useEffect(() => {
    if (loading || draftBaseRef.current == null) return;
    const current: GenericDraft = {
      mbti,
      enneagram,
      reliability,
      selected: [...selected].sort((a, b) => a - b),
      freeText,
      page,
    };
    const snapshot = JSON.stringify(current);
    if (snapshot === draftBaseRef.current) return;
    draftBaseRef.current = snapshot;
    if (mbti || enneagram || reliability || selected.size > 0 || freeText) {
      saveSurveyDraft(survey.id, current);
    } else {
      clearSurveyDraft(survey.id);
      setRestoredDraft(false);
    }
  }, [loading, survey.id, mbti, enneagram, reliability, selected, freeText, page]);

  function clearDraftAndReset() {
    clearSurveyDraft(survey.id);
    const base = baseStateRef.current;
    draftBaseRef.current = JSON.stringify({
      ...base,
      selected: [...base.selected].sort((a, b) => a - b),
      page: 0,
    });
    setMbti(base.mbti);
    setEnneagram(base.enneagram);
    setReliability(base.reliability);
    setSelected(new Set(base.selected));
    setFreeText(base.freeText);
    setPage(0);
    setKeyword("");
    setConfirming(false);
    setRestoredDraft(false);
    setError(null);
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

  function goPage(next: number) {
    setPage(Math.min(Math.max(next, 0), pageCount - 1));
    window.scrollTo({ top: 0 });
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
      setKeyword("");
      setPage(0);
      return;
    }
    if (!reliability) {
      setError("MBTIの信頼度を選択してください");
      setConfirming(false);
      setKeyword("");
      setPage(0);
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
    clearSurveyDraft(survey.id);
    router.push(`/survey/${slug}/results`);
  }

  function handleConfirm() {
    if (!mbti) {
      setError("あなたのMBTIを選択してください（1ページ目）");
      setKeyword("");
      goPage(0);
      return;
    }
    if (!reliability) {
      setError("MBTIの信頼度を選択してください（1ページ目）");
      setKeyword("");
      goPage(0);
      return;
    }
    if (selected.size === 0) {
      setError("1つ以上選択してください");
      return;
    }
    setError(null);
    setConfirming(true);
    window.scrollTo({ top: 0 });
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
          {restoredDraft ? (
            <p className="message info">
              前回途中まで答えた内容を復元しました。答えたところまではこの端末に自動保存されます（送信するまで集計には入りません）。
              <button
                type="button"
                className="secondary-button"
                onClick={clearDraftAndReset}
                style={{ marginLeft: 8 }}
              >
                途中保存を消して最初から
              </button>
            </p>
          ) : (
            <p className="note">
              答えたところまではこの端末に自動保存されます。途中で閉じても、開き直せば続きから答えられます（送信するまで集計には入りません）。
            </p>
          )}

          {!searchResults && currentPage === 0 && (
            <>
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
              <p className="note">
                ジャンルごとにページが分かれています。当てはまるものにチェックしていってください（全
                {pageCount}ページ）。
              </p>
            </>
          )}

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
          ) : pageData ? (
            <div className="gs-cat">
              <div className="gs-page-head">
                <span>{pageData.title}</span>
                {selectedCountInPage(pageData) > 0 && (
                  <span className="gs-count">
                    {selectedCountInPage(pageData)}件選択中
                  </span>
                )}
              </div>
              {pageData.smalls.map((small) => {
                const sCount = selectedCountIn(small);
                return (
                  <div key={small.id}>
                    <div className="gs-sub-head gs-sub-head-static">
                      <span>{small.label}</span>
                      {sCount > 0 && (
                        <span className="gs-count">{sCount}件選択中</span>
                      )}
                    </div>
                    {optionsOf(small.id).map((o) => renderOption(o))}
                  </div>
                );
              })}
              {pageData.directOpts.map((o) => renderOption(o))}
            </div>
          ) : null}

          <div className="gs-fixed-bar">
            <div className="gs-fixed-bar-inner">
              <span className="gs-selected-count">
                選択中 {selected.size}件
              </span>
              <span className="gs-page-indicator">
                ページ {currentPage + 1}/{pageCount}
              </span>
              <button
                className="secondary-button"
                type="button"
                disabled={currentPage === 0}
                onClick={() => goPage(currentPage - 1)}
              >
                前へ
              </button>
              {isLastPage ? (
                <button
                  className="primary-button"
                  type="button"
                  onClick={handleConfirm}
                >
                  確認する
                </button>
              ) : (
                <button
                  className="primary-button"
                  type="button"
                  onClick={() => goPage(currentPage + 1)}
                >
                  次へ
                </button>
              )}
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
