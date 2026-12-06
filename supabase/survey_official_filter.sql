-- 公式受検者のみ絞り込み（2026-12-06）
-- Q2「MBTIの自己認識について」で「MBTI®公式を受検したことがある」を選んだ回答者のみに絞る。
-- 既存の4引数版は残し、p_official_only 付きの5引数版をオーバーロードとして追加する。

create or replace function survey_ranking(p_survey_id bigint, p_qkey text, p_mbti text default null, p_age text default null, p_official_only boolean default false)
returns table(option_label text, votes bigint, respondents bigint)
language sql stable security definer set search_path = public as $$
  with resp as (
    select id from survey_responses
    where survey_id = p_survey_id
      and (p_mbti is null or mbti = p_mbti)
      and (p_age is null or age_range = p_age)
      and (not p_official_only or exists (
        select 1 from survey_answers a2
        join survey_options o2 on o2.id = a2.option_id
        join survey_questions q2 on q2.id = o2.question_id and q2.survey_id = p_survey_id and q2.qkey = 'q2'
        where a2.response_id = survey_responses.id
          and o2.label = 'MBTI®公式を受検したことがある'
      ))
  ), n as (select count(*)::bigint as cnt from resp)
  select o.label, count(a.id)::bigint, (select cnt from n)
  from survey_options o
  join survey_questions q on q.id = o.question_id and q.survey_id = p_survey_id and q.qkey = p_qkey
  left join survey_answers a on a.option_id = o.id and a.response_id in (select id from resp)
  group by o.label, o.sort_order
  having (select cnt from n) >= 1
  order by count(a.id) desc, o.sort_order;
$$;
grant execute on function survey_ranking(bigint, text, text, text, boolean) to anon, authenticated;

create or replace function survey_respondent_count(p_survey_id bigint, p_mbti text default null, p_age text default null, p_official_only boolean default false)
returns bigint
language sql stable security definer set search_path = public as $$
  select count(*)::bigint from survey_responses
  where survey_id = p_survey_id
    and (p_mbti is null or mbti = p_mbti)
    and (p_age is null or age_range = p_age)
    and (not p_official_only or exists (
      select 1 from survey_answers a2
      join survey_options o2 on o2.id = a2.option_id
      join survey_questions q2 on q2.id = o2.question_id and q2.survey_id = p_survey_id and q2.qkey = 'q2'
      where a2.response_id = survey_responses.id
        and o2.label = 'MBTI®公式を受検したことがある'
    ));
$$;
grant execute on function survey_respondent_count(bigint, text, text, boolean) to anon, authenticated;
