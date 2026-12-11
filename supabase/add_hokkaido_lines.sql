-- CSV一括登録（/tmp/hokkaido.csv、5件）

insert into categories (name, sort_order)
select '路線', coalesce((select max(sort_order) from categories where parent_id is null), 0) + 1
where not exists (select 1 from categories where name = '路線');

insert into categories (name, sort_order, parent_id)
select v.name,
       coalesce((select max(sort_order) from categories
                 where parent_id = (select id from categories where name = '路線')), 0)
       + row_number() over (),
       (select id from categories where name = '路線')
from (values ('北海道の路線'), ('青森の路線')) as v(name)
where not exists (select 1 from categories c where c.name = v.name);

with data(name, mbti, wing, cats) as (values
    ('北海道新幹線','ENTJ','5w6','北海道の路線|青森の路線'),
    ('函館本線','ESTJ','3w4','北海道の路線'),
    ('室蘭本線','ISTP','8w9','北海道の路線'),
    ('千歳線','ESTP','3w2','北海道の路線'),
    ('石勝線','INTJ','6w5','北海道の路線')
)
insert into subjects (name, category_id, tags, provisional_mbti, provisional_wing, is_provisional)
select d.name,
       (select id from categories where name = split_part(d.cats, '|', 1)),
       string_to_array(d.cats, '|'),
       d.mbti, d.wing, true
from data d
where not exists (select 1 from subjects s where s.name = d.name);

with data(name, mbti, wing, cats) as (values
    ('北海道新幹線','ENTJ','5w6','北海道の路線|青森の路線'),
    ('函館本線','ESTJ','3w4','北海道の路線'),
    ('室蘭本線','ISTP','8w9','北海道の路線'),
    ('千歳線','ESTP','3w2','北海道の路線'),
    ('石勝線','INTJ','6w5','北海道の路線')
)
insert into subject_categories (subject_id, category_id)
select s.id, c.id
from data d
join subjects s on s.name = d.name
join categories c on c.name = any(string_to_array(d.cats, '|'))
on conflict do nothing;

with data(name, mbti, wing, cats) as (values
    ('北海道新幹線','ENTJ','5w6','北海道の路線|青森の路線'),
    ('函館本線','ESTJ','3w4','北海道の路線'),
    ('室蘭本線','ISTP','8w9','北海道の路線'),
    ('千歳線','ESTP','3w2','北海道の路線'),
    ('石勝線','INTJ','6w5','北海道の路線')
),
subs as (select s.id, d.mbti, d.wing from data d join subjects s on s.name = d.name)
insert into votes_mbti_axis (subject_id, axis, choice, is_provisional)
select subs.id, ax.axis, substring(subs.mbti from ax.pos for 1), true
from subs, (values ('IE',1),('NS',2),('FT',3),('JP',4)) as ax(axis, pos)
where not exists (
  select 1 from votes_mbti_axis v
  where v.subject_id = subs.id and v.axis = ax.axis and v.is_provisional
);

with data(name, mbti, wing, cats) as (values
    ('北海道新幹線','ENTJ','5w6','北海道の路線|青森の路線'),
    ('函館本線','ESTJ','3w4','北海道の路線'),
    ('室蘭本線','ISTP','8w9','北海道の路線'),
    ('千歳線','ESTP','3w2','北海道の路線'),
    ('石勝線','INTJ','6w5','北海道の路線')
),
subs as (select s.id, d.mbti, d.wing from data d join subjects s on s.name = d.name)
insert into votes_wing (subject_id, wing, is_provisional)
select subs.id, subs.wing, true
from subs
where not exists (
  select 1 from votes_wing v
  where v.subject_id = subs.id and v.is_provisional
);

select
  (select count(*) from subjects) as total_subjects,
  (select count(*) from subject_categories) as total_links;
