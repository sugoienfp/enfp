-- アンケート機能（簡略版）：スキーマ＋RLS＋集計/送信関数＋初期データ
create table if not exists surveys (
  id bigint generated always as identity primary key,
  slug text not null unique,
  title text not null,
  description text,
  status text not null default 'open' check (status in ('open','closed')),
  version int not null default 1,
  created_at timestamptz not null default now()
);
create table if not exists survey_questions (
  id bigint generated always as identity primary key,
  survey_id bigint not null references surveys(id) on delete cascade,
  qkey text not null,
  label text not null,
  qtype text not null check (qtype in ('single','multi','text')),
  required boolean not null default false,
  max_choices int,
  sort_order int not null default 0,
  unique (survey_id, qkey)
);
create table if not exists survey_options (
  id bigint generated always as identity primary key,
  question_id bigint not null references survey_questions(id) on delete cascade,
  label text not null,
  sort_order int not null default 0
);
create table if not exists survey_responses (
  id bigint generated always as identity primary key,
  survey_id bigint not null references surveys(id) on delete cascade,
  survey_version int not null default 1,
  user_id uuid references auth.users(id) on delete set null,
  mbti text not null,
  age_range text,
  created_at timestamptz not null default now()
);
create unique index if not exists survey_responses_user_unique
  on survey_responses (survey_id, user_id) where user_id is not null;
create table if not exists survey_answers (
  id bigint generated always as identity primary key,
  response_id bigint not null references survey_responses(id) on delete cascade,
  question_id bigint not null references survey_questions(id) on delete cascade,
  option_id bigint references survey_options(id) on delete cascade,
  text_value text
);

alter table surveys enable row level security;
alter table survey_questions enable row level security;
alter table survey_options enable row level security;
alter table survey_responses enable row level security;
alter table survey_answers enable row level security;

drop policy if exists "surveys_select_all" on surveys;
create policy "surveys_select_all" on surveys for select using (true);
drop policy if exists "surveys_update_owner" on surveys;
create policy "surveys_update_owner" on surveys for update
  using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338'::uuid)
  with check (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338'::uuid);
drop policy if exists "survey_questions_select_all" on survey_questions;
create policy "survey_questions_select_all" on survey_questions for select using (true);
drop policy if exists "survey_options_select_all" on survey_options;
create policy "survey_options_select_all" on survey_options for select using (true);
drop policy if exists "survey_responses_select_own_or_owner" on survey_responses;
create policy "survey_responses_select_own_or_owner" on survey_responses for select
  using (auth.uid() = user_id or auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338'::uuid);
drop policy if exists "survey_responses_delete_owner" on survey_responses;
create policy "survey_responses_delete_owner" on survey_responses for delete
  using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338'::uuid);
drop policy if exists "survey_answers_select_own_or_owner" on survey_answers;
create policy "survey_answers_select_own_or_owner" on survey_answers for select
  using (exists (select 1 from survey_responses r where r.id = response_id
    and (r.user_id = auth.uid() or auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338'::uuid)));

grant select on surveys, survey_questions, survey_options to anon, authenticated;
grant update on surveys to authenticated;
grant select, delete on survey_responses to authenticated;
grant select on survey_answers to authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- 送信（検証つき・security definer）
create or replace function submit_survey_response(p_survey_id bigint, p_mbti text, p_age text, p_answers jsonb)
returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_survey surveys%rowtype;
  v_uid uuid := auth.uid();
  v_response_id bigint;
  v_q3 bigint; v_q4 bigint; v_q5 bigint;
begin
  select * into v_survey from surveys where id = p_survey_id;
  if not found or v_survey.status <> 'open' then
    raise exception 'このアンケートは受付を終了しています';
  end if;
  if p_mbti is null or p_mbti not in ('INTJ','INTP','ENTJ','ENTP','INFJ','INFP','ENFJ','ENFP','ISTJ','ISFJ','ESTJ','ESFJ','ISTP','ISFP','ESTP','ESFP','不明・未診断') then
    raise exception 'MBTIを選択してください';
  end if;
  if p_age is not null and p_age not in ('17歳以下','18〜22歳','23〜27歳','28〜34歳','35〜44歳','45歳以上','回答しない') then
    raise exception '年齢の選択が不正です';
  end if;
  if v_uid is not null and exists (select 1 from survey_responses where survey_id = p_survey_id and user_id = v_uid) then
    raise exception 'このアンケートには既に回答済みです';
  end if;
  select id into v_q3 from survey_questions where survey_id = p_survey_id and qkey = 'q3';
  select id into v_q4 from survey_questions where survey_id = p_survey_id and qkey = 'q4';
  select id into v_q5 from survey_questions where survey_id = p_survey_id and qkey = 'q5';
  insert into survey_responses (survey_id, survey_version, user_id, mbti, age_range)
  values (p_survey_id, v_survey.version, v_uid, p_mbti, p_age)
  returning id into v_response_id;
  if p_answers ? 'q3' then
    if jsonb_array_length(p_answers->'q3') > 5 then raise exception 'Q3は最大5つまでです'; end if;
    insert into survey_answers (response_id, question_id, option_id)
    select v_response_id, v_q3, (x)::bigint
    from jsonb_array_elements_text(p_answers->'q3') as x
    where (x)::bigint in (select id from survey_options where question_id = v_q3);
  end if;
  if p_answers ? 'q4' then
    if jsonb_array_length(p_answers->'q4') > 5 then raise exception 'Q4は最大5つまでです'; end if;
    insert into survey_answers (response_id, question_id, option_id)
    select v_response_id, v_q4, (x)::bigint
    from jsonb_array_elements_text(p_answers->'q4') as x
    where (x)::bigint in (select id from survey_options where question_id = v_q4);
  end if;
  if p_answers ? 'q5' and length(trim(p_answers->>'q5')) > 0 then
    insert into survey_answers (response_id, question_id, text_value)
    values (v_response_id, v_q5, left(trim(p_answers->>'q5'), 1000));
  end if;
  return v_response_id;
end;
$$;
revoke all on function submit_survey_response(bigint, text, text, jsonb) from public;
grant execute on function submit_survey_response(bigint, text, text, jsonb) to anon, authenticated;

-- ランキング（絞り込みつき・回答1件から表示）
create or replace function survey_ranking(p_survey_id bigint, p_qkey text, p_mbti text default null, p_age text default null)
returns table(option_label text, votes bigint, respondents bigint)
language sql stable security definer set search_path = public as $$
  with resp as (
    select id from survey_responses
    where survey_id = p_survey_id
      and (p_mbti is null or mbti = p_mbti)
      and (p_age is null or age_range = p_age)
  ), n as (select count(*)::bigint as cnt from resp)
  select o.label, count(a.id)::bigint, (select cnt from n)
  from survey_options o
  join survey_questions q on q.id = o.question_id and q.survey_id = p_survey_id and q.qkey = p_qkey
  left join survey_answers a on a.option_id = o.id and a.response_id in (select id from resp)
  group by o.label, o.sort_order
  having (select cnt from n) >= 1
  order by count(a.id) desc, o.sort_order;
$$;
grant execute on function survey_ranking(bigint, text, text, text) to anon, authenticated;

-- グループ別ランキング（group_by: mbti / age / IE / NS / FT / JP）
create or replace function survey_group_ranking(p_survey_id bigint, p_qkey text, p_group_by text)
returns table(group_label text, option_label text, votes bigint, respondents bigint)
language sql stable security definer set search_path = public as $$
  with resp as (
    select id,
      case
        when p_group_by = 'mbti' then mbti
        when p_group_by = 'age' then coalesce(age_range, '未回答')
        when p_group_by = 'IE' then substring(mbti from 1 for 1)
        when p_group_by = 'NS' then substring(mbti from 2 for 1)
        when p_group_by = 'FT' then substring(mbti from 3 for 1)
        when p_group_by = 'JP' then substring(mbti from 4 for 1)
      end as g
    from survey_responses
    where survey_id = p_survey_id
      and (p_group_by = 'age' or mbti <> '不明・未診断')
  ), gn as (select g, count(*)::bigint as cnt from resp group by g)
  select r.g, o.label, count(a.id)::bigint, gn.cnt
  from resp r
  join gn on gn.g = r.g and gn.cnt >= 1
  join survey_questions q on q.survey_id = p_survey_id and q.qkey = p_qkey
  join survey_options o on o.question_id = q.id
  left join survey_answers a on a.option_id = o.id and a.response_id = r.id
  group by r.g, o.label, o.sort_order, gn.cnt
  order by r.g, count(a.id) desc, o.sort_order;
$$;
grant execute on function survey_group_ranking(bigint, text, text) to anon, authenticated;

-- ジャンル×価値観クロス
create or replace function survey_cross_ranking(p_survey_id bigint)
returns table(genre_label text, value_label text, votes bigint, respondents bigint)
language sql stable security definer set search_path = public as $$
  with n as (select count(*)::bigint as cnt from survey_responses where survey_id = p_survey_id),
  q3 as (select id from survey_questions where survey_id = p_survey_id and qkey = 'q3'),
  q4 as (select id from survey_questions where survey_id = p_survey_id and qkey = 'q4')
  select og.label, ov.label, count(*)::bigint, (select cnt from n)
  from survey_answers ag
  join survey_answers av on av.response_id = ag.response_id and av.question_id = (select id from q4)
  join survey_options og on og.id = ag.option_id
  join survey_options ov on ov.id = av.option_id
  where ag.question_id = (select id from q3) and (select cnt from n) >= 1
  group by og.label, ov.label
  order by count(*) desc
  limit 20;
$$;
grant execute on function survey_cross_ranking(bigint) to anon, authenticated;

create or replace function survey_respondent_count(p_survey_id bigint, p_mbti text default null, p_age text default null)
returns bigint
language sql stable security definer set search_path = public as $$
  select count(*)::bigint from survey_responses
  where survey_id = p_survey_id
    and (p_mbti is null or mbti = p_mbti)
    and (p_age is null or age_range = p_age);
$$;
grant execute on function survey_respondent_count(bigint, text, text) to anon, authenticated;


insert into surveys (slug, title, description, status, version)
values ('christmas-presents', 'MBTI別クリスマスプレゼント調査',
  'MBTIタイプ別に、クリスマスにもらうと嬉しいプレゼントを調査します。', 'open', 1)
on conflict (slug) do nothing;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order)
select id, 'q1', 'あなたのMBTIは？', 'single', true, null, 1 from surveys where slug='christmas-presents'
on conflict (survey_id, qkey) do nothing;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order)
select id, 'q2', 'あなたの年齢は？', 'single', false, null, 2 from surveys where slug='christmas-presents'
on conflict (survey_id, qkey) do nothing;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order)
select id, 'q3', 'どんなジャンルのプレゼントをもらうと嬉しいですか？', 'multi', false, 5, 3 from surveys where slug='christmas-presents'
on conflict (survey_id, qkey) do nothing;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order)
select id, 'q4', 'どんなプレゼントをもらうと嬉しいですか？', 'multi', false, 5, 4 from surveys where slug='christmas-presents'
on conflict (survey_id, qkey) do nothing;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order)
select id, 'q5', '具体的にどんなプレゼントが欲しいですか？', 'text', false, null, 5 from surveys where slug='christmas-presents'
on conflict (survey_id, qkey) do nothing;

insert into survey_options (question_id, label, sort_order)
select q.id, '衣服', 1 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '衣服');
insert into survey_options (question_id, label, sort_order)
select q.id, '靴', 2 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '靴');
insert into survey_options (question_id, label, sort_order)
select q.id, 'バッグ', 3 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'バッグ');
insert into survey_options (question_id, label, sort_order)
select q.id, '財布・革小物', 4 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '財布・革小物');
insert into survey_options (question_id, label, sort_order)
select q.id, 'ジュエリー・アクセサリー', 5 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'ジュエリー・アクセサリー');
insert into survey_options (question_id, label, sort_order)
select q.id, '腕時計', 6 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '腕時計');
insert into survey_options (question_id, label, sort_order)
select q.id, 'ファッション小物', 7 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'ファッション小物');
insert into survey_options (question_id, label, sort_order)
select q.id, '香水・フレグランス', 8 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '香水・フレグランス');
insert into survey_options (question_id, label, sort_order)
select q.id, 'メイク用品', 9 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'メイク用品');
insert into survey_options (question_id, label, sort_order)
select q.id, 'スキンケア用品', 10 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'スキンケア用品');
insert into survey_options (question_id, label, sort_order)
select q.id, '美容家電', 11 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '美容家電');
insert into survey_options (question_id, label, sort_order)
select q.id, 'デジタルガジェット', 12 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'デジタルガジェット');
insert into survey_options (question_id, label, sort_order)
select q.id, '生活家電', 13 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '生活家電');
insert into survey_options (question_id, label, sort_order)
select q.id, 'ゲーム・ゲーム機', 14 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'ゲーム・ゲーム機');
insert into survey_options (question_id, label, sort_order)
select q.id, '本・漫画', 15 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '本・漫画');
insert into survey_options (question_id, label, sort_order)
select q.id, '文房具・仕事道具', 16 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '文房具・仕事道具');
insert into survey_options (question_id, label, sort_order)
select q.id, 'インテリア・家具', 17 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'インテリア・家具');
insert into survey_options (question_id, label, sort_order)
select q.id, '寝具・リラックス用品', 18 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '寝具・リラックス用品');
insert into survey_options (question_id, label, sort_order)
select q.id, '食器・調理器具', 19 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '食器・調理器具');
insert into survey_options (question_id, label, sort_order)
select q.id, 'お菓子・スイーツ', 20 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'お菓子・スイーツ');
insert into survey_options (question_id, label, sort_order)
select q.id, '高級食材', 21 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '高級食材');
insert into survey_options (question_id, label, sort_order)
select q.id, '酒類・飲料', 22 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '酒類・飲料');
insert into survey_options (question_id, label, sort_order)
select q.id, '花・植物', 23 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '花・植物');
insert into survey_options (question_id, label, sort_order)
select q.id, 'ぬいぐるみ・人形', 24 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'ぬいぐるみ・人形');
insert into survey_options (question_id, label, sort_order)
select q.id, '推し活・キャラクターグッズ', 25 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '推し活・キャラクターグッズ');
insert into survey_options (question_id, label, sort_order)
select q.id, 'スポーツ・アウトドア用品', 26 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'スポーツ・アウトドア用品');
insert into survey_options (question_id, label, sort_order)
select q.id, '趣味・創作活動用品', 27 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '趣味・創作活動用品');
insert into survey_options (question_id, label, sort_order)
select q.id, '旅行・食事・体験チケット', 28 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '旅行・食事・体験チケット');
insert into survey_options (question_id, label, sort_order)
select q.id, '手作り品・オーダーメイド品', 29 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '手作り品・オーダーメイド品');
insert into survey_options (question_id, label, sort_order)
select q.id, '現金・ギフトカード', 30 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '現金・ギフトカード');
insert into survey_options (question_id, label, sort_order)
select q.id, 'その他', 31 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'その他');
insert into survey_options (question_id, label, sort_order)
select q.id, '特に欲しいものはない', 32 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q3'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '特に欲しいものはない');
insert into survey_options (question_id, label, sort_order)
select q.id, '気持ちのこもったもの', 1 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '気持ちのこもったもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '高級品・ブランド品', 2 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '高級品・ブランド品');
insert into survey_options (question_id, label, sort_order)
select q.id, '実用性の高いもの', 3 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '実用性の高いもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '自分では買わないもの', 4 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '自分では買わないもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '以前から欲しかったもの', 5 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '以前から欲しかったもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '自分の趣味に合ったもの', 6 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '自分の趣味に合ったもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '手作りのもの', 7 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '手作りのもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '世界に一つしかないもの', 8 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '世界に一つしかないもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '思い出に残るもの', 9 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '思い出に残るもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '一緒に楽しめるもの', 10 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '一緒に楽しめるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, 'サプライズ性のあるもの', 11 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'サプライズ性のあるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, 'ユーモアのあるもの', 12 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'ユーモアのあるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '知的好奇心を刺激するもの', 13 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '知的好奇心を刺激するもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '新しい趣味のきっかけになるもの', 14 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '新しい趣味のきっかけになるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '自己成長につながるもの', 15 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '自己成長につながるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '生活の質を高めるもの', 16 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '生活の質を高めるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '時間や労力を節約できるもの', 17 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '時間や労力を節約できるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '癒やしを与えてくれるもの', 18 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '癒やしを与えてくれるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '美的センスを感じるもの', 19 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '美的センスを感じるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '希少性の高いもの', 20 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '希少性の高いもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '流行の最先端をいくもの', 21 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '流行の最先端をいくもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '長く使い続けられるもの', 22 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '長く使い続けられるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, 'コレクション性のあるもの', 23 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'コレクション性のあるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '自分への理解を感じられるもの', 24 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '自分への理解を感じられるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '相手の個性やセンスが表れたもの', 25 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '相手の個性やセンスが表れたもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '相手が選ぶのに苦労したもの', 26 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '相手が選ぶのに苦労したもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '愛情や関係性を象徴するもの', 27 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '愛情や関係性を象徴するもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '社会的ステータスを高めるもの', 28 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '社会的ステータスを高めるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '消費してなくなるもの', 29 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '消費してなくなるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, '自由に使い道を決められるもの', 30 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '自由に使い道を決められるもの');
insert into survey_options (question_id, label, sort_order)
select q.id, 'その他', 31 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = 'その他');
insert into survey_options (question_id, label, sort_order)
select q.id, '特にこだわりはない', 32 from survey_questions q
join surveys s on s.id = q.survey_id
where s.slug='christmas-presents' and q.qkey='q4'
  and not exists (select 1 from survey_options o where o.question_id = q.id and o.label = '特にこだわりはない');
-- 締切（2026-12-05追加）: ends_at を過ぎたら送信を拒否
alter table surveys add column if not exists ends_at timestamptz;
update surveys set ends_at = '2026-12-18 23:59:59+09'::timestamptz where slug = 'christmas-presents';

create or replace function check_survey_deadline() returns trigger
language plpgsql as $$
declare v_ends timestamptz; v_status text;
begin
  select ends_at, status into v_ends, v_status from surveys where id = new.survey_id;
  if v_status <> 'open' or (v_ends is not null and now() > v_ends) then
    raise exception 'このアンケートは受付を終了しています';
  end if;
  return new;
end $$;

drop trigger if exists trg_survey_deadline on survey_responses;
create trigger trg_survey_deadline before insert on survey_responses
  for each row execute function check_survey_deadline();
