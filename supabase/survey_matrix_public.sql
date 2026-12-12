-- 「人から何をされると嬉しい？」(kind='matrix') の集計を一般公開するためのRPC（2026-12-13追加）
-- 既存の管理者用 matrix_aggregate / matrix_responses_admin は変更しない。
-- プライバシー: MBTI別・エニアグラム別は回答者5人未満のグループの内訳を返さない。
-- 公開中の項目（is_published=true）のみ対象（旧14項目の非公開分を除外）。
-- 信頼度スコープは generic 側の generic_reliability_match を流用する
-- （survey_generic_attrs.sql 適用済み前提）。

drop function if exists matrix_public_aggregate(bigint, text, text, text);
drop function if exists matrix_public_group_counts(bigint, text, text);

-- 公開集計: 項目×4択の票数と母数。
-- p_group_by: 'all' | 'mbti' | 'enneagram'
-- p_group_key: 指定時はそのグループのみ（PostgREST 1000行上限対策。136項目×4択=544行/グループ）
-- p_reliability_scope: 'all' | 'self_official' | 'official'
create function matrix_public_aggregate(
  p_survey_id bigint,
  p_group_by text,
  p_group_key text default null,
  p_reliability_scope text default 'all'
)
returns table(group_key text, item_id bigint, label text, sort_order int, value smallint, votes bigint, respondents bigint)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare
  v_qid bigint;
begin
  if p_group_by not in ('all', 'mbti', 'enneagram') then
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
           end as gk
    from survey_responses r
    where r.survey_id = p_survey_id
      and generic_reliability_match(p_reliability_scope, r.reliability)
  ),
  groups as (
    select gk, count(*)::bigint as n
    from resp
    where gk is not null
      and (p_group_key is null or gk = p_group_key)
    group by gk
    -- プライバシー: タイプ別は回答者5人未満の内訳を返さない（'all' は常時返す）
    having p_group_by = 'all' or count(*) >= 5
    union all
    -- 回答0件でも 'all' は母数0で返す
    select 'all', 0::bigint
    where p_group_by = 'all'
      and (p_group_key is null or p_group_key = 'all')
      and not exists (select 1 from resp)
  )
  select g.gk, o.id, o.label, o.sort_order, v.val,
         count(a.id)::bigint, g.n
  from groups g
  cross join survey_options o
  cross join (values (4::smallint), (3::smallint), (2::smallint), (1::smallint)) as v(val)
  left join resp rp on rp.gk = g.gk
  left join survey_answers a
    on a.response_id = rp.id and a.option_id = o.id and a.value = v.val
  where o.question_id = v_qid
    and o.is_published
  group by g.gk, g.n, o.id, o.label, o.sort_order, v.val
  order by g.gk, o.sort_order, o.id, v.val desc;
end;
$$;
grant execute on function matrix_public_aggregate(bigint, text, text, text) to anon, authenticated;

-- 公開用グループ別回答者数（人数表示・内訳非表示判定用）。
-- MBTI別・エニアグラム別は5人未満のグループも件数自体は返す。
create function matrix_public_group_counts(
  p_survey_id bigint,
  p_group_by text,
  p_reliability_scope text default 'all'
)
returns table(group_key text, respondents bigint)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if p_group_by not in ('all', 'mbti', 'enneagram') then
    raise exception '集計条件が不正です';
  end if;

  return query
  with resp as (
    select case p_group_by
             when 'all' then 'all'
             when 'mbti' then r.mbti
             when 'enneagram' then r.enneagram
           end as gk
    from survey_responses r
    where r.survey_id = p_survey_id
      and generic_reliability_match(p_reliability_scope, r.reliability)
  )
  select gk, count(*)::bigint
  from resp
  where gk is not null
  group by gk
  union all
  select 'all', 0::bigint
  where p_group_by = 'all'
    and not exists (select 1 from resp)
  order by 1;
end;
$$;
grant execute on function matrix_public_group_counts(bigint, text, text) to anon, authenticated;
