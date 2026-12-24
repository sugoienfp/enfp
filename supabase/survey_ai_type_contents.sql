-- AIへの向き合い方17タイプ：タイプ固有コンテンツ（あるある3選・MBTIイメージ対応）
-- 固定データとして管理し、管理画面（/admin/ai-agi）から編集できる。
-- 診断の採点には使わない。MBTIとの対応はイメージ上の類似性で、統計データではない。
create table if not exists ai_type_contents (
  code text primary key,
  aruaru text[] not null default '{}',
  mbti_image text[] not null default '{}',
  updated_at timestamptz not null default now()
);

alter table ai_type_contents enable row level security;

drop policy if exists ai_type_contents_public_read on ai_type_contents;
create policy ai_type_contents_public_read
  on ai_type_contents for select
  using (true);

drop policy if exists ai_type_contents_owner_insert on ai_type_contents;
create policy ai_type_contents_owner_insert
  on ai_type_contents for insert
  with check (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');

drop policy if exists ai_type_contents_owner_update on ai_type_contents;
create policy ai_type_contents_owner_update
  on ai_type_contents for update
  using (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338')
  with check (auth.uid() = 'd614de3e-12b7-4a5e-89aa-27d24a552338');

revoke all on table ai_type_contents from public, anon, authenticated;
grant select on table ai_type_contents to anon, authenticated;
grant insert, update on table ai_type_contents to authenticated;

insert into ai_type_contents (code, aruaru, mbti_image) values
  ('RAIP', array['新モデルの発表で人生計画が変わる', '10年後も今の職業があるとは限らない', '人類の次の形態に興味がある'], array['ENTP', 'ENTJ']),
  ('RAIO', array['AGI後の世界について一晩語れる', '人類の宇宙進出まで想像している', 'なお、明日の予定は特に変わらない'], array['INTP', 'ENFP']),
  ('RAHP', array['AI時代に価値が上がる能力を考えている', 'AIは使い倒すが、主導権は渡したくない', '既存の社会制度が続く前提で生きていない'], array['INTJ', 'ENTJ']),
  ('RAHO', array['技術発展こそ人類の希望だと思う', 'AIには人間を幸せにしてほしい', 'シンギュラリティ後も人間らしくありたい'], array['ENFJ', 'ENFP']),
  ('RSIP', array['AGIの恩恵とリスクを両方考える', 'AIと共生するために今から準備している', '開発競争のニュースを見ると複雑な気持ちになる'], array['INFJ', 'INTJ']),
  ('RSIO', array['AIの進化にワクワクしつつ怖くもなる', 'AIに意識があるかという話が好き', '人類の今後について考え込むことがある'], array['INTP', 'INFJ']),
  ('RSHP', array['AIに任せていいことの境界線を考える', '技術発展より先に安全性を確認してほしい', '人間が主導権を失う未来に備えている'], array['INTJ', 'ISTJ']),
  ('RSHO', array['AGIのリスクを世間は過小評価していると思う', '賢いことと善良なことは別だと思う', '便利さと引き換えに何を失うのか気になる'], array['INFJ', 'INTP']),
  ('EAIP', array['未来を語るより、とりあえずAIを使う', '面倒な作業を見つけると自動化したくなる', '気づいたらAI前提の生活になっている'], array['ISTP', 'ESTP']),
  ('EAIO', array['新しいAIが出るととりあえず触る', 'SFが少しずつ現実になるのが楽しい', 'AIの進化に期待しているが人生計画は変えていない'], array['ENTP', 'ENFP', 'ESTP']),
  ('EAHP', array['AIで浮いた時間を人間にしかできないことに使いたい', 'AIを使う能力も実力のうちだと思う', 'AGIを待つより今できることをやる'], array['ESTJ', 'ENTJ']),
  ('EAHO', array['AIで生活が便利になるなら大歓迎', 'いつの時代も新しい仕事は生まれると思う', '何だかんだ人類は適応すると思っている'], array['ESFP', 'ESFJ']),
  ('ESIP', array['AIの回答は便利だが一応裏を取る', '周囲の導入事例を見てから取り入れる', 'リスクを理解した上で使いこなしたい'], array['ISTP', 'ISTJ']),
  ('ESIO', array['AIと人間の違いについて考えるのが好き', 'AIとの友情も案外ありかもしれないと思う', '技術には興味があるが過度な期待はしない'], array['INFP', 'ISFP']),
  ('ESHP', array['AIを使っても基礎能力は身につけておきたい', '最終判断は自分で下したい', '必要な技術は取り入れるが依存はしたくない'], array['ISTJ', 'ESTJ']),
  ('ESHO', array['AIで代替できるからといって代替すべきとは思わない', '人間が作ったという事実に価値を感じる', '便利にならなくても残してほしいものがある'], array['ISFJ', 'ISFP']),
  ('U', array['AIが今後どうなるか、正直まだ分からない。', '推進派にも慎重派にも、それぞれ一理あると思う。', 'AIは使うけど、それによって社会がどう変わるかまでは考えていない。'], array[]::text[])
on conflict (code) do nothing;
