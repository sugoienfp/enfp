-- 性格類型データベース：テーブル作成用SQL
-- Supabase ダッシュボード > SQL Editor に貼って実行する。
-- 実行後に supabase/rls.sql も続けて実行すること。

create table if not exists categories (
  id bigint generated always as identity primary key,
  name text not null unique,
  sort_order int not null default 0
);
insert into categories (name, sort_order) values
  ('物', 1), ('動物', 2), ('文字', 3)
on conflict (name) do nothing;

create table if not exists subjects (
  id bigint generated always as identity primary key,
  name text not null,
  category_id bigint not null references categories(id),
  tags text[] not null default '{}',
  provisional_mbti text,
  provisional_wing text,
  is_provisional boolean not null default false,
  created_at timestamptz not null default now()
);

-- MBTIは4軸（I/E・N/S・F/T・J/P）で投票する
create table if not exists votes_mbti_axis (
  id bigint generated always as identity primary key,
  subject_id bigint not null references subjects(id) on delete cascade,
  axis text not null check (axis in ('IE','NS','FT','JP')),
  choice text not null check (choice in ('I','E','N','S','F','T','J','P')),
  user_id uuid references auth.users(id) on delete cascade,
  is_provisional boolean not null default false,
  created_at timestamptz not null default now()
);
-- 同じユーザーが同じ対象・同じ軸に二重投票しないよう一意制約
create unique index if not exists votes_mbti_axis_user_unique
  on votes_mbti_axis (subject_id, axis, user_id)
  where user_id is not null;

create table if not exists votes_wing (
  id bigint generated always as identity primary key,
  subject_id bigint not null references subjects(id) on delete cascade,
  wing text not null check (wing in (
    '1w9','1w2','2w1','2w3','3w2','3w4','4w3','4w5','5w4','5w6',
    '6w5','6w7','7w6','7w8','8w7','8w9','9w8','9w1')),
  user_id uuid references auth.users(id) on delete cascade,
  is_provisional boolean not null default false,
  created_at timestamptz not null default now()
);
create unique index if not exists votes_wing_user_unique
  on votes_wing (subject_id, user_id)
  where user_id is not null;

-- マイページ：自分のタイプ＋自己認識チェック3つ
create table if not exists profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  my_mbti text,
  my_enneagram int check (my_enneagram between 1 and 9),
  age_range text,
  gender text,
  birthday date,
  blood_type text,
  country text,
  mbti_official_taken boolean not null default false,
  self_analysis_advanced boolean not null default false,
  diagnosis_only boolean not null default false,
  updated_at timestamptz not null default now()
);

-- 追加・修正リクエストのみ（通報・削除依頼は作らない）
create table if not exists requests (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('add','question_type','question_all')),
  target_type text,
  name text not null,
  category text,
  note text,
  status text not null default 'open',
  user_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
