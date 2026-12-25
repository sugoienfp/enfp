#!/usr/bin/env python3
"""countrySurvey.json から survey_country.sql を生成する。"""
import json, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
d = json.loads((root/"src/lib/countrySurvey.json").read_text())
def q(s): return "'" + s.replace("'", "''") + "'"
MBTI = ["INTJ","INTP","ENTJ","ENTP","INFJ","INFP","ENFJ","ENFP","ISTJ","ISFJ","ESTJ","ESFJ","ISTP","ISFP","ESTP","ESFP"]
out = []
out.append("""-- 日本以外で生活するならどこに住みたい？（2026-12-25追加）
-- slug='doko-ni-sumitai', kind='country'。既存テーブルを再利用し、既存アンケートは変更しない。
-- 設問・選択肢の正本は src/lib/countrySurvey.json（supabase/gen_country_seed.py で生成）。
alter table surveys drop constraint if exists surveys_kind_check;
alter table surveys add constraint surveys_kind_check
  check (kind in ('classic', 'generic', 'matrix', 'form', 'country'));
""")
out.append(f"""insert into surveys (slug, title, description, status, version, kind, ends_at)
values ({q(d['slug'])}, {q(d['title'])}, {q(d['description'])}, 'open', 1, 'country', null)
on conflict (slug) do update set title = excluded.title, description = excluded.description, kind = 'country';
""")
questions = [
 ("mbti","あなたのMBTIを教えてください","single","true",1),
 ("self_understanding","MBTIの自己理解度を教えてください","single","true",2),
 ("country1","日本以外で生活するとしたら、どの国・地域に住みたいですか？（第1希望）","single","true",3),
 ("country2","第2希望の国・地域はどこですか？","single","false",4),
 ("country3","第3希望の国・地域はどこですか？","single","false",5),
 ("environment","希望する居住環境を教えてください（複数選択可）","multi","false",6),
 ("city_text","具体的に住みたい都市・地域があれば教えてください。","text","false",7),
 ("reasons","その国・地域を希望する理由は何ですか？（複数選択可）","multi","false",8),
 ("reason_text","理由を自由に記述してください。","text","false",9),
]
for qkey,label,qtype,req,order in questions:
    out.append(f"""insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, {q(qkey)}, {q(label)}, {q(qtype)}, {req}, null, {order}, false, null from surveys where slug = {q(d['slug'])}
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;
""")

def option(qkey,label,okey,order,category=None,free=False):
    cat = "null"
    if category:
        cat = f"(select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug={q(d['slug'])} and qq.qkey={q(qkey)} and c.label={q(category)})"
    out.append(f"""insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, {q(label)}, {order}, {q(okey)}, {cat}, true, false, {str(free).lower()}
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug={q(d['slug'])} and qq.qkey={q(qkey)}
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;
""")

for i,t in enumerate(MBTI): option("mbti",t,t,i+1)
for i,o in enumerate(d["selfUnderstanding"]): option("self_understanding",o["label"],o["okey"],i+1)
# country categories + options for country1..3
for qkey in ["country1","country2","country3"]:
    for i,r in enumerate(d["regions"]+[ {"label":"その他"} ]):
        out.append(f"""insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, {q(r['label'])}, {i+1}, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug={q(d['slug'])} and qq.qkey={q(qkey)}
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label={q(r['label'])} and c.parent_id is null);
""")
    order=0
    for r in d["regions"]:
        for c in r["countries"]:
            order+=1; option(qkey,c["label"],c["okey"],order,category=r["label"])
    option(qkey,"その他（自由記述）","other",order+1,category="その他",free=True)
for i,label in enumerate(d["environment"]): option("environment",label,f"env{i+1}",i+1)
for i,label in enumerate(d["reasons"]):
    option("reasons",label,"other" if label.startswith("その他") else f"reason{i+1}",i+1,free=label.startswith("その他"))
(root/"supabase/survey_country_seed.sql").write_text("\n".join(out))
print("seed lines", len(out))
