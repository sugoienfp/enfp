-- 時刻カテゴリーと午前0時〜午後11時半（30分刻み48件）の追加（2026-12-11）
-- 初期タイプは暫定票（is_provisional）として入れる。

insert into categories (name, sort_order)
select '時刻', 5
where not exists (select 1 from categories where name = '時刻');

with data(name, mbti, wing) as (values
    ('午前0時','INFJ','4w5'),
    ('午前0時半','INFP','4w5'),
    ('午前1時','INTP','5w4'),
    ('午前1時半','ENTP','7w8'),
    ('午前2時','INTP','5w4'),
    ('午前2時半','INFP','4w5'),
    ('午前3時','INFJ','5w4'),
    ('午前3時半','INTJ','5w4'),
    ('午前4時','INTJ','5w6'),
    ('午前4時半','ISTJ','1w9'),
    ('午前5時','ISTJ','1w9'),
    ('午前5時半','ISFJ','6w5'),
    ('午前6時','ESTJ','1w2'),
    ('午前6時半','ESFJ','2w1'),
    ('午前7時','ISFJ','6w5'),
    ('午前7時半','ESTJ','6w5'),
    ('午前8時','ESTJ','1w2'),
    ('午前8時半','ENTJ','3w4'),
    ('午前9時','ENTJ','3w2'),
    ('午前9時半','ESTJ','3w2'),
    ('午前10時','ENTJ','3w4'),
    ('午前10時半','ENTP','7w6'),
    ('午前11時','ESTP','3w2'),
    ('午前11時半','ESFP','7w6'),
    ('午後0時','ESFJ','2w3'),
    ('午後0時半','ESFP','7w6'),
    ('午後1時','ISFP','9w8'),
    ('午後1時半','INFP','9w1'),
    ('午後2時','ISFP','9w1'),
    ('午後2時半','INTP','5w6'),
    ('午後3時','ENFP','7w6'),
    ('午後3時半','ENTP','7w8'),
    ('午後4時','ESTP','7w8'),
    ('午後4時半','ENTJ','3w4'),
    ('午後5時','ESTJ','3w2'),
    ('午後5時半','ENFP','7w6'),
    ('午後6時','ESFJ','2w3'),
    ('午後6時半','ENFJ','2w3'),
    ('午後7時','ESFP','7w6'),
    ('午後7時半','ESTP','7w8'),
    ('午後8時','ENFP','7w8'),
    ('午後8時半','ENTP','7w8'),
    ('午後9時','ISFP','9w1'),
    ('午後9時半','ISFJ','2w1'),
    ('午後10時','INFP','4w3'),
    ('午後10時半','INFJ','4w5'),
    ('午後11時','ISTP','9w8'),
    ('午後11時半','INFP','4w5')
),
cat as (select id from categories where name = '時刻')
insert into subjects (name, category_id, tags, provisional_mbti, provisional_wing, is_provisional)
select d.name, cat.id, array['時刻'], d.mbti, d.wing, true
from data d, cat
where not exists (
  select 1 from subjects s where s.category_id = cat.id and s.name = d.name
);

with data(name, mbti, wing) as (values
    ('午前0時','INFJ','4w5'),
    ('午前0時半','INFP','4w5'),
    ('午前1時','INTP','5w4'),
    ('午前1時半','ENTP','7w8'),
    ('午前2時','INTP','5w4'),
    ('午前2時半','INFP','4w5'),
    ('午前3時','INFJ','5w4'),
    ('午前3時半','INTJ','5w4'),
    ('午前4時','INTJ','5w6'),
    ('午前4時半','ISTJ','1w9'),
    ('午前5時','ISTJ','1w9'),
    ('午前5時半','ISFJ','6w5'),
    ('午前6時','ESTJ','1w2'),
    ('午前6時半','ESFJ','2w1'),
    ('午前7時','ISFJ','6w5'),
    ('午前7時半','ESTJ','6w5'),
    ('午前8時','ESTJ','1w2'),
    ('午前8時半','ENTJ','3w4'),
    ('午前9時','ENTJ','3w2'),
    ('午前9時半','ESTJ','3w2'),
    ('午前10時','ENTJ','3w4'),
    ('午前10時半','ENTP','7w6'),
    ('午前11時','ESTP','3w2'),
    ('午前11時半','ESFP','7w6'),
    ('午後0時','ESFJ','2w3'),
    ('午後0時半','ESFP','7w6'),
    ('午後1時','ISFP','9w8'),
    ('午後1時半','INFP','9w1'),
    ('午後2時','ISFP','9w1'),
    ('午後2時半','INTP','5w6'),
    ('午後3時','ENFP','7w6'),
    ('午後3時半','ENTP','7w8'),
    ('午後4時','ESTP','7w8'),
    ('午後4時半','ENTJ','3w4'),
    ('午後5時','ESTJ','3w2'),
    ('午後5時半','ENFP','7w6'),
    ('午後6時','ESFJ','2w3'),
    ('午後6時半','ENFJ','2w3'),
    ('午後7時','ESFP','7w6'),
    ('午後7時半','ESTP','7w8'),
    ('午後8時','ENFP','7w8'),
    ('午後8時半','ENTP','7w8'),
    ('午後9時','ISFP','9w1'),
    ('午後9時半','ISFJ','2w1'),
    ('午後10時','INFP','4w3'),
    ('午後10時半','INFJ','4w5'),
    ('午後11時','ISTP','9w8'),
    ('午後11時半','INFP','4w5')
),
cat as (select id from categories where name = '時刻'),
subs as (
  select s.id, d.mbti, d.wing
  from data d join cat on true
  join subjects s on s.category_id = cat.id and s.name = d.name
)
insert into votes_mbti_axis (subject_id, axis, choice, is_provisional)
select subs.id, ax.axis, substring(subs.mbti from ax.pos for 1), true
from subs, (values ('IE',1),('NS',2),('FT',3),('JP',4)) as ax(axis, pos)
where not exists (
  select 1 from votes_mbti_axis v
  where v.subject_id = subs.id and v.axis = ax.axis and v.is_provisional
);

with data(name, mbti, wing) as (values
    ('午前0時','INFJ','4w5'),
    ('午前0時半','INFP','4w5'),
    ('午前1時','INTP','5w4'),
    ('午前1時半','ENTP','7w8'),
    ('午前2時','INTP','5w4'),
    ('午前2時半','INFP','4w5'),
    ('午前3時','INFJ','5w4'),
    ('午前3時半','INTJ','5w4'),
    ('午前4時','INTJ','5w6'),
    ('午前4時半','ISTJ','1w9'),
    ('午前5時','ISTJ','1w9'),
    ('午前5時半','ISFJ','6w5'),
    ('午前6時','ESTJ','1w2'),
    ('午前6時半','ESFJ','2w1'),
    ('午前7時','ISFJ','6w5'),
    ('午前7時半','ESTJ','6w5'),
    ('午前8時','ESTJ','1w2'),
    ('午前8時半','ENTJ','3w4'),
    ('午前9時','ENTJ','3w2'),
    ('午前9時半','ESTJ','3w2'),
    ('午前10時','ENTJ','3w4'),
    ('午前10時半','ENTP','7w6'),
    ('午前11時','ESTP','3w2'),
    ('午前11時半','ESFP','7w6'),
    ('午後0時','ESFJ','2w3'),
    ('午後0時半','ESFP','7w6'),
    ('午後1時','ISFP','9w8'),
    ('午後1時半','INFP','9w1'),
    ('午後2時','ISFP','9w1'),
    ('午後2時半','INTP','5w6'),
    ('午後3時','ENFP','7w6'),
    ('午後3時半','ENTP','7w8'),
    ('午後4時','ESTP','7w8'),
    ('午後4時半','ENTJ','3w4'),
    ('午後5時','ESTJ','3w2'),
    ('午後5時半','ENFP','7w6'),
    ('午後6時','ESFJ','2w3'),
    ('午後6時半','ENFJ','2w3'),
    ('午後7時','ESFP','7w6'),
    ('午後7時半','ESTP','7w8'),
    ('午後8時','ENFP','7w8'),
    ('午後8時半','ENTP','7w8'),
    ('午後9時','ISFP','9w1'),
    ('午後9時半','ISFJ','2w1'),
    ('午後10時','INFP','4w3'),
    ('午後10時半','INFJ','4w5'),
    ('午後11時','ISTP','9w8'),
    ('午後11時半','INFP','4w5')
),
cat as (select id from categories where name = '時刻'),
subs as (
  select s.id, d.mbti, d.wing
  from data d join cat on true
  join subjects s on s.category_id = cat.id and s.name = d.name
)
insert into votes_wing (subject_id, wing, is_provisional)
select subs.id, subs.wing, true
from subs
where not exists (
  select 1 from votes_wing v
  where v.subject_id = subs.id and v.is_provisional
);

select
  (select count(*) from subjects s join categories c on c.id = s.category_id where c.name = '時刻') as time_subjects,
  (select count(*) from votes_mbti_axis v join subjects s on s.id = v.subject_id join categories c on c.id = s.category_id where c.name = '時刻' and v.is_provisional) as prov_axis_votes,
  (select count(*) from votes_wing v join subjects s on s.id = v.subject_id join categories c on c.id = s.category_id where c.name = '時刻' and v.is_provisional) as prov_wing_votes,
  (select count(*) from subjects) as total_subjects;
