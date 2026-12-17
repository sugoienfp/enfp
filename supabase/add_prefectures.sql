-- CSV一括登録（/tmp/prefectures.csv、47件）

insert into categories (name, sort_order)
select '都道府県', coalesce((select max(sort_order) from categories where parent_id is null), 0) + 1
where not exists (select 1 from categories where name = '都道府県');

insert into categories (name, sort_order, parent_id)
select v.name,
       coalesce((select max(sort_order) from categories
                 where parent_id = (select id from categories where name = '都道府県')), 0)
       + row_number() over (),
       (select id from categories where name = '都道府県')
from (values ('北海道地方'), ('東北地方'), ('関東地方'), ('中部地方'), ('近畿地方'), ('中国地方'), ('四国地方'), ('九州・沖縄地方')) as v(name)
where not exists (select 1 from categories c where c.name = v.name);

with data(name, mbti, wing, cats) as (values
    ('北海道','ISTP','9w8','北海道地方'),
    ('青森県','ISFP','4w3','東北地方'),
    ('岩手県','INFP','9w1','東北地方'),
    ('宮城県','ENFJ','3w2','東北地方'),
    ('秋田県','ISFP','4w5','東北地方'),
    ('山形県','ISFJ','6w5','東北地方'),
    ('福島県','ISFJ','2w1','東北地方'),
    ('茨城県','ESTP','8w9','関東地方'),
    ('栃木県','ISTJ','6w5','関東地方'),
    ('群馬県','ESTJ','8w7','関東地方'),
    ('埼玉県','ISFJ','6w7','関東地方'),
    ('千葉県','ESFP','7w6','関東地方'),
    ('東京都','ENTJ','3w4','関東地方'),
    ('神奈川県','ENFJ','3w4','関東地方'),
    ('新潟県','ISTJ','1w9','中部地方'),
    ('富山県','ESTJ','6w5','中部地方'),
    ('石川県','ISFP','1w9','中部地方'),
    ('福井県','ISTJ','3w4','中部地方'),
    ('山梨県','ISTP','5w6','中部地方'),
    ('長野県','INTJ','1w9','中部地方'),
    ('岐阜県','ISTP','6w5','中部地方'),
    ('静岡県','ISFP','9w8','中部地方'),
    ('愛知県','ESTJ','3w4','中部地方'),
    ('三重県','ISFJ','9w1','近畿地方'),
    ('滋賀県','ENTP','1w2','近畿地方'),
    ('京都府','INTJ','4w3','近畿地方'),
    ('大阪府','ENTP','7w8','近畿地方'),
    ('兵庫県','ENFJ','4w3','近畿地方'),
    ('奈良県','INFJ','5w4','近畿地方'),
    ('和歌山県','ISFP','9w8','近畿地方'),
    ('鳥取県','INFP','9w1','中国地方'),
    ('島根県','INFJ','5w4','中国地方'),
    ('岡山県','INTJ','3w4','中国地方'),
    ('広島県','ESTP','8w9','中国地方'),
    ('山口県','ENFJ','1w2','中国地方'),
    ('徳島県','ISTP','7w8','四国地方'),
    ('香川県','INTP','5w6','四国地方'),
    ('愛媛県','ESFJ','2w3','四国地方'),
    ('高知県','ENFP','8w7','四国地方'),
    ('福岡県','ESTP','3w2','九州・沖縄地方'),
    ('佐賀県','ISTJ','5w6','九州・沖縄地方'),
    ('長崎県','ENFP','4w5','九州・沖縄地方'),
    ('熊本県','ENTJ','8w9','九州・沖縄地方'),
    ('大分県','ISFP','9w1','九州・沖縄地方'),
    ('宮崎県','ESFP','9w8','九州・沖縄地方'),
    ('鹿児島県','ISTJ','8w9','九州・沖縄地方'),
    ('沖縄県','ESFP','7w6','九州・沖縄地方')
)
insert into subjects (name, category_id, tags, provisional_mbti, provisional_wing, is_provisional)
select d.name,
       (select id from categories where name = split_part(d.cats, '|', 1)),
       string_to_array(d.cats, '|'),
       d.mbti, d.wing, true
from data d
where not exists (select 1 from subjects s where s.name = d.name);

with data(name, mbti, wing, cats) as (values
    ('北海道','ISTP','9w8','北海道地方'),
    ('青森県','ISFP','4w3','東北地方'),
    ('岩手県','INFP','9w1','東北地方'),
    ('宮城県','ENFJ','3w2','東北地方'),
    ('秋田県','ISFP','4w5','東北地方'),
    ('山形県','ISFJ','6w5','東北地方'),
    ('福島県','ISFJ','2w1','東北地方'),
    ('茨城県','ESTP','8w9','関東地方'),
    ('栃木県','ISTJ','6w5','関東地方'),
    ('群馬県','ESTJ','8w7','関東地方'),
    ('埼玉県','ISFJ','6w7','関東地方'),
    ('千葉県','ESFP','7w6','関東地方'),
    ('東京都','ENTJ','3w4','関東地方'),
    ('神奈川県','ENFJ','3w4','関東地方'),
    ('新潟県','ISTJ','1w9','中部地方'),
    ('富山県','ESTJ','6w5','中部地方'),
    ('石川県','ISFP','1w9','中部地方'),
    ('福井県','ISTJ','3w4','中部地方'),
    ('山梨県','ISTP','5w6','中部地方'),
    ('長野県','INTJ','1w9','中部地方'),
    ('岐阜県','ISTP','6w5','中部地方'),
    ('静岡県','ISFP','9w8','中部地方'),
    ('愛知県','ESTJ','3w4','中部地方'),
    ('三重県','ISFJ','9w1','近畿地方'),
    ('滋賀県','ENTP','1w2','近畿地方'),
    ('京都府','INTJ','4w3','近畿地方'),
    ('大阪府','ENTP','7w8','近畿地方'),
    ('兵庫県','ENFJ','4w3','近畿地方'),
    ('奈良県','INFJ','5w4','近畿地方'),
    ('和歌山県','ISFP','9w8','近畿地方'),
    ('鳥取県','INFP','9w1','中国地方'),
    ('島根県','INFJ','5w4','中国地方'),
    ('岡山県','INTJ','3w4','中国地方'),
    ('広島県','ESTP','8w9','中国地方'),
    ('山口県','ENFJ','1w2','中国地方'),
    ('徳島県','ISTP','7w8','四国地方'),
    ('香川県','INTP','5w6','四国地方'),
    ('愛媛県','ESFJ','2w3','四国地方'),
    ('高知県','ENFP','8w7','四国地方'),
    ('福岡県','ESTP','3w2','九州・沖縄地方'),
    ('佐賀県','ISTJ','5w6','九州・沖縄地方'),
    ('長崎県','ENFP','4w5','九州・沖縄地方'),
    ('熊本県','ENTJ','8w9','九州・沖縄地方'),
    ('大分県','ISFP','9w1','九州・沖縄地方'),
    ('宮崎県','ESFP','9w8','九州・沖縄地方'),
    ('鹿児島県','ISTJ','8w9','九州・沖縄地方'),
    ('沖縄県','ESFP','7w6','九州・沖縄地方')
)
insert into subject_categories (subject_id, category_id)
select s.id, c.id
from data d
join subjects s on s.name = d.name
join categories c on c.name = any(string_to_array(d.cats, '|'))
on conflict do nothing;

with data(name, mbti, wing, cats) as (values
    ('北海道','ISTP','9w8','北海道地方'),
    ('青森県','ISFP','4w3','東北地方'),
    ('岩手県','INFP','9w1','東北地方'),
    ('宮城県','ENFJ','3w2','東北地方'),
    ('秋田県','ISFP','4w5','東北地方'),
    ('山形県','ISFJ','6w5','東北地方'),
    ('福島県','ISFJ','2w1','東北地方'),
    ('茨城県','ESTP','8w9','関東地方'),
    ('栃木県','ISTJ','6w5','関東地方'),
    ('群馬県','ESTJ','8w7','関東地方'),
    ('埼玉県','ISFJ','6w7','関東地方'),
    ('千葉県','ESFP','7w6','関東地方'),
    ('東京都','ENTJ','3w4','関東地方'),
    ('神奈川県','ENFJ','3w4','関東地方'),
    ('新潟県','ISTJ','1w9','中部地方'),
    ('富山県','ESTJ','6w5','中部地方'),
    ('石川県','ISFP','1w9','中部地方'),
    ('福井県','ISTJ','3w4','中部地方'),
    ('山梨県','ISTP','5w6','中部地方'),
    ('長野県','INTJ','1w9','中部地方'),
    ('岐阜県','ISTP','6w5','中部地方'),
    ('静岡県','ISFP','9w8','中部地方'),
    ('愛知県','ESTJ','3w4','中部地方'),
    ('三重県','ISFJ','9w1','近畿地方'),
    ('滋賀県','ENTP','1w2','近畿地方'),
    ('京都府','INTJ','4w3','近畿地方'),
    ('大阪府','ENTP','7w8','近畿地方'),
    ('兵庫県','ENFJ','4w3','近畿地方'),
    ('奈良県','INFJ','5w4','近畿地方'),
    ('和歌山県','ISFP','9w8','近畿地方'),
    ('鳥取県','INFP','9w1','中国地方'),
    ('島根県','INFJ','5w4','中国地方'),
    ('岡山県','INTJ','3w4','中国地方'),
    ('広島県','ESTP','8w9','中国地方'),
    ('山口県','ENFJ','1w2','中国地方'),
    ('徳島県','ISTP','7w8','四国地方'),
    ('香川県','INTP','5w6','四国地方'),
    ('愛媛県','ESFJ','2w3','四国地方'),
    ('高知県','ENFP','8w7','四国地方'),
    ('福岡県','ESTP','3w2','九州・沖縄地方'),
    ('佐賀県','ISTJ','5w6','九州・沖縄地方'),
    ('長崎県','ENFP','4w5','九州・沖縄地方'),
    ('熊本県','ENTJ','8w9','九州・沖縄地方'),
    ('大分県','ISFP','9w1','九州・沖縄地方'),
    ('宮崎県','ESFP','9w8','九州・沖縄地方'),
    ('鹿児島県','ISTJ','8w9','九州・沖縄地方'),
    ('沖縄県','ESFP','7w6','九州・沖縄地方')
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
    ('北海道','ISTP','9w8','北海道地方'),
    ('青森県','ISFP','4w3','東北地方'),
    ('岩手県','INFP','9w1','東北地方'),
    ('宮城県','ENFJ','3w2','東北地方'),
    ('秋田県','ISFP','4w5','東北地方'),
    ('山形県','ISFJ','6w5','東北地方'),
    ('福島県','ISFJ','2w1','東北地方'),
    ('茨城県','ESTP','8w9','関東地方'),
    ('栃木県','ISTJ','6w5','関東地方'),
    ('群馬県','ESTJ','8w7','関東地方'),
    ('埼玉県','ISFJ','6w7','関東地方'),
    ('千葉県','ESFP','7w6','関東地方'),
    ('東京都','ENTJ','3w4','関東地方'),
    ('神奈川県','ENFJ','3w4','関東地方'),
    ('新潟県','ISTJ','1w9','中部地方'),
    ('富山県','ESTJ','6w5','中部地方'),
    ('石川県','ISFP','1w9','中部地方'),
    ('福井県','ISTJ','3w4','中部地方'),
    ('山梨県','ISTP','5w6','中部地方'),
    ('長野県','INTJ','1w9','中部地方'),
    ('岐阜県','ISTP','6w5','中部地方'),
    ('静岡県','ISFP','9w8','中部地方'),
    ('愛知県','ESTJ','3w4','中部地方'),
    ('三重県','ISFJ','9w1','近畿地方'),
    ('滋賀県','ENTP','1w2','近畿地方'),
    ('京都府','INTJ','4w3','近畿地方'),
    ('大阪府','ENTP','7w8','近畿地方'),
    ('兵庫県','ENFJ','4w3','近畿地方'),
    ('奈良県','INFJ','5w4','近畿地方'),
    ('和歌山県','ISFP','9w8','近畿地方'),
    ('鳥取県','INFP','9w1','中国地方'),
    ('島根県','INFJ','5w4','中国地方'),
    ('岡山県','INTJ','3w4','中国地方'),
    ('広島県','ESTP','8w9','中国地方'),
    ('山口県','ENFJ','1w2','中国地方'),
    ('徳島県','ISTP','7w8','四国地方'),
    ('香川県','INTP','5w6','四国地方'),
    ('愛媛県','ESFJ','2w3','四国地方'),
    ('高知県','ENFP','8w7','四国地方'),
    ('福岡県','ESTP','3w2','九州・沖縄地方'),
    ('佐賀県','ISTJ','5w6','九州・沖縄地方'),
    ('長崎県','ENFP','4w5','九州・沖縄地方'),
    ('熊本県','ENTJ','8w9','九州・沖縄地方'),
    ('大分県','ISFP','9w1','九州・沖縄地方'),
    ('宮崎県','ESFP','9w8','九州・沖縄地方'),
    ('鹿児島県','ISTJ','8w9','九州・沖縄地方'),
    ('沖縄県','ESFP','7w6','九州・沖縄地方')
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
