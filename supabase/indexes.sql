-- 負荷対策のインデックス（2026-12-11）
-- subject_current_types() の集計と対象一覧の絞り込みを、投票が増えても速く保つ。

create index if not exists idx_votes_axis_subject_axis
  on votes_mbti_axis (subject_id, axis);
create index if not exists idx_votes_wing_subject
  on votes_wing (subject_id);
create index if not exists idx_subjects_category
  on subjects (category_id);
create index if not exists idx_survey_answers_response
  on survey_answers (response_id);
create index if not exists idx_survey_responses_survey
  on survey_responses (survey_id);
