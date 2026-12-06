-- 性格類型データベース：Row Level Security (RLS) 設定
-- schema.sql の実行後に、SQL Editor でこのファイルを実行する。
--
-- 方針:
--   読み取り（カテゴリー・対象・投票集計） …… 全員可（未ログイン含む）
--   投票の書き込み                    …… ログイン中ユーザー本人の分のみ
--   プロフィールの読み書き             …… 本人の分のみ
--   リクエスト送信                    …… 誰でも送信可。閲覧は管理者（service_role）のみ

-- ========== categories ==========
alter table categories enable row level security;

drop policy if exists "categories_select_all" on categories;
create policy "categories_select_all"
  on categories for select
  using (true);
-- 書き込みポリシーは作らない（管理はダッシュボード / service_role 経由のみ）

-- ========== subjects ==========
alter table subjects enable row level security;

drop policy if exists "subjects_select_all" on subjects;
create policy "subjects_select_all"
  on subjects for select
  using (true);

-- ========== votes_mbti_axis ==========
alter table votes_mbti_axis enable row level security;

drop policy if exists "votes_mbti_axis_select_all" on votes_mbti_axis;
create policy "votes_mbti_axis_select_all"
  on votes_mbti_axis for select
  using (true);

drop policy if exists "votes_mbti_axis_insert_own" on votes_mbti_axis;
create policy "votes_mbti_axis_insert_own"
  on votes_mbti_axis for insert
  with check (auth.uid() = user_id and is_provisional = false);

drop policy if exists "votes_mbti_axis_update_own" on votes_mbti_axis;
create policy "votes_mbti_axis_update_own"
  on votes_mbti_axis for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id and is_provisional = false);

drop policy if exists "votes_mbti_axis_delete_own" on votes_mbti_axis;
create policy "votes_mbti_axis_delete_own"
  on votes_mbti_axis for delete
  using (auth.uid() = user_id);

-- ========== votes_wing ==========
alter table votes_wing enable row level security;

drop policy if exists "votes_wing_select_all" on votes_wing;
create policy "votes_wing_select_all"
  on votes_wing for select
  using (true);

drop policy if exists "votes_wing_insert_own" on votes_wing;
create policy "votes_wing_insert_own"
  on votes_wing for insert
  with check (auth.uid() = user_id and is_provisional = false);

drop policy if exists "votes_wing_update_own" on votes_wing;
create policy "votes_wing_update_own"
  on votes_wing for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id and is_provisional = false);

drop policy if exists "votes_wing_delete_own" on votes_wing;
create policy "votes_wing_delete_own"
  on votes_wing for delete
  using (auth.uid() = user_id);

-- ========== profiles ==========
alter table profiles enable row level security;

drop policy if exists "profiles_select_own" on profiles;
create policy "profiles_select_own"
  on profiles for select
  using (auth.uid() = user_id);

drop policy if exists "profiles_insert_own" on profiles;
create policy "profiles_insert_own"
  on profiles for insert
  with check (auth.uid() = user_id);

drop policy if exists "profiles_update_own" on profiles;
create policy "profiles_update_own"
  on profiles for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "profiles_delete_own" on profiles;
create policy "profiles_delete_own"
  on profiles for delete
  using (auth.uid() = user_id);

-- ========== requests ==========
alter table requests enable row level security;

-- 送信は誰でも可（ログイン時は user_id が自分のものの場合のみ）
drop policy if exists "requests_insert_any" on requests;
create policy "requests_insert_any"
  on requests for insert
  with check (user_id is null or auth.uid() = user_id);
-- 閲覧ポリシーは作らない：
--   anon / authenticated からは読めず、管理者は service_role（RLSバイパス）で確認する。

-- ========== 権限（GRANT） ==========
-- Management API 経由で作ったテーブルにはデフォルト権限が付かないため明示する
grant select on categories, subjects, votes_mbti_axis, votes_wing to anon, authenticated;
grant insert, update, delete on votes_mbti_axis, votes_wing to authenticated;
grant select, insert, update, delete on profiles to authenticated;
grant insert on requests to anon, authenticated;
grant update on requests to authenticated;
grant select on requests to authenticated; -- 2026-12-06: 管理者画面の読込に必要（SELECT権限漏れで「リクエストを読み込めませんでした」が出ていた）
grant usage, select on all sequences in schema public to anon, authenticated;

-- ========== 管理者（オーナー）のみ閲覧 ==========
-- オーナーの user_id はデプロイ環境ごとに異なる。実値はDBにのみ設定し、ここには書かない。
-- requests_select_owner / requests_update_owner / profiles_select_owner を
-- オーナーの auth.uid() で作成すること。
