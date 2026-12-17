#!/usr/bin/env python3
"""CSV（名前,MBTI,ウィング,カテゴリ|カテゴリ）から対象を一括登録するSQLを生成する。

使い方: python3 import_subjects.py <csvファイル> <出力sql> [親カテゴリ名]
- カテゴリ欄は「|」区切りで複数カテゴリに対応（多対多）。
- 親カテゴリ名を指定すると、CSV内のカテゴリはその子カテゴリとして作られる。
- 既存の対象（同名）は新規作成せず、カテゴリ追加のみ。暫定票も既存なら追加しない。
"""
import sys

def main() -> None:
    csv_path, out_path = sys.argv[1], sys.argv[2]
    parent = sys.argv[3] if len(sys.argv) > 3 else None
    rows = []
    for line in open(csv_path, encoding="utf-8"):
        line = line.strip()
        if not line:
            continue
        parts = line.split(",")
        assert len(parts) == 4, f"bad line: {line}"
        rows.append(parts)
    # 同名の行はカテゴリを統合する（タイプが一致していることが前提）
    merged: dict[str, list[str]] = {}
    for name, mbti, wing, cats in rows:
        if name in merged:
            prev = merged[name]
            assert prev[1] == mbti and prev[2] == wing, f"type mismatch: {name}"
            for c in cats.split("|"):
                if c not in prev[3].split("|"):
                    prev[3] += "|" + c
        else:
            merged[name] = [name, mbti, wing, cats]
    rows = list(merged.values())
    # カテゴリは出現順
    cats: list[str] = []
    for r in rows:
        for c in r[3].split("|"):
            if c not in cats:
                cats.append(c)
    values = ",\n    ".join(
        f"('{n}','{m}','{w}','{c}')" for n, m, w, c in rows
    )
    cat_values = ", ".join(f"('{c}')" for c in cats)
    if parent:
        cat_sql = f"""
insert into categories (name, sort_order)
select '{parent}', coalesce((select max(sort_order) from categories where parent_id is null), 0) + 1
where not exists (select 1 from categories where name = '{parent}');

insert into categories (name, sort_order, parent_id)
select v.name,
       coalesce((select max(sort_order) from categories
                 where parent_id = (select id from categories where name = '{parent}')), 0)
       + row_number() over (),
       (select id from categories where name = '{parent}')
from (values {cat_values}) as v(name)
where not exists (select 1 from categories c where c.name = v.name);
"""
    else:
        cat_sql = f"""
insert into categories (name, sort_order)
select v.name,
       coalesce((select max(sort_order) from categories where parent_id is null), 0)
       + row_number() over ()
from (values {cat_values}) as v(name)
where not exists (select 1 from categories c where c.name = v.name);
"""
    sql = f"""-- CSV一括登録（{csv_path}、{len(rows)}件）
{cat_sql}
with data(name, mbti, wing, cats) as (values
    {values}
)
insert into subjects (name, category_id, tags, provisional_mbti, provisional_wing, is_provisional)
select d.name,
       (select id from categories where name = split_part(d.cats, '|', 1)),
       string_to_array(d.cats, '|'),
       d.mbti, d.wing, true
from data d
where not exists (select 1 from subjects s where s.name = d.name);

with data(name, mbti, wing, cats) as (values
    {values}
)
insert into subject_categories (subject_id, category_id)
select s.id, c.id
from data d
join subjects s on s.name = d.name
join categories c on c.name = any(string_to_array(d.cats, '|'))
on conflict do nothing;

with data(name, mbti, wing, cats) as (values
    {values}
),
subs as (select s.id, d.mbti, d.wing from data d join subjects s on s.name = d.name)
insert into votes_mbti_axis (subject_id, axis, choice, is_provisional)
select subs.id, ax.axis, substring(subs.mbti from ax.pos for 1), true
from subs, (values ('IE',1),('NS',2),('FT',3),('JP',4)) as ax(axis, pos)
where not exists (
  select 1 from votes_mbti_axis v
  where v.subject_id = subs.id and v.axis = ax.axis and v.is_provisional
);

with data(name, mbti, wing, cats) as (values
    {values}
),
subs as (select s.id, d.mbti, d.wing from data d join subjects s on s.name = d.name)
insert into votes_wing (subject_id, wing, is_provisional)
select subs.id, subs.wing, true
from subs
where not exists (
  select 1 from votes_wing v
  where v.subject_id = subs.id and v.is_provisional
);

select
  (select count(*) from subjects) as total_subjects,
  (select count(*) from subject_categories) as total_links;
"""
    open(out_path, "w", encoding="utf-8").write(sql)
    print(f"{len(rows)} rows, categories={cats} -> {out_path}")

if __name__ == "__main__":
    main()
