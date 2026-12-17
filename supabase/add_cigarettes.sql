-- CSV一括登録（/tmp/cigarettes.csv、43件）

insert into categories (name, sort_order)
select 'タバコ', coalesce((select max(sort_order) from categories where parent_id is null), 0) + 1
where not exists (select 1 from categories where name = 'タバコ');

insert into categories (name, sort_order, parent_id)
select v.name,
       coalesce((select max(sort_order) from categories
                 where parent_id = (select id from categories where name = 'タバコ')), 0)
       + row_number() over (),
       (select id from categories where name = 'タバコ')
from (values ('紙巻きタバコ'), ('加熱式タバコ'), ('旧銘柄・旧ブランド名')) as v(name)
where not exists (select 1 from categories c where c.name = v.name);

with data(name, mbti, wing, cats) as (values
    ('メビウス','ISFJ','6w7','紙巻きタバコ|加熱式タバコ'),
    ('セブンスター','ESTJ','8w9','紙巻きタバコ'),
    ('ピース','INFJ','4w5','紙巻きタバコ'),
    ('ホープ','ISTP','8w9','紙巻きタバコ'),
    ('ハイライト','ENFP','7w8','紙巻きタバコ'),
    ('キャメル','ENTP','7w6','紙巻きタバコ|加熱式タバコ'),
    ('ウィンストン','ISTJ','6w5','紙巻きタバコ'),
    ('ピアニッシモ','ISFP','4w3','紙巻きタバコ'),
    ('アメリカンスピリット','INFP','1w9','紙巻きタバコ'),
    ('わかば','ISTJ','9w8','紙巻きタバコ'),
    ('エコー','ISTP','5w6','紙巻きタバコ'),
    ('ウルマ','ISFP','9w8','紙巻きタバコ'),
    ('マールボロ','ESTP','8w7','紙巻きタバコ'),
    ('ラーク','ESTJ','3w2','紙巻きタバコ'),
    ('パーラメント','INTJ','3w4','紙巻きタバコ'),
    ('バージニア・エス','ESFJ','2w3','紙巻きタバコ'),
    ('ラッキーストライク','ESTP','7w8','紙巻きタバコ|加熱式タバコ'),
    ('ケント','INTP','5w6','紙巻きタバコ|加熱式タバコ'),
    ('クール','ISTP','7w8','紙巻きタバコ'),
    ('ダンヒル','ENTJ','3w4','紙巻きタバコ'),
    ('ロスマンズ','ISTJ','3w4','紙巻きタバコ'),
    ('カプリ','ISFP','3w4','紙巻きタバコ'),
    ('JPS','INTJ','4w3','紙巻きタバコ'),
    ('ブラックデビル','ENFP','4w3','紙巻きタバコ'),
    ('アークロイヤル','INFP','7w6','紙巻きタバコ'),
    ('ガラム','ESFP','8w7','紙巻きタバコ'),
    ('中南海','ISTJ','1w9','紙巻きタバコ'),
    ('ウエスト','ESTP','6w7','紙巻きタバコ'),
    ('プエブロ','ISFP','1w9','紙巻きタバコ'),
    ('ボヘーム・シガー','ENTP','4w3','紙巻きタバコ'),
    ('マイルドセブン','ISFJ','9w1','旧銘柄・旧ブランド名'),
    ('キャスター','INFP','9w1','旧銘柄・旧ブランド名'),
    ('キャビン','ISTJ','6w5','旧銘柄・旧ブランド名'),
    ('ゴールデンバット','ISTP','9w8','旧銘柄・旧ブランド名'),
    ('セーラム','INFJ','9w1','旧銘柄・旧ブランド名'),
    ('ゴロワーズ','INTJ','8w9','旧銘柄・旧ブランド名'),
    ('ジタン','ENFP','4w5','旧銘柄・旧ブランド名'),
    ('テリア','ENTJ','3w2','加熱式タバコ'),
    ('センティア','ISFJ','6w7','加熱式タバコ'),
    ('エボ','ENTP','3w4','加熱式タバコ'),
    ('ネオ','ENTP','7w6','加熱式タバコ'),
    ('ヴァルト','INTJ','5w6','加熱式タバコ'),
    ('ミックス','ESFP','7w6','加熱式タバコ')
)
insert into subjects (name, category_id, tags, provisional_mbti, provisional_wing, is_provisional)
select d.name,
       (select id from categories where name = split_part(d.cats, '|', 1)),
       string_to_array(d.cats, '|'),
       d.mbti, d.wing, true
from data d
where not exists (select 1 from subjects s where s.name = d.name);

with data(name, mbti, wing, cats) as (values
    ('メビウス','ISFJ','6w7','紙巻きタバコ|加熱式タバコ'),
    ('セブンスター','ESTJ','8w9','紙巻きタバコ'),
    ('ピース','INFJ','4w5','紙巻きタバコ'),
    ('ホープ','ISTP','8w9','紙巻きタバコ'),
    ('ハイライト','ENFP','7w8','紙巻きタバコ'),
    ('キャメル','ENTP','7w6','紙巻きタバコ|加熱式タバコ'),
    ('ウィンストン','ISTJ','6w5','紙巻きタバコ'),
    ('ピアニッシモ','ISFP','4w3','紙巻きタバコ'),
    ('アメリカンスピリット','INFP','1w9','紙巻きタバコ'),
    ('わかば','ISTJ','9w8','紙巻きタバコ'),
    ('エコー','ISTP','5w6','紙巻きタバコ'),
    ('ウルマ','ISFP','9w8','紙巻きタバコ'),
    ('マールボロ','ESTP','8w7','紙巻きタバコ'),
    ('ラーク','ESTJ','3w2','紙巻きタバコ'),
    ('パーラメント','INTJ','3w4','紙巻きタバコ'),
    ('バージニア・エス','ESFJ','2w3','紙巻きタバコ'),
    ('ラッキーストライク','ESTP','7w8','紙巻きタバコ|加熱式タバコ'),
    ('ケント','INTP','5w6','紙巻きタバコ|加熱式タバコ'),
    ('クール','ISTP','7w8','紙巻きタバコ'),
    ('ダンヒル','ENTJ','3w4','紙巻きタバコ'),
    ('ロスマンズ','ISTJ','3w4','紙巻きタバコ'),
    ('カプリ','ISFP','3w4','紙巻きタバコ'),
    ('JPS','INTJ','4w3','紙巻きタバコ'),
    ('ブラックデビル','ENFP','4w3','紙巻きタバコ'),
    ('アークロイヤル','INFP','7w6','紙巻きタバコ'),
    ('ガラム','ESFP','8w7','紙巻きタバコ'),
    ('中南海','ISTJ','1w9','紙巻きタバコ'),
    ('ウエスト','ESTP','6w7','紙巻きタバコ'),
    ('プエブロ','ISFP','1w9','紙巻きタバコ'),
    ('ボヘーム・シガー','ENTP','4w3','紙巻きタバコ'),
    ('マイルドセブン','ISFJ','9w1','旧銘柄・旧ブランド名'),
    ('キャスター','INFP','9w1','旧銘柄・旧ブランド名'),
    ('キャビン','ISTJ','6w5','旧銘柄・旧ブランド名'),
    ('ゴールデンバット','ISTP','9w8','旧銘柄・旧ブランド名'),
    ('セーラム','INFJ','9w1','旧銘柄・旧ブランド名'),
    ('ゴロワーズ','INTJ','8w9','旧銘柄・旧ブランド名'),
    ('ジタン','ENFP','4w5','旧銘柄・旧ブランド名'),
    ('テリア','ENTJ','3w2','加熱式タバコ'),
    ('センティア','ISFJ','6w7','加熱式タバコ'),
    ('エボ','ENTP','3w4','加熱式タバコ'),
    ('ネオ','ENTP','7w6','加熱式タバコ'),
    ('ヴァルト','INTJ','5w6','加熱式タバコ'),
    ('ミックス','ESFP','7w6','加熱式タバコ')
)
insert into subject_categories (subject_id, category_id)
select s.id, c.id
from data d
join subjects s on s.name = d.name
join categories c on c.name = any(string_to_array(d.cats, '|'))
on conflict do nothing;

with data(name, mbti, wing, cats) as (values
    ('メビウス','ISFJ','6w7','紙巻きタバコ|加熱式タバコ'),
    ('セブンスター','ESTJ','8w9','紙巻きタバコ'),
    ('ピース','INFJ','4w5','紙巻きタバコ'),
    ('ホープ','ISTP','8w9','紙巻きタバコ'),
    ('ハイライト','ENFP','7w8','紙巻きタバコ'),
    ('キャメル','ENTP','7w6','紙巻きタバコ|加熱式タバコ'),
    ('ウィンストン','ISTJ','6w5','紙巻きタバコ'),
    ('ピアニッシモ','ISFP','4w3','紙巻きタバコ'),
    ('アメリカンスピリット','INFP','1w9','紙巻きタバコ'),
    ('わかば','ISTJ','9w8','紙巻きタバコ'),
    ('エコー','ISTP','5w6','紙巻きタバコ'),
    ('ウルマ','ISFP','9w8','紙巻きタバコ'),
    ('マールボロ','ESTP','8w7','紙巻きタバコ'),
    ('ラーク','ESTJ','3w2','紙巻きタバコ'),
    ('パーラメント','INTJ','3w4','紙巻きタバコ'),
    ('バージニア・エス','ESFJ','2w3','紙巻きタバコ'),
    ('ラッキーストライク','ESTP','7w8','紙巻きタバコ|加熱式タバコ'),
    ('ケント','INTP','5w6','紙巻きタバコ|加熱式タバコ'),
    ('クール','ISTP','7w8','紙巻きタバコ'),
    ('ダンヒル','ENTJ','3w4','紙巻きタバコ'),
    ('ロスマンズ','ISTJ','3w4','紙巻きタバコ'),
    ('カプリ','ISFP','3w4','紙巻きタバコ'),
    ('JPS','INTJ','4w3','紙巻きタバコ'),
    ('ブラックデビル','ENFP','4w3','紙巻きタバコ'),
    ('アークロイヤル','INFP','7w6','紙巻きタバコ'),
    ('ガラム','ESFP','8w7','紙巻きタバコ'),
    ('中南海','ISTJ','1w9','紙巻きタバコ'),
    ('ウエスト','ESTP','6w7','紙巻きタバコ'),
    ('プエブロ','ISFP','1w9','紙巻きタバコ'),
    ('ボヘーム・シガー','ENTP','4w3','紙巻きタバコ'),
    ('マイルドセブン','ISFJ','9w1','旧銘柄・旧ブランド名'),
    ('キャスター','INFP','9w1','旧銘柄・旧ブランド名'),
    ('キャビン','ISTJ','6w5','旧銘柄・旧ブランド名'),
    ('ゴールデンバット','ISTP','9w8','旧銘柄・旧ブランド名'),
    ('セーラム','INFJ','9w1','旧銘柄・旧ブランド名'),
    ('ゴロワーズ','INTJ','8w9','旧銘柄・旧ブランド名'),
    ('ジタン','ENFP','4w5','旧銘柄・旧ブランド名'),
    ('テリア','ENTJ','3w2','加熱式タバコ'),
    ('センティア','ISFJ','6w7','加熱式タバコ'),
    ('エボ','ENTP','3w4','加熱式タバコ'),
    ('ネオ','ENTP','7w6','加熱式タバコ'),
    ('ヴァルト','INTJ','5w6','加熱式タバコ'),
    ('ミックス','ESFP','7w6','加熱式タバコ')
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
    ('メビウス','ISFJ','6w7','紙巻きタバコ|加熱式タバコ'),
    ('セブンスター','ESTJ','8w9','紙巻きタバコ'),
    ('ピース','INFJ','4w5','紙巻きタバコ'),
    ('ホープ','ISTP','8w9','紙巻きタバコ'),
    ('ハイライト','ENFP','7w8','紙巻きタバコ'),
    ('キャメル','ENTP','7w6','紙巻きタバコ|加熱式タバコ'),
    ('ウィンストン','ISTJ','6w5','紙巻きタバコ'),
    ('ピアニッシモ','ISFP','4w3','紙巻きタバコ'),
    ('アメリカンスピリット','INFP','1w9','紙巻きタバコ'),
    ('わかば','ISTJ','9w8','紙巻きタバコ'),
    ('エコー','ISTP','5w6','紙巻きタバコ'),
    ('ウルマ','ISFP','9w8','紙巻きタバコ'),
    ('マールボロ','ESTP','8w7','紙巻きタバコ'),
    ('ラーク','ESTJ','3w2','紙巻きタバコ'),
    ('パーラメント','INTJ','3w4','紙巻きタバコ'),
    ('バージニア・エス','ESFJ','2w3','紙巻きタバコ'),
    ('ラッキーストライク','ESTP','7w8','紙巻きタバコ|加熱式タバコ'),
    ('ケント','INTP','5w6','紙巻きタバコ|加熱式タバコ'),
    ('クール','ISTP','7w8','紙巻きタバコ'),
    ('ダンヒル','ENTJ','3w4','紙巻きタバコ'),
    ('ロスマンズ','ISTJ','3w4','紙巻きタバコ'),
    ('カプリ','ISFP','3w4','紙巻きタバコ'),
    ('JPS','INTJ','4w3','紙巻きタバコ'),
    ('ブラックデビル','ENFP','4w3','紙巻きタバコ'),
    ('アークロイヤル','INFP','7w6','紙巻きタバコ'),
    ('ガラム','ESFP','8w7','紙巻きタバコ'),
    ('中南海','ISTJ','1w9','紙巻きタバコ'),
    ('ウエスト','ESTP','6w7','紙巻きタバコ'),
    ('プエブロ','ISFP','1w9','紙巻きタバコ'),
    ('ボヘーム・シガー','ENTP','4w3','紙巻きタバコ'),
    ('マイルドセブン','ISFJ','9w1','旧銘柄・旧ブランド名'),
    ('キャスター','INFP','9w1','旧銘柄・旧ブランド名'),
    ('キャビン','ISTJ','6w5','旧銘柄・旧ブランド名'),
    ('ゴールデンバット','ISTP','9w8','旧銘柄・旧ブランド名'),
    ('セーラム','INFJ','9w1','旧銘柄・旧ブランド名'),
    ('ゴロワーズ','INTJ','8w9','旧銘柄・旧ブランド名'),
    ('ジタン','ENFP','4w5','旧銘柄・旧ブランド名'),
    ('テリア','ENTJ','3w2','加熱式タバコ'),
    ('センティア','ISFJ','6w7','加熱式タバコ'),
    ('エボ','ENTP','3w4','加熱式タバコ'),
    ('ネオ','ENTP','7w6','加熱式タバコ'),
    ('ヴァルト','INTJ','5w6','加熱式タバコ'),
    ('ミックス','ESFP','7w6','加熱式タバコ')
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
