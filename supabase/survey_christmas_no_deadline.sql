-- 2026-12-18: クリスマスプレゼント調査の期限をなくす（太郎の指示）
-- 既存回答はそのまま保持。ends_at が null の間は受付中として扱われる
-- （表示側 surveyDeadlineLabel は null で非表示、送信トリガーも拒否しない）。
update surveys
set ends_at = null, status = 'open'
where slug = 'christmas-presents';
