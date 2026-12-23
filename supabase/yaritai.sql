-- やりたいことリスト（公開・ログインなし）
create table if not exists yaritai_items (
  id bigint generated always as identity primary key,
  title text not null check (char_length(title) between 1 and 100),
  category text not null default 'その他',
  fingerprint text,
  hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists yaritai_reactions (
  item_id bigint not null references yaritai_items(id) on delete cascade,
  kind text not null check (kind in ('want','done')),
  fingerprint text not null,
  created_at timestamptz not null default now(),
  primary key (item_id, kind, fingerprint)
);
create table if not exists yaritai_reports (
  item_id bigint not null references yaritai_items(id) on delete cascade,
  fingerprint text not null,
  created_at timestamptz not null default now(),
  primary key (item_id, fingerprint)
);
alter table yaritai_items enable row level security;
alter table yaritai_reactions enable row level security;
alter table yaritai_reports enable row level security;
-- 直接アクセスは管理者のみ。一般はRPC経由（fingerprint非公開）
drop policy if exists yaritai_admin_all on yaritai_items;
create policy yaritai_admin_all on yaritai_items for all
  using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338')
  with check (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');
revoke all on yaritai_items, yaritai_reactions, yaritai_reports from anon, authenticated;
grant select, insert, update, delete on yaritai_items to authenticated;

create or replace function yaritai_list(p_anon_id text default null)
returns table(id bigint, title text, category text, created_at timestamptz,
  want_count bigint, done_count bigint, my_want boolean, my_done boolean, mine boolean)
language sql stable security definer set search_path = public as $$
  select i.id, i.title, i.category, i.created_at,
    (select count(*) from yaritai_reactions r where r.item_id=i.id and r.kind='want'),
    (select count(*) from yaritai_reactions r where r.item_id=i.id and r.kind='done'),
    exists(select 1 from yaritai_reactions r where r.item_id=i.id and r.kind='want' and r.fingerprint=request_fingerprint(p_anon_id)),
    exists(select 1 from yaritai_reactions r where r.item_id=i.id and r.kind='done' and r.fingerprint=request_fingerprint(p_anon_id)),
    (i.fingerprint is not null and i.fingerprint = request_fingerprint(p_anon_id))
  from yaritai_items i where not i.hidden order by i.created_at desc limit 500;
$$;

create or replace function yaritai_add(p_title text, p_category text, p_anon_id text default null)
returns bigint language plpgsql security definer set search_path = public as $$
declare v_id bigint; v_title text := trim(p_title);
begin
  if v_title = '' or char_length(v_title) > 100 then raise exception 'invalid title'; end if;
  insert into yaritai_items(title, category, fingerprint)
  values (v_title, coalesce(nullif(trim(p_category),''),'その他'), request_fingerprint(p_anon_id))
  returning id into v_id;
  return v_id;
end $$;

create or replace function yaritai_react(p_item_id bigint, p_kind text, p_anon_id text default null)
returns boolean language plpgsql security definer set search_path = public as $$
declare v_fp text := request_fingerprint(p_anon_id); v_exists boolean;
begin
  if p_kind not in ('want','done') or v_fp is null then raise exception 'invalid'; end if;
  select exists(select 1 from yaritai_reactions where item_id=p_item_id and kind=p_kind and fingerprint=v_fp) into v_exists;
  if v_exists then
    delete from yaritai_reactions where item_id=p_item_id and kind=p_kind and fingerprint=v_fp;
    return false;
  else
    insert into yaritai_reactions(item_id,kind,fingerprint) values (p_item_id,p_kind,v_fp);
    return true;
  end if;
end $$;

create or replace function yaritai_report(p_item_id bigint, p_anon_id text default null)
returns void language plpgsql security definer set search_path = public as $$
declare v_fp text := request_fingerprint(p_anon_id); v_n int;
begin
  if v_fp is null then raise exception 'invalid'; end if;
  insert into yaritai_reports(item_id,fingerprint) values (p_item_id,v_fp) on conflict do nothing;
  select count(*) into v_n from yaritai_reports where item_id=p_item_id;
  if v_n >= 3 then update yaritai_items set hidden=true where id=p_item_id; end if;
end $$;

create or replace function yaritai_delete_mine(p_item_id bigint, p_anon_id text default null)
returns boolean language plpgsql security definer set search_path = public as $$
declare v_fp text := request_fingerprint(p_anon_id); v_n int;
begin
  delete from yaritai_items where id=p_item_id and fingerprint=v_fp;
  get diagnostics v_n = row_count;
  return v_n > 0;
end $$;

grant execute on function yaritai_list(text), yaritai_add(text,text,text),
  yaritai_react(bigint,text,text), yaritai_report(bigint,text), yaritai_delete_mine(bigint,text)
  to anon, authenticated;
