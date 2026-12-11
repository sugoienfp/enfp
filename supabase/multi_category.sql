-- カテゴリ多対多＋親子関係（2026-12-11）
-- subjects.category_id は「主カテゴリー」として残し、所属は subject_categories で管理する。
-- 詳細ページ・ID・投票・コメントは対象に紐づくため、カテゴリ変更で消えない。

alter table categories
  add column if not exists parent_id bigint references categories(id) on delete set null;

create table if not exists subject_categories (
  subject_id bigint not null references subjects(id) on delete cascade,
  category_id bigint not null references categories(id) on delete cascade,
  primary key (subject_id, category_id)
);
create index if not exists idx_subject_categories_category
  on subject_categories (category_id);

-- 既存の主カテゴリーを所属として移行
insert into subject_categories (subject_id, category_id)
select id, category_id from subjects where category_id is not null
on conflict do nothing;

alter table subject_categories enable row level security;
drop policy if exists subject_categories_select_all on subject_categories;
create policy subject_categories_select_all on subject_categories
  for select using (true);
drop policy if exists subject_categories_insert_owner on subject_categories;
create policy subject_categories_insert_owner on subject_categories
  for insert with check (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');
drop policy if exists subject_categories_delete_owner on subject_categories;
create policy subject_categories_delete_owner on subject_categories
  for delete using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');
grant select on subject_categories to anon, authenticated;
grant insert, delete on subject_categories to authenticated;

-- 管理画面からカテゴリーを作成・編集できるように（オーナーのみ）
drop policy if exists categories_insert_owner on categories;
create policy categories_insert_owner on categories
  for insert with check (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');
drop policy if exists categories_update_owner on categories;
create policy categories_update_owner on categories
  for update using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');
drop policy if exists categories_delete_owner on categories;
create policy categories_delete_owner on categories
  for delete using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');
grant insert, update, delete on categories to authenticated;
grant usage, select on sequence categories_id_seq to authenticated;

-- 管理画面から主カテゴリーを変更できるように（オーナーのみ）
drop policy if exists subjects_update_owner on subjects;
create policy subjects_update_owner on subjects
  for update using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');
grant update on subjects to authenticated;
