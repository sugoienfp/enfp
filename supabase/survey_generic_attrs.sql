-- 汎用アンケート回答者属性の追加（2026-12-12）
-- エニアグラム（ウィングまで・任意）と信頼度（casual/self/official）を
-- survey_responses に追加し、generic系RPCを属性対応版に置き換える。
-- classic アンケート（christmas-presents）の行は両列とも null のままで影響なし。
-- 冪等: 再実行しても重複・エラーにならない。

alter table survey_responses add column if not exists enneagram text;
alter table survey_responses add column if not exists reliability text;

-- 信頼度スコープ判定。'all' は全員（信頼度未回答=null も含む）、
-- 'self_official' は self/official、'official' は official のみ。
-- 未知のスコープは 'all' として扱う。
create or replace function generic_reliability_match(p_scope text, p_reliability text)
returns boolean
language sql immutable as $$
  select case
    when p_scope = 'official' then p_reliability = 'official'
    when p_scope = 'self_official' then p_reliability in ('self', 'official')
    else true
  end;
$$;

-- 旧シグネチャを落とす（新版はデフォルト引数つきなので旧フロントの
-- 名前付き引数呼び出しもそのまま解決できる）
drop function if exists submit_generic_survey(bigint, text, bigint[], text, text);
drop function if exists submit_generic_survey(bigint, text, bigint[], text, text, text, text);
drop function if exists get_my_generic_response(bigint, text);
drop function if exists generic_ranking(bigint, text, text);
drop function if exists generic_ranking(bigint, text, text, text);
drop function if exists generic_by_mbti(bigint, text, text);
drop function if exists generic_by_mbti(bigint, text, text, text);
drop function if exists generic_type_counts(bigint);
drop function if exists generic_type_counts(bigint, text);
drop function if exists generic_by_enneagram(bigint, text, text, text);
drop function if exists generic_enneagram_counts(bigint, text);

-- 送信（検証つき・回答変更は上書き・security definer）
-- deadlineトリガーは survey_responses の insert 時にしか発火しないため、
-- 更新時も含めて status / ends_at はこの関数内で必ず確認する。
create function submit_generic_survey(
  p_survey_id bigint, p_mbti text, p_option_ids bigint[], p_free_text text, p_anon_id text,
  p_enneagram text default null, p_reliability text default null
)
returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_survey surveys%rowtype;
  v_q survey_questions%rowtype;
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
  v_ids bigint[];
  v_has_exclusive boolean;
  v_free_id bigint;
  v_free text := nullif(trim(coalesce(p_free_text, '')), '');
  v_enneagram text := nullif(trim(coalesce(p_enneagram, '')), '');
  v_reliability text := nullif(trim(coalesce(p_reliability, '')), '');
  v_response_id bigint;
begin
  select * into v_survey from surveys where id = p_survey_id and kind = 'generic';
  if not found or v_survey.status <> 'open'
     or (v_survey.ends_at is not null and now() > v_survey.ends_at) then
    raise exception 'このアンケートは受付を終了しています';
  end if;
  if p_mbti is null or p_mbti not in ('INTJ','INTP','ENTJ','ENTP','INFJ','INFP','ENFJ','ENFP','ISTJ','ISFJ','ESTJ','ESFJ','ISTP','ISFP','ESTP','ESFP','不明・未診断') then
    raise exception 'MBTIを選択してください';
  end if;
  if v_enneagram is not null and v_enneagram not in ('1w9','1w2','2w1','2w3','3w2','3w4','4w3','4w5','5w4','5w6','6w5','6w7','7w6','7w8','8w7','8w9','9w8','9w1') then
    raise exception 'エニアグラムの値が不正です';
  end if;
  if v_reliability is not null and v_reliability not in ('casual','self','official') then
    raise exception '信頼度の値が不正です';
  end if;
  select * into v_q from survey_questions
  where survey_id = p_survey_id and qkey = 'main';
  if not found then
    raise exception '質問が見つかりません';
  end if;

  -- 対象質問の公開中選択肢のみ受理（重複は除去）
  select coalesce(array_agg(distinct o.id), '{}'::bigint[]) into v_ids
  from survey_options o
  where o.question_id = v_q.id and o.is_published
    and o.id = any (coalesce(p_option_ids, '{}'::bigint[]));

  -- exclusive（「特にない」等）が含まれる場合は他選択肢と自由記述を除去。
  -- exclusive同士も同時選択不可とし、並び順で最初の1つだけ残す。
  select exists (
    select 1 from survey_options o where o.id = any (v_ids) and o.exclusive
  ) into v_has_exclusive;
  if v_has_exclusive then
    select array[o.id] into v_ids
    from survey_options o
    where o.id = any (v_ids) and o.exclusive
    order by o.sort_order, o.id
    limit 1;
    v_free := null;
  end if;

  -- 自由記述は is_free_text 選択肢が選ばれているときだけ保存する
  select id into v_free_id from survey_options
  where question_id = v_q.id and is_free_text and is_published
  order by sort_order, id limit 1;
  if not v_q.allow_free_text or v_free_id is null or not (v_free_id = any (v_ids)) then
    v_free := null;
  end if;

  if coalesce(array_length(v_ids, 1), 0) = 0 then
    raise exception '1つ以上選択してください';
  end if;
  if v_q.qtype = 'single' and array_length(v_ids, 1) > 1 then
    raise exception '1つだけ選択してください';
  end if;
  if v_q.max_choices is not null and array_length(v_ids, 1) > v_q.max_choices then
    raise exception '最大%つまで選択できます', v_q.max_choices;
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
    set mbti = p_mbti,
        enneagram = v_enneagram,
        reliability = v_reliability,
        fingerprint = coalesce(fingerprint, v_fp),
        user_id = coalesce(user_id, v_uid)
    where id = v_response_id;
    delete from survey_answers
    where response_id = v_response_id and question_id = v_q.id;
  else
    insert into survey_responses (survey_id, survey_version, user_id, mbti, enneagram, reliability, fingerprint)
    values (p_survey_id, v_survey.version, v_uid, p_mbti, v_enneagram, v_reliability, v_fp)
    returning id into v_response_id;
  end if;

  insert into survey_answers (response_id, question_id, option_id, text_value)
  select v_response_id, v_q.id, o.id,
         case when o.id = v_free_id then left(v_free, 1000) end
  from survey_options o
  where o.id = any (v_ids);

  return v_response_id;
end;
$$;
revoke all on function submit_generic_survey(bigint, text, bigint[], text, text, text, text) from public;
grant execute on function submit_generic_survey(bigint, text, bigint[], text, text, text, text) to anon, authenticated;

-- 自分の既存回答（回答変更画面の初期値用）。無ければ0行。
create function get_my_generic_response(p_survey_id bigint, p_anon_id text)
returns table(mbti text, enneagram text, reliability text, option_ids bigint[], free_text text)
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
      select array_agg(a.option_id order by a.option_id)
      from survey_answers a
      join survey_questions q on q.id = a.question_id and q.qkey = 'main'
      where a.response_id = v_rid and a.option_id is not null
    ), '{}'::bigint[]),
    (
      select a.text_value
      from survey_answers a
      join survey_questions q on q.id = a.question_id and q.qkey = 'main'
      join survey_options o on o.id = a.option_id and o.is_free_text
      where a.response_id = v_rid
      limit 1
    );
end;
$$;
revoke all on function get_my_generic_response(bigint, text) from public;
grant execute on function get_my_generic_response(bigint, text) to anon, authenticated;

-- ランキング。p_level: 'option'（選択人数）/ 'small' / 'big'（配下を1つ以上選んだ
-- ユニーク回答者数）。非公開選択肢も過去データとして集計に含める。
-- p_reliability_scope で母数と票の両方を信頼度で絞る。
create function generic_ranking(
  p_survey_id bigint, p_level text, p_mbti text default null,
  p_reliability_scope text default 'all'
)
returns table(item_id bigint, label text, parent_label text, votes bigint, respondents bigint)
language plpgsql stable security definer set search_path = public as $$
declare
  v_qid bigint;
  v_resp bigint;
begin
  select id into v_qid from survey_questions
  where survey_id = p_survey_id and qkey = 'main';
  if v_qid is null then
    return;
  end if;
  select count(*) into v_resp from survey_responses
  where survey_id = p_survey_id and (p_mbti is null or mbti = p_mbti)
    and generic_reliability_match(p_reliability_scope, reliability);

  if p_level = 'option' then
    return query
    select o.id, o.label, c.label,
           count(distinct a.response_id)::bigint, v_resp
    from survey_options o
    left join survey_option_categories c on c.id = o.category_id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and (p_mbti is null or mbti = p_mbti)
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where o.question_id = v_qid
    group by o.id, o.label, c.label, o.sort_order
    order by count(distinct a.response_id) desc, o.sort_order, o.id;
  elsif p_level = 'small' then
    return query
    select c.id, c.label, p.label,
           count(distinct a.response_id)::bigint, v_resp
    from survey_option_categories c
    join survey_option_categories p on p.id = c.parent_id
    left join survey_options o on o.category_id = c.id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and (p_mbti is null or mbti = p_mbti)
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where c.question_id = v_qid and c.parent_id is not null
    group by c.id, c.label, p.label, p.sort_order, c.sort_order
    order by count(distinct a.response_id) desc, p.sort_order, c.sort_order, c.id;
  elsif p_level = 'big' then
    return query
    select c.id, c.label, null::text,
           count(distinct a.response_id)::bigint, v_resp
    from survey_option_categories c
    left join survey_option_categories sub
      on sub.parent_id = c.id or sub.id = c.id
    left join survey_options o on o.category_id = sub.id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and (p_mbti is null or mbti = p_mbti)
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where c.question_id = v_qid and c.parent_id is null
    group by c.id, c.label, c.sort_order
    order by count(distinct a.response_id) desc, c.sort_order, c.id;
  end if;
end;
$$;
revoke all on function generic_ranking(bigint, text, text, text) from public;
grant execute on function generic_ranking(bigint, text, text, text) to anon, authenticated;

-- MBTIタイプ別ランキング（不明・未診断は除く）。respondents はタイプ内回答者数。
-- p_mbti 指定時はそのタイプのみ返す（全タイプ×全選択肢はPostgRESTの1000行上限に
-- かかるため、画面・CSVからはタイプごとに取得すること）。
create function generic_by_mbti(
  p_survey_id bigint, p_level text, p_mbti text default null,
  p_reliability_scope text default 'all'
)
returns table(mbti text, item_id bigint, label text, parent_label text, votes bigint, respondents bigint)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare
  v_qid bigint;
begin
  select id into v_qid from survey_questions
  where survey_id = p_survey_id and qkey = 'main';
  if v_qid is null then
    return;
  end if;

  if p_level = 'option' then
    return query
    with types as (
      select r.mbti as t, count(*)::bigint as n
      from survey_responses r
      where r.survey_id = p_survey_id and r.mbti <> '不明・未診断'
        and (p_mbti is null or r.mbti = p_mbti)
        and generic_reliability_match(p_reliability_scope, r.reliability)
      group by r.mbti
    )
    select ty.t, o.id, o.label, c.label,
           count(distinct a.response_id)::bigint, ty.n
    from types ty
    cross join survey_options o
    left join survey_option_categories c on c.id = o.category_id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and mbti = ty.t
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where o.question_id = v_qid
    group by ty.t, ty.n, o.id, o.label, c.label, o.sort_order
    order by ty.t, count(distinct a.response_id) desc, o.sort_order, o.id;
  elsif p_level = 'small' then
    return query
    with types as (
      select r.mbti as t, count(*)::bigint as n
      from survey_responses r
      where r.survey_id = p_survey_id and r.mbti <> '不明・未診断'
        and (p_mbti is null or r.mbti = p_mbti)
        and generic_reliability_match(p_reliability_scope, r.reliability)
      group by r.mbti
    )
    select ty.t, c.id, c.label, p.label,
           count(distinct a.response_id)::bigint, ty.n
    from types ty
    cross join survey_option_categories c
    join survey_option_categories p on p.id = c.parent_id
    left join survey_options o on o.category_id = c.id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and mbti = ty.t
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where c.question_id = v_qid and c.parent_id is not null
    group by ty.t, ty.n, c.id, c.label, p.label, p.sort_order, c.sort_order
    order by ty.t, count(distinct a.response_id) desc, p.sort_order, c.sort_order, c.id;
  elsif p_level = 'big' then
    return query
    with types as (
      select r.mbti as t, count(*)::bigint as n
      from survey_responses r
      where r.survey_id = p_survey_id and r.mbti <> '不明・未診断'
        and (p_mbti is null or r.mbti = p_mbti)
        and generic_reliability_match(p_reliability_scope, r.reliability)
      group by r.mbti
    )
    select ty.t, c.id, c.label, null::text,
           count(distinct a.response_id)::bigint, ty.n
    from types ty
    cross join survey_option_categories c
    left join survey_option_categories sub
      on sub.parent_id = c.id or sub.id = c.id
    left join survey_options o on o.category_id = sub.id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and mbti = ty.t
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where c.question_id = v_qid and c.parent_id is null
    group by ty.t, ty.n, c.id, c.label, c.sort_order
    order by ty.t, count(distinct a.response_id) desc, c.sort_order, c.id;
  end if;
end;
$$;
revoke all on function generic_by_mbti(bigint, text, text, text) from public;
grant execute on function generic_by_mbti(bigint, text, text, text) to anon, authenticated;

-- エニアグラム（ウィング）別ランキング（未回答=null は除く）。
-- respondents はウィング内回答者数。p_enneagram 指定時はそのウィングのみ返す
-- （全ウィング×全選択肢はPostgRESTの1000行上限にかかるため）。
create function generic_by_enneagram(
  p_survey_id bigint, p_level text, p_enneagram text default null,
  p_reliability_scope text default 'all'
)
returns table(enneagram text, item_id bigint, label text, parent_label text, votes bigint, respondents bigint)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare
  v_qid bigint;
begin
  select id into v_qid from survey_questions
  where survey_id = p_survey_id and qkey = 'main';
  if v_qid is null then
    return;
  end if;

  if p_level = 'option' then
    return query
    with wings as (
      select r.enneagram as t, count(*)::bigint as n
      from survey_responses r
      where r.survey_id = p_survey_id and r.enneagram is not null
        and (p_enneagram is null or r.enneagram = p_enneagram)
        and generic_reliability_match(p_reliability_scope, r.reliability)
      group by r.enneagram
    )
    select w.t, o.id, o.label, c.label,
           count(distinct a.response_id)::bigint, w.n
    from wings w
    cross join survey_options o
    left join survey_option_categories c on c.id = o.category_id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and enneagram = w.t
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where o.question_id = v_qid
    group by w.t, w.n, o.id, o.label, c.label, o.sort_order
    order by w.t, count(distinct a.response_id) desc, o.sort_order, o.id;
  elsif p_level = 'small' then
    return query
    with wings as (
      select r.enneagram as t, count(*)::bigint as n
      from survey_responses r
      where r.survey_id = p_survey_id and r.enneagram is not null
        and (p_enneagram is null or r.enneagram = p_enneagram)
        and generic_reliability_match(p_reliability_scope, r.reliability)
      group by r.enneagram
    )
    select w.t, c.id, c.label, p.label,
           count(distinct a.response_id)::bigint, w.n
    from wings w
    cross join survey_option_categories c
    join survey_option_categories p on p.id = c.parent_id
    left join survey_options o on o.category_id = c.id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and enneagram = w.t
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where c.question_id = v_qid and c.parent_id is not null
    group by w.t, w.n, c.id, c.label, p.label, p.sort_order, c.sort_order
    order by w.t, count(distinct a.response_id) desc, p.sort_order, c.sort_order, c.id;
  elsif p_level = 'big' then
    return query
    with wings as (
      select r.enneagram as t, count(*)::bigint as n
      from survey_responses r
      where r.survey_id = p_survey_id and r.enneagram is not null
        and (p_enneagram is null or r.enneagram = p_enneagram)
        and generic_reliability_match(p_reliability_scope, r.reliability)
      group by r.enneagram
    )
    select w.t, c.id, c.label, null::text,
           count(distinct a.response_id)::bigint, w.n
    from wings w
    cross join survey_option_categories c
    left join survey_option_categories sub
      on sub.parent_id = c.id or sub.id = c.id
    left join survey_options o on o.category_id = sub.id
    left join survey_answers a on a.option_id = o.id
      and a.response_id in (
        select id from survey_responses
        where survey_id = p_survey_id and enneagram = w.t
          and generic_reliability_match(p_reliability_scope, reliability)
      )
    where c.question_id = v_qid and c.parent_id is null
    group by w.t, w.n, c.id, c.label, c.sort_order
    order by w.t, count(distinct a.response_id) desc, c.sort_order, c.id;
  end if;
end;
$$;
revoke all on function generic_by_enneagram(bigint, text, text, text) from public;
grant execute on function generic_by_enneagram(bigint, text, text, text) to anon, authenticated;

-- タイプ別回答者数（不明・未診断含む）
create function generic_type_counts(
  p_survey_id bigint, p_reliability_scope text default 'all'
)
returns table(mbti text, respondents bigint)
language sql stable security definer set search_path = public as $$
  select mbti, count(*)::bigint
  from survey_responses
  where survey_id = p_survey_id
    and generic_reliability_match(p_reliability_scope, reliability)
  group by mbti
  order by count(*) desc, mbti;
$$;
revoke all on function generic_type_counts(bigint, text) from public;
grant execute on function generic_type_counts(bigint, text) to anon, authenticated;

-- ウィング別回答者数（未回答=null は除く）
create function generic_enneagram_counts(
  p_survey_id bigint, p_reliability_scope text default 'all'
)
returns table(enneagram text, respondents bigint)
language sql stable security definer set search_path = public as $$
  select enneagram, count(*)::bigint
  from survey_responses
  where survey_id = p_survey_id and enneagram is not null
    and generic_reliability_match(p_reliability_scope, reliability)
  group by enneagram
  order by count(*) desc, enneagram;
$$;
revoke all on function generic_enneagram_counts(bigint, text) from public;
grant execute on function generic_enneagram_counts(bigint, text) to anon, authenticated;
