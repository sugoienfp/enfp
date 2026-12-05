-- 暫定タイプを「投票1票分」に分解して入れるSQL（データ取込後に1回だけ実行）
-- MBTI例「ISFJ」→ I / S / F / J に各1票、ウィング例「1w2」→ 1w2 に1票。
-- どちらも is_provisional = true、user_id = null（誰の票でもない暫定分）。
-- ※ 二重実行すると暫定票が増えるので、実行は1回だけ。

insert into votes_mbti_axis (subject_id, axis, choice, user_id, is_provisional)
select id, 'IE', substring(provisional_mbti from 1 for 1), null::uuid, true
from subjects where provisional_mbti is not null
union all
select id, 'NS', substring(provisional_mbti from 2 for 1), null::uuid, true
from subjects where provisional_mbti is not null
union all
select id, 'FT', substring(provisional_mbti from 3 for 1), null::uuid, true
from subjects where provisional_mbti is not null
union all
select id, 'JP', substring(provisional_mbti from 4 for 1), null::uuid, true
from subjects where provisional_mbti is not null;

insert into votes_wing (subject_id, wing, user_id, is_provisional)
select id, provisional_wing, null::uuid, true
from subjects where provisional_wing is not null;
