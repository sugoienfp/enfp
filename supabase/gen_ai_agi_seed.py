#!/usr/bin/env python3
"""aiAgiSurvey.json から survey_ai_agi.sql のシード部分を生成する。

使い方: python3 supabase/gen_ai_agi_seed.py
設問定義（src/lib/aiAgiSurvey.json）を変更したらこれを実行してから
survey_ai_agi.sql をDBに適用すること。
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEF_PATH = os.path.join(ROOT, "src/lib/aiAgiSurvey.json")
SQL_PATH = os.path.join(ROOT, "supabase/survey_ai_agi.sql")


def q(s):
    if s is None:
        return "null"
    return "'" + str(s).replace("'", "''") + "'"


def main():
    d = json.load(open(DEF_PATH, encoding="utf-8"))
    lines = []
    lines.append("-- シード: アンケート本体（aiAgiSurvey.json から生成）")
    lines.append(
        "insert into surveys (slug, title, description, status, version, kind, ends_at)\n"
        f"values ({q(d['slug'])}, {q(d['title'])}, {q(d['description'])},"
        " 'open', 1, 'form', null)\n"
        "on conflict (slug) do update set title = excluded.title,"
        " description = excluded.description, kind = 'form';"
    )
    lines.append("")
    lines.append("-- シード: 設問")
    for i, qu in enumerate(d["questions"], 1):
        label = f"{qu['code']}. {qu['label']}"
        lines.append(
            "insert into survey_questions"
            " (survey_id, qkey, label, qtype, required, max_choices, sort_order,"
            " allow_free_text, description)\n"
            f"select id, {q(qu['key'])}, {q(label)}, {q(qu['type'])},"
            f" {str(qu['required']).lower()}, null, {i},"
            f" {str(qu['type'] == 'text').lower()}, {q(qu.get('description'))}"
            f" from surveys where slug = {q(d['slug'])}\n"
            "on conflict (survey_id, qkey) do update set label = excluded.label,"
            " qtype = excluded.qtype, required = excluded.required,"
            " sort_order = excluded.sort_order,"
            " allow_free_text = excluded.allow_free_text,"
            " description = excluded.description;"
        )
    lines.append("")
    lines.append("-- シード: 選択肢")
    for qu in d["questions"]:
        for i, o in enumerate(qu["options"], 1):
            lines.append(
                "insert into survey_options"
                " (question_id, label, sort_order, okey, exclusive, is_free_text,"
                " is_published)\n"
                f"select qq.id, {q(o['label'])}, {i}, {q(o['key'])},"
                f" {str(bool(o.get('exclusive'))).lower()},"
                f" {str(bool(o.get('freeText'))).lower()}, true\n"
                "from survey_questions qq"
                " join surveys s on s.id = qq.survey_id"
                f" where s.slug = {q(d['slug'])} and qq.qkey = {q(qu['key'])}\n"
                "on conflict (question_id, okey) where okey is not null"
                " do update set label = excluded.label,"
                " sort_order = excluded.sort_order,"
                " exclusive = excluded.exclusive,"
                " is_free_text = excluded.is_free_text,"
                " is_published = true;"
            )

    sql = open(SQL_PATH, encoding="utf-8").read()
    seed = "\n".join(lines)
    new = re.sub(
        r"-- BEGIN GENERATED SEED\n.*?-- END GENERATED SEED",
        "-- BEGIN GENERATED SEED\n" + seed + "\n-- END GENERATED SEED",
        sql,
        flags=re.S,
    )
    assert new != sql or seed in sql
    open(SQL_PATH, "w", encoding="utf-8").write(new)
    print(f"seed generated: {len(d['questions'])} questions, "
          f"{sum(len(x['options']) for x in d['questions'])} options")


if __name__ == "__main__":
    main()
