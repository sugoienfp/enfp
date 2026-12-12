-- matrix型アンケート「人から何をされると嬉しい？」エニアグラムをウィングまで（18択）に変更（2026-12-12）
-- 既存回答の enneagram は null のためデータ移行は不要。
-- matrix_aggregate の enneagram / mbti_enneagram グループは enneagram 列の値をそのまま
-- group_key に使うため変更不要（組み合わせは 'ENFP×7w6' 形式になる）。
-- 冪等: 再実行可。

-- 送信（検証つき・回答変更は上書き・security definer）
-- p_answers は {"option_id": value} 形式。全公開項目への回答必須、value は 1〜4 のみ。
-- 属性は null か正規値のみ（enneagram はウィングまで18択）。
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
