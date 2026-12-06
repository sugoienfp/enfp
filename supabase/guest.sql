-- 会員登録なし運用（2026-12-06）
-- 一般ユーザーの登録・ログインを廃止し、投票とアンケートはゲストで可能にする。
-- 1人1回の制限は、IPアドレス＋ブラウザ情報のハッシュ（fingerprint）を
-- サーバー側で計算して保持することで行う。生のIPアドレスは保存しない。

-- 端末ごとに発行する匿名ID（ブラウザ保存）を主キーとし、
-- 無い場合はIPアドレス＋ブラウザ情報のハッシュを使う。生の値は保存しない。
drop function if exists cast_axis_vote(bigint, text, text);
drop function if exists cast_wing_vote(bigint, text);
drop function if exists submit_survey_response(bigint, text, text, jsonb);
drop function if exists request_fingerprint();

create or replace function request_fingerprint(p_anon_id text default null) returns text
language sql stable as $$
  select case
    when p_anon_id is not null and length(p_anon_id) >= 8 then md5('anon:' || p_anon_id)
    when coalesce(current_setting('request.headers', true), '') = '' then null
    else md5(
      coalesce(
        nullif(current_setting('request.headers', true)::json ->> 'cf-connecting-ip', ''),
        nullif(current_setting('request.headers', true)::json ->> 'x-real-ip', ''),
        split_part(coalesce(current_setting('request.headers', true)::json ->> 'x-forwarded-for', ''), ',', 1),
        ''
      ) || '|' ||
      coalesce(current_setting('request.headers', true)::json ->> 'user-agent', '')
    )
  end;
$$;

alter table votes_mbti_axis add column if not exists fingerprint text;
alter table votes_wing add column if not exists fingerprint text;
alter table survey_responses add column if not exists fingerprint text;

create unique index if not exists uq_axis_vote_fp
  on votes_mbti_axis (subject_id, axis, fingerprint) where fingerprint is not null;
create unique index if not exists uq_wing_vote_fp
  on votes_wing (subject_id, fingerprint) where fingerprint is not null;
create unique index if not exists uq_survey_resp_fp
  on survey_responses (survey_id, fingerprint) where fingerprint is not null;

-- 軸投票（ゲスト可・同じ人は上書き）
create or replace function cast_axis_vote(p_subject_id bigint, p_axis text, p_choice text, p_anon_id text default null)
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
begin
  if p_axis not in ('IE', 'NS', 'FT', 'JP') then
    raise exception '軸が不正です';
  end if;
  if (p_axis = 'IE' and p_choice not in ('I', 'E'))
     or (p_axis = 'NS' and p_choice not in ('N', 'S'))
     or (p_axis = 'FT' and p_choice not in ('F', 'T'))
     or (p_axis = 'JP' and p_choice not in ('J', 'P')) then
    raise exception '選択が不正です';
  end if;
  if not exists (select 1 from subjects where id = p_subject_id) then
    raise exception '対象が見つかりません';
  end if;
  delete from votes_mbti_axis
  where subject_id = p_subject_id and axis = p_axis
    and ((v_fp is not null and fingerprint = v_fp)
         or (v_uid is not null and user_id = v_uid));
  insert into votes_mbti_axis (subject_id, axis, choice, user_id, fingerprint, is_provisional)
  values (p_subject_id, p_axis, p_choice, v_uid, v_fp, false);
end;
$$;
revoke all on function cast_axis_vote(bigint, text, text, text) from public;
grant execute on function cast_axis_vote(bigint, text, text, text) to anon, authenticated;

-- ウィング投票（ゲスト可・同じ人は上書き）
create or replace function cast_wing_vote(p_subject_id bigint, p_wing text, p_anon_id text default null)
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
begin
  if p_wing not in ('1w9','1w2','2w1','2w3','3w2','3w4','4w3','4w5','5w4','5w6',
                    '6w5','6w7','7w6','7w8','8w7','8w9','9w8','9w1') then
    raise exception 'ウィングが不正です';
  end if;
  if not exists (select 1 from subjects where id = p_subject_id) then
    raise exception '対象が見つかりません';
  end if;
  delete from votes_wing
  where subject_id = p_subject_id
    and ((v_fp is not null and fingerprint = v_fp)
         or (v_uid is not null and user_id = v_uid));
  insert into votes_wing (subject_id, wing, user_id, fingerprint, is_provisional)
  values (p_subject_id, p_wing, v_uid, v_fp, false);
end;
$$;
revoke all on function cast_wing_vote(bigint, text, text) from public;
grant execute on function cast_wing_vote(bigint, text, text) to anon, authenticated;

-- 投票テーブルへの直接書き込みを禁止（RPC経由のみ）
drop policy if exists "votes_mbti_axis_insert_own" on votes_mbti_axis;
drop policy if exists "votes_mbti_axis_update_own" on votes_mbti_axis;
drop policy if exists "votes_mbti_axis_delete_own" on votes_mbti_axis;
drop policy if exists "votes_wing_insert_own" on votes_wing;
drop policy if exists "votes_wing_update_own" on votes_wing;
drop policy if exists "votes_wing_delete_own" on votes_wing;
revoke insert, update, delete on votes_mbti_axis, votes_wing from anon, authenticated;

-- アンケート送信に fingerprint による1人1回制限を追加
create or replace function submit_survey_response(p_survey_id bigint, p_mbti text, p_age text, p_answers jsonb, p_anon_id text default null)
returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_survey surveys%rowtype;
  v_uid uuid := auth.uid();
  v_fp text := request_fingerprint(p_anon_id);
  v_response_id bigint;
  v_q2 bigint; v_q3 bigint; v_q4 bigint; v_q5 bigint;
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
  if v_fp is not null and exists (select 1 from survey_responses where survey_id = p_survey_id and fingerprint = v_fp) then
    raise exception 'このアンケートには既に回答済みです';
  end if;
  select id into v_q2 from survey_questions where survey_id = p_survey_id and qkey = 'q2';
  select id into v_q3 from survey_questions where survey_id = p_survey_id and qkey = 'q3';
  select id into v_q4 from survey_questions where survey_id = p_survey_id and qkey = 'q4';
  select id into v_q5 from survey_questions where survey_id = p_survey_id and qkey = 'q5';
  insert into survey_responses (survey_id, survey_version, user_id, mbti, age_range, fingerprint)
  values (p_survey_id, v_survey.version, v_uid, p_mbti, p_age, v_fp)
  returning id into v_response_id;
  if p_answers ? 'q2' and (p_answers->>'q2') is not null and length(p_answers->>'q2') > 0 then
    insert into survey_answers (response_id, question_id, option_id)
    select v_response_id, v_q2, (p_answers->>'q2')::bigint
    where (p_answers->>'q2')::bigint in (select id from survey_options where question_id = v_q2);
  end if;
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
revoke all on function submit_survey_response(bigint, text, text, jsonb, text) from public;
grant execute on function submit_survey_response(bigint, text, text, jsonb, text) to anon, authenticated;
