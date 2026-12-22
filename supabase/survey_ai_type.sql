-- AIへの向き合い方16タイプ診断（診断ロジック v1、2026-12-22追加）
-- 既存アンケート ai-agi の保存済み回答から決定的に判定する。回答データは変更しない。
-- フロント側 src/lib/aiType.ts と同じロジック。点数・重みを変える場合は両方更新し版を上げる。

-- 選択肢キー -> 点数（分からない等は null = 欠損）
create or replace function ai_type_option_score(p_qkey text, p_okey text)
returns numeric
language sql immutable as $$
  select case
    when p_qkey in ('q2','q4','q8','q9','q10','q12','q14','q15','q17') then
      case p_okey
        when 'strongly_agree' then 100 when 'somewhat_agree' then 75
        when 'neither' then 50 when 'somewhat_disagree' then 25
        when 'strongly_disagree' then 0 end
    when p_qkey = 'q1' then
      case p_okey
        when 'already' then 100 when 'by_2027' then 95
        when '2028_2030' then 85 when '2031_2040' then 70
        when '2041_2050' then 50 when '2051_2100' then 25
        when 'after_2101' then 10 when 'never' then 0 end
    when p_qkey = 'q3' then
      case p_okey
        when 'under_1m' then 100 when '1m_1y' then 85
        when '1_5y' then 70 when '5_10y' then 55
        when '10_30y' then 30 when 'over_30y' then 10
        when 'never' then 0 end
    when p_qkey = 'q18' then
      case p_okey
        when 'changed_greatly' then 100 when 'changed_somewhat' then 75
        when 'aware_not_changed' then 40 when 'aware_not_considered' then 20
        when 'no_impact' then 0 end
  end;
$$;

-- sel: {"q1":["by_2027"],...} 形式の選択集合から4軸スコアとタイプコードを返す
create or replace function ai_type_scores(p_sel jsonb)
returns jsonb
language plpgsql immutable as $$
declare
  s1 numeric; n1 int; s2 numeric; s3 numeric; n3 int; s4 numeric;
  q9 numeric; q17 numeric; q15 numeric;
  c1 text; c2 text; c3 text; c4 text;
begin
  select avg(v), count(v) into s1, n1 from (values
    (ai_type_option_score('q1', p_sel -> 'q1' ->> 0)),
    (ai_type_option_score('q2', p_sel -> 'q2' ->> 0)),
    (ai_type_option_score('q3', p_sel -> 'q3' ->> 0)),
    (ai_type_option_score('q4', p_sel -> 'q4' ->> 0))
  ) t(v);
  if n1 < 2 then s1 := null; end if;

  q9 := ai_type_option_score('q9', p_sel -> 'q9' ->> 0);
  q17 := ai_type_option_score('q17', p_sel -> 'q17' ->> 0);
  s2 := case when q9 is null then null
             when q17 is null then q9
             else (q9 * 2 + q17) / 3 end;

  q15 := ai_type_option_score('q15', p_sel -> 'q15' ->> 0);
  select avg(v), count(v) into s3, n3 from (values
    (ai_type_option_score('q8', p_sel -> 'q8' ->> 0)),
    (ai_type_option_score('q10', p_sel -> 'q10' ->> 0)),
    (ai_type_option_score('q12', p_sel -> 'q12' ->> 0)),
    (ai_type_option_score('q14', p_sel -> 'q14' ->> 0)),
    (case when q15 is null then null else 100 - q15 end)
  ) t(v);
  if n3 < 2 then s3 := null; end if;

  s4 := ai_type_option_score('q18', p_sel -> 'q18' ->> 0);

  c1 := case when s1 is null then null when s1 > 50 then 'R' else 'E' end;
  c2 := case when s2 is null then null when s2 > 50 then 'A' else 'S' end;
  c3 := case when s3 is null then null when s3 > 50 then 'I' else 'H' end;
  c4 := case when s4 is null then null when s4 > 50 then 'P' else 'O' end;

  return jsonb_build_object(
    'version', 1,
    'axis1', s1, 'axis2', s2, 'axis3', s3, 'axis4', s4,
    'code', case when c1 is not null and c2 is not null and c3 is not null and c4 is not null
                 then c1 || c2 || c3 || c4 end
  );
end;
$$;

-- AIタイプ集計。p_filters は form_survey_aggregate と同じ形式・同じ公開ルール
-- （職業・専攻は総回答30件未満では絞り込み不可、MBTI×年齢/職業のクロスは不可）。
-- 個人の回答そのものは返さず、集計値だけを返す。
create or replace function ai_type_aggregate(
  p_survey_id bigint,
  p_filters jsonb default '{}'::jsonb
)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_total_all bigint;
  v_result jsonb;
  v_has_mbti boolean;
  v_has_age_job boolean;
begin
  if not exists (select 1 from surveys where id = p_survey_id and kind = 'form') then
    raise exception 'アンケートが見つかりません';
  end if;
  p_filters := coalesce(p_filters, '{}'::jsonb);
  if exists (
    select 1 from jsonb_object_keys(p_filters) as k
    where k not in ('a3', 'a1', 'a2', 'a5', 'a4', 'b1', 'b2', 'b3')
  ) then
    raise exception '絞り込み条件が不正です';
  end if;

  drop table if exists _ai_resp;
  create temp table _ai_resp on commit drop as
  select r.id,
    coalesce((
      select jsonb_object_agg(q.qkey, keys)
      from (
        select q2.qkey, jsonb_agg(o.okey order by o.sort_order) as keys
        from survey_answers a
        join survey_questions q2 on q2.id = a.question_id
        join survey_options o on o.id = a.option_id and o.okey is not null
        where a.response_id = r.id
        group by q2.qkey
      ) q
    ), '{}'::jsonb) as sel,
    (select a.value from survey_answers a
       join survey_questions q on q.id = a.question_id
      where a.response_id = r.id and q.qkey = 'q6' and a.value is not null
      limit 1) as pdoom
  from survey_responses r
  where r.survey_id = p_survey_id;

  select count(*) into v_total_all from _ai_resp;

  v_has_mbti := jsonb_typeof(p_filters -> 'a3') = 'array'
    and jsonb_array_length(p_filters -> 'a3') > 0;
  v_has_age_job :=
    (jsonb_typeof(p_filters -> 'a1') = 'array' and jsonb_array_length(p_filters -> 'a1') > 0)
    or (jsonb_typeof(p_filters -> 'a2') = 'array' and jsonb_array_length(p_filters -> 'a2') > 0);
  if v_has_mbti and v_has_age_job then
    return jsonb_build_object('blocked_cross', true, 'total_all', v_total_all);
  end if;
  if v_total_all < 30 and (
    (jsonb_typeof(p_filters -> 'a2') = 'array' and jsonb_array_length(p_filters -> 'a2') > 0)
    or (jsonb_typeof(p_filters -> 'a5') = 'array' and jsonb_array_length(p_filters -> 'a5') > 0)
  ) then
    return jsonb_build_object('hidden_attribute', true, 'total_all', v_total_all);
  end if;

  -- 絞り込み（設問内OR・設問間AND）
  delete from _ai_resp r
  where exists (
    select 1 from jsonb_each(p_filters) f(k, v)
    where jsonb_typeof(f.v) = 'array' and jsonb_array_length(f.v) > 0
      and not exists (
        select 1 from jsonb_array_elements_text(f.v) want
        where r.sel -> f.k @> jsonb_build_array(want)
      )
  );

  alter table _ai_resp add column diag jsonb;
  update _ai_resp set diag = ai_type_scores(sel) where true;

  select jsonb_build_object(
    'version', 1,
    'total_all', v_total_all,
    'total', (select count(*) from _ai_resp),
    'typed', (select count(*) from _ai_resp where diag ->> 'code' is not null),
    'type_counts', coalesce((
      select jsonb_agg(jsonb_build_object('code', code, 'count', n) order by code)
      from (select diag ->> 'code' as code, count(*) n from _ai_resp
            where diag ->> 'code' is not null group by 1) t
    ), '[]'::jsonb),
    'mbti_type_counts', coalesce((
      select jsonb_agg(jsonb_build_object('mbti', mbti, 'code', code, 'count', n))
      from (select coalesce(sel -> 'a3' ->> 0, 'unknown') as mbti,
                   diag ->> 'code' as code, count(*) n
            from _ai_resp where diag ->> 'code' is not null group by 1, 2) t
    ), '[]'::jsonb),
    'mbti_axis_avg', coalesce((
      select jsonb_agg(jsonb_build_object(
        'mbti', mbti, 'n', n,
        'axis1', a1, 'axis1_n', n1, 'axis2', a2, 'axis2_n', n2,
        'axis3', a3, 'axis3_n', n3, 'axis4', a4, 'axis4_n', n4))
      from (
        select coalesce(sel -> 'a3' ->> 0, 'unknown') as mbti, count(*) n,
          round(avg((diag ->> 'axis1')::numeric), 1) a1,
          count(diag ->> 'axis1') n1,
          round(avg((diag ->> 'axis2')::numeric), 1) a2,
          count(diag ->> 'axis2') n2,
          round(avg((diag ->> 'axis3')::numeric), 1) a3,
          count(diag ->> 'axis3') n3,
          round(avg((diag ->> 'axis4')::numeric), 1) a4,
          count(diag ->> 'axis4') n4
        from _ai_resp group by 1
      ) t
    ), '[]'::jsonb),
    'type_stats', coalesce((
      select jsonb_agg(jsonb_build_object(
        'code', b.code, 'n', b.n,
        'pdoom_n', b.pdoom_n, 'pdoom_mean', b.pdoom_mean, 'pdoom_median', b.pdoom_median,
        'paid_n', b.paid_n, 'paid_denom', b.paid_denom,
        'c1_agree_n', b.c1_agree_n, 'c1_n', b.c1_n,
        'q1_counts', q1c.counts, 'q18_counts', q18c.counts))
      from (
        select diag ->> 'code' as code, count(*) n,
          count(pdoom) pdoom_n,
          round(avg(pdoom)::numeric, 1) pdoom_mean,
          percentile_cont(0.5) within group (order by pdoom) pdoom_median,
          count(*) filter (where sel -> 'b2' @> '["personal_paid"]'::jsonb
                              or sel -> 'b2' @> '["org_partial"]'::jsonb) paid_n,
          count(*) filter (where sel ? 'b2'
                              and not (sel -> 'b2' @> '["not_using"]'::jsonb)) paid_denom,
          count(*) filter (where sel -> 'c1' ->> 0 in ('strongly_agree','somewhat_agree')) c1_agree_n,
          count(*) filter (where sel -> 'c1' ->> 0 in
            ('strongly_agree','somewhat_agree','neither','somewhat_disagree','strongly_disagree')) c1_n
        from _ai_resp
        where diag ->> 'code' is not null
        group by diag ->> 'code'
      ) b
      left join lateral (
        select coalesce(jsonb_object_agg(k, c), '{}'::jsonb) as counts from (
          select sel -> 'q1' ->> 0 as k, count(*) c from _ai_resp
          where diag ->> 'code' = b.code and sel -> 'q1' ->> 0 is not null
          group by 1) s
      ) q1c on true
      left join lateral (
        select coalesce(jsonb_object_agg(k, c), '{}'::jsonb) as counts from (
          select sel -> 'q18' ->> 0 as k, count(*) c from _ai_resp
          where diag ->> 'code' = b.code and sel -> 'q18' ->> 0 is not null
          group by 1) s
      ) q18c on true
    ), '[]'::jsonb)
  ) into v_result;

  return v_result;
end;
$$;
revoke all on function ai_type_aggregate(bigint, jsonb) from public;
grant execute on function ai_type_aggregate(bigint, jsonb) to anon, authenticated;
revoke all on function ai_type_scores(jsonb) from public;
revoke all on function ai_type_option_score(text, text) from public;
