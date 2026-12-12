"use client";

import Link from "next/link";
import { useCallback, useEffect, useMemo, useState } from "react";
import { fetchAllRows, getSupabase } from "@/lib/supabase";
import { MBTI_TYPES, OWNER_USER_ID } from "@/lib/constants";
import {
  ENNEAGRAM_WINGS,
  loadGenericStructure,
  normalizeRankRows,
  type ByEnneagramRow,
  type ByMbtiRow,
  type GenericCategory,
  type GenericOption,
  type GenericQuestion,
  type GenericSurvey,
  type RankRow,
} from "@/lib/genericSurvey";

interface FreeTextRow {
  id: number;
  response_id: number;
  text_value: string | null;
}
interface ResponseRow {
  id: number;
  mbti: string;
  created_at: string;
}

/**
 * 汎用アンケート管理画面（管理者のみ）。
 * 作成・編集・カテゴリ/選択肢の並び替え・公開切替・CSV出力・自由記述確認。
 */
export default function AdminSurveysPage() {
  const [loading, setLoading] = useState(true);
  const [isOwner, setIsOwner] = useState(false);
  const [email, setEmail] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  const [surveys, setSurveys] = useState<GenericSurvey[]>([]);
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [question, setQuestion] = useState<GenericQuestion | null>(null);
  const [categories, setCategories] = useState<GenericCategory[]>([]);
  const [options, setOptions] = useState<GenericOption[]>([]);
  const [freeTexts, setFreeTexts] = useState<
    { mbti: string; created_at: string; text: string }[]
  >([]);

  // 新規作成フォーム
  const [newTitle, setNewTitle] = useState("");
  const [newSlug, setNewSlug] = useState("");
  const [newQuestion, setNewQuestion] = useState("");

  // 編集ドラフト
  const [drafts, setDrafts] = useState<Record<string, string>>({});
  const [addDrafts, setAddDrafts] = useState<Record<string, string>>({});

  const survey = surveys.find((s) => s.id === selectedId) ?? null;

  const loadSurveys = useCallback(async () => {
    const supabase = getSupabase();
    const { data } = await supabase
      .from("surveys")
      .select("*")
      .eq("kind", "generic")
      .order("id");
    const list = (data ?? []) as GenericSurvey[];
    setSurveys(list);
    return list;
  }, []);

  const loadStructure = useCallback(async (surveyId: number) => {
    const structure = await loadGenericStructure(surveyId);
    setQuestion(structure.question);
    setCategories(structure.categories);
    setOptions(structure.options);
    const d: Record<string, string> = {};
    for (const c of structure.categories) d[`cat-${c.id}`] = c.label;
    for (const o of structure.options) d[`opt-${o.id}`] = o.label;
    setDrafts(d);

    // 自由記述の原文（管理者のみRLSで読める）
    if (structure.question) {
      const supabase = getSupabase();
      const [answers, responses] = await Promise.all([
        fetchAllRows<FreeTextRow>(() =>
          supabase
            .from("survey_answers")
            .select("id, response_id, text_value")
            .eq("question_id", structure.question!.id)
            .not("text_value", "is", null)
            .order("id")
        ),
        fetchAllRows<ResponseRow>(() =>
          supabase
            .from("survey_responses")
            .select("id, mbti, created_at")
            .eq("survey_id", surveyId)
            .order("id")
        ),
      ]);
      const respById = new Map(responses.map((r) => [r.id, r]));
      setFreeTexts(
        answers
          .filter((a) => (a.text_value ?? "").trim() !== "")
          .map((a) => ({
            mbti: respById.get(a.response_id)?.mbti ?? "?",
            created_at: respById.get(a.response_id)?.created_at ?? "",
            text: a.text_value as string,
          }))
      );
    } else {
      setFreeTexts([]);
    }
  }, []);

  useEffect(() => {
    (async () => {
      const supabase = getSupabase();
      const { data } = await supabase.auth.getSession();
      const user = data.session?.user;
      if (!user) {
        setLoading(false);
        return;
      }
      setEmail(user.email ?? "");
      const owner = user.id === OWNER_USER_ID;
      setIsOwner(owner);
      if (owner) {
        const list = await loadSurveys();
        if (list.length > 0) {
          setSelectedId(list[0].id);
          await loadStructure(list[0].id);
        }
      }
      setLoading(false);
    })();
  }, [loadSurveys, loadStructure]);

  async function run(fn: () => PromiseLike<{ error: { message: string } | null }>) {
    setError(null);
    setNotice(null);
    const { error: err } = await fn();
    if (err) {
      setError(err.message);
      return false;
    }
    return true;
  }

  async function refresh() {
    await loadSurveys();
    if (selectedId != null) await loadStructure(selectedId);
  }

  async function createSurvey() {
    if (!newTitle.trim() || !newSlug.trim() || !newQuestion.trim()) {
      setError("タイトル・slug・質問文を入力してください");
      return;
    }
    const supabase = getSupabase();
    const { data, error: err } = await supabase
      .from("surveys")
      .insert({
        slug: newSlug.trim(),
        title: newTitle.trim(),
        description: "",
        status: "closed",
        version: 1,
        kind: "generic",
      })
      .select("*")
      .single();
    if (err || !data) {
      setError(err?.message ?? "作成に失敗しました");
      return;
    }
    const { error: qErr } = await supabase.from("survey_questions").insert({
      survey_id: data.id,
      qkey: "main",
      label: newQuestion.trim(),
      qtype: "multi",
      required: true,
      max_choices: null,
      sort_order: 1,
      allow_free_text: false,
    });
    if (qErr) {
      setError(qErr.message);
      return;
    }
    setNewTitle("");
    setNewSlug("");
    setNewQuestion("");
    await loadSurveys();
    setSelectedId(data.id);
    await loadStructure(data.id);
    setNotice("作成しました（初期状態は非公開です。選択肢を用意してから公開してください）");
  }

  async function updateSurvey(patch: Partial<GenericSurvey>) {
    if (!survey) return;
    const supabase = getSupabase();
    if (
      await run(() =>
        supabase.from("surveys").update(patch).eq("id", survey.id)
      )
    ) {
      await loadSurveys();
    }
  }

  async function updateQuestion(patch: Partial<GenericQuestion>) {
    if (!question) return;
    const supabase = getSupabase();
    if (
      await run(() =>
        supabase.from("survey_questions").update(patch).eq("id", question.id)
      )
    ) {
      await refresh();
    }
  }

  const bigCats = useMemo(
    () => categories.filter((c) => c.parent_id == null),
    [categories]
  );
  const smallCatsOf = (bigId: number) =>
    categories.filter((c) => c.parent_id === bigId);
  const optionsOf = (catId: number | null) =>
    options.filter((o) => o.category_id === catId);

  /** 同じ親グループ内で sort_order を入れ替える */
  async function moveCategory(cat: GenericCategory, dir: -1 | 1) {
    const siblings = categories.filter((c) => c.parent_id === cat.parent_id);
    const idx = siblings.findIndex((c) => c.id === cat.id);
    const other = siblings[idx + dir];
    if (!other) return;
    const supabase = getSupabase();
    await run(async () => {
      const r1 = await supabase
        .from("survey_option_categories")
        .update({ sort_order: other.sort_order })
        .eq("id", cat.id);
      if (r1.error) return r1;
      return supabase
        .from("survey_option_categories")
        .update({ sort_order: cat.sort_order })
        .eq("id", other.id);
    });
    await refresh();
  }

  async function moveOption(opt: GenericOption, dir: -1 | 1) {
    const siblings = options.filter((o) => o.category_id === opt.category_id);
    const idx = siblings.findIndex((o) => o.id === opt.id);
    const other = siblings[idx + dir];
    if (!other) return;
    const supabase = getSupabase();
    await run(async () => {
      const r1 = await supabase
        .from("survey_options")
        .update({ sort_order: other.sort_order })
        .eq("id", opt.id);
      if (r1.error) return r1;
      return supabase
        .from("survey_options")
        .update({ sort_order: opt.sort_order })
        .eq("id", other.id);
    });
    await refresh();
  }

  async function addCategory(parentId: number | null, key: string) {
    const label = (addDrafts[key] ?? "").trim();
    if (!label || !question) return;
    const siblings = categories.filter((c) => c.parent_id === parentId);
    const sortOrder =
      siblings.length > 0
        ? Math.max(...siblings.map((c) => c.sort_order)) + 1
        : 1;
    const supabase = getSupabase();
    if (
      await run(() =>
        supabase.from("survey_option_categories").insert({
          question_id: question.id,
          parent_id: parentId,
          label,
          sort_order: sortOrder,
        })
      )
    ) {
      setAddDrafts((d) => ({ ...d, [key]: "" }));
      await refresh();
    }
  }

  async function addOption(catId: number | null, key: string) {
    const label = (addDrafts[key] ?? "").trim();
    if (!label || !question) return;
    const sortOrder =
      options.length > 0
        ? Math.max(...options.map((o) => o.sort_order)) + 1
        : 1;
    const supabase = getSupabase();
    if (
      await run(() =>
        supabase.from("survey_options").insert({
          question_id: question.id,
          category_id: catId,
          label,
          sort_order: sortOrder,
        })
      )
    ) {
      setAddDrafts((d) => ({ ...d, [key]: "" }));
      await refresh();
    }
  }

  async function exportCsv() {
    if (!survey) return;
    const supabase = getSupabase();
    const rankRes = await supabase.rpc("generic_ranking", {
      p_survey_id: survey.id,
      p_level: "option",
    });
    // タイプ別は1000行上限を避けるためタイプごとに取得する
    const byResults = await Promise.all(
      MBTI_TYPES.map((t) =>
        supabase.rpc("generic_by_mbti", {
          p_survey_id: survey.id,
          p_level: "option",
          p_mbti: t,
        })
      )
    );
    // ウィング別も同様にウィングごとに取得する
    const enneaResults = await Promise.all(
      ENNEAGRAM_WINGS.map((w) =>
        supabase.rpc("generic_by_enneagram", {
          p_survey_id: survey.id,
          p_level: "option",
          p_enneagram: w,
        })
      )
    );
    // 信頼度別はスコープ集計の差分から casual / self / official を出す
    const [selfOfficialRes, officialRes] = await Promise.all([
      supabase.rpc("generic_ranking", {
        p_survey_id: survey.id,
        p_level: "option",
        p_reliability_scope: "self_official",
      }),
      supabase.rpc("generic_ranking", {
        p_survey_id: survey.id,
        p_level: "option",
        p_reliability_scope: "official",
      }),
    ]);
    const rankRows = normalizeRankRows(rankRes.data as RankRow[] | null);
    const byRows = byResults.flatMap((r) =>
      normalizeRankRows(r.data as ByMbtiRow[] | null)
    );
    const enneaRows = enneaResults.flatMap((r) =>
      normalizeRankRows(r.data as ByEnneagramRow[] | null)
    );
    const selfOfficialById = new Map(
      normalizeRankRows(selfOfficialRes.data as RankRow[] | null).map((r) => [
        r.item_id,
        r,
      ])
    );
    const officialById = new Map(
      normalizeRankRows(officialRes.data as RankRow[] | null).map((r) => [
        r.item_id,
        r,
      ])
    );
    const catById = new Map(categories.map((c) => [c.id, c]));
    const optById = new Map(options.map((o) => [o.id, o]));
    const pctStr = (votes: number, respondents: number) =>
      respondents > 0
        ? (Math.round((votes / respondents) * 1000) / 10).toFixed(1)
        : "0.0";
    const byKey = new Map<string, ByMbtiRow>();
    for (const r of byRows) byKey.set(`${r.mbti}:${r.item_id}`, r);
    const enneaKey = new Map<string, ByEnneagramRow>();
    for (const r of enneaRows) enneaKey.set(`${r.enneagram}:${r.item_id}`, r);

    const esc = (v: string) => `"${v.replace(/"/g, '""')}"`;
    const header = [
      "大カテゴリ",
      "小カテゴリ",
      "選択肢",
      "選択人数",
      "選択率(%)",
      ...MBTI_TYPES.map((t) => `${t}選択率(%)`),
      ...ENNEAGRAM_WINGS.map((w) => `${w}選択率(%)`),
      "信頼度:ネットで診断したことある程度 選択率(%)",
      "信頼度:自己理解が進んでる 選択率(%)",
      "信頼度:公式セッション受検 選択率(%)",
    ];
    const lines = [header.map(esc).join(",")];
    for (const r of rankRows) {
      const opt = optById.get(r.item_id);
      const cat = opt?.category_id != null ? catById.get(opt.category_id) : null;
      const big =
        cat && cat.parent_id != null ? catById.get(cat.parent_id) : cat;
      const small = cat && cat.parent_id != null ? cat : null;
      // 信頼度別: official はそのまま、self = (self+official) - official、
      // casual = 全体 - (self+official)（信頼度未回答の既存回答は casual に含まれる）
      const so = selfOfficialById.get(r.item_id);
      const off = officialById.get(r.item_id);
      const soVotes = so?.votes ?? 0;
      const soResp = so?.respondents ?? 0;
      const offVotes = off?.votes ?? 0;
      const offResp = off?.respondents ?? 0;
      lines.push(
        [
          big?.label ?? "",
          small?.label ?? "",
          r.label,
          String(r.votes),
          pctStr(r.votes, r.respondents),
          ...MBTI_TYPES.map((t) => {
            const br = byKey.get(`${t}:${r.item_id}`);
            return br ? pctStr(br.votes, br.respondents) : "";
          }),
          ...ENNEAGRAM_WINGS.map((w) => {
            const br = enneaKey.get(`${w}:${r.item_id}`);
            return br ? pctStr(br.votes, br.respondents) : "";
          }),
          pctStr(r.votes - soVotes, r.respondents - soResp),
          pctStr(soVotes - offVotes, soResp - offResp),
          pctStr(offVotes, offResp),
        ]
          .map(esc)
          .join(",")
      );
    }
    const blob = new Blob(["\uFEFF" + lines.join("\n")], {
      type: "text/csv;charset=utf-8",
    });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `${survey.slug}_ranking.csv`;
    a.click();
    URL.revokeObjectURL(url);
  }

  if (loading) return <p>読み込み中…</p>;
  if (!email) {
    return (
      <div>
        <h1>アンケート管理</h1>
        <p className="note">
          管理者アカウントで <Link href="/login">ログイン</Link>{" "}
          してから開いてください。
        </p>
      </div>
    );
  }
  if (!isOwner) {
    return (
      <div>
        <h1>アンケート管理</h1>
        <p className="message error">
          このアカウントは管理者アカウントではないため、管理データは表示されません。
        </p>
      </div>
    );
  }

  const renderOptionRow = (opt: GenericOption) => {
    const supabase = getSupabase();
    const key = `opt-${opt.id}`;
    return (
      <div key={opt.id} className="gs-admin-row" style={{ paddingLeft: 16 }}>
        <input
          type="text"
          value={drafts[key] ?? opt.label}
          onChange={(e) => setDrafts((d) => ({ ...d, [key]: e.target.value }))}
          aria-label="選択肢名"
        />
        <button
          type="button"
          onClick={async () => {
            if (
              await run(() =>
                supabase
                  .from("survey_options")
                  .update({ label: (drafts[key] ?? "").trim() })
                  .eq("id", opt.id)
              )
            )
              await refresh();
          }}
        >
          保存
        </button>
        <button type="button" onClick={() => moveOption(opt, -1)}>
          ↑
        </button>
        <button type="button" onClick={() => moveOption(opt, 1)}>
          ↓
        </button>
        <select
          value={opt.category_id ?? ""}
          aria-label="カテゴリ移動"
          onChange={async (e) => {
            const v = e.target.value ? Number(e.target.value) : null;
            if (
              await run(() =>
                supabase
                  .from("survey_options")
                  .update({ category_id: v })
                  .eq("id", opt.id)
              )
            )
              await refresh();
          }}
        >
          <option value="">（カテゴリなし）</option>
          {bigCats.map((big) => (
            <optgroup key={big.id} label={big.label}>
              <option value={big.id}>{big.label}（直下）</option>
              {smallCatsOf(big.id).map((small) => (
                <option key={small.id} value={small.id}>
                  {small.label}
                </option>
              ))}
            </optgroup>
          ))}
        </select>
        <button
          type="button"
          onClick={async () => {
            if (
              await run(() =>
                supabase
                  .from("survey_options")
                  .update({ is_published: !opt.is_published })
                  .eq("id", opt.id)
              )
            )
              await refresh();
          }}
        >
          {opt.is_published ? "公開中" : "非公開"}
        </button>
        <label>
          <input
            type="checkbox"
            checked={opt.exclusive}
            onChange={async (e) => {
              if (
                await run(() =>
                  supabase
                    .from("survey_options")
                    .update({ exclusive: e.target.checked })
                    .eq("id", opt.id)
                )
              )
                await refresh();
            }}
          />
          排他
        </label>
        <label>
          <input
            type="checkbox"
            checked={opt.is_free_text}
            onChange={async (e) => {
              if (
                await run(() =>
                  supabase
                    .from("survey_options")
                    .update({ is_free_text: e.target.checked })
                    .eq("id", opt.id)
                )
              )
                await refresh();
            }}
          />
          自由記述
        </label>
        <button
          type="button"
          onClick={async () => {
            if (
              !window.confirm(
                `選択肢「${opt.label}」を削除しますか？（過去の回答も消えます。残したい場合は非公開にしてください）`
              )
            )
              return;
            if (
              await run(() =>
                supabase.from("survey_options").delete().eq("id", opt.id)
              )
            )
              await refresh();
          }}
        >
          削除
        </button>
      </div>
    );
  };

  const renderCategoryRow = (cat: GenericCategory, isBig: boolean) => {
    const supabase = getSupabase();
    const key = `cat-${cat.id}`;
    return (
      <div
        key={cat.id}
        className="gs-admin-row"
        style={isBig ? { fontWeight: 700 } : { paddingLeft: 16 }}
      >
        <span>{isBig ? "大" : "小"}</span>
        <input
          type="text"
          value={drafts[key] ?? cat.label}
          onChange={(e) => setDrafts((d) => ({ ...d, [key]: e.target.value }))}
          aria-label="カテゴリ名"
        />
        <button
          type="button"
          onClick={async () => {
            if (
              await run(() =>
                supabase
                  .from("survey_option_categories")
                  .update({ label: (drafts[key] ?? "").trim() })
                  .eq("id", cat.id)
              )
            )
              await refresh();
          }}
        >
          保存
        </button>
        <button type="button" onClick={() => moveCategory(cat, -1)}>
          ↑
        </button>
        <button type="button" onClick={() => moveCategory(cat, 1)}>
          ↓
        </button>
        <button
          type="button"
          onClick={async () => {
            if (
              await run(() =>
                supabase
                  .from("survey_option_categories")
                  .update({ is_published: !cat.is_published })
                  .eq("id", cat.id)
              )
            )
              await refresh();
          }}
        >
          {cat.is_published ? "公開中" : "非公開"}
        </button>
        <button
          type="button"
          onClick={async () => {
            if (
              !window.confirm(
                `カテゴリ「${cat.label}」を削除しますか？（配下の小カテゴリも消え、選択肢はカテゴリなしになります）`
              )
            )
              return;
            if (
              await run(() =>
                supabase
                  .from("survey_option_categories")
                  .delete()
                  .eq("id", cat.id)
              )
            )
              await refresh();
          }}
        >
          削除
        </button>
      </div>
    );
  };

  const renderAddRow = (
    key: string,
    placeholder: string,
    onAdd: () => void
  ) => (
    <div className="gs-admin-row" style={{ paddingLeft: 16 }}>
      <input
        type="text"
        placeholder={placeholder}
        value={addDrafts[key] ?? ""}
        onChange={(e) => setAddDrafts((d) => ({ ...d, [key]: e.target.value }))}
      />
      <button type="button" onClick={onAdd}>
        追加
      </button>
    </div>
  );

  return (
    <div>
      <h1>アンケート管理（汎用）</h1>
      <p className="note">
        <Link href="/admin">← 管理者画面</Link>　ログイン中：{email}
      </p>
      {error && <p className="message error">{error}</p>}
      {notice && <p className="message ok">{notice}</p>}

      <h2>アンケート一覧</h2>
      {surveys.length === 0 && <p className="note">まだありません。</p>}
      <div className="chip-row">
        {surveys.map((s) => (
          <button
            key={s.id}
            type="button"
            className={selectedId === s.id ? "chip selected" : "chip"}
            onClick={async () => {
              setSelectedId(s.id);
              await loadStructure(s.id);
            }}
          >
            {s.title}（{s.status === "open" ? "公開中" : "終了"}）
          </button>
        ))}
      </div>

      <div className="card">
        <strong>新規作成</strong>
        <div className="gs-admin-row">
          <input
            type="text"
            placeholder="タイトル"
            value={newTitle}
            onChange={(e) => setNewTitle(e.target.value)}
          />
          <input
            type="text"
            placeholder="slug（URL用・英数字とハイフン）"
            value={newSlug}
            onChange={(e) => setNewSlug(e.target.value)}
          />
          <input
            type="text"
            placeholder="質問文"
            value={newQuestion}
            onChange={(e) => setNewQuestion(e.target.value)}
          />
          <button type="button" onClick={createSurvey}>
            作成
          </button>
        </div>
      </div>

      {survey && question && (
        <div>
          <h2>基本設定：{survey.title}</h2>
          <div className="card">
            <div className="gs-admin-row">
              <span>タイトル</span>
              <input
                type="text"
                value={drafts["survey-title"] ?? survey.title}
                onChange={(e) =>
                  setDrafts((d) => ({ ...d, "survey-title": e.target.value }))
                }
              />
              <button
                type="button"
                onClick={() =>
                  updateSurvey({
                    title: (drafts["survey-title"] ?? survey.title).trim(),
                  })
                }
              >
                保存
              </button>
            </div>
            <div className="gs-admin-row">
              <span>説明</span>
              <input
                type="text"
                value={drafts["survey-desc"] ?? survey.description ?? ""}
                onChange={(e) =>
                  setDrafts((d) => ({ ...d, "survey-desc": e.target.value }))
                }
              />
              <button
                type="button"
                onClick={() =>
                  updateSurvey({
                    description: drafts["survey-desc"] ?? survey.description ?? "",
                  })
                }
              >
                保存
              </button>
            </div>
            <div className="gs-admin-row">
              <span>質問文</span>
              <input
                type="text"
                value={drafts["question-label"] ?? question.label}
                onChange={(e) =>
                  setDrafts((d) => ({ ...d, "question-label": e.target.value }))
                }
              />
              <button
                type="button"
                onClick={() =>
                  updateQuestion({
                    label: (drafts["question-label"] ?? question.label).trim(),
                  })
                }
              >
                保存
              </button>
            </div>
            <div className="gs-admin-row">
              <span>状態：{survey.status === "open" ? "公開中" : "終了"}</span>
              <button
                type="button"
                onClick={() =>
                  updateSurvey({
                    status: survey.status === "open" ? "closed" : "open",
                  })
                }
              >
                {survey.status === "open" ? "終了する" : "公開する"}
              </button>
              <span>選択方式</span>
              <select
                value={question.qtype}
                onChange={(e) => updateQuestion({ qtype: e.target.value })}
                aria-label="単一/複数選択"
              >
                <option value="multi">複数選択</option>
                <option value="single">単一選択</option>
              </select>
              <span>選択上限（空欄=無制限）</span>
              <input
                type="number"
                min={1}
                style={{ width: 80 }}
                value={
                  drafts["max-choices"] ??
                  (question.max_choices != null
                    ? String(question.max_choices)
                    : "")
                }
                onChange={(e) =>
                  setDrafts((d) => ({ ...d, "max-choices": e.target.value }))
                }
                aria-label="選択上限"
              />
              <button
                type="button"
                onClick={() => {
                  const v = (drafts["max-choices"] ?? "").trim();
                  updateQuestion({
                    max_choices: v === "" ? null : Math.max(1, Number(v)),
                  });
                }}
              >
                保存
              </button>
              <label>
                <input
                  type="checkbox"
                  checked={question.allow_free_text}
                  onChange={(e) =>
                    updateQuestion({ allow_free_text: e.target.checked })
                  }
                />
                自由記述を許可
              </label>
            </div>
            <p className="note">
              回答ページ：
              <Link href={`/survey/${survey.slug}`}>/survey/{survey.slug}</Link>
              　集計：
              <Link href={`/survey/${survey.slug}/results`}>
                /survey/{survey.slug}/results
              </Link>
            </p>
            <p>
              <button
                className="secondary-button"
                type="button"
                onClick={exportCsv}
              >
                集計CSVをダウンロード
              </button>
            </p>
          </div>

          <h2>カテゴリ・選択肢</h2>
          {bigCats.map((big) => (
            <div key={big.id} className="card">
              {renderCategoryRow(big, true)}
              {smallCatsOf(big.id).map((small) => (
                <div key={small.id}>
                  {renderCategoryRow(small, false)}
                  {optionsOf(small.id).map(renderOptionRow)}
                  {renderAddRow(`add-opt-${small.id}`, "選択肢を追加", () =>
                    addOption(small.id, `add-opt-${small.id}`)
                  )}
                </div>
              ))}
              {optionsOf(big.id).map(renderOptionRow)}
              {renderAddRow(`add-opt-${big.id}`, "大カテゴリ直下に選択肢を追加", () =>
                addOption(big.id, `add-opt-${big.id}`)
              )}
              {renderAddRow(`add-small-${big.id}`, "小カテゴリを追加", () =>
                addCategory(big.id, `add-small-${big.id}`)
              )}
            </div>
          ))}
          <div className="card">
            <strong>カテゴリなしの選択肢</strong>
            {optionsOf(null).map(renderOptionRow)}
            {renderAddRow("add-opt-none", "選択肢を追加", () =>
              addOption(null, "add-opt-none")
            )}
          </div>
          <div className="card">
            {renderAddRow("add-big", "大カテゴリを追加", () =>
              addCategory(null, "add-big")
            )}
          </div>

          <h2>自由記述（管理者のみ・{freeTexts.length}件）</h2>
          {freeTexts.length === 0 && <p className="note">まだありません。</p>}
          {freeTexts.map((f, i) => (
            <div key={i} className="card">
              <p className="note">
                {f.mbti}
                {f.created_at &&
                  ` ／ ${new Date(f.created_at).toLocaleString("ja-JP")}`}
              </p>
              <p style={{ whiteSpace: "pre-wrap" }}>{f.text}</p>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
