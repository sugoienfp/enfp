-- 追加リクエストにタイプ予想（MBTI予想・エニアグラム予想）を追加（2026-12-12）
-- requests への insert は既存の直接insert経路（requests_insert_any ポリシー＋
-- grant insert on requests to anon, authenticated）のまま。新列もテーブル単位の
-- GRANT/ポリシーでカバーされるため追加の権限設定は不要。
-- 値は check 制約で 16タイプ / 18ウィング以外を弾く（null は未選択として許可）。

alter table requests add column if not exists mbti_guess text;
alter table requests add column if not exists enneagram_guess text;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'requests_mbti_guess_check'
  ) then
    alter table requests add constraint requests_mbti_guess_check
      check (
        mbti_guess is null or mbti_guess in (
          'INTJ','INTP','ENTJ','ENTP','INFJ','INFP','ENFJ','ENFP',
          'ISTJ','ISFJ','ESTJ','ESFJ','ISTP','ISFP','ESTP','ESFP'
        )
      );
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'requests_enneagram_guess_check'
  ) then
    alter table requests add constraint requests_enneagram_guess_check
      check (
        enneagram_guess is null or enneagram_guess in (
          '1w9','1w2','2w1','2w3','3w2','3w4','4w3','4w5','5w4',
          '5w6','6w5','6w7','7w6','7w8','8w7','8w9','9w8','9w1'
        )
      );
  end if;
end $$;
