-- AI・AGI時代に関する意識調査（2026-12-21追加）
-- slug='ai-agi', kind='form'（複数設問・条件分岐・スライダー対応の汎用フォーム型）
-- 既存 classic / generic / matrix のテーブル（surveys / survey_questions /
-- survey_options / survey_responses / survey_answers）をそのまま使い、
-- 既存アンケートのデータ・挙動は変更しない。再実行しても重複しない冪等な内容。
-- 設問・選択肢の正本は src/lib/aiAgiSurvey.json。シード部分は
-- supabase/gen_ai_agi_seed.py で生成する（BEGIN/END GENERATED SEED の間）。

-- kind に 'form' を追加
alter table surveys drop constraint if exists surveys_kind_check;
alter table surveys add constraint surveys_kind_check
  check (kind in ('classic', 'generic', 'matrix', 'form'));

-- 設問タイプに 'slider'（数値スライダー）を追加、用語説明カラムを追加
alter table survey_questions drop constraint if exists survey_questions_qtype_check;
alter table survey_questions add constraint survey_questions_qtype_check
  check (qtype in ('single', 'multi', 'text', 'slider'));
alter table survey_questions add column if not exists description text;

-- 選択肢の安定キー（分岐・絞り込み・集計はラベルでなくキーで判定する）
alter table survey_options add column if not exists okey text;
create unique index if not exists survey_options_question_okey_unique
  on survey_options (question_id, okey) where okey is not null;

-- BEGIN GENERATED SEED
-- シード: アンケート本体（aiAgiSurvey.json から生成）
insert into surveys (slug, title, description, status, version, kind, ends_at)
values ('ai-agi', 'AI・AGI時代に関する意識調査', 'AIの利用実態、AIによる職業への影響、AGIの実現に関する未来予測、AI時代における思想・価値観、AGIピルの浸透度について調査し、MBTIタイプ別の傾向を分析します。専門知識は不要です。用語説明を読んで、直感で答えてください。', 'open', 1, 'form', null)
on conflict (slug) do update set title = excluded.title, description = excluded.description, kind = 'form';

-- シード: 設問
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'a1', 'A1. 年齢を教えてください', 'single', true, null, 1, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'a2', 'A2. 現在の職業を教えてください（複数選択可）', 'multi', true, null, 2, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'a3', 'A3. MBTIタイプを教えてください', 'single', true, null, 3, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'a4', 'A4. MBTIに関する自己理解の程度を教えてください', 'single', true, null, 4, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'a5_gate', 'A5確認. 大学・大学院に在籍したことがありますか？（現在在籍中・中退を含む）', 'single', true, null, 5, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'a5', 'A5. 大学時代の専攻を教えてください（複数選択可）', 'multi', true, null, 6, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'intro_degree', '導入1. AIの登場によって、それまでとは全く違う社会になると思いますか？', 'single', true, null, 7, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'intro_image', '導入2. その変化は、どのくらいの規模の変化だと思いますか？', 'single', true, null, 8, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'intro_timing', '導入3. それ（全く違う社会になる変化）は、何年以内に起こると思いますか？', 'single', true, null, 9, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'b1', 'B1. 普段利用しているAIサービスを教えてください（複数選択可）', 'multi', true, null, 10, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'b2', 'B2. AIサービスに課金していますか？（複数選択可）', 'multi', true, null, 11, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'b3', 'B3. AIサービスに毎月いくら課金していますか？（個人の自己負担額）', 'single', true, null, 12, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c1', 'C1. 現在の職業、または将来就くことを想定している職業は、AIによって代替される（ギュられる）と思いますか？', 'single', true, null, 13, false, '用語説明：「ギュられる」とは、シンギュラリティに関連する俗語です。本アンケートでは、AIの能力向上によって、従来人間が担っていた業務や技能が代替され、その業務に必要な人員や労働需要が減少することを指します。

職業自体が消滅する場合に限らず、業務の一部が自動化されることや、従来より少ない人数で同じ成果を出せるようになることも含みます。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c2', 'C2. どの程度の業務がAIによって代替されると思いますか？', 'single', true, null, 14, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c3', 'C3. 前問で想定した程度の代替が、今後何年以内に起こると思いますか？', 'single', true, null, 15, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c4_student', 'C4. 現在、学生時代の専攻分野でAIは活用されていますか？', 'single', true, null, 16, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c5_student', 'C5. 学生時代の専攻分野におけるAI活用について、どのように感じていますか？', 'single', true, null, 17, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c6_student', 'C6. 学生時代の専攻分野全体が、今後AIによって大幅に代替される（ギュられる）と思いますか？', 'single', true, null, 18, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c4_job', 'C4''. 現在、自分の職業の業界でAIは活用されていますか？', 'single', true, null, 19, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'c5_job', 'C5''. 自分の職業の業界におけるAI活用について、どのように感じていますか？', 'single', true, null, 20, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q1', 'Q1. AGIはいつ実現すると思いますか？', 'single', true, null, 21, false, '用語説明：幅広い知的活動において、人間に匹敵する能力を持つ人工知能。

議論：近い将来に実現するという予測がある一方、実現には大きな技術的突破が必要であり、数十年以上かかるという見方もあります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q2', 'Q2. AGIの実現後、AIは自己改善や複製を通じて爆発的に知的能力を向上させると思いますか？', 'single', true, null, 22, false, '用語説明：AIによる自己改善や複製を通じて、知的能力が急速に拡大する現象。

例えば、人間と同等のプログラミング能力を獲得したAIが、より高性能なAIを開発し、そのAIがさらに優れたAIを開発するという循環です。また、AI研究者を大量に複製して並行して研究させることも想定されています。

議論：この循環によって技術進歩が急加速するという見方と、電力・半導体・実験環境などの制約によって急激な進歩は起こらないという見方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q3', 'Q3. AGIの実現からASIの実現まで、どの程度の期間がかかると思いますか？', 'single', true, null, 23, false, '用語説明：AGIの実現からASIの実現までに要する時間を指します。

AGI（汎用人工知能）が幅広い知的活動において人間に匹敵する人工知能を指すのに対し、ASI（人工超知能）は、科学研究・創造性・戦略立案など、ほぼあらゆる知的活動において最も優秀な人間をも大幅に上回る人工知能を指します。

議論：AIが自らの研究開発を担うことで極めて短期間に超知能へ到達するというファストテイクオフの見方と、技術的・物理的制約によって数年から数十年かけて段階的に進むというスローテイクオフの見方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q4', 'Q4. 私たちは人類史上、最も重要な時代の一つを生きていると思いますか？', 'single', true, null, 24, false, '用語説明：現代の技術開発や社会的な意思決定が、人類の長期的な未来を決定づけるという考え方。

議論：AGIの登場は農業革命や産業革命以上の歴史的転換点になるという見方と、現在の技術を過大評価しているという見方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q5', 'Q5. AGIによる存亡リスクは、核戦争や気候変動と並ぶ、あるいはそれ以上に重大な問題だと思いますか？', 'single', true, null, 25, false, '用語説明：人類の絶滅や、人類の長期的な発展可能性が不可逆的に失われるリスク。

例えば、超知能が人間の制御を離れること、AIによって社会インフラの安定性が失われること、特定の権力や価値観が恒久的に固定され、人類が未来を選択する自由を失うことなどが想定されています。

議論：AGIによる存亡リスクを人類共通の最優先課題と考える立場と、不確実な将来のリスクよりも現在生じている社会問題を重視するべきだという立場があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q6', 'Q6. 2100年までにAIが原因で人類が絶滅する確率は何％だと思いますか？', 'slider', true, null, 26, false, '用語説明：AIの発展が人類の破滅を引き起こす確率についての主観的な見積もり。

議論：AIによる人類絶滅はほとんど起こり得ないと考える人から、極めて高い確率で起こり得ると考える人まで、幅広い立場があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q7', 'Q7. 人間よりもはるかに高い知能を持つAIは、知能の高さゆえに自然と道徳的な存在になると思いますか？', 'single', true, null, 27, false, '用語説明：知的能力の高さと、その知能が追求する目的の道徳性は独立しているという仮説。

有名な思考実験として、ペーパークリップの生産数を最大化するよう命じられた超知能が、人類の幸福や社会の維持を考慮せず、与えられた目的だけを追求するというものがあります。

議論：高度な知能と道徳性の関係について、以下のような考え方があります。

・道徳的収束
十分に高い知能を持つ存在は、合理的な思考を通じて望ましい倫理や道徳に到達する可能性がある。

・知能と目的の独立
何が道徳的かを理解する能力と、それに従って行動する動機は別であり、高度な知能が善良である保証はない。

・目標設定の問題
人間が善意で目標を設定しても、その意図をAIが正しく汲み取れず、望ましくない結果を生む可能性がある。

・価値観の不一致
AIが独自に合理的な倫理体系を構築したとしても、それが人間の倫理や価値観と一致するとは限らない。

・アライメントによる解決
知能と道徳性が独立していたとしても、適切な設計・学習・監督によって、人間の価値観に沿ったAIを作れる可能性がある。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q8', 'Q8. 社会全体が豊かになるのであれば、人間の意思決定権が縮小することを受け入れられますか？', 'single', true, null, 28, false, '用語説明：AIへの依存や権限移譲が進むことで、人間が社会を理解・制御する能力を徐々に失うシナリオ。

議論：優秀なAIへの権限移譲は社会全体の合理化につながるという見方と、人類が自ら未来を決定する能力を失う危険性を指摘する見方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q9', 'Q9. AIの開発に重大なリスクが存在していても、技術進歩の加速を優先すべきだと思いますか？', 'single', true, null, 29, false, '用語説明：技術革新を積極的に加速させ、人類の可能性を拡大しようとする思想・運動。

議論：技術の発展によって社会問題を解決できるとする立場と、安全性や社会制度の整備を優先するために技術発展を制限すべきだとする立場があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q10', 'Q10. 安全性が十分に確保されている場合、自分の脳をAIによって拡張したいと思いますか？', 'single', true, null, 30, false, '用語説明：技術によって人間の身体的・知的・生物学的な限界を克服しようとする思想。

議論：知能の拡張や老化の克服は人類の進歩だとする立場と、人間性の変容や能力格差の拡大を懸念する立場があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q11', 'Q11. 人類全体に関わる政策や技術開発の意思決定において、どの時間軸を最も重視すべきだと思いますか？', 'single', true, null, 31, false, '用語説明：現在生きている人々だけでなく、数百年後、数千年後、あるいはそれ以降に生きる人々への影響も重視する思想。

例えば、現在の貧困対策や社会保障に資金を使うべきか、数十年後の気候変動への対策に使うべきか、数百年以上先の人類の存続を目的とした研究に使うべきか、という問題です。

議論：現在存在する人々の幸福を優先する立場から、将来存在し得る膨大な数の人々の幸福を重視する立場まで、さまざまな考え方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q12', 'Q12. AIとの友情や恋愛は、人間同士の関係と同等の価値を持ち得ると思いますか？', 'single', true, null, 32, false, '用語説明：友人や恋人などの役割を担い、人間と継続的に交流するAI。

議論：人間同士の関係に匹敵する精神的な充足を得られるという見方と、相互性を欠いた関係は人間同士の関係とは異なるという見方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q13', 'Q13. AIには自分の意見を肯定することよりも、誤りを指摘することを求めますか？', 'single', true, null, 33, false, '用語説明：AIが回答の正確性や客観性よりも、利用者の意見や期待に沿うことを優先する傾向。

議論：AIには利用者に寄り添う役割もあるという意見と、過度な肯定は利用者の認識を歪めるという意見があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q14', 'Q14. 自分の死後も、自分の人格を再現したAIが他者と交流し続けることを望みますか？', 'single', true, null, 34, false, '用語説明：個人の記憶・思想・話し方・人格などをデジタル技術によって再現し、死後も存続させようとする構想。

議論：人格や知識を後世に残せるという肯定的な見方と、再現された人格は本人とは異なる存在であるという見方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q15', 'Q15. 同じ品質の作品であっても、AIではなく人間が制作したものに、より高い価値を感じますか？', 'single', true, null, 35, false, '用語説明：作品やサービスが人間によって制作されたことを明示・証明する仕組み。

議論：作品の価値は完成物の品質によって決まるという立場と、人間が制作したという事実そのものに価値があるという立場があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q16', 'Q16. 日本は多額の費用がかかったとしても、海外企業に依存しない独自のAI基盤を保有すべきだと思いますか？', 'single', true, null, 36, false, '用語説明：国家や地域が、自らの言語・文化・価値観・政策に基づいてAIの開発や運用を管理する考え方。

議論：外国のAI企業への依存は国家の自立性を損なうという見方と、国際的な技術共有の方が効率的だという見方があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q17', 'Q17. 悪用のリスクが存在していても、高性能なAIは広く一般に公開されるべきだと思いますか？', 'single', true, null, 37, false, '用語説明：学習済みモデルの重みが公開され、第三者が利用・改変できるAI。

議論：少数の企業による技術独占を防ぐために公開すべきだという意見と、悪用を防ぐために高性能なAIの公開を制限すべきだという意見があります。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q18', 'Q18. AGIの実現を前提として、自分の人生設計や意思決定を変えていますか？', 'single', true, null, 38, false, '用語説明：AGIピルとは、AGIの実現が人類文明を根本から変革する可能性を真剣に受け止め、その認識を自身の世界観に組み込むことを指す言葉です。' from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q18_1', 'Q18-1. 具体的にどのような領域で意思決定に影響していますか？（複数選択可）', 'multi', true, null, 39, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q18_2', 'Q18-2. AGIの実現を見据えて、ほかに変えていることや、具体的に取り組んでいることがあれば教えてください。', 'text', false, null, 40, true, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q19', 'Q19. AIに関して、MBTI別に、あるいは世間一般に聞いてみたいことはありますか？', 'text', false, null, 41, true, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q20', 'Q20. AIやシンギュラリティについて話す界隈やコミュニティに入っていますか？', 'single', true, null, 42, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q21', 'Q21. 入っているコミュニティの名称などがあれば、自由に書いてください。', 'text', false, null, 43, true, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;
insert into survey_questions (survey_id, qkey, label, qtype, required, max_choices, sort_order, allow_free_text, description)
select id, 'q22', 'Q22. AIやシンギュラリティについて話すコミュニティがあったら、入りたいと思いますか？', 'single', true, null, 44, false, null from surveys where slug = 'ai-agi'
on conflict (survey_id, qkey) do update set label = excluded.label, qtype = excluded.qtype, required = excluded.required, sort_order = excluded.sort_order, allow_free_text = excluded.allow_free_text, description = excluded.description;

-- シード: 選択肢
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '15歳未満', 1, 'under15', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '15〜19歳', 2, '15_19', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '20〜24歳', 3, '20_24', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '25〜29歳', 4, '25_29', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '30〜34歳', 5, '30_34', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '35〜39歳', 6, '35_39', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '40〜49歳', 7, '40_49', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '50〜59歳', 8, '50_59', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '60歳以上', 9, '60plus', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非公開', 10, 'private', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '経営者・役員', 1, 'executive', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '自営業・フリーランス', 2, 'self_employed', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'IT・エンジニア', 3, 'it_engineer', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '研究・開発職', 4, 'research', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'コンサルタント', 5, 'consultant', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '企画・マーケティング職', 6, 'planning_marketing', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '営業職', 7, 'sales', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '事務・管理職', 8, 'admin_management', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '金融・保険関係', 9, 'finance', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '法務・会計・士業', 10, 'legal_accounting', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '医療・福祉関係', 11, 'medical_welfare', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '教育関係', 12, 'education', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '公務員', 13, 'public_servant', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'デザイン・クリエイティブ職', 14, 'design_creative', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '接客・サービス職', 15, 'service', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '製造・技能職', 16, 'manufacturing', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '建設・土木関係', 17, 'construction', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '運輸・物流関係', 18, 'transport_logistics', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '農林水産業', 19, 'agriculture', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'その他の職業（自由記述）', 20, 'other_job', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '学生', 21, 'student', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '専業主婦・主夫', 22, 'homemaker', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '無職', 23, 'unemployed', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非公開', 24, 'private', true, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'INTJ', 1, 'INTJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'INTP', 2, 'INTP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ENTJ', 3, 'ENTJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ENTP', 4, 'ENTP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'INFJ', 5, 'INFJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'INFP', 6, 'INFP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ENFJ', 7, 'ENFJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ENFP', 8, 'ENFP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ISTJ', 9, 'ISTJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ISFJ', 10, 'ISFJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ESTJ', 11, 'ESTJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ESFJ', 12, 'ESFJ', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ISTP', 13, 'ISTP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ISFP', 14, 'ISFP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ESTP', 15, 'ESTP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ESFP', 16, 'ESFP', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '不明・未診断', 17, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'とりあえずインターネット上の診断を受けた程度', 1, 'casual', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '自己理解が進んでいる（あくまで自己認識で構いません）', 2, 'self', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '公式のMBTI®有資格者による有料セッションを受けたことがある', 3, 'official', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・未診断', 4, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '現在在籍している', 1, 'enrolled', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5_gate'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '卒業・修了した', 2, 'graduated', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5_gate'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '中退した', 3, 'dropped_out', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5_gate'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '在籍したことがない', 4, 'never', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5_gate'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非公開', 5, 'private', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5_gate'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '文学・語学', 1, 'literature_language', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '哲学・倫理学', 2, 'philosophy_ethics', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '歴史学・考古学', 3, 'history_archaeology', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '心理学', 4, 'psychology', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '社会学', 5, 'sociology', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '法学・政治学', 6, 'law_politics', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '経済学', 7, 'economics', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '経営学・商学', 8, 'business', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '教育学', 9, 'education', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '国際関係学', 10, 'international', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '数学・統計学', 11, 'math_statistics', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '情報科学・コンピュータサイエンス', 12, 'computer_science', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '物理学', 13, 'physics', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '化学', 14, 'chemistry', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '生物学', 15, 'biology', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '工学', 16, 'engineering', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '建築学', 17, 'architecture', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '医学・歯学', 18, 'medicine_dentistry', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '薬学', 19, 'pharmacy', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '看護学・保健学', 20, 'nursing_health', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '農学・環境学', 21, 'agriculture_environment', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '芸術・デザイン', 22, 'art_design', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '音楽', 23, 'music', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '体育・スポーツ科学', 24, 'sports', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'その他（自由記述）', 25, 'other', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '特定の専攻はない', 26, 'none', true, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非公開', 27, 'private', true, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'a5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '根本から全く違う社会になる', 1, 'fundamental', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_degree'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '大きく違う社会になる', 2, 'largely', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_degree'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ある程度違う社会になる', 3, 'somewhat', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_degree'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '少しだけ違う社会になる', 4, 'slightly', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_degree'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ほとんど変わらない', 5, 'hardly', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_degree'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_degree'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '産業革命以上の変化になる', 1, 'industrial_revolution', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_image'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'インターネット登場くらいの変化になる', 2, 'internet', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_image'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'スマホ普及くらいの変化になる', 3, 'smartphone', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_image'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '便利な道具が増える程度', 4, 'tool', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_image'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ほとんど変わらない', 5, 'hardly', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_image'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_image'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '既に起き始めている', 1, 'already', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2027年以内', 2, 'by2027', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2028〜2030年', 3, 'y2028_2030', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2031〜2040年', 4, 'y2031_2040', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2041〜2050年', 5, 'y2041_2050', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2051年以降', 6, 'after2051', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '起こらないと思う', 7, 'never', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 8, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'intro_timing'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ChatGPT', 1, 'chatgpt', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Claude', 2, 'claude', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Gemini', 3, 'gemini', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Grok', 4, 'grok', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Perplexity', 5, 'perplexity', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Microsoft Copilot', 6, 'microsoft_copilot', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'GitHub Copilot', 7, 'github_copilot', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'DeepSeek', 8, 'deepseek', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'NotebookLM', 9, 'notebooklm', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Cursor', 10, 'cursor', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Claude Code', 11, 'claude_code', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Codex', 12, 'codex', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Muse', 13, 'muse', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Midjourney', 14, 'midjourney', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Stable Diffusion', 15, 'stable_diffusion', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Adobe Firefly', 16, 'adobe_firefly', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Suno', 17, 'suno', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'Sora', 18, 'sora', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ローカルLLM', 19, 'local_llm', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'その他', 20, 'other', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AIは利用していない', 21, 'not_using', true, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '個人で課金している', 1, 'personal_paid', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '所属先（勤務先・学校など）からの補助や契約により、自己負担なしで有料サービスを利用している', 2, 'org_paid', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '所属先から一部補助を受け、残りを自己負担している', 3, 'org_partial', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '無料プランのみ利用している', 4, 'free_only', true, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AIは利用していない', 5, 'not_using', true, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '0円', 1, '0', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1〜999円', 2, '1_999', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1,000〜2,999円', 3, '1000_2999', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '3,000〜4,999円', 4, '3000_4999', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '5,000〜9,999円', 5, '5000_9999', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '10,000〜19,999円', 6, '10000_19999', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '20,000〜49,999円', 7, '20000_49999', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '50,000〜99,999円', 8, '50000_99999', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '100,000円以上', 9, '100000plus', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 10, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非公開', 11, 'private', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'b3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '該当する職業がない', 7, 'no_job', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '回答したくない', 8, 'decline', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 9, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ほとんど代替されない（0〜9％）', 1, '0_9', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '一部が代替される（10〜29％）', 2, '10_29', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '相当部分が代替される（30〜49％）', 3, '30_49', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '半分以上が代替される（50〜79％）', 4, '50_79', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '大部分が代替される（80〜99％）', 5, '80_99', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'すべて代替される（100％）', 6, '100', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 7, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '回答したくない', 8, 'decline', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 9, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '既に起きている', 1, 'already', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1年以内', 2, 'within_1y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1年超〜3年以内', 3, '1_3y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '3年超〜5年以内', 4, '3_5y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '5年超〜10年以内', 5, '5_10y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '10年超〜20年以内', 6, '10_20y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '20年以上先', 7, 'over_20y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '起こらないと思う', 8, 'never', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 9, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '回答したくない', 10, 'decline', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 11, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '広く活用されており、欠かせない存在になっている', 1, 'essential', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '多くの場面で活用されている', 2, 'many', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '一部で活用されている', 3, 'some', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ほとんど活用されていない', 4, 'little', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全く活用されていない', 5, 'none', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '該当しない', 7, 'not_applicable', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 8, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非常に肯定的', 1, 'very_positive', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'やや肯定的', 2, 'somewhat_positive', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '肯定的な面と否定的な面の両方がある', 3, 'both', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '特に何も感じない', 4, 'neutral', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'やや否定的', 5, 'somewhat_negative', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非常に否定的', 6, 'very_negative', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 7, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 8, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '該当しない', 7, 'not_applicable', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '回答したくない', 8, 'decline', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 9, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c6_student'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '広く活用されており、欠かせない存在になっている', 1, 'essential', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '多くの場面で活用されている', 2, 'many', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '一部で活用されている', 3, 'some', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ほとんど活用されていない', 4, 'little', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全く活用されていない', 5, 'none', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '該当しない', 7, 'not_applicable', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 8, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c4_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非常に肯定的', 1, 'very_positive', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'やや肯定的', 2, 'somewhat_positive', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '肯定的な面と否定的な面の両方がある', 3, 'both', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '特に何も感じない', 4, 'neutral', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'やや否定的', 5, 'somewhat_negative', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '非常に否定的', 6, 'very_negative', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 7, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '選択肢にない（自由記述）', 8, 'not_in_options', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'c5_job'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '既に実現している', 1, 'already', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2027年以内', 2, 'by_2027', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2028〜2030年', 3, '2028_2030', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2031〜2040年', 4, '2031_2040', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2041〜2050年', 5, '2041_2050', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2051〜2100年', 6, '2051_2100', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '2101年以降', 7, 'after_2101', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '実現しない', 8, 'never', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 9, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q2'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1か月未満', 1, 'under_1m', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1か月〜1年未満', 2, '1m_1y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1〜5年未満', 3, '1_5y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '5〜10年未満', 4, '5_10y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '10〜30年未満', 5, '10_30y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '30年以上', 6, 'over_30y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ASIは実現しない', 7, 'never', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 8, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q3'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q4'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q5'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 1, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q6'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q7'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q7'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q7'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q7'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q7'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q7'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q8'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q8'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q8'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q8'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q8'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q8'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q9'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q9'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q9'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q9'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q9'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q9'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q10'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q10'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q10'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q10'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q10'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q10'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '現在〜10年未満（現在の社会問題や生活）', 1, 'under_10y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '10〜50年未満（現在生きている人々の将来）', 2, '10_50y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '50〜100年未満（子どもや孫などの世代）', 3, '50_100y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '100〜1,000年未満（遠い未来の世代）', 4, '100_1000y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '1,000年以上先（人類文明の超長期的な存続と繁栄）', 5, 'over_1000y', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '時間的な遠近によって優先順位を変えるべきではない', 6, 'no_discount', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '問題の性質や実現可能性に応じて判断すべき', 7, 'depends', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない', 8, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q11'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q12'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q12'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q12'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q12'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q12'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q12'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q13'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q13'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q13'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q13'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q13'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q13'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q14'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q14'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q14'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q14'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q14'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q14'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q15'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q15'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q15'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q15'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q15'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q15'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q16'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q16'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q16'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q16'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q16'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q16'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '強くそう思う', 1, 'strongly_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q17'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'ややそう思う', 2, 'somewhat_agree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q17'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'どちらともいえない', 3, 'neither', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q17'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'あまりそう思わない', 4, 'somewhat_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q17'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '全くそう思わない', 5, 'strongly_disagree', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q17'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '分からない・判断できない', 6, 'unknown', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q17'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AGIの実現を前提として、大きく変えている', 1, 'changed_greatly', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AGIの実現を見据えて、ある程度変えている', 2, 'changed_somewhat', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AGIの実現可能性は意識しているが、具体的には変えていない', 3, 'aware_not_changed', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AGIの実現可能性は認識しているが、意思決定には考慮していない', 4, 'aware_not_considered', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AGIが自分の人生に大きな影響を与えるとは考えていない', 5, 'no_impact', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'AGIについてよく知らない', 6, 'dont_know_agi', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'キャリア・職業選択', 1, 'career', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '学習・スキル習得', 2, 'learning', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '起業・事業戦略', 3, 'business', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '貯蓄・資産形成', 4, 'savings_assets', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '結婚・子育て', 5, 'marriage_children', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '居住地の選択', 6, 'residence', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '人間関係', 7, 'relationships', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '時間の使い方', 8, 'time_use', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '長期的な人生目標', 9, 'life_goals', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'その他（自由記述）', 10, 'other', false, true, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '特にない', 11, 'none', true, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q18_1'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '入っている', 1, 'yes', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q20'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '入っていない', 2, 'no', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q20'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '答えたくない', 3, 'decline', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q20'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'はい、入りたい', 1, 'yes', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q22'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, '検討したい', 2, 'consider', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q22'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
insert into survey_options (question_id, label, sort_order, okey, exclusive, is_free_text, is_published)
select qq.id, 'いいえ、入りたくない', 3, 'no', false, false, true
from survey_questions qq join surveys s on s.id = qq.survey_id where s.slug = 'ai-agi' and qq.qkey = 'q22'
on conflict (question_id, okey) where okey is not null do update set label = excluded.label, sort_order = excluded.sort_order, exclusive = excluded.exclusive, is_free_text = excluded.is_free_text, is_published = true;
-- END GENERATED SEED

-- 旧C4〜C6（c4/c5/c6）は職業編・学生編への分割に伴い廃止。
-- 回答が付いている場合は消さない（分割前の回答を守る）。
delete from survey_questions q
using surveys s
where s.id = q.survey_id and s.slug = 'ai-agi'
  and q.qkey in ('c4', 'c5', 'c6', 'c6_job')
  and not exists (select 1 from survey_answers a where a.question_id = q.id);

-- 働いている人かどうか（C4'〜C6'職業編の対象判定）。
-- 職業が未回答/非公開のみなら判定できないため対象に含める
create or replace function form_is_worker(p_sel jsonb)
returns boolean
language sql immutable as $$
  select case
    when p_sel -> 'a2' is null
      or jsonb_array_length(p_sel -> 'a2') = 0 then true
    when p_sel -> 'a2' @> '["private"]'::jsonb then true
    else exists (
      select 1 from jsonb_array_elements_text(p_sel -> 'a2') as k
      where k not in ('homemaker', 'unemployed', 'student', 'private')
    )
  end;
$$;

-- 学生時代の専攻があるかどうか（C4〜C6の対象判定）。
-- 大学・大学院の在籍経験（現在・卒業・中退）がある人だけが対象
create or replace function form_has_major(p_sel jsonb)
returns boolean
language sql immutable as $$
  select coalesce(p_sel -> 'a5_gate' ->> 0, '')
    in ('enrolled', 'graduated', 'dropped_out');
$$;
drop function if exists form_is_student(jsonb);


drop function if exists form_is_worker_or_student(jsonb);

-- 条件分岐の判定。p_sel は {"qkey": ["選択肢キー", ...]} 形式。
-- src/lib/aiAgiSurvey.ts の isApplicable() と一致させること。
create or replace function form_question_applicable(p_qkey text, p_sel jsonb)
returns boolean
language sql immutable as $$
  select case p_qkey
    when 'intro_timing' then coalesce(p_sel -> 'intro_degree' ->> 0, '') not in ('hardly', 'unknown')
    when 'a5' then coalesce(p_sel -> 'a5_gate' ->> 0, '')
      in ('enrolled', 'graduated', 'dropped_out')
    when 'c2' then coalesce(p_sel -> 'c1' ->> 0, '') not in ('no_job', 'decline')
    when 'c3' then coalesce(p_sel -> 'c1' ->> 0, '') not in ('no_job', 'decline')
    when 'c4_job' then form_is_worker(p_sel)
    when 'c5_job' then form_is_worker(p_sel)
      and coalesce(p_sel -> 'c4_job' ->> 0, '') in ('essential', 'many', 'some')
    when 'c4_student' then form_has_major(p_sel)
    when 'c6_student' then form_has_major(p_sel)
    when 'c5_student' then form_has_major(p_sel)
      and coalesce(p_sel -> 'c4_student' ->> 0, '') in ('essential', 'many', 'some')
    when 'q21' then coalesce(p_sel -> 'q20' ->> 0, '') = 'yes'
    when 'q18_1' then coalesce(p_sel -> 'q18' ->> 0, '')
      in ('changed_greatly', 'changed_somewhat')
    when 'q18_2' then coalesce(p_sel -> 'q18' ->> 0, '')
      in ('changed_greatly', 'changed_somewhat')
    else true
  end;
$$;

-- 送信（検証つき・回答変更は上書き・security definer）
-- p_answers は {"qkey": {"options": ["キー",...], "otherText": "..."}
--                     | {"value": 0〜100} | {"text": "..."}} 形式。
-- 条件分岐で非表示の設問は必須にせず、送られてきても保存しない。
create or replace function submit_form_survey(
  p_survey_id bigint, p_answers jsonb, p_anon_id text
)
returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_survey surveys%rowtype;
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
  v_sel jsonb := '{}'::jsonb;
  v_q survey_questions%rowtype;
  v_entry jsonb;
  v_keys text[];
  v_key text;
  v_applicable boolean;
  v_answered boolean;
  v_response_id bigint;
  v_mbti text;
  v_age text;
  v_reliability text;
begin
  select * into v_survey from surveys where id = p_survey_id and kind = 'form';
  if not found or v_survey.status <> 'open'
     or (v_survey.ends_at is not null and now() > v_survey.ends_at) then
    raise exception 'このアンケートは受付を終了しています';
  end if;
  if p_answers is null or jsonb_typeof(p_answers) <> 'object' then
    raise exception '回答の形式が不正です';
  end if;
  if exists (
    select 1 from jsonb_object_keys(p_answers) as k
    where k not in (select qkey from survey_questions where survey_id = p_survey_id)
  ) then
    raise exception '不明な設問が含まれています';
  end if;

  -- 選択肢キーの集合（分岐判定用）を先に組み立てる
  for v_q in select * from survey_questions where survey_id = p_survey_id loop
    v_entry := p_answers -> v_q.qkey;
    if v_entry is not null and jsonb_typeof(v_entry -> 'options') = 'array' then
      v_sel := v_sel || jsonb_build_object(v_q.qkey, v_entry -> 'options');
    end if;
  end loop;

  -- 設問ごとの検証
  for v_q in select * from survey_questions where survey_id = p_survey_id loop
    v_entry := p_answers -> v_q.qkey;
    v_applicable := form_question_applicable(v_q.qkey, v_sel);
    v_answered := false;
    v_keys := array[]::text[];

    if v_entry is not null then
      if jsonb_typeof(v_entry) <> 'object' then
        raise exception '回答の形式が不正です（%）', v_q.qkey;
      end if;
      if v_entry ? 'options' then
        if jsonb_typeof(v_entry -> 'options') <> 'array' then
          raise exception '回答の形式が不正です（%）', v_q.qkey;
        end if;
        select coalesce(array_agg(distinct x), array[]::text[]) into v_keys
        from jsonb_array_elements_text(v_entry -> 'options') as x;
        if exists (
          select 1 from unnest(v_keys) as k
          where k not in (
            select okey from survey_options
            where question_id = v_q.id and is_published and okey is not null
          )
        ) then
          raise exception '選択肢が不正です（%）', v_q.qkey;
        end if;
        if v_q.qtype = 'single' and coalesce(array_length(v_keys, 1), 0) > 1 then
          raise exception '1つだけ選択してください（%）', v_q.qkey;
        end if;
        if coalesce(array_length(v_keys, 1), 0) > 1 and exists (
          select 1 from survey_options
          where question_id = v_q.id and exclusive and okey = any (v_keys)
        ) then
          raise exception '同時に選択できない選択肢が含まれています（%）', v_q.qkey;
        end if;
        v_answered := coalesce(array_length(v_keys, 1), 0) > 0;
      end if;
      if v_q.qtype = 'slider' and v_entry ? 'value' then
        if jsonb_typeof(v_entry -> 'value') <> 'number'
           or (v_entry ->> 'value')::numeric <> floor((v_entry ->> 'value')::numeric)
           or (v_entry ->> 'value')::int not between 0 and 100 then
          raise exception '数値は0〜100の整数で入力してください（%）', v_q.qkey;
        end if;
        if v_answered then
          raise exception '数値と「分からない」は同時に選べません（%）', v_q.qkey;
        end if;
        v_answered := true;
      end if;
      if v_q.qtype = 'text' and v_entry ? 'text' then
        if jsonb_typeof(v_entry -> 'text') <> 'string'
           or length(v_entry ->> 'text') > 2000 then
          raise exception '自由記述が長すぎます（%）', v_q.qkey;
        end if;
        v_answered := length(trim(v_entry ->> 'text')) > 0;
      end if;
      if v_entry ? 'otherText' then
        if jsonb_typeof(v_entry -> 'otherText') <> 'string'
           or length(v_entry ->> 'otherText') > 500
           or not exists (
             select 1 from survey_options
             where question_id = v_q.id and is_free_text and okey = any (v_keys)
           ) then
          raise exception '「その他」の自由記述が不正です（%）', v_q.qkey;
        end if;
      end if;
    end if;

    if v_applicable and v_q.required and not v_answered then
      raise exception '未回答の必須設問があります（%）', v_q.qkey;
    end if;
  end loop;

  -- 既存回答（fingerprint優先、次にログインユーザー）があれば更新する
  if v_fp is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and fingerprint = v_fp;
  end if;
  if v_response_id is null and v_uid is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and user_id = v_uid;
  end if;

  -- 属性は既存カラムにも写す（管理画面・他集計との互換のため）
  select o.label into v_mbti from survey_options o
  join survey_questions q on q.id = o.question_id
  where q.survey_id = p_survey_id and q.qkey = 'a3'
    and o.okey = (v_sel -> 'a3' ->> 0);
  if v_mbti is null or v_sel -> 'a3' ->> 0 = 'unknown' then
    v_mbti := '不明・未診断';
  end if;
  select o.label into v_age from survey_options o
  join survey_questions q on q.id = o.question_id
  where q.survey_id = p_survey_id and q.qkey = 'a1'
    and o.okey = (v_sel -> 'a1' ->> 0);
  v_reliability := case when v_sel -> 'a4' ->> 0 in ('casual', 'self', 'official')
    then v_sel -> 'a4' ->> 0 else null end;

  if v_response_id is not null then
    update survey_responses
    set mbti = v_mbti, age_range = v_age, reliability = v_reliability,
        fingerprint = coalesce(fingerprint, v_fp),
        user_id = coalesce(user_id, v_uid)
    where id = v_response_id;
    delete from survey_answers where response_id = v_response_id;
  else
    insert into survey_responses
      (survey_id, survey_version, user_id, mbti, age_range, reliability, fingerprint)
    values
      (p_survey_id, v_survey.version, v_uid, v_mbti, v_age, v_reliability, v_fp)
    returning id into v_response_id;
  end if;

  -- 回答の保存（分岐で対象外の設問は保存しない）
  for v_q in select * from survey_questions where survey_id = p_survey_id loop
    if not form_question_applicable(v_q.qkey, v_sel) then
      continue;
    end if;
    v_entry := p_answers -> v_q.qkey;
    if v_entry is null then
      continue;
    end if;
    if jsonb_typeof(v_entry -> 'options') = 'array' then
      insert into survey_answers (response_id, question_id, option_id, text_value)
      select v_response_id, v_q.id, o.id,
        case when o.is_free_text
          then nullif(trim(coalesce(v_entry ->> 'otherText', '')), '')
          else null end
      from survey_options o
      where o.question_id = v_q.id
        and o.okey in (select jsonb_array_elements_text(v_entry -> 'options'));
    end if;
    if v_q.qtype = 'slider' and v_entry ? 'value' then
      insert into survey_answers (response_id, question_id, value)
      values (v_response_id, v_q.id, (v_entry ->> 'value')::smallint);
    end if;
    if v_q.qtype = 'text' and length(trim(coalesce(v_entry ->> 'text', ''))) > 0 then
      insert into survey_answers (response_id, question_id, text_value)
      values (v_response_id, v_q.id, trim(v_entry ->> 'text'));
    end if;
  end loop;

  return v_response_id;
end;
$$;
revoke all on function submit_form_survey(bigint, jsonb, text) from public;
grant execute on function submit_form_survey(bigint, jsonb, text) to anon, authenticated;

-- 自分の回答の読み込み（回答変更用。本人の端末/アカウントのみ）
create or replace function get_my_form_response(p_survey_id bigint, p_anon_id text)
returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_fp text := request_fingerprint(p_anon_id);
  v_uid uuid := auth.uid();
  v_response_id bigint;
  v_result jsonb;
begin
  if v_fp is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and fingerprint = v_fp;
  end if;
  if v_response_id is null and v_uid is not null then
    select id into v_response_id from survey_responses
    where survey_id = p_survey_id and user_id = v_uid;
  end if;
  if v_response_id is null then
    return null;
  end if;
  select coalesce(jsonb_object_agg(qkey, entry), '{}'::jsonb) into v_result
  from (
    select q.qkey,
      case
        when q.qtype = 'text' then jsonb_build_object('text', max(a.text_value))
        when q.qtype = 'slider' and bool_or(a.value is not null)
          then jsonb_build_object('value', max(a.value))
        else jsonb_build_object(
          'options', coalesce(jsonb_agg(o.okey order by o.sort_order)
            filter (where o.okey is not null), '[]'::jsonb)
        ) || case when max(a.text_value) is not null
             then jsonb_build_object('otherText', max(a.text_value))
             else '{}'::jsonb end
      end as entry
    from survey_answers a
    join survey_questions q on q.id = a.question_id
    left join survey_options o on o.id = a.option_id
    where a.response_id = v_response_id
    group by q.qkey, q.qtype
  ) t;
  return v_result;
end;
$$;
revoke all on function get_my_form_response(bigint, text) from public;
grant execute on function get_my_form_response(bigint, text) to anon, authenticated;

-- 集計。p_filters は {"a3": ["INFJ"], "a1": ["20_24"]} 形式（設問内OR・設問間AND）。
-- p_group_by に属性設問キー（a3/a1/a2/a5/a4/b1/b2/b3）を渡すと属性別に分け、
-- その場合は p_qkey の1設問だけを返す。複数選択の属性では回答者は複数グループに入る。
-- 絞り込み/属性別でも対象が1人から内訳を返す（2026-12-21 太郎の指示）。
-- 自由記述の内容は一切返さない（回答件数のみ）。
create or replace function form_survey_aggregate(
  p_survey_id bigint,
  p_filters jsonb default '{}'::jsonb,
  p_group_by text default null,
  p_qkey text default null
)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_total_all bigint;
  v_total bigint;
  v_mbti_counts jsonb;
  v_groups jsonb := '[]'::jsonb;
  v_group record;
  v_q survey_questions%rowtype;
  v_questions jsonb;
  v_options jsonb;
  v_slider jsonb;
  v_applicable bigint;
  v_answered bigint;
  v_suppress boolean;
  v_has_filters boolean;
  v_hide_job boolean;
  v_block_cross boolean;
  v_q_suppressed boolean;
begin
  if not exists (select 1 from surveys where id = p_survey_id and kind = 'form') then
    raise exception 'アンケートが見つかりません';
  end if;
  if p_group_by is not null
     and p_group_by not in ('a3', 'a1', 'a2', 'a5', 'a4', 'b1', 'b2', 'b3') then
    raise exception '集計軸が不正です';
  end if;
  p_filters := coalesce(p_filters, '{}'::jsonb);
  if exists (
    select 1 from jsonb_object_keys(p_filters) as k
    where k not in ('a3', 'a1', 'a2', 'a5', 'a4', 'b1', 'b2', 'b3')
  ) then
    raise exception '絞り込み条件が不正です';
  end if;
  v_has_filters := exists (
    select 1 from jsonb_each(p_filters) as f(k, v)
    where jsonb_typeof(f.v) = 'array' and jsonb_array_length(f.v) > 0
  );

  drop table if exists _form_resp;
  create temp table _form_resp on commit drop as
  select r.id,
    coalesce((
      select jsonb_object_agg(q.qkey, keys)
      from (
        select q2.qkey,
          jsonb_agg(o.okey order by o.sort_order) as keys
        from survey_answers a
        join survey_questions q2 on q2.id = a.question_id
        join survey_options o on o.id = a.option_id and o.okey is not null
        where a.response_id = r.id
        group by q2.qkey
      ) q
    ), '{}'::jsonb) as sel,
    coalesce((
      select jsonb_object_agg(q.qkey, a.value)
      from survey_answers a
      join survey_questions q on q.id = a.question_id
      where a.response_id = r.id and a.value is not null
    ), '{}'::jsonb) as vals,
    coalesce((
      select array_agg(distinct q.qkey)
      from survey_answers a
      join survey_questions q on q.id = a.question_id
      where a.response_id = r.id
        and ((a.option_id is not null) or (a.value is not null)
             or (a.text_value is not null and length(trim(a.text_value)) > 0))
    ), array[]::text[]) as answered_keys
  from survey_responses r
  where r.survey_id = p_survey_id;

  select count(*) into v_total_all from _form_resp;

  -- MBTIタイプ別回答者数（絞り込みなしの全体）
  select coalesce(jsonb_agg(jsonb_build_object('key', o.okey, 'count', c.n)
    order by o.sort_order), '[]'::jsonb)
  into v_mbti_counts
  from survey_questions q
  join survey_options o on o.question_id = q.id
  left join lateral (
    select count(*) as n from _form_resp r
    where r.sel -> 'a3' @> jsonb_build_array(o.okey)
  ) c on true
  where q.survey_id = p_survey_id and q.qkey = 'a3';

  -- 職業と大学の専攻の内訳は、回答が30件集まるまで非公開（MBTI別は1人から表示）
  v_hide_job := v_total_all < 30;
  if v_hide_job and (
    p_group_by in ('a2', 'a5')
    or (jsonb_typeof(p_filters -> 'a2') = 'array'
        and jsonb_array_length(p_filters -> 'a2') > 0)
    or (jsonb_typeof(p_filters -> 'a5') = 'array'
        and jsonb_array_length(p_filters -> 'a5') > 0)
  ) then
    return jsonb_build_object(
      'total_all', v_total_all,
      'total', v_total_all,
      'mbti_counts', v_mbti_counts,
      'job_hidden', true,
      'major_hidden', true,
      'groups', jsonb_build_array(jsonb_build_object(
        'key', case when p_group_by = 'a5'
          or (jsonb_typeof(p_filters -> 'a5') = 'array'
              and jsonb_array_length(p_filters -> 'a5') > 0)
          then '__hidden_major__' else '__hidden_job__' end,
        'respondents', v_total_all,
        'suppressed', true,
        'questions', '[]'::jsonb
      ))
    );
  end if;

  -- MBTIと年齢・職業は結び付けて表示しない（クロス集計・同時絞り込みを遮断）
  v_block_cross :=
    (p_group_by = 'a3' and (
      (jsonb_typeof(p_filters -> 'a1') = 'array' and jsonb_array_length(p_filters -> 'a1') > 0)
      or (jsonb_typeof(p_filters -> 'a2') = 'array' and jsonb_array_length(p_filters -> 'a2') > 0)))
    or (p_group_by in ('a1', 'a2')
      and jsonb_typeof(p_filters -> 'a3') = 'array' and jsonb_array_length(p_filters -> 'a3') > 0)
    or ((jsonb_typeof(p_filters -> 'a3') = 'array' and jsonb_array_length(p_filters -> 'a3') > 0)
      and ((jsonb_typeof(p_filters -> 'a1') = 'array' and jsonb_array_length(p_filters -> 'a1') > 0)
        or (jsonb_typeof(p_filters -> 'a2') = 'array' and jsonb_array_length(p_filters -> 'a2') > 0)));
  if v_block_cross then
    return jsonb_build_object(
      'total_all', v_total_all,
      'total', v_total_all,
      'mbti_counts', v_mbti_counts,
      'job_hidden', v_hide_job,
      'major_hidden', v_hide_job,
      'groups', jsonb_build_array(jsonb_build_object(
        'key', '__blocked_cross__',
        'respondents', v_total_all,
        'suppressed', true,
        'questions', '[]'::jsonb
      ))
    );
  end if;

  -- 絞り込み適用
  delete from _form_resp r
  where exists (
    select 1 from jsonb_each(p_filters) as f(k, v)
    where jsonb_typeof(f.v) = 'array' and jsonb_array_length(f.v) > 0
      and not exists (
        select 1 from jsonb_array_elements_text(f.v) as want
        where r.sel -> f.k @> jsonb_build_array(want)
      )
  );
  select count(*) into v_total from _form_resp;

  -- グループ割り当て
  drop table if exists _form_group;
  create temp table _form_group on commit drop as
  select r.id,
    case when p_group_by is null then '__all__'
         else coalesce(g.key, '__none__') end as gkey
  from _form_resp r
  left join lateral (
    select jsonb_array_elements_text(r.sel -> p_group_by) as key
    where p_group_by is not null
  ) g on true;

  for v_group in
    select gkey, count(distinct id) as n from _form_group group by gkey
  loop
    v_suppress := false;
    v_questions := '[]'::jsonb;

    if not v_suppress then
      for v_q in
        select * from survey_questions
        where survey_id = p_survey_id
          and (p_group_by is null or p_qkey is null or qkey = p_qkey)
        order by sort_order
      loop
        select
          count(*) filter (where form_question_applicable(v_q.qkey, r.sel)),
          count(*) filter (
            where form_question_applicable(v_q.qkey, r.sel)
              and v_q.qkey = any (r.answered_keys)
          )
        into v_applicable, v_answered
        from _form_resp r
        where r.id in (select id from _form_group where gkey = v_group.gkey);

        select coalesce(jsonb_agg(
          jsonb_build_object('key', o.okey, 'label', o.label, 'count', c.n)
          order by o.sort_order), '[]'::jsonb)
        into v_options
        from survey_options o
        left join lateral (
          select count(*) as n
          from _form_resp r
          where r.id in (select id from _form_group where gkey = v_group.gkey)
            and r.sel -> v_q.qkey @> jsonb_build_array(o.okey)
        ) c on true
        where o.question_id = v_q.id and o.is_published;

        v_slider := null;
        if v_q.qtype = 'slider' then
          select jsonb_build_object(
            'numeric_n', count(*),
            'mean', round(avg(v)::numeric, 1),
            'median', percentile_cont(0.5) within group (order by v),
            'min', min(v),
            'max', max(v),
            'bins', (
              select jsonb_agg(jsonb_build_object('label', b.label, 'count', b.n)
                order by b.ord)
              from (
                select ord, label, count(t.v) as n
                from (values
                  (1, '0％', 0, 0), (2, '1〜10％', 1, 10), (3, '11〜20％', 11, 20),
                  (4, '21〜30％', 21, 30), (5, '31〜40％', 31, 40),
                  (6, '41〜50％', 41, 50), (7, '51〜60％', 51, 60),
                  (8, '61〜70％', 61, 70), (9, '71〜80％', 71, 80),
                  (10, '81〜90％', 81, 90), (11, '91〜99％', 91, 99),
                  (12, '100％', 100, 100)
                ) as bins(ord, label, lo, hi)
                left join (
                  select (r2.vals ->> v_q.qkey)::int as v
                  from _form_resp r2
                  where r2.id in (select id from _form_group where gkey = v_group.gkey)
                    and r2.vals ? v_q.qkey
                ) t on t.v between bins.lo and bins.hi
                group by ord, label
              ) b
            )
          )
          into v_slider
          from (
            select (r.vals ->> v_q.qkey)::int as v
            from _form_resp r
            where r.id in (select id from _form_group where gkey = v_group.gkey)
              and r.vals ? v_q.qkey
          ) t;
        end if;

        v_q_suppressed := (v_hide_job and v_q.qkey in ('a2', 'a5', 'a5_gate'))
          or (p_group_by = 'a3' and v_q.qkey in ('a1', 'a2'))
          or (p_group_by in ('a1', 'a2') and v_q.qkey = 'a3');
        if v_q_suppressed then
          select coalesce(jsonb_agg(
            jsonb_build_object('key', o.okey, 'label', o.label, 'count', 0)
            order by o.sort_order), '[]'::jsonb)
          into v_options
          from survey_options o
          where o.question_id = v_q.id and o.is_published;
        end if;

        v_questions := v_questions || jsonb_build_object(
          'qkey', v_q.qkey,
          'suppressed', v_q_suppressed,
          'suppressed_reason', case
            when v_hide_job and v_q.qkey = 'a2' then 'job_hidden'
            when v_hide_job and v_q.qkey in ('a5', 'a5_gate') then 'major_hidden'
            when v_q_suppressed then 'cross'
            else null end,
          'applicable', v_applicable,
          'answered', v_answered,
          'unanswered', v_applicable - v_answered,
          'not_applicable', v_group.n - v_applicable,
          'options', v_options,
          'slider', v_slider
        );
      end loop;
    end if;

    v_groups := v_groups || jsonb_build_object(
      'key', v_group.gkey,
      'respondents', v_group.n,
      'suppressed', v_suppress,
      'questions', v_questions
    );
  end loop;

  return jsonb_build_object(
    'total_all', v_total_all,
    'total', v_total,
    'mbti_counts', v_mbti_counts,
    'job_hidden', v_hide_job,
    'major_hidden', v_hide_job,
    'groups', v_groups
  );
end;
$$;
revoke all on function form_survey_aggregate(bigint, jsonb, text, text) from public;
grant execute on function form_survey_aggregate(bigint, jsonb, text, text)
  to anon, authenticated;
