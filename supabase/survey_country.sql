-- 日本以外で生活するならどこに住みたい？（2026-12-25追加）
-- slug='doko-ni-sumitai', kind='country'。既存テーブルを再利用し、既存アンケートは変更しない。
-- 設問・選択肢の正本は src/lib/countrySurvey.json（supabase/gen_country_seed.py で生成）。
alter table surveys drop constraint if exists surveys_kind_check;
alter table surveys add constraint surveys_kind_check
  check (kind in ('classic', 'generic', 'matrix', 'form', 'country'));

insert into surveys (slug, title, description, status, version, kind, ends_at)
values ('doko-ni-sumitai', '日本以外で生活するならどこに住みたい？', '日本以外で生活するとしたら、どの国・地域に住みたいですか？MBTIタイプ別に希望国・居住環境・理由を集計します。', 'open', 1, 'country', null)
on conflict (slug) do update set title = excluded.title, description = excluded.description, kind = 'country';

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'mbti', 'あなたのMBTIを教えてください', 'single', true, null, 1, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'self_understanding', 'MBTIの自己理解度を教えてください', 'single', true, null, 2, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'country1', '日本以外で生活するとしたら、どの国・地域に住みたいですか？（第1希望）', 'single', true, null, 3, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'country2', '第2希望の国・地域はどこですか？', 'single', false, null, 4, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'country3', '第3希望の国・地域はどこですか？', 'single', false, null, 5, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'environment', '希望する居住環境を教えてください（複数選択可）', 'multi', false, null, 6, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'city_text', '具体的に住みたい都市・地域があれば教えてください。', 'text', false, null, 7, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'reasons', 'その国・地域を希望する理由は何ですか？（複数選択可）', 'multi', false, null, 8, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'reason_text', '理由を自由に記述してください。', 'text', false, null, 9, false, null from surveys where slug = 'doko-ni-sumitai'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'INTJ', 1, 'INTJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'INTP', 2, 'INTP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ENTJ', 3, 'ENTJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ENTP', 4, 'ENTP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'INFJ', 5, 'INFJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'INFP', 6, 'INFP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ENFJ', 7, 'ENFJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ENFP', 8, 'ENFP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ISTJ', 9, 'ISTJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ISFJ', 10, 'ISFJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ESTJ', 11, 'ESTJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ESFJ', 12, 'ESFJ', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ISTP', 13, 'ISTP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ISFP', 14, 'ISFP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ESTP', 15, 'ESTP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ESFP', 16, 'ESFP', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='mbti'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ネット診断を受けたことがある程度', 1, 'casual', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='self_understanding'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '自己理解が深まっている（あくまで自己認識で構いません）', 2, 'self', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='self_understanding'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'MBTI®︎の公式セッションを受けたことがある', 3, 'official', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='self_understanding'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東アジア', 1, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東南アジア', 2, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東南アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南アジア', 3, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中央アジア', 4, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中央アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中東', 5, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中東' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '北ヨーロッパ', 6, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='北ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '西ヨーロッパ', 7, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='西ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南ヨーロッパ', 8, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東ヨーロッパ', 9, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '北アメリカ', 10, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='北アメリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中央アメリカ・カリブ海', 11, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中央アメリカ・カリブ海' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南アメリカ', 12, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南アメリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'アフリカ', 13, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='アフリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'オセアニア', 14, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='オセアニア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'その他', 15, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country1'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='その他' and c.parent_id is null);

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '中国', 1, 'china', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '台湾', 2, 'taiwan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '香港', 3, 'hong-kong', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マカオ', 4, 'macau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '韓国', 5, 'south-korea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北朝鮮', 6, 'north-korea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モンゴル', 7, 'mongolia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'インドネシア', 8, 'indonesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カンボジア', 9, 'cambodia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シンガポール', 10, 'singapore', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タイ', 11, 'thailand', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '東ティモール', 12, 'timor-leste', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィリピン', 13, 'philippines', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルネイ', 14, 'brunei', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベトナム', 15, 'vietnam', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マレーシア', 16, 'malaysia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ミャンマー', 17, 'myanmar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ラオス', 18, 'laos', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アフガニスタン', 19, 'afghanistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'インド', 20, 'india', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スリランカ', 21, 'sri-lanka', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ネパール', 22, 'nepal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パキスタン', 23, 'pakistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バングラデシュ', 24, 'bangladesh', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブータン', 25, 'bhutan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モルディブ', 26, 'maldives', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウズベキスタン', 27, 'uzbekistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カザフスタン', 28, 'kazakhstan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キルギス', 29, 'kyrgyzstan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タジキスタン', 30, 'tajikistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トルクメニスタン', 31, 'turkmenistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アラブ首長国連邦', 32, 'uae', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イエメン', 33, 'yemen', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イスラエル', 34, 'israel', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イラク', 35, 'iraq', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イラン', 36, 'iran', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オマーン', 37, 'oman', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カタール', 38, 'qatar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キプロス', 39, 'cyprus', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クウェート', 40, 'kuwait', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サウジアラビア', 41, 'saudi-arabia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シリア', 42, 'syria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トルコ', 43, 'turkey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バーレーン', 44, 'bahrain', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パレスチナ', 45, 'palestine', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ヨルダン', 46, 'jordan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レバノン', 47, 'lebanon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アイスランド', 48, 'iceland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アイルランド', 49, 'ireland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イギリス', 50, 'united-kingdom', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エストニア', 51, 'estonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーランド諸島', 52, 'aland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガーンジー', 53, 'guernsey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジャージー', 54, 'jersey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スヴァールバル', 55, 'svalbard', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スウェーデン', 56, 'sweden', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'デンマーク', 57, 'denmark', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ノルウェー', 58, 'norway', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フェロー諸島', 59, 'faroe-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィンランド', 60, 'finland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マン島', 61, 'isle-of-man', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ラトビア', 62, 'latvia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リトアニア', 63, 'lithuania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーストリア', 64, 'austria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オランダ', 65, 'netherlands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スイス', 66, 'switzerland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドイツ', 67, 'germany', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス', 68, 'france', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベルギー', 69, 'belgium', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モナコ', 70, 'monaco', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リヒテンシュタイン', 71, 'liechtenstein', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルクセンブルク', 72, 'luxembourg', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルバニア', 73, 'albania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンドラ', 74, 'andorra', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イタリア', 75, 'italy', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギリシャ', 76, 'greece', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北マケドニア', 77, 'north-macedonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クロアチア', 78, 'croatia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サンマリノ', 79, 'san-marino', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジブラルタル', 80, 'gibraltar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スペイン', 81, 'spain', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スロベニア', 82, 'slovenia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セルビア', 83, 'serbia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バチカン', 84, 'vatican', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボスニア・ヘルツェゴビナ', 85, 'bosnia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ポルトガル', 86, 'portugal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マルタ', 87, 'malta', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モンテネグロ', 88, 'montenegro', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウクライナ', 89, 'ukraine', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スロバキア', 90, 'slovakia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チェコ', 91, 'czechia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ハンガリー', 92, 'hungary', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルガリア', 93, 'bulgaria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベラルーシ', 94, 'belarus', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ポーランド', 95, 'poland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モルドバ', 96, 'moldova', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ロシア', 97, 'russia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルーマニア', 98, 'romania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アメリカ', 99, 'usa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カナダ', 100, 'canada', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グリーンランド', 101, 'greenland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サンピエール島・ミクロン島', 102, 'saint-pierre-miquelon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バミューダ', 103, 'bermuda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンギラ', 104, 'anguilla', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンティグア・バーブーダ', 105, 'antigua-barbuda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルバ', 106, 'aruba', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '英領バージン諸島', 107, 'british-virgin-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エルサルバドル', 108, 'el-salvador', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キューバ', 109, 'cuba', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キュラソー', 110, 'curacao', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアドループ', 111, 'guadeloupe', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアテマラ', 112, 'guatemala', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グレナダ', 113, 'grenada', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ケイマン諸島', 114, 'cayman-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コスタリカ', 115, 'costa-rica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジャマイカ', 116, 'jamaica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サン・バルテルミー', 117, 'saint-barthelemy', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サン・マルタン', 118, 'saint-martin', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シント・マールテン', 119, 'sint-maarten', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントクリストファー・ネイビス', 120, 'saint-kitts-nevis', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントビンセント・グレナディーン', 121, 'saint-vincent', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントルシア', 122, 'saint-lucia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タークス・カイコス諸島', 123, 'turks-caicos', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドミニカ共和国', 124, 'dominican-republic', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドミニカ国', 125, 'dominica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トリニダード・トバゴ', 126, 'trinidad-tobago', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニカラグア', 127, 'nicaragua', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ハイチ', 128, 'haiti', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パナマ', 129, 'panama', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バハマ', 130, 'bahamas', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バルバドス', 131, 'barbados', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'プエルトリコ', 132, 'puerto-rico', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベリーズ', 133, 'belize', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボネール島', 134, 'bonaire', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ホンジュラス', 135, 'honduras', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マルティニーク', 136, 'martinique', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '米領バージン諸島', 137, 'us-virgin-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'メキシコ', 138, 'mexico', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モントセラート', 139, 'montserrat', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルゼンチン', 140, 'argentina', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウルグアイ', 141, 'uruguay', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エクアドル', 142, 'ecuador', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガイアナ', 143, 'guyana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コロンビア', 144, 'colombia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スリナム', 145, 'suriname', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チリ', 146, 'chile', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パラグアイ', 147, 'paraguay', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブラジル', 148, 'brazil', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス領ギアナ', 149, 'french-guiana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フォークランド諸島', 150, 'falkland-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベネズエラ', 151, 'venezuela', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ペルー', 152, 'peru', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボリビア', 153, 'bolivia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルジェリア', 154, 'algeria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンゴラ', 155, 'angola', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウガンダ', 156, 'uganda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エジプト', 157, 'egypt', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エスワティニ', 158, 'eswatini', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エチオピア', 159, 'ethiopia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エリトリア', 160, 'eritrea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガーナ', 161, 'ghana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カーボベルデ', 162, 'cabo-verde', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガボン', 163, 'gabon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カメルーン', 164, 'cameroon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガンビア', 165, 'gambia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギニア', 166, 'guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギニアビサウ', 167, 'guinea-bissau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ケニア', 168, 'kenya', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コートジボワール', 169, 'cote-divoire', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コモロ', 170, 'comoros', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コンゴ共和国', 171, 'congo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コンゴ民主共和国', 172, 'dr-congo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サントメ・プリンシペ', 173, 'sao-tome', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ザンビア', 174, 'zambia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シエラレオネ', 175, 'sierra-leone', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジブチ', 176, 'djibouti', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジンバブエ', 177, 'zimbabwe', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スーダン', 178, 'sudan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セーシェル', 179, 'seychelles', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '赤道ギニア', 180, 'equatorial-guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セネガル', 181, 'senegal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントヘレナ', 182, 'saint-helena', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ソマリア', 183, 'somalia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タンザニア', 184, 'tanzania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チャド', 185, 'chad', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '中央アフリカ', 186, 'central-african-republic', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チュニジア', 187, 'tunisia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トーゴ', 188, 'togo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナイジェリア', 189, 'nigeria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナミビア', 190, 'namibia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '西サハラ', 191, 'western-sahara', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニジェール', 192, 'niger', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルキナファソ', 193, 'burkina-faso', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルンジ', 194, 'burundi', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベナン', 195, 'benin', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボツワナ', 196, 'botswana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マダガスカル', 197, 'madagascar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マヨット', 198, 'mayotte', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マラウイ', 199, 'malawi', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マリ', 200, 'mali', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '南アフリカ', 201, 'south-africa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '南スーダン', 202, 'south-sudan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モザンビーク', 203, 'mozambique', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モーリシャス', 204, 'mauritius', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モーリタニア', 205, 'mauritania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モロッコ', 206, 'morocco', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リビア', 207, 'libya', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リベリア', 208, 'liberia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルワンダ', 209, 'rwanda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レソト', 210, 'lesotho', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レユニオン', 211, 'reunion', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウォリス・フツナ', 212, 'wallis-futuna', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーストラリア', 213, 'australia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キリバス', 214, 'kiribati', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアム', 215, 'guam', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クック諸島', 216, 'cook-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クリスマス島', 217, 'christmas-island', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ココス諸島', 218, 'cocos-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サモア', 219, 'samoa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ソロモン諸島', 220, 'solomon-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ツバル', 221, 'tuvalu', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トケラウ', 222, 'tokelau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トンガ', 223, 'tonga', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナウル', 224, 'nauru', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニウエ', 225, 'niue', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニューカレドニア', 226, 'new-caledonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニュージーランド', 227, 'new-zealand', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ノーフォーク島', 228, 'norfolk-island', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バヌアツ', 229, 'vanuatu', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パプアニューギニア', 230, 'papua-new-guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パラオ', 231, 'palau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ピトケアン諸島', 232, 'pitcairn', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィジー', 233, 'fiji', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス領ポリネシア', 234, 'french-polynesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北マリアナ諸島', 235, 'northern-mariana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マーシャル諸島', 236, 'marshall-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ミクロネシア連邦', 237, 'micronesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '米領サモア', 238, 'american-samoa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'その他（自由記述）', 239, 'other', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1' and c.label='その他'), true, false, true
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country1'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東アジア', 1, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東南アジア', 2, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東南アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南アジア', 3, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中央アジア', 4, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中央アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中東', 5, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中東' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '北ヨーロッパ', 6, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='北ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '西ヨーロッパ', 7, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='西ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南ヨーロッパ', 8, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東ヨーロッパ', 9, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '北アメリカ', 10, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='北アメリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中央アメリカ・カリブ海', 11, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中央アメリカ・カリブ海' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南アメリカ', 12, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南アメリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'アフリカ', 13, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='アフリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'オセアニア', 14, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='オセアニア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'その他', 15, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country2'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='その他' and c.parent_id is null);

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '中国', 1, 'china', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '台湾', 2, 'taiwan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '香港', 3, 'hong-kong', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マカオ', 4, 'macau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '韓国', 5, 'south-korea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北朝鮮', 6, 'north-korea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モンゴル', 7, 'mongolia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'インドネシア', 8, 'indonesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カンボジア', 9, 'cambodia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シンガポール', 10, 'singapore', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タイ', 11, 'thailand', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '東ティモール', 12, 'timor-leste', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィリピン', 13, 'philippines', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルネイ', 14, 'brunei', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベトナム', 15, 'vietnam', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マレーシア', 16, 'malaysia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ミャンマー', 17, 'myanmar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ラオス', 18, 'laos', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アフガニスタン', 19, 'afghanistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'インド', 20, 'india', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スリランカ', 21, 'sri-lanka', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ネパール', 22, 'nepal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パキスタン', 23, 'pakistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バングラデシュ', 24, 'bangladesh', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブータン', 25, 'bhutan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モルディブ', 26, 'maldives', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウズベキスタン', 27, 'uzbekistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カザフスタン', 28, 'kazakhstan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キルギス', 29, 'kyrgyzstan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タジキスタン', 30, 'tajikistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トルクメニスタン', 31, 'turkmenistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アラブ首長国連邦', 32, 'uae', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イエメン', 33, 'yemen', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イスラエル', 34, 'israel', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イラク', 35, 'iraq', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イラン', 36, 'iran', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オマーン', 37, 'oman', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カタール', 38, 'qatar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キプロス', 39, 'cyprus', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クウェート', 40, 'kuwait', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サウジアラビア', 41, 'saudi-arabia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シリア', 42, 'syria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トルコ', 43, 'turkey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バーレーン', 44, 'bahrain', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パレスチナ', 45, 'palestine', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ヨルダン', 46, 'jordan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レバノン', 47, 'lebanon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アイスランド', 48, 'iceland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アイルランド', 49, 'ireland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イギリス', 50, 'united-kingdom', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エストニア', 51, 'estonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーランド諸島', 52, 'aland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガーンジー', 53, 'guernsey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジャージー', 54, 'jersey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スヴァールバル', 55, 'svalbard', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スウェーデン', 56, 'sweden', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'デンマーク', 57, 'denmark', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ノルウェー', 58, 'norway', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フェロー諸島', 59, 'faroe-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィンランド', 60, 'finland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マン島', 61, 'isle-of-man', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ラトビア', 62, 'latvia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リトアニア', 63, 'lithuania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーストリア', 64, 'austria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オランダ', 65, 'netherlands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スイス', 66, 'switzerland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドイツ', 67, 'germany', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス', 68, 'france', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベルギー', 69, 'belgium', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モナコ', 70, 'monaco', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リヒテンシュタイン', 71, 'liechtenstein', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルクセンブルク', 72, 'luxembourg', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルバニア', 73, 'albania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンドラ', 74, 'andorra', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イタリア', 75, 'italy', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギリシャ', 76, 'greece', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北マケドニア', 77, 'north-macedonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クロアチア', 78, 'croatia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サンマリノ', 79, 'san-marino', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジブラルタル', 80, 'gibraltar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スペイン', 81, 'spain', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スロベニア', 82, 'slovenia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セルビア', 83, 'serbia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バチカン', 84, 'vatican', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボスニア・ヘルツェゴビナ', 85, 'bosnia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ポルトガル', 86, 'portugal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マルタ', 87, 'malta', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モンテネグロ', 88, 'montenegro', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウクライナ', 89, 'ukraine', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スロバキア', 90, 'slovakia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チェコ', 91, 'czechia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ハンガリー', 92, 'hungary', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルガリア', 93, 'bulgaria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベラルーシ', 94, 'belarus', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ポーランド', 95, 'poland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モルドバ', 96, 'moldova', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ロシア', 97, 'russia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルーマニア', 98, 'romania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アメリカ', 99, 'usa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カナダ', 100, 'canada', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グリーンランド', 101, 'greenland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サンピエール島・ミクロン島', 102, 'saint-pierre-miquelon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バミューダ', 103, 'bermuda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンギラ', 104, 'anguilla', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンティグア・バーブーダ', 105, 'antigua-barbuda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルバ', 106, 'aruba', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '英領バージン諸島', 107, 'british-virgin-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エルサルバドル', 108, 'el-salvador', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キューバ', 109, 'cuba', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キュラソー', 110, 'curacao', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアドループ', 111, 'guadeloupe', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアテマラ', 112, 'guatemala', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グレナダ', 113, 'grenada', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ケイマン諸島', 114, 'cayman-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コスタリカ', 115, 'costa-rica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジャマイカ', 116, 'jamaica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サン・バルテルミー', 117, 'saint-barthelemy', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サン・マルタン', 118, 'saint-martin', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シント・マールテン', 119, 'sint-maarten', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントクリストファー・ネイビス', 120, 'saint-kitts-nevis', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントビンセント・グレナディーン', 121, 'saint-vincent', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントルシア', 122, 'saint-lucia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タークス・カイコス諸島', 123, 'turks-caicos', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドミニカ共和国', 124, 'dominican-republic', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドミニカ国', 125, 'dominica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トリニダード・トバゴ', 126, 'trinidad-tobago', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニカラグア', 127, 'nicaragua', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ハイチ', 128, 'haiti', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パナマ', 129, 'panama', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バハマ', 130, 'bahamas', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バルバドス', 131, 'barbados', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'プエルトリコ', 132, 'puerto-rico', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベリーズ', 133, 'belize', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボネール島', 134, 'bonaire', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ホンジュラス', 135, 'honduras', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マルティニーク', 136, 'martinique', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '米領バージン諸島', 137, 'us-virgin-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'メキシコ', 138, 'mexico', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モントセラート', 139, 'montserrat', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルゼンチン', 140, 'argentina', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウルグアイ', 141, 'uruguay', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エクアドル', 142, 'ecuador', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガイアナ', 143, 'guyana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コロンビア', 144, 'colombia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スリナム', 145, 'suriname', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チリ', 146, 'chile', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パラグアイ', 147, 'paraguay', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブラジル', 148, 'brazil', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス領ギアナ', 149, 'french-guiana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フォークランド諸島', 150, 'falkland-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベネズエラ', 151, 'venezuela', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ペルー', 152, 'peru', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボリビア', 153, 'bolivia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルジェリア', 154, 'algeria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンゴラ', 155, 'angola', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウガンダ', 156, 'uganda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エジプト', 157, 'egypt', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エスワティニ', 158, 'eswatini', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エチオピア', 159, 'ethiopia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エリトリア', 160, 'eritrea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガーナ', 161, 'ghana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カーボベルデ', 162, 'cabo-verde', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガボン', 163, 'gabon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カメルーン', 164, 'cameroon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガンビア', 165, 'gambia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギニア', 166, 'guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギニアビサウ', 167, 'guinea-bissau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ケニア', 168, 'kenya', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コートジボワール', 169, 'cote-divoire', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コモロ', 170, 'comoros', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コンゴ共和国', 171, 'congo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コンゴ民主共和国', 172, 'dr-congo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サントメ・プリンシペ', 173, 'sao-tome', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ザンビア', 174, 'zambia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シエラレオネ', 175, 'sierra-leone', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジブチ', 176, 'djibouti', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジンバブエ', 177, 'zimbabwe', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スーダン', 178, 'sudan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セーシェル', 179, 'seychelles', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '赤道ギニア', 180, 'equatorial-guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セネガル', 181, 'senegal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントヘレナ', 182, 'saint-helena', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ソマリア', 183, 'somalia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タンザニア', 184, 'tanzania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チャド', 185, 'chad', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '中央アフリカ', 186, 'central-african-republic', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チュニジア', 187, 'tunisia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トーゴ', 188, 'togo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナイジェリア', 189, 'nigeria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナミビア', 190, 'namibia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '西サハラ', 191, 'western-sahara', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニジェール', 192, 'niger', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルキナファソ', 193, 'burkina-faso', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルンジ', 194, 'burundi', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベナン', 195, 'benin', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボツワナ', 196, 'botswana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マダガスカル', 197, 'madagascar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マヨット', 198, 'mayotte', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マラウイ', 199, 'malawi', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マリ', 200, 'mali', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '南アフリカ', 201, 'south-africa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '南スーダン', 202, 'south-sudan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モザンビーク', 203, 'mozambique', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モーリシャス', 204, 'mauritius', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モーリタニア', 205, 'mauritania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モロッコ', 206, 'morocco', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リビア', 207, 'libya', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リベリア', 208, 'liberia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルワンダ', 209, 'rwanda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レソト', 210, 'lesotho', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レユニオン', 211, 'reunion', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウォリス・フツナ', 212, 'wallis-futuna', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーストラリア', 213, 'australia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キリバス', 214, 'kiribati', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアム', 215, 'guam', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クック諸島', 216, 'cook-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クリスマス島', 217, 'christmas-island', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ココス諸島', 218, 'cocos-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サモア', 219, 'samoa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ソロモン諸島', 220, 'solomon-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ツバル', 221, 'tuvalu', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トケラウ', 222, 'tokelau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トンガ', 223, 'tonga', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナウル', 224, 'nauru', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニウエ', 225, 'niue', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニューカレドニア', 226, 'new-caledonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニュージーランド', 227, 'new-zealand', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ノーフォーク島', 228, 'norfolk-island', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バヌアツ', 229, 'vanuatu', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パプアニューギニア', 230, 'papua-new-guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パラオ', 231, 'palau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ピトケアン諸島', 232, 'pitcairn', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィジー', 233, 'fiji', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス領ポリネシア', 234, 'french-polynesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北マリアナ諸島', 235, 'northern-mariana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マーシャル諸島', 236, 'marshall-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ミクロネシア連邦', 237, 'micronesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '米領サモア', 238, 'american-samoa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'その他（自由記述）', 239, 'other', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2' and c.label='その他'), true, false, true
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country2'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東アジア', 1, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東南アジア', 2, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東南アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南アジア', 3, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中央アジア', 4, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中央アジア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中東', 5, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中東' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '北ヨーロッパ', 6, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='北ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '西ヨーロッパ', 7, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='西ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南ヨーロッパ', 8, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '東ヨーロッパ', 9, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='東ヨーロッパ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '北アメリカ', 10, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='北アメリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '中央アメリカ・カリブ海', 11, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='中央アメリカ・カリブ海' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, '南アメリカ', 12, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='南アメリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'アフリカ', 13, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='アフリカ' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'オセアニア', 14, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='オセアニア' and c.parent_id is null);

insert into survey_option_categories (question_id, parent_id, label, sort_order, is_published)
select qq.id, null, 'その他', 15, true from survey_questions qq join surveys s on s.id=qq.survey_id
where s.slug='doko-ni-sumitai' and qq.qkey='country3'
and not exists (select 1 from survey_option_categories c where c.question_id=qq.id and c.label='その他' and c.parent_id is null);

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '中国', 1, 'china', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '台湾', 2, 'taiwan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '香港', 3, 'hong-kong', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マカオ', 4, 'macau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '韓国', 5, 'south-korea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北朝鮮', 6, 'north-korea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モンゴル', 7, 'mongolia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'インドネシア', 8, 'indonesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カンボジア', 9, 'cambodia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シンガポール', 10, 'singapore', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タイ', 11, 'thailand', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '東ティモール', 12, 'timor-leste', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィリピン', 13, 'philippines', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルネイ', 14, 'brunei', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベトナム', 15, 'vietnam', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マレーシア', 16, 'malaysia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ミャンマー', 17, 'myanmar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ラオス', 18, 'laos', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アフガニスタン', 19, 'afghanistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'インド', 20, 'india', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スリランカ', 21, 'sri-lanka', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ネパール', 22, 'nepal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パキスタン', 23, 'pakistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バングラデシュ', 24, 'bangladesh', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブータン', 25, 'bhutan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モルディブ', 26, 'maldives', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウズベキスタン', 27, 'uzbekistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カザフスタン', 28, 'kazakhstan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キルギス', 29, 'kyrgyzstan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タジキスタン', 30, 'tajikistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トルクメニスタン', 31, 'turkmenistan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アジア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アラブ首長国連邦', 32, 'uae', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イエメン', 33, 'yemen', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イスラエル', 34, 'israel', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イラク', 35, 'iraq', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イラン', 36, 'iran', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オマーン', 37, 'oman', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カタール', 38, 'qatar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キプロス', 39, 'cyprus', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クウェート', 40, 'kuwait', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サウジアラビア', 41, 'saudi-arabia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シリア', 42, 'syria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トルコ', 43, 'turkey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バーレーン', 44, 'bahrain', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パレスチナ', 45, 'palestine', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ヨルダン', 46, 'jordan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レバノン', 47, 'lebanon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中東'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アイスランド', 48, 'iceland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アイルランド', 49, 'ireland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イギリス', 50, 'united-kingdom', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エストニア', 51, 'estonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーランド諸島', 52, 'aland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガーンジー', 53, 'guernsey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジャージー', 54, 'jersey', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スヴァールバル', 55, 'svalbard', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スウェーデン', 56, 'sweden', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'デンマーク', 57, 'denmark', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ノルウェー', 58, 'norway', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フェロー諸島', 59, 'faroe-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィンランド', 60, 'finland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マン島', 61, 'isle-of-man', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ラトビア', 62, 'latvia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リトアニア', 63, 'lithuania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーストリア', 64, 'austria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オランダ', 65, 'netherlands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スイス', 66, 'switzerland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドイツ', 67, 'germany', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス', 68, 'france', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベルギー', 69, 'belgium', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モナコ', 70, 'monaco', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リヒテンシュタイン', 71, 'liechtenstein', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルクセンブルク', 72, 'luxembourg', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='西ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルバニア', 73, 'albania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンドラ', 74, 'andorra', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'イタリア', 75, 'italy', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギリシャ', 76, 'greece', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北マケドニア', 77, 'north-macedonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クロアチア', 78, 'croatia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サンマリノ', 79, 'san-marino', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジブラルタル', 80, 'gibraltar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スペイン', 81, 'spain', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スロベニア', 82, 'slovenia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セルビア', 83, 'serbia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バチカン', 84, 'vatican', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボスニア・ヘルツェゴビナ', 85, 'bosnia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ポルトガル', 86, 'portugal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マルタ', 87, 'malta', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モンテネグロ', 88, 'montenegro', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウクライナ', 89, 'ukraine', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スロバキア', 90, 'slovakia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チェコ', 91, 'czechia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ハンガリー', 92, 'hungary', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルガリア', 93, 'bulgaria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベラルーシ', 94, 'belarus', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ポーランド', 95, 'poland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モルドバ', 96, 'moldova', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ロシア', 97, 'russia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルーマニア', 98, 'romania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='東ヨーロッパ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アメリカ', 99, 'usa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カナダ', 100, 'canada', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グリーンランド', 101, 'greenland', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サンピエール島・ミクロン島', 102, 'saint-pierre-miquelon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バミューダ', 103, 'bermuda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='北アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンギラ', 104, 'anguilla', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンティグア・バーブーダ', 105, 'antigua-barbuda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルバ', 106, 'aruba', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '英領バージン諸島', 107, 'british-virgin-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エルサルバドル', 108, 'el-salvador', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キューバ', 109, 'cuba', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キュラソー', 110, 'curacao', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアドループ', 111, 'guadeloupe', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアテマラ', 112, 'guatemala', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グレナダ', 113, 'grenada', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ケイマン諸島', 114, 'cayman-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コスタリカ', 115, 'costa-rica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジャマイカ', 116, 'jamaica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サン・バルテルミー', 117, 'saint-barthelemy', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サン・マルタン', 118, 'saint-martin', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シント・マールテン', 119, 'sint-maarten', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントクリストファー・ネイビス', 120, 'saint-kitts-nevis', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントビンセント・グレナディーン', 121, 'saint-vincent', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントルシア', 122, 'saint-lucia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タークス・カイコス諸島', 123, 'turks-caicos', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドミニカ共和国', 124, 'dominican-republic', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ドミニカ国', 125, 'dominica', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トリニダード・トバゴ', 126, 'trinidad-tobago', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニカラグア', 127, 'nicaragua', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ハイチ', 128, 'haiti', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パナマ', 129, 'panama', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バハマ', 130, 'bahamas', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バルバドス', 131, 'barbados', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'プエルトリコ', 132, 'puerto-rico', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベリーズ', 133, 'belize', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボネール島', 134, 'bonaire', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ホンジュラス', 135, 'honduras', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マルティニーク', 136, 'martinique', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '米領バージン諸島', 137, 'us-virgin-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'メキシコ', 138, 'mexico', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モントセラート', 139, 'montserrat', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='中央アメリカ・カリブ海'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルゼンチン', 140, 'argentina', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウルグアイ', 141, 'uruguay', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エクアドル', 142, 'ecuador', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガイアナ', 143, 'guyana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コロンビア', 144, 'colombia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スリナム', 145, 'suriname', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チリ', 146, 'chile', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パラグアイ', 147, 'paraguay', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブラジル', 148, 'brazil', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス領ギアナ', 149, 'french-guiana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フォークランド諸島', 150, 'falkland-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベネズエラ', 151, 'venezuela', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ペルー', 152, 'peru', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボリビア', 153, 'bolivia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='南アメリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アルジェリア', 154, 'algeria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'アンゴラ', 155, 'angola', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウガンダ', 156, 'uganda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エジプト', 157, 'egypt', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エスワティニ', 158, 'eswatini', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エチオピア', 159, 'ethiopia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'エリトリア', 160, 'eritrea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガーナ', 161, 'ghana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カーボベルデ', 162, 'cabo-verde', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガボン', 163, 'gabon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'カメルーン', 164, 'cameroon', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ガンビア', 165, 'gambia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギニア', 166, 'guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ギニアビサウ', 167, 'guinea-bissau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ケニア', 168, 'kenya', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コートジボワール', 169, 'cote-divoire', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コモロ', 170, 'comoros', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コンゴ共和国', 171, 'congo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'コンゴ民主共和国', 172, 'dr-congo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サントメ・プリンシペ', 173, 'sao-tome', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ザンビア', 174, 'zambia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'シエラレオネ', 175, 'sierra-leone', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジブチ', 176, 'djibouti', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ジンバブエ', 177, 'zimbabwe', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'スーダン', 178, 'sudan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セーシェル', 179, 'seychelles', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '赤道ギニア', 180, 'equatorial-guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セネガル', 181, 'senegal', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'セントヘレナ', 182, 'saint-helena', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ソマリア', 183, 'somalia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'タンザニア', 184, 'tanzania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チャド', 185, 'chad', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '中央アフリカ', 186, 'central-african-republic', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'チュニジア', 187, 'tunisia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トーゴ', 188, 'togo', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナイジェリア', 189, 'nigeria', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナミビア', 190, 'namibia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '西サハラ', 191, 'western-sahara', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニジェール', 192, 'niger', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルキナファソ', 193, 'burkina-faso', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ブルンジ', 194, 'burundi', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ベナン', 195, 'benin', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ボツワナ', 196, 'botswana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マダガスカル', 197, 'madagascar', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マヨット', 198, 'mayotte', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マラウイ', 199, 'malawi', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マリ', 200, 'mali', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '南アフリカ', 201, 'south-africa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '南スーダン', 202, 'south-sudan', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モザンビーク', 203, 'mozambique', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モーリシャス', 204, 'mauritius', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モーリタニア', 205, 'mauritania', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'モロッコ', 206, 'morocco', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リビア', 207, 'libya', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リベリア', 208, 'liberia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ルワンダ', 209, 'rwanda', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レソト', 210, 'lesotho', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'レユニオン', 211, 'reunion', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='アフリカ'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ウォリス・フツナ', 212, 'wallis-futuna', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'オーストラリア', 213, 'australia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'キリバス', 214, 'kiribati', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'グアム', 215, 'guam', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クック諸島', 216, 'cook-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'クリスマス島', 217, 'christmas-island', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ココス諸島', 218, 'cocos-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'サモア', 219, 'samoa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ソロモン諸島', 220, 'solomon-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ツバル', 221, 'tuvalu', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トケラウ', 222, 'tokelau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'トンガ', 223, 'tonga', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ナウル', 224, 'nauru', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニウエ', 225, 'niue', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニューカレドニア', 226, 'new-caledonia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ニュージーランド', 227, 'new-zealand', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ノーフォーク島', 228, 'norfolk-island', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'バヌアツ', 229, 'vanuatu', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パプアニューギニア', 230, 'papua-new-guinea', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'パラオ', 231, 'palau', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ピトケアン諸島', 232, 'pitcairn', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フィジー', 233, 'fiji', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'フランス領ポリネシア', 234, 'french-polynesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '北マリアナ諸島', 235, 'northern-mariana', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'マーシャル諸島', 236, 'marshall-islands', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'ミクロネシア連邦', 237, 'micronesia', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '米領サモア', 238, 'american-samoa', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='オセアニア'), true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'その他（自由記述）', 239, 'other', (select c.id from survey_option_categories c join survey_questions qq on qq.id=c.question_id join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3' and c.label='その他'), true, false, true
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='country3'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '世界有数の大都市', 1, 'env1', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '中規模の都市', 2, 'env2', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '地方都市', 3, 'env3', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '都市近郊・郊外', 4, 'env4', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '田舎・農村', 5, 'env5', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '自然豊かな地域', 6, 'env6', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '海沿いの地域', 7, 'env7', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '山間部', 8, 'env8', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'リゾート地', 9, 'env9', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '特にこだわらない', 10, 'env10', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'その他', 11, 'env11', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='environment'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '治安', 1, 'reason1', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '物価・生活費', 2, 'reason2', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '給与水準', 3, 'reason3', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '税金・社会保険料', 4, 'reason4', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '医療制度', 5, 'reason5', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '教育水準', 6, 'reason6', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '社会保障制度', 7, 'reason7', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '経済成長・将来性', 8, 'reason8', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '就職・起業のしやすさ', 9, 'reason9', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '政治思想・社会制度', 10, 'reason10', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '個人の自由', 11, 'reason11', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '人権・ジェンダー平等', 12, 'reason12', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '国民性・人柄', 13, 'reason13', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '人間関係・コミュニティ', 14, 'reason14', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '外国人への寛容さ', 15, 'reason15', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '文化・歴史', 16, 'reason16', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '食文化', 17, 'reason17', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '娯楽・サブカルチャー', 18, 'reason18', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '気候', 19, 'reason19', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '自然環境', 20, 'reason20', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '都市インフラ', 21, 'reason21', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '言語', 22, 'reason22', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '恋愛・結婚のしやすさ', 23, 'reason23', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '子育てのしやすさ', 24, 'reason24', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '日本へのアクセス', 25, 'reason25', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, '直感的な憧れ・イメージ', 26, 'reason26', null, true, false, false
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

insert into survey_options (question_id, label, sort_order, okey, category_id, is_published, exclusive, is_free_text)
select qq.id, 'その他（自由記述）', 27, 'other', null, true, false, true
from survey_questions qq join surveys s on s.id=qq.survey_id where s.slug='doko-ni-sumitai' and qq.qkey='reasons'
on conflict (question_id, okey) where okey is not null do update set label=excluded.label, sort_order=excluded.sort_order, category_id=excluded.category_id, is_free_text=excluded.is_free_text, is_published=true;

-- 送信（検証つき・security definer）。回答形式は form 型と同じ
-- { qkey: {options:[okey...], otherText} / {text} }。1人1回答（同じ端末は更新）。
create or replace function submit_country_survey(
  p_survey_id bigint, p_answers jsonb, p_anon_id text
)
returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_survey surveys%rowtype;
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
  v_q survey_questions%rowtype;
  v_entry jsonb;
  v_keys text[];
  v_answered boolean;
  v_response_id bigint;
  v_mbti text;
  v_reliability text;
  v_countries text[];
begin
  select * into v_survey from surveys where id = p_survey_id and kind = 'country';
  if not found or v_survey.status <> 'open'
     or (v_survey.ends_at is not null and now() > v_survey.ends_at) then
    raise exception 'このアンケートは受付を終了しています';
  end if;
  if p_answers is null or jsonb_typeof(p_answers) <> 'object' then
    raise exception '回答の形式が不正です';
  end if;
  if exists (
    select 1 from jsonb_object_keys(p_answers) as k
    where k not in (select qkey from survey_questions where survey_id = p_survey_id)
  ) then
    raise exception '不明な設問が含まれています';
  end if;

  for v_q in select * from survey_questions where survey_id = p_survey_id loop
    v_entry := p_answers -> v_q.qkey;
    v_answered := false;
    v_keys := array[]::text[];
    if v_entry is not null then
      if jsonb_typeof(v_entry) <> 'object' then
        raise exception '回答の形式が不正です（%）', v_q.qkey;
      end if;
      if v_entry ? 'options' then
        if jsonb_typeof(v_entry -> 'options') <> 'array' then
          raise exception '回答の形式が不正です（%）', v_q.qkey;
        end if;
        select coalesce(array_agg(distinct x), array[]::text[]) into v_keys
        from jsonb_array_elements_text(v_entry -> 'options') as x;
        if exists (
          select 1 from unnest(v_keys) as k
          where k not in (
            select okey from survey_options
            where question_id = v_q.id and is_published and okey is not null
          )
        ) then
          raise exception '選択肢が不正です（%）', v_q.qkey;
        end if;
        if v_q.qtype = 'single' and coalesce(array_length(v_keys, 1), 0) > 1 then
          raise exception '1つだけ選択してください（%）', v_q.qkey;
        end if;
        v_answered := coalesce(array_length(v_keys, 1), 0) > 0;
      end if;
      if v_q.qtype = 'text' and v_entry ? 'text' then
        if jsonb_typeof(v_entry -> 'text') <> 'string'
           or length(v_entry ->> 'text') > 2000 then
          raise exception '自由記述が長すぎます（%）', v_q.qkey;
        end if;
        v_answered := length(trim(v_entry ->> 'text')) > 0;
      end if;
      if v_entry ? 'otherText' then
        if jsonb_typeof(v_entry -> 'otherText') <> 'string'
           or length(v_entry ->> 'otherText') > 500
           or not exists (
             select 1 from survey_options
             where question_id = v_q.id and is_free_text and okey = any (v_keys)
           ) then
          raise exception '「その他」の自由記述が不正です（%）', v_q.qkey;
        end if;
      end if;
    end if;
    if v_q.required and not v_answered then
      raise exception '未回答の必須設問があります（%）', v_q.qkey;
    end if;
  end loop;

  -- 第1〜第3希望の重複禁止（「その他」は自由記述が異なりうるため除く）
  select coalesce(array_agg(k), array[]::text[]) into v_countries
  from (
    select jsonb_array_elements_text(p_answers -> qk -> 'options') as k
    from unnest(array['country1','country2','country3']) as qk
    where jsonb_typeof(p_answers -> qk -> 'options') = 'array'
  ) t where k <> 'other';
  if (select count(*) from unnest(v_countries)) <>
     (select count(distinct k) from unnest(v_countries) as k) then
    raise exception '第1〜第3希望で同じ国・地域は選択できません';
  end if;

  if v_fp is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and fingerprint = v_fp;
  end if;
  if v_response_id is null and v_uid is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and user_id = v_uid;
  end if;

  v_mbti := p_answers -> 'mbti' -> 'options' ->> 0;
  v_reliability := p_answers -> 'self_understanding' -> 'options' ->> 0;
  if v_reliability not in ('casual','self','official') then
    v_reliability := null;
  end if;

  if v_response_id is not null then
    update survey_responses
    set mbti = v_mbti, reliability = v_reliability,
        fingerprint = coalesce(fingerprint, v_fp),
        user_id = coalesce(user_id, v_uid)
    where id = v_response_id;
    delete from survey_answers where response_id = v_response_id;
  else
    insert into survey_responses
      (survey_id, survey_version, user_id, mbti, reliability, fingerprint)
    values (p_survey_id, v_survey.version, v_uid, v_mbti, v_reliability, v_fp)
    returning id into v_response_id;
  end if;

  for v_q in select * from survey_questions where survey_id = p_survey_id loop
    v_entry := p_answers -> v_q.qkey;
    if v_entry is null then continue; end if;
    if jsonb_typeof(v_entry -> 'options') = 'array' then
      insert into survey_answers (response_id, question_id, option_id, text_value)
      select v_response_id, v_q.id, o.id,
        case when o.is_free_text
          then nullif(trim(coalesce(v_entry ->> 'otherText', '')), '')
          else null end
      from survey_options o
      where o.question_id = v_q.id
        and o.okey in (select jsonb_array_elements_text(v_entry -> 'options'));
    end if;
    if v_q.qtype = 'text' and length(trim(coalesce(v_entry ->> 'text', ''))) > 0 then
      insert into survey_answers (response_id, question_id, text_value)
      values (v_response_id, v_q.id, trim(v_entry ->> 'text'));
    end if;
  end loop;
  return v_response_id;
end;
$$;
revoke all on function submit_country_survey(bigint, jsonb, text) from public;
grant execute on function submit_country_survey(bigint, jsonb, text) to anon, authenticated;

-- 公開集計。自由記述の原文は含めない（「その他」は件数のみ）。
-- p_self: null=全て / casual / self / official（MBTIの自己理解度で絞り込み）
create or replace function country_survey_aggregate(
  p_survey_id bigint, p_self text default null
)
returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_result jsonb;
begin
  if p_self is not null and p_self not in ('casual','self','official') then
    raise exception '絞り込み条件が不正です';
  end if;
  with resp as (
    select r.id, r.mbti, r.reliability
    from survey_responses r
    join surveys s on s.id = r.survey_id and s.kind = 'country'
    where r.survey_id = p_survey_id
      and (p_self is null or r.reliability = p_self)
  ),
  ans as (
    select a.response_id, q.qkey, o.okey, o.label, c.label as region
    from survey_answers a
    join survey_questions q on q.id = a.question_id
    join survey_options o on o.id = a.option_id
    left join survey_option_categories c on c.id = o.category_id
    where a.response_id in (select id from resp)
  )
  select jsonb_build_object(
    'total', (select count(*) from resp),
    'mbtiCounts', coalesce((select jsonb_agg(jsonb_build_object('mbti', mbti, 'votes', n) order by n desc, mbti)
      from (select mbti, count(*) n from resp group by mbti) t), '[]'::jsonb),
    'selfCounts', coalesce((select jsonb_agg(jsonb_build_object('self', reliability, 'votes', n))
      from (select reliability, count(*) n from resp where reliability is not null group by reliability) t), '[]'::jsonb),
    'firstRanking', coalesce((select jsonb_agg(jsonb_build_object(
        'okey', okey, 'label', label, 'region', region, 'votes', n) order by n desc, label)
      from (select okey, label, region, count(*) n from ans where qkey='country1' group by okey, label, region) t), '[]'::jsonb),
    'totalRanking', coalesce((select jsonb_agg(jsonb_build_object(
        'okey', okey, 'label', label, 'region', region, 'votes', n,
        'first', f, 'second', s2, 'third', t3) order by n desc, f desc, label)
      from (select okey, label, region, count(*) n,
              count(*) filter (where qkey='country1') f,
              count(*) filter (where qkey='country2') s2,
              count(*) filter (where qkey='country3') t3
            from ans where qkey in ('country1','country2','country3')
            group by okey, label, region) t), '[]'::jsonb),
    'byMbtiCountry', coalesce((select jsonb_agg(jsonb_build_object(
        'mbti', mbti, 'okey', okey, 'label', label, 'region', region, 'votes', n,
        'respondents', respondents) order by mbti, n desc, label)
      from (select r.mbti, a.okey, a.label, a.region, count(*) n,
              (select count(*) from resp r2 where r2.mbti = r.mbti) respondents
            from ans a join resp r on r.id = a.response_id
            where a.qkey='country1' group by r.mbti, a.okey, a.label, a.region) t), '[]'::jsonb),
    'byMbtiEnvironment', coalesce((select jsonb_agg(jsonb_build_object(
        'mbti', mbti, 'label', label, 'votes', n, 'respondents', respondents)
        order by mbti, n desc, label)
      from (select r.mbti, a.label, count(*) n,
              (select count(*) from resp r2 where r2.mbti = r.mbti) respondents
            from ans a join resp r on r.id = a.response_id
            where a.qkey='environment' group by r.mbti, a.label) t), '[]'::jsonb),
    'byMbtiReason', coalesce((select jsonb_agg(jsonb_build_object(
        'mbti', mbti, 'label', label, 'votes', n, 'respondents', respondents)
        order by mbti, n desc, label)
      from (select r.mbti, a.label, count(*) n,
              (select count(*) from resp r2 where r2.mbti = r.mbti) respondents
            from ans a join resp r on r.id = a.response_id
            where a.qkey='reasons' group by r.mbti, a.label) t), '[]'::jsonb),
    'environmentRanking', coalesce((select jsonb_agg(jsonb_build_object(
        'label', label, 'votes', n) order by n desc, label)
      from (select label, count(*) n from ans where qkey='environment' group by label) t), '[]'::jsonb),
    'reasonRanking', coalesce((select jsonb_agg(jsonb_build_object(
        'label', label, 'votes', n) order by n desc, label)
      from (select label, count(*) n from ans where qkey='reasons' group by label) t), '[]'::jsonb),
    'byCountryReason', coalesce((select jsonb_agg(jsonb_build_object(
        'okey', okey, 'country', country, 'label', label, 'votes', n,
        'respondents', respondents) order by country, n desc, label)
      from (select c.okey, c.label as country, a.label, count(*) n,
              (select count(*) from ans a2 where a2.qkey='country1' and a2.okey = c.okey) respondents
            from ans c
            join ans a on a.response_id = c.response_id and a.qkey='reasons'
            where c.qkey='country1'
            group by c.okey, c.label, a.label) t), '[]'::jsonb)
  ) into v_result;
  return v_result;
end;
$$;
revoke all on function country_survey_aggregate(bigint, text) from public;
grant execute on function country_survey_aggregate(bigint, text) to anon, authenticated;
