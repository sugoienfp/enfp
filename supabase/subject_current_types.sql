-- 対象ごとの現在のタイプ（最多の組み合わせ）をサーバー側で集計する（2026-12-11）
-- 投票行を全件クライアントに送ると PostgREST の1000行上限で欠けるため。
-- ルールは詳細ページと同じ：各軸は多数派（同数は左側）、投票なしの軸は「?」、
-- ウィングは最多票（同数は 1w9,1w2,... の並び順で先のもの）。

create or replace function subject_current_types()
returns table(subject_id bigint, mbti_type text, top_wing text)
language sql stable security definer set search_path = public as $$
  with axes(axis, left_letter, right_letter, pos) as (
    values ('IE','I','E',1), ('NS','N','S',2), ('FT','F','T',3), ('JP','J','P',4)
  ),
  winners as (
    select s.id as subject_id, a.pos,
      case
        when count(v.id) = 0 then '?'
        when count(v.id) filter (where v.choice = a.left_letter)
           >= count(v.id) filter (where v.choice = a.right_letter)
          then a.left_letter
        else a.right_letter
      end as letter
    from subjects s
    cross join axes a
    left join votes_mbti_axis v on v.subject_id = s.id and v.axis = a.axis
    group by s.id, a.pos, a.left_letter, a.right_letter
  ),
  types as (
    select subject_id, string_agg(letter, '' order by pos) as mbti_type
    from winners
    group by subject_id
  ),
  wing_counts as (
    select subject_id, wing,
      row_number() over (
        partition by subject_id
        order by count(*) desc,
          array_position(
            array['1w9','1w2','2w1','2w3','3w2','3w4','4w3','4w5','5w4','5w6',
                  '6w5','6w7','7w6','7w8','8w7','8w9','9w8','9w1'],
            wing)
      ) as rn
    from votes_wing
    group by subject_id, wing
  )
  select t.subject_id, t.mbti_type, w.wing as top_wing
  from types t
  left join wing_counts w on w.subject_id = t.subject_id and w.rn = 1;
$$;
grant execute on function subject_current_types() to anon, authenticated;
