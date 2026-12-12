-- マトリクス型アンケート（2026-12-12追加）
-- 「人から何をされると嬉しい？」(slug='ureshii-koto', kind='matrix')
-- 14項目 × 4択（すごく嬉しい=4 / 嬉しい=3 / あまり=2 / むしろ嫌だ=1）。
-- 属性（MBTI / エニアグラムタイプ1〜9 / 自己分析の程度）はすべて任意・未回答はNULL。
-- 既存 classic（christmas-presents）/ generic（jibun-no-suki）の挙動は変更しない。
-- 再実行しても重複しない冪等な内容にすること。

-- kind に 'matrix' を追加
alter table surveys drop constraint if exists surveys_kind_check;
alter table surveys add constraint surveys_kind_check
  check (kind in ('classic', 'generic', 'matrix'));

-- matrix では MBTI 未回答（NULL）を許す。classic/generic は従来通り値を入れる
alter table survey_responses alter column mbti drop not null;

-- matrix の回答値（1〜4）。他形式では null のまま
alter table survey_answers add column if not exists value smallint;

-- シード: アンケート本体
insert into surveys (slug, title, description, status, version, kind, ends_at)
values ('ureshii-koto', '人から何をされると嬉しい？',
        '人からされるとどのくらい嬉しいか、直感で回答してください（全14項目）',
        'open', 1, 'matrix', null)
on conflict (slug) do update set kind = 'matrix';

insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text)
select id, 'main',
       '以下の項目について、人からされるとどのくらい嬉しいか、直感で回答してください。',
       'multi', true, null, 1, false
from surveys where slug = 'ureshii-koto'
on conflict (survey_id, qkey) do nothing;

-- シード: 14項目（カテゴリなし。ラベルで冪等判定）
insert into survey_options (question_id, label, sort_order)
select q.id, v.label, v.ord
from survey_questions q
join surveys s on s.id = q.survey_id and s.slug = 'ureshii-koto'
join (values
  (1,  '褒められる'),
  (2,  '一緒に時間を過ごしてもらえる'),
  (3,  'プレゼントをもらえる'),
  (4,  '困ったときに助けてもらえる'),
  (5,  'スキンシップをされる'),
  (6,  '自分のことを深く理解してもらえる'),
  (7,  '自分の自由やペースを尊重してもらえる'),
  (8,  '頼りにされる・相談される'),
  (9,  '知的な刺激を与えてもらえる'),
  (10, '夢や目標を応援してもらえる'),
  (11, '欠点や弱さを受け入れてもらえる'),
  (12, '特別扱い・優先してもらえる'),
  (13, '笑わせてもらえる'),
  (14, '尊敬・憧れの対象にされる')
) as v(ord, label) on true
where q.qkey = 'main'
  and not exists (
    select 1 from survey_options o
    where o.question_id = q.id and o.label = v.label
  );

-- 送信（検証つき・回答変更は上書き・security definer）
-- p_answers は {"option_id": value} 形式。全公開項目への回答必須、value は 1〜4 のみ。
-- 属性は null か正規値のみ（enneagram はウィングまで18択。survey_matrix_wing.sql で変更）。
-- deadlineトリガーは insert 時にしか発火しないため status / ends_at は関数内で確認する。
drop function if exists submit_matrix_survey(bigint, text, text, text, jsonb, text);
create function submit_matrix_survey(
  p_survey_id bigint, p_mbti text, p_enneagram text, p_reliability text,
  p_answers jsonb, p_anon_id text
)
returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_survey surveys%rowtype;
  v_q survey_questions%rowtype;
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
  v_mbti text := nullif(trim(coalesce(p_mbti, '')), '');
  v_enneagram text := nullif(trim(coalesce(p_enneagram, '')), '');
  v_reliability text := nullif(trim(coalesce(p_reliability, '')), '');
  v_option_count int;
  v_answer_count int;
  v_response_id bigint;
begin
  select * into v_survey from surveys where id = p_survey_id and kind = 'matrix';
  if not found or v_survey.status <> 'open'
     or (v_survey.ends_at is not null and now() > v_survey.ends_at) then
    raise exception 'このアンケートは受付を終了しています';
  end if;
  if v_mbti is not null and v_mbti not in ('INTJ','INTP','ENTJ','ENTP','INFJ','INFP','ENFJ','ENFP','ISTJ','ISFJ','ESTJ','ESFJ','ISTP','ISFP','ESTP','ESFP') then
    raise exception 'MBTIの値が不正です';
  end if;
  if v_enneagram is not null and v_enneagram not in ('1w9','1w2','2w1','2w3','3w2','3w4','4w3','4w5','5w4','5w6','6w5','6w7','7w6','7w8','8w7','8w9','9w8','9w1') then
    raise exception 'エニアグラムの値が不正です';
  end if;
  if v_reliability is not null and v_reliability not in ('casual','self','official') then
    raise exception '自己分析の程度の値が不正です';
  end if;
  select * into v_q from survey_questions
  where survey_id = p_survey_id and qkey = 'main';
  if not found then
    raise exception '質問が見つかりません';
  end if;
  if p_answers is null or jsonb_typeof(p_answers) <> 'object' then
    raise exception '回答の形式が不正です';
  end if;

  -- 公開中の全項目に、1〜4 の値で回答されていること（余分なキーも不可）
  select count(*) into v_option_count
  from survey_options o
  where o.question_id = v_q.id and o.is_published;
  select count(*) into v_answer_count from jsonb_object_keys(p_answers);
  if v_answer_count <> v_option_count then
    raise exception 'すべての項目に回答してください';
  end if;
  if exists (
    select 1
    from survey_options o
    where o.question_id = v_q.id and o.is_published
      and coalesce(p_answers ->> o.id::text, '') !~ '^[1-4]$'
  ) then
    raise exception 'すべての項目に回答してください';
  end if;

  -- 既存回答（fingerprint優先、次にログインユーザー）があれば更新する
  if v_fp is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and fingerprint = v_fp;
  end if;
  if v_response_id is null and v_uid is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and user_id = v_uid;
  end if;

  if v_response_id is not null then
    update survey_responses
    set mbti = v_mbti,
        enneagram = v_enneagram,
        reliability = v_reliability,
        fingerprint = coalesce(fingerprint, v_fp),
        user_id = coalesce(user_id, v_uid)
    where id = v_response_id;
    delete from survey_answers
    where response_id = v_response_id and question_id = v_q.id;
  else
    insert into survey_responses (survey_id, survey_version, user_id, mbti, enneagram, reliability, fingerprint)
    values (p_survey_id, v_survey.version, v_uid, v_mbti, v_enneagram, v_reliability, v_fp)
    returning id into v_response_id;
  end if;

  insert into survey_answers (response_id, question_id, option_id, value)
  select v_response_id, v_q.id, o.id, (p_answers ->> o.id::text)::smallint
  from survey_options o
  where o.question_id = v_q.id and o.is_published;

  return v_response_id;
end;
$$;
grant execute on function submit_matrix_survey(bigint, text, text, text, jsonb, text) to anon, authenticated;

-- 自分の回答（回答変更・結果表示用。無ければ0行）
drop function if exists get_my_matrix_response(bigint, text);
create function get_my_matrix_response(p_survey_id bigint, p_anon_id text)
returns table(mbti text, enneagram text, reliability text, answers jsonb)
language plpgsql stable security definer set search_path = public as $$
declare
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
  v_rid bigint;
  v_mbti text;
  v_enneagram text;
  v_reliability text;
begin
  if v_fp is not null then
    select r.id, r.mbti, r.enneagram, r.reliability
      into v_rid, v_mbti, v_enneagram, v_reliability
    from survey_responses r
    where r.survey_id = p_survey_id and r.fingerprint = v_fp;
  end if;
  if v_rid is null and v_uid is not null then
    select r.id, r.mbti, r.enneagram, r.reliability
      into v_rid, v_mbti, v_enneagram, v_reliability
    from survey_responses r
    where r.survey_id = p_survey_id and r.user_id = v_uid;
  end if;
  if v_rid is null then
    return;
  end if;
  return query
  select v_mbti, v_enneagram, v_reliability,
    coalesce((
      select jsonb_object_agg(a.option_id::text, a.value)
      from survey_answers a
      join survey_questions q on q.id = a.question_id and q.qkey = 'main'
      where a.response_id = v_rid and a.option_id is not null and a.value is not null
    ), '{}'::jsonb);
end;
$$;
grant execute on function get_my_matrix_response(bigint, text) to anon, authenticated;

-- 集計（管理者のみ。個人の回答を一般公開しないため）
-- p_group_by: 'all' | 'mbti' | 'enneagram' | 'reliability' | 'mbti_enneagram'
-- group_key は属性値（組み合わせは 'ENFP×7' 形式、どちらかnullの回答は除外）。
-- respondents はそのグループの回答者数（母数）。
drop function if exists matrix_aggregate(bigint, text);
create function matrix_aggregate(p_survey_id bigint, p_group_by text)
returns table(group_key text, item_id bigint, label text, value smallint, votes bigint, respondents bigint)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare
  v_qid bigint;
begin
  if auth.uid() is distinct from 'd614de3e-12b7-4a5e-89aa-27d24a552338'::uuid then
    raise exception '管理者のみ利用できます';
  end if;
  if p_group_by not in ('all', 'mbti', 'enneagram', 'reliability', 'mbti_enneagram') then
    raise exception '集計条件が不正です';
  end if;
  select id into v_qid from survey_questions
  where survey_id = p_survey_id and qkey = 'main';
  if v_qid is null then
    return;
  end if;

  return query
  with resp as (
    select r.id,
           case p_group_by
             when 'all' then 'all'
             when 'mbti' then r.mbti
             when 'enneagram' then r.enneagram
             when 'reliability' then r.reliability
             when 'mbti_enneagram' then
               case when r.mbti is not null and r.enneagram is not null
                    then r.mbti || '×' || r.enneagram end
           end as gk
    from survey_responses r
    where r.survey_id = p_survey_id
  ),
  groups as (
    select gk, count(*)::bigint as n
    from resp
    where gk is not null
    group by gk
    union all
    -- 回答0件でも 'all' は母数0で返す
    select 'all', 0::bigint
    where p_group_by = 'all'
      and not exists (select 1 from resp)
  )
  select g.gk, o.id, o.label, v.val,
         count(a.id)::bigint, g.n
  from groups g
  cross join survey_options o
  cross join (values (4::smallint), (3::smallint), (2::smallint), (1::smallint)) as v(val)
  left join resp rp on rp.gk = g.gk
  left join survey_answers a
    on a.response_id = rp.id and a.option_id = o.id and a.value = v.val
  where o.question_id = v_qid
  group by g.gk, g.n, o.id, o.label, o.sort_order, v.val
  order by g.gk, o.sort_order, o.id, v.val desc;
end;
$$;
grant execute on function matrix_aggregate(bigint, text) to authenticated;

-- 回答一覧（管理者のみ。CSVエクスポート・回答日時確認用）
drop function if exists matrix_responses_admin(bigint);
create function matrix_responses_admin(p_survey_id bigint)
returns table(id bigint, mbti text, enneagram text, reliability text, created_at timestamptz, answers jsonb)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if auth.uid() is distinct from 'd614de3e-12b7-4a5e-89aa-27d24a552338'::uuid then
    raise exception '管理者のみ利用できます';
  end if;
  return query
  select r.id, r.mbti, r.enneagram, r.reliability, r.created_at,
    coalesce((
      select jsonb_object_agg(a.option_id::text, a.value)
      from survey_answers a
      join survey_questions q on q.id = a.question_id and q.qkey = 'main'
      where a.response_id = r.id and a.option_id is not null and a.value is not null
    ), '{}'::jsonb)
  from survey_responses r
  where r.survey_id = p_survey_id
  order by r.created_at desc, r.id desc;
end;
$$;
grant execute on function matrix_responses_admin(bigint) to authenticated;
