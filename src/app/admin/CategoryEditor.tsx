"use client";

// 管理画面：対象の所属カテゴリー編集（多対多）とカテゴリー追加
import { useEffect, useMemo, useState } from "react";
import { fetchAllRows, getSupabase } from "@/lib/supabase";
import type { Category } from "@/lib/types";

interface SubjectLite {
  id: number;
  name: string;
  category_id: number | null;
}

export default function CategoryEditor() {
  const [categories, setCategories] = useState<Category[]>([]);
  const [subjects, setSubjects] = useState<SubjectLite[]>([]);
  const [links, setLinks] = useState<Map<number, Set<number>>>(new Map());
  const [query, setQuery] = useState("");
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [checked, setChecked] = useState<Set<number>>(new Set());
  const [message, setMessage] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);
  const [newCatName, setNewCatName] = useState("");
  const [newCatParent, setNewCatParent] = useState<string>("");

  async function load() {
    const supabase = getSupabase();
    const [catRes, subs, linkRows] = await Promise.all([
      supabase.from("categories").select("*").order("sort_order"),
      fetchAllRows<SubjectLite>(() =>
        supabase.from("subjects").select("id, name, category_id").order("id")
      ),
      fetchAllRows<{ subject_id: number; category_id: number }>(() =>
        supabase
          .from("subject_categories")
          .select("subject_id, category_id")
          .order("subject_id")
      ),
    ]);
    setCategories((catRes.data ?? []) as Category[]);
    setSubjects(subs);
    const map = new Map<number, Set<number>>();
    for (const l of linkRows) {
      const set = map.get(l.subject_id) ?? new Set<number>();
      set.add(l.category_id);
      map.set(l.subject_id, set);
    }
    setLinks(map);
  }

  useEffect(() => {
    load();
  }, []);

  const candidates = useMemo(() => {
    const q = query.trim();
    if (!q) return [];
    return subjects.filter((s) => s.name.includes(q)).slice(0, 20);
  }, [subjects, query]);

  const selected = subjects.find((s) => s.id === selectedId) ?? null;

  function pick(s: SubjectLite) {
    setSelectedId(s.id);
    setChecked(new Set(links.get(s.id) ?? []));
    setMessage(null);
  }

  async function save() {
    if (!selected) return;
    setSaving(true);
    setMessage(null);
    const supabase = getSupabase();
    const current = links.get(selected.id) ?? new Set<number>();
    const toAdd = [...checked].filter((id) => !current.has(id));
    const toRemove = [...current].filter((id) => !checked.has(id));
    let err: string | null = null;
    if (toRemove.length > 0) {
      const { error } = await supabase
        .from("subject_categories")
        .delete()
        .eq("subject_id", selected.id)
        .in("category_id", toRemove);
      if (error) err = error.message;
    }
    if (!err && toAdd.length > 0) {
      const { error } = await supabase.from("subject_categories").insert(
        toAdd.map((category_id) => ({ subject_id: selected.id, category_id }))
      );
      if (error) err = error.message;
    }
    // 主カテゴリーは選択中の先頭（並び順）に合わせる
    if (!err && checked.size > 0) {
      const primary = categories.find((c) => checked.has(c.id));
      if (primary && primary.id !== selected.category_id) {
        const { error } = await supabase
          .from("subjects")
          .update({ category_id: primary.id })
          .eq("id", selected.id);
        if (error) err = error.message;
      }
    }
    setSaving(false);
    if (err) {
      setMessage(`保存に失敗しました：${err}`);
    } else {
      setMessage(`「${selected.name}」の所属カテゴリーを保存しました。`);
      await load();
    }
  }

  async function addCategory() {
    const name = newCatName.trim();
    if (!name) return;
    const supabase = getSupabase();
    const parentId = newCatParent ? Number(newCatParent) : null;
    const siblings = categories.filter((c) => c.parent_id === parentId);
    const sortOrder =
      siblings.length > 0
        ? Math.max(...siblings.map((c) => c.sort_order)) + 1
        : 1;
    const { error } = await supabase.from("categories").insert({
      name,
      sort_order: sortOrder,
      parent_id: parentId,
    });
    if (error) {
      setMessage(`カテゴリー追加に失敗しました：${error.message}`);
    } else {
      setMessage(`カテゴリー「${name}」を追加しました。`);
      setNewCatName("");
      setNewCatParent("");
      await load();
    }
  }

  const topCategories = categories.filter((c) => !c.parent_id);

  function renderCheckbox(c: Category, depth: number) {
    return (
      <label
        key={c.id}
        className="checkbox"
        style={depth > 0 ? { marginLeft: depth * 24 } : undefined}
      >
        <input
          type="checkbox"
          checked={checked.has(c.id)}
          onChange={(e) => {
            const next = new Set(checked);
            if (e.target.checked) next.add(c.id);
            else next.delete(c.id);
            setChecked(next);
          }}
        />
        {c.name}
      </label>
    );
  }

  function renderTree(c: Category, depth: number): React.ReactNode {
    return (
      <div key={c.id}>
        {renderCheckbox(c, depth)}
        {categories
          .filter((x) => x.parent_id === c.id)
          .map((x) => renderTree(x, depth + 1))}
      </div>
    );
  }

  // 親カテゴリー選択肢用に、階層パス付きで全カテゴリーを並べる
  function categoryOptions(): { id: number; label: string }[] {
    const out: { id: number; label: string }[] = [];
    const walk = (c: Category, prefix: string) => {
      const label = prefix ? `${prefix} ＞ ${c.name}` : c.name;
      out.push({ id: c.id, label });
      categories
        .filter((x) => x.parent_id === c.id)
        .forEach((x) => walk(x, label));
    };
    topCategories.forEach((c) => walk(c, ""));
    return out;
  }

  return (
    <div>
      <h2>対象のカテゴリー編集</h2>
      <div className="card">
        <label htmlFor="cat-editor-query">対象名で検索</label>
        <input
          id="cat-editor-query"
          type="text"
          placeholder="例：京浜東北線"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
        />
        {candidates.length > 0 && (
          <div className="chip-row">
            {candidates.map((s) => (
              <button
                key={s.id}
                className={selectedId === s.id ? "chip selected" : "chip"}
                onClick={() => pick(s)}
              >
                {s.name}
              </button>
            ))}
          </div>
        )}
        {selected && (
          <div>
            <p className="note">
              「{selected.name}」の所属カテゴリー（複数選択可）
            </p>
            {topCategories.map((c) => renderTree(c, 0))}
            <button onClick={save} disabled={saving}>
              {saving ? "保存中…" : "保存する"}
            </button>
          </div>
        )}
        {message && <p className="note">{message}</p>}
      </div>

      <div className="card">
        <label htmlFor="new-cat-name">新しいカテゴリー名</label>
        <input
          id="new-cat-name"
          type="text"
          placeholder="例：大阪の路線"
          value={newCatName}
          onChange={(e) => setNewCatName(e.target.value)}
        />
        <label htmlFor="new-cat-parent">親カテゴリー（任意）</label>
        <select
          id="new-cat-parent"
          value={newCatParent}
          onChange={(e) => setNewCatParent(e.target.value)}
        >
          <option value="">なし（トップ階層）</option>
          {categoryOptions().map((o) => (
            <option key={o.id} value={o.id}>
              {o.label}
            </option>
          ))}
        </select>
        <button onClick={addCategory} disabled={!newCatName.trim()}>
          カテゴリーを追加
        </button>
      </div>
    </div>
  );
}
