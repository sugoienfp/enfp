#!/usr/bin/env python3
"""generic_survey_seed.json から冪等なシードSQLを生成し、survey_generic.sql の
マーカー区間（-- BEGIN GENERATED SEED 〜 -- END GENERATED SEED）に書き込む。

使い方: python3 supabase/gen_generic_seed.py
再実行しても重複登録されない（label基準の not exists ＋ フラグ同期update）。
"""
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
SEED_JSON = HERE / "generic_survey_seed.json"
SQL_FILE = HERE / "survey_generic.sql"
BEGIN = "-- BEGIN GENERATED SEED (gen_generic_seed.py)"
END = "-- END GENERATED SEED"

EXPECTED_PER_BIG = [27, 30, 30, 36, 34, 30, 37, 20, 17, 20, 26, 9]


def q(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"


def main() -> int:
    data = json.loads(SEED_JSON.read_text(encoding="utf-8"))
    slug = data["slug"]
    cats = data["categories"]

    # --- カウント検証 ---
    big = len(cats)
    small = sum(len(c["children"]) for c in cats)
    per_big = [sum(len(s["options"]) for s in c["children"]) for c in cats]
    total_opts = sum(per_big)
    labels = [
        o if isinstance(o, str) else o["label"]
        for c in cats
        for s in c["children"]
        for o in s["options"]
    ]
    dupes = sorted({x for x in labels if labels.count(x) > 1})
    print(f"大カテゴリ {big} / 小カテゴリ {small} / 選択肢 {total_opts}")
    print(f"大カテゴリ別選択肢数 {per_big}")
    if dupes:
        print(f"エラー: 選択肢ラベルが重複しています: {dupes}", file=sys.stderr)
        return 1
    if (big, small, total_opts) != (12, 54, 316) or per_big != EXPECTED_PER_BIG:
        print("エラー: 期待カウント（12/54/316）と一致しません", file=sys.stderr)
        return 1

    lines: list[str] = []
    lines.append(f"-- アンケート「{data['title']}」シード（冪等）")
    lines.append(
        "insert into surveys (slug, title, description, status, version, kind, ends_at) values ("
        f"{q(slug)}, {q(data['title'])}, {q(data['description'])}, 'open', 1, 'generic', null)"
    )
    lines.append("on conflict (slug) do update set kind = 'generic';")
    lines.append(
        "insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text)"
    )
    lines.append(
        f"select id, 'main', {q(data['question_label'])}, 'multi', true, null, 1, true "
        f"from surveys where slug = {q(slug)}"
    )
    lines.append("on conflict (survey_id, qkey) do nothing;")
    lines.append("")

    # カテゴリ（大→小）。sort_order は親ごとの連番
    for bi, cat in enumerate(cats, start=1):
        lines.append(
            "insert into survey_option_categories (question_id, parent_id, label, sort_order)"
        )
        lines.append(
            f"select q.id, null, {q(cat['label'])}, {bi} from survey_questions q "
            f"join surveys s on s.id = q.survey_id where s.slug = {q(slug)} and q.qkey = 'main' "
            f"and not exists (select 1 from survey_option_categories c "
            f"where c.question_id = q.id and c.parent_id is null and c.label = {q(cat['label'])});"
        )
        for si, sub in enumerate(cat["children"], start=1):
            lines.append(
                "insert into survey_option_categories (question_id, parent_id, label, sort_order)"
            )
            lines.append(
                f"select q.id, p.id, {q(sub['label'])}, {si} from survey_questions q "
                f"join surveys s on s.id = q.survey_id "
                f"join survey_option_categories p on p.question_id = q.id and p.parent_id is null and p.label = {q(cat['label'])} "
                f"where s.slug = {q(slug)} and q.qkey = 'main' "
                f"and not exists (select 1 from survey_option_categories c "
                f"where c.question_id = q.id and c.parent_id = p.id and c.label = {q(sub['label'])});"
            )
    lines.append("")

    # 選択肢。sort_order は質問内の通し番号
    order = 0
    for cat in cats:
        for sub in cat["children"]:
            for opt in sub["options"]:
                order += 1
                if isinstance(opt, str):
                    label, exclusive, free_text = opt, False, False
                else:
                    label = opt["label"]
                    exclusive = bool(opt.get("exclusive"))
                    free_text = bool(opt.get("is_free_text"))
                lines.append(
                    "insert into survey_options (question_id, category_id, label, sort_order, exclusive, is_free_text)"
                )
                lines.append(
                    f"select q.id, c.id, {q(label)}, {order}, {str(exclusive).lower()}, {str(free_text).lower()} "
                    f"from survey_questions q join surveys s on s.id = q.survey_id "
                    f"join survey_option_categories p on p.question_id = q.id and p.parent_id is null and p.label = {q(cat['label'])} "
                    f"join survey_option_categories c on c.question_id = q.id and c.parent_id = p.id and c.label = {q(sub['label'])} "
                    f"where s.slug = {q(slug)} and q.qkey = 'main' "
                    f"and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = {q(label)});"
                )
                # 既存行がある場合も所属・並び・フラグを同期（冪等）
                lines.append(
                    f"update survey_options o set category_id = c.id, sort_order = {order}, "
                    f"exclusive = {str(exclusive).lower()}, is_free_text = {str(free_text).lower()} "
                    f"from survey_questions q join surveys s on s.id = q.survey_id "
                    f"join survey_option_categories p on p.question_id = q.id and p.parent_id is null and p.label = {q(cat['label'])} "
                    f"join survey_option_categories c on c.question_id = q.id and c.parent_id = p.id and c.label = {q(sub['label'])} "
                    f"where o.question_id = q.id and o.label = {q(label)} and s.slug = {q(slug)} and q.qkey = 'main';"
                )

    block = BEGIN + "\n" + "\n".join(lines) + "\n" + END
    sql = SQL_FILE.read_text(encoding="utf-8")
    pattern = re.compile(re.escape(BEGIN) + r".*?" + re.escape(END), re.S)
    if not pattern.search(sql):
        print(f"エラー: {SQL_FILE.name} にマーカーがありません", file=sys.stderr)
        return 1
    SQL_FILE.write_text(pattern.sub(lambda _: block, sql), encoding="utf-8")
    print(f"{SQL_FILE.name} のシード区間を更新しました（選択肢 {order} 件）")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
