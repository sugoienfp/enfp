import { selectedKeys, type FormAnswers } from "./aiAgiSurvey";
import type { Lang } from "./i18n";

/**
 * AIへの向き合い方17タイプ診断（診断ロジック v2）
 * 既存アンケート「AI・AGI時代に関する意識調査」の保存済み回答から、
 * 決定的なスコアリングで判定する。属性（MBTI・年齢・職業・専攻）は使わない。
 * 既存16タイプは四軸（R/E・A/S・I/H・P/O）の組み合わせ。第17タイプ U（未形成型）は、
 * 明示的な「分からない・判断できない」等により判断不明となった軸が3軸以上の場合。
 * 中庸・中立（50点など得点の拮抗）は未形成とは区別し、Uにはしない。
 * 判断不明の軸が2軸以下の場合は16タイプに分類し、判断不明の軸と同点の軸は
 * 分類上の便宜として E・S・H・O 側として数える（生データには反映しない）。
 * 未回答・有効回答不足（明示的な判断不明ではない軸）はUの数に含めず、
 * 便宜的な分類もせず判定保留とする。
 * 集計用に supabase/survey_ai_type.sql の ai_type_scores() が同じロジックを持つ。
 * 点数・重みを変える場合は両方を更新し、AI_TYPE_VERSION を上げること。
 */
export const AI_TYPE_VERSION = 2;

export interface AiAxisDef {
  id: "future" | "attitude" | "human" | "action";
  title: string;
  highCode: string;
  highName: string;
  highDesc: string;
  lowCode: string;
  lowName: string;
  lowDesc: string;
}

export const AI_AXES: AiAxisDef[] = [
  {
    id: "future",
    title: "未来認識",
    highCode: "R",
    highName: "革命型",
    highDesc: "AGIによって社会や文明が不連続かつ急激に変化する未来を想定する傾向",
    lowCode: "E",
    lowName: "漸進型",
    lowDesc: "AIによる変化が段階的に進行し、既存社会との連続性が保たれる未来を想定する傾向",
  },
  {
    id: "attitude",
    title: "技術への態度",
    highCode: "A",
    highName: "加速型",
    highDesc: "リスクが存在していても、技術革新や人類の可能性の拡大を積極的に推進する傾向",
    lowCode: "S",
    lowName: "慎重型",
    lowDesc: "技術発展において、安全性やリスク管理、社会的な制度整備を重視する傾向",
  },
  {
    id: "human",
    title: "人間観",
    highCode: "I",
    highName: "融合型",
    highDesc: "人間とAIの境界が変容することや、AIが人間の能力・役割を担うことに肯定的な傾向",
    lowCode: "H",
    lowName: "人間中心型",
    lowDesc: "人間固有の価値、役割、自律性、意思決定権などを重視する傾向",
  },
  {
    id: "action",
    title: "行動変容",
    highCode: "P",
    highName: "適応型",
    highDesc: "AIやAGIによる将来の変化を想定し、現在の人生設計や意思決定を変えている傾向",
    lowCode: "O",
    lowName: "観測型",
    lowDesc: "AIの発展を認識していても、現段階では具体的な人生設計や行動を大きく変えていない傾向",
  },
];

export interface AiTypeDef {
  code: string;
  name: string;
  description: string;
  /** タイプ固有のあるある3選（固定データ。管理画面で編集した内容がDBにあればそちらを優先） */
  aruaru: string[];
  /** MBTIで例えるとこのタイプっぽいかも、というイメージ上の対応（統計データではない） */
  mbtiImage: string[];
}

export const AI_TYPES: AiTypeDef[] = [
  { code: "RAIP", name: "文明の開拓者", description: "AIを人類文明の根本的な変革をもたらす存在として捉えるタイプ。技術発展を積極的に支持し、人間とAIの融合にも肯定的。将来の変化を予測するだけでなく、自らの人生設計にも反映している。", aruaru: ["新モデルの発表で人生計画が変わる", "10年後も今の職業があるとは限らない", "人類の次の形態に興味がある"], mbtiImage: ["ENTP", "ENTJ"] },
  { code: "RAIO", name: "未来の夢想家", description: "AIによる急激な文明の変化を想定し、技術の進歩や人間の可能性の拡張を歓迎するタイプ。一方で、現時点では自身の生活を大きく変えるよりも、未来の展開そのものに関心を持っている。", aruaru: ["AGI後の世界について一晩語れる", "人類の宇宙進出まで想像している", "なお、明日の予定は特に変わらない"], mbtiImage: ["INTP", "ENFP"] },
  { code: "RAHP", name: "新時代の戦略家", description: "AGIによる大規模な社会変革を想定し、その変化に備えて積極的に行動するタイプ。技術革新を支持する一方、人間の主体性や固有の価値を維持することも重視している。", aruaru: ["AI時代に価値が上がる能力を考えている", "AIは使い倒すが、主導権は渡したくない", "既存の社会制度が続く前提で生きていない"], mbtiImage: ["INTJ", "ENTJ"] },
  { code: "RAHO", name: "人類の進歩主義者", description: "AIによる文明の変化を想定し、技術革新を積極的に支持するタイプ。ただし、AIは人類の発展のために活用されるべきだと考え、人間中心の価値観を保持する傾向がある。", aruaru: ["技術発展こそ人類の希望だと思う", "AIには人間を幸せにしてほしい", "シンギュラリティ後も人間らしくありたい"], mbtiImage: ["ENFJ", "ENFP"] },
  { code: "RSIP", name: "共生社会の設計者", description: "AIによる文明の変化を強く意識し、人間とAIの共生や融合に可能性を感じるタイプ。技術発展には慎重な姿勢を持ちながらも、自らは新しい時代に適応するための行動を取っている。", aruaru: ["AGIの恩恵とリスクを両方考える", "AIと共生するために今から準備している", "開発競争のニュースを見ると複雑な気持ちになる"], mbtiImage: ["INFJ", "INTJ"] },
  { code: "RSIO", name: "未来文明の観測者", description: "AGIがもたらす文明の変容を想定し、人間とAIの境界が変化する可能性を受け入れるタイプ。安全性や社会的影響を重視し、現在はその展開を注意深く見守っている。", aruaru: ["AIの進化にワクワクしつつ怖くもなる", "AIに意識があるかという話が好き", "人類の今後について考え込むことがある"], mbtiImage: ["INTP", "INFJ"] },
  { code: "RSHP", name: "人類の守護者", description: "AGIによる大きな社会変革を想定する一方、人間の自律性や安全性を重視するタイプ。将来的なリスクや社会の変化を考慮し、自らの人生設計にも積極的に反映している。", aruaru: ["AIに任せていいことの境界線を考える", "技術発展より先に安全性を確認してほしい", "人間が主導権を失う未来に備えている"], mbtiImage: ["INTJ", "ISTJ"] },
  { code: "RSHO", name: "文明の監視者", description: "AIによって世界が大きく変わる可能性を認識しながら、人類の安全や人間固有の価値を重視するタイプ。急激な変化に飛び込むよりも、その影響を慎重に見極めようとする。", aruaru: ["AGIのリスクを世間は過小評価していると思う", "賢いことと善良なことは別だと思う", "便利さと引き換えに何を失うのか気になる"], mbtiImage: ["INFJ", "INTP"] },
  { code: "EAIP", name: "技術の実践者", description: "AIを既存社会を段階的に発展させる技術として捉え、その活用や能力拡張に積極的なタイプ。壮大な未来予測よりも、現在から実践できる変化を重視している。", aruaru: ["未来を語るより、とりあえずAIを使う", "面倒な作業を見つけると自動化したくなる", "気づいたらAI前提の生活になっている"], mbtiImage: ["ISTP", "ESTP"] },
  { code: "EAIO", name: "技術の愛好家", description: "AIの進歩や新しい技術に関心を持ち、人間とAIの融合にも比較的肯定的なタイプ。将来の大規模な社会変革を強く想定するというより、技術そのものの発展を楽しみにしている。", aruaru: ["新しいAIが出るととりあえず触る", "SFが少しずつ現実になるのが楽しい", "AIの進化に期待しているが人生計画は変えていない"], mbtiImage: ["ENTP", "ENFP", "ESTP"] },
  { code: "EAHP", name: "現実の改革者", description: "AIを人間社会を改善する実用的な技術として捉えるタイプ。技術革新を歓迎し、自らも変化に適応する一方、人間の主体性や判断を重視している。", aruaru: ["AIで浮いた時間を人間にしかできないことに使いたい", "AIを使う能力も実力のうちだと思う", "AGIを待つより今できることをやる"], mbtiImage: ["ESTJ", "ENTJ"] },
  { code: "EAHO", name: "技術の楽観主義者", description: "AIの発展によって既存社会がより便利で豊かになることを期待するタイプ。人間中心の価値観を維持しながら、技術の進歩を肯定的に見守っている。", aruaru: ["AIで生活が便利になるなら大歓迎", "いつの時代も新しい仕事は生まれると思う", "何だかんだ人類は適応すると思っている"], mbtiImage: ["ESFP", "ESFJ"] },
  { code: "ESIP", name: "慎重な適応者", description: "AIの発展を段階的な変化として捉え、安全性やリスクに配慮しながら適応するタイプ。AIとの共生や能力の拡張に柔軟で、現実的な範囲で行動を変えている。", aruaru: ["AIの回答は便利だが一応裏を取る", "周囲の導入事例を見てから取り入れる", "リスクを理解した上で使いこなしたい"], mbtiImage: ["ISTP", "ISTJ"] },
  { code: "ESIO", name: "共生の探究者", description: "AIによる社会の変化を慎重に見極めながら、人間とAIが新しい関係を築く可能性に関心を持つタイプ。急激な技術推進よりも、安全で持続的な共生を重視する。", aruaru: ["AIと人間の違いについて考えるのが好き", "AIとの友情も案外ありかもしれないと思う", "技術には興味があるが過度な期待はしない"], mbtiImage: ["INFP", "ISFP"] },
  { code: "ESHP", name: "自律の実務家", description: "AIを人間の生活や仕事を支援する技術として捉えるタイプ。安全性と人間の自律性を重視しながらも、現実的な必要性に応じて自身の行動を変えている。", aruaru: ["AIを使っても基礎能力は身につけておきたい", "最終判断は自分で下したい", "必要な技術は取り入れるが依存はしたくない"], mbtiImage: ["ISTJ", "ESTJ"] },
  { code: "ESHO", name: "人間社会の保守者", description: "既存の社会や人間固有の価値を重視するタイプ。AIの発展に対しては慎重な姿勢を取り、技術の影響を見極めながら現在の生活や価値観を維持する傾向がある。", aruaru: ["AIで代替できるからといって代替すべきとは思わない", "人間が作ったという事実に価値を感じる", "便利にならなくても残してほしいものがある"], mbtiImage: ["ISFJ", "ISFP"] },
  // 第17タイプ。四軸の組み合わせではなく、判断不明の軸が3軸以上の場合に判定する。
  // MBTIイメージは付けない（未形成であることとMBTIを結び付けない）。
  { code: "U", name: "未形成型", description: "AIの発展や社会への影響について、現時点では特定の立場を形成していないタイプ。AIへの関心の有無や利用頻度にかかわらず、未来予測・技術発展・人間観などについて判断を保留している。", aruaru: ["AIが今後どうなるか、正直まだ分からない。", "推進派にも慎重派にも、それぞれ一理あると思う。", "AIは使うけど、それによって社会がどう変わるかまでは考えていない。"], mbtiImage: [] },
];

export const aiTypeByCode = new Map(AI_TYPES.map((t) => [t.code, t]));

/**
 * 英語表示用コンテンツ。スコアリング・軸判定・タイプコードには一切影響しない
 * 表示専用データ。日本語が正本で、こちらはその英訳。
 */
export const AI_AXES_EN: Record<
  AiAxisDef["id"],
  Pick<AiAxisDef, "title" | "highName" | "highDesc" | "lowName" | "lowDesc">
> = {
  future: {
    title: "View of the future",
    highName: "Revolutionary",
    highDesc:
      "Tends to expect AGI to change society and civilization abruptly and discontinuously",
    lowName: "Gradual",
    lowDesc:
      "Tends to expect AI-driven change to unfold step by step, in continuity with existing society",
  },
  attitude: {
    title: "Attitude toward technology",
    highName: "Pro-acceleration",
    highDesc:
      "Actively pushes technological innovation and the expansion of human potential, even when risks exist",
    lowName: "Cautious",
    lowDesc:
      "Prioritizes safety, risk management, and social institutions in technological development",
  },
  human: {
    title: "View of humanity",
    highName: "Fusion",
    highDesc:
      "Positive about the boundary between humans and AI shifting, and about AI taking on human abilities and roles",
    lowName: "Human-centered",
    lowDesc:
      "Values what is uniquely human: human worth, roles, autonomy, and the right to make decisions",
  },
  action: {
    title: "Changes to your own life",
    highName: "Adaptive",
    highDesc:
      "Already changing current life plans and decisions in anticipation of future change from AI and AGI",
    lowName: "Observer",
    lowDesc:
      "Aware of AI's progress, but has not yet made major changes to concrete life plans or behavior",
  },
};

export const AI_TYPES_EN: Record<
  string,
  Pick<AiTypeDef, "name" | "description" | "aruaru">
> = {
  RAIP: {
    name: "Pioneer of Civilization",
    description:
      "Sees AI as something that will fundamentally transform human civilization. Actively supports technological development and is positive about humans merging with AI. You don't just predict future change — you reflect it in your own life plans.",
    aruaru: [
      "A new model release can change your life plan",
      "You don't assume your current job will still exist in 10 years",
      "You're interested in humanity's next form",
    ],
  },
  RAIO: {
    name: "Dreamer of the Future",
    description:
      "Expects AI to bring rapid civilizational change, and welcomes technological progress and the expansion of human potential. For now, though, you're more interested in how the future unfolds than in drastically changing your own life.",
    aruaru: [
      "You could talk all night about the post-AGI world",
      "You even imagine humanity expanding into space",
      "And yet, tomorrow's plans are basically unchanged",
    ],
  },
  RAHP: {
    name: "Strategist of the New Era",
    description:
      "Expects AGI to bring large-scale social transformation, and actively prepares for it. While supporting technological innovation, you also value preserving human agency and what is uniquely human.",
    aruaru: [
      "You think about which abilities will gain value in the AI era",
      "You'll use AI to the fullest, but you don't want to hand over control",
      "You don't live on the assumption that today's social systems will last",
    ],
  },
  RAHO: {
    name: "Champion of Human Progress",
    description:
      "Expects AI to transform civilization and actively supports technological innovation. At the same time, you believe AI should be used for humanity's development, and tend to hold on to human-centered values.",
    aruaru: [
      "You believe technological progress is humanity's hope",
      "You want AI to make people happy",
      "You want to stay human even after the Singularity",
    ],
  },
  RSIP: {
    name: "Architect of Coexistence",
    description:
      "Strongly aware of the civilizational change AI will bring, and sees potential in human–AI coexistence and integration. Cautious about technological development, yet personally taking action to adapt to the new era.",
    aruaru: [
      "You think about both the benefits and the risks of AGI",
      "You're preparing now to coexist with AI",
      "News about the development race leaves you with mixed feelings",
    ],
  },
  RSIO: {
    name: "Observer of Future Civilization",
    description:
      "Expects AGI to transform civilization, and accepts that the boundary between humans and AI may change. You value safety and social impact, and for now are watching developments carefully.",
    aruaru: [
      "AI's evolution both excites and scares you",
      "You love talking about whether AI could be conscious",
      "You sometimes get lost thinking about humanity's future",
    ],
  },
  RSHP: {
    name: "Guardian of Humanity",
    description:
      "Expects AGI to bring major social transformation, while valuing human autonomy and safety. You actively reflect future risks and social change in your own life plans.",
    aruaru: [
      "You think about where to draw the line on what to leave to AI",
      "You want safety confirmed before pushing ahead with development",
      "You're preparing for a future where humans might lose control",
    ],
  },
  RSHO: {
    name: "Watchdog of Civilization",
    description:
      "Recognizes that AI could change the world dramatically, while valuing humanity's safety and what is uniquely human. Rather than leaping into rapid change, you try to carefully assess its impact.",
    aruaru: [
      "You think society underestimates the risks of AGI",
      "You believe being smart and being good are different things",
      "You wonder what we'll lose in exchange for convenience",
    ],
  },
  EAIP: {
    name: "Hands-On Technologist",
    description:
      "Sees AI as a technology that gradually develops existing society, and is proactive about using it and expanding your abilities. You value changes you can put into practice now over grand predictions about the future.",
    aruaru: [
      "Rather than talking about the future, you just use AI",
      "When you spot a tedious task, you want to automate it",
      "Before you know it, your life assumes AI is there",
    ],
  },
  EAIO: {
    name: "Technology Enthusiast",
    description:
      "Interested in AI progress and new technology, and relatively positive about humans merging with AI. Rather than strongly expecting large-scale social transformation, you look forward to the technology itself developing.",
    aruaru: [
      "When a new AI comes out, you try it right away",
      "You enjoy watching science fiction gradually become real",
      "You have high hopes for AI, but haven't changed your life plans",
    ],
  },
  EAHP: {
    name: "Real-World Reformer",
    description:
      "Sees AI as a practical technology for improving human society. You welcome technological innovation and adapt to change yourself, while valuing human agency and judgment.",
    aruaru: [
      "You want to spend the time AI saves you on things only humans can do",
      "You think the ability to use AI is itself a skill",
      "Rather than waiting for AGI, you do what you can now",
    ],
  },
  EAHO: {
    name: "Technology Optimist",
    description:
      "Expects AI development to make existing society more convenient and richer. While maintaining human-centered values, you watch technological progress with a positive outlook.",
    aruaru: [
      "If AI makes life more convenient, you're all for it",
      "You believe new jobs will be born in every era",
      "You figure humanity will adapt one way or another",
    ],
  },
  ESIP: {
    name: "Cautious Adapter",
    description:
      "Sees AI development as gradual change, and adapts while minding safety and risks. You're flexible about coexisting with AI and expanding your abilities, and change your behavior within realistic bounds.",
    aruaru: [
      "AI answers are handy, but you double-check them anyway",
      "You look at how others have adopted it before bringing it in yourself",
      "You want to master it with a proper understanding of the risks",
    ],
  },
  ESIO: {
    name: "Explorer of Coexistence",
    description:
      "Carefully assesses how AI is changing society, while taking an interest in the possibility of humans and AI building a new relationship. You value safe, sustainable coexistence over rushing technology forward.",
    aruaru: [
      "You love thinking about the difference between AI and humans",
      "You think friendship with an AI might actually be possible",
      "You're interested in technology, but don't get your hopes up too much",
    ],
  },
  ESHP: {
    name: "Self-Reliant Pragmatist",
    description:
      "Sees AI as a technology that supports human life and work. While valuing safety and human autonomy, you change your own behavior as practical necessity demands.",
    aruaru: [
      "Even using AI, you want to keep your fundamental skills",
      "You want to make the final call yourself",
      "You'll adopt the technology you need, but don't want to depend on it",
    ],
  },
  ESHO: {
    name: "Preserver of Human Society",
    description:
      "Values existing society and what is uniquely human. You take a cautious stance toward AI development, assessing its impact while tending to maintain your current life and values.",
    aruaru: [
      "Just because AI can replace something doesn't mean it should",
      "You value the fact that something was made by a human",
      "There are things you want kept even if they don't become more convenient",
    ],
  },
  U: {
    name: "Undefined",
    description:
      "You have not yet formed a particular stance on how AI will develop or affect society. Regardless of how interested you are in AI or how often you use it, you are holding off on judgments about future predictions, technological development, and views of humanity.",
    aruaru: [
      "Honestly, you still don't know what will happen with AI.",
      "You think both the promoters and the cautious side have a point.",
      "You use AI, but haven't really thought about how it might change society.",
    ],
  },
};

/** 軸定義を表示言語に合わせて返す（コードは不変） */
export function localizedAxis(def: AiAxisDef, lang: Lang): AiAxisDef {
  return lang === "en" ? { ...def, ...AI_AXES_EN[def.id] } : def;
}

/** タイプ定義を表示言語に合わせて返す（コード・MBTIイメージは不変） */
export function localizedType(def: AiTypeDef, lang: Lang): AiTypeDef {
  const en = AI_TYPES_EN[def.code];
  return lang === "en" && en ? { ...def, ...en } : def;
}

/** 境界型・中庸・判断保留・判定保留まわりの表示文言 */
export const AI_TYPE_JUDGMENT_TEXT = {
  ja: {
    borderline: "※境界型（45〜55点）：両方の傾向を持っています",
    neutral: "※中庸（50点）：分類上は下側のコードとして数えています",
    unknownAxis: "判断保留",
    missingAxis: "判定保留（未回答・有効回答が不足しています）",
    pendingAxis: "判定保留（有効回答が不足しています）",
    pendingType:
      "未回答・有効回答が不足している軸があるため、17タイプへの分類は判定保留です。判定できた軸だけ表示します。",
  },
  en: {
    borderline:
      "Borderline (45–55): you have tendencies of both sides.",
    neutral:
      "Neutral (50 points): counted as the lower-side code for classification.",
    unknownAxis: "Judgment on hold",
    missingAxis: "Not judged (unanswered or not enough valid answers)",
    pendingAxis: "Not judged (not enough valid answers)",
    pendingType:
      "Some axes are unanswered or don't have enough valid answers, so your classification into the 17 types is on hold. Only the axes that could be judged are shown.",
  },
} as const;

const LIKERT: Record<string, number> = {
  strongly_agree: 100,
  somewhat_agree: 75,
  neither: 50,
  somewhat_disagree: 25,
  strongly_disagree: 0,
};

const Q1_SCORES: Record<string, number> = {
  already: 100,
  by_2027: 95,
  "2028_2030": 85,
  "2031_2040": 70,
  "2041_2050": 50,
  "2051_2100": 25,
  after_2101: 10,
  never: 0,
};

const Q3_SCORES: Record<string, number> = {
  under_1m: 100,
  "1m_1y": 85,
  "1_5y": 70,
  "5_10y": 55,
  "10_30y": 30,
  over_30y: 10,
  never: 0,
};

const Q18_SCORES: Record<string, number> = {
  changed_greatly: 100,
  changed_somewhat: 75,
  aware_not_changed: 40,
  aware_not_considered: 20,
  no_impact: 0,
};

/** 明示的な判断不明を示す選択肢キー（設問ごと）。未回答とは区別する。 */
const UNKNOWN_KEYS: Record<string, string> = {
  q1: "unknown",
  q2: "unknown",
  q3: "unknown",
  q4: "unknown",
  q8: "unknown",
  q9: "unknown",
  q10: "unknown",
  q12: "unknown",
  q14: "unknown",
  q15: "unknown",
  q17: "unknown",
  q18: "dont_know_agi",
};

type AnswerKind = "scored" | "unknown" | "missing";

function answerOf(
  answers: FormAnswers,
  qkey: string,
  table: Record<string, number>
): { kind: AnswerKind; score: number | null } {
  const key = selectedKeys(answers, qkey)[0];
  if (!key) return { kind: "missing", score: null };
  if (key === UNKNOWN_KEYS[qkey]) return { kind: "unknown", score: null };
  if (!(key in table)) return { kind: "missing", score: null };
  return { kind: "scored", score: table[key] };
}

interface AxisInput {
  score: number | null;
  /** 得点に加算された有効回答数（判断不明は加算しない） */
  answered: number;
  /** 明示的な判断不明の回答数 */
  unknownAnswers: number;
}

function averageAxis(
  entries: { kind: AnswerKind; score: number | null }[]
): AxisInput {
  const valid = entries
    .map((e) => e.score)
    .filter((v): v is number => v != null);
  return {
    score:
      valid.length === 0
        ? null
        : valid.reduce((a, b) => a + b, 0) / valid.length,
    answered: valid.length,
    unknownAnswers: entries.filter((e) => e.kind === "unknown").length,
  };
}

/**
 * 軸の状態。
 * - judged: 有効回答が最低数を満たし、傾向を判定できる（判断不明の回答が
 *   混ざっていても、他の設問で十分に判定できる場合はこちら）
 * - unknown: 明示的な判断不明の回答があり、有効回答だけでは判定できない
 * - missing: 未回答・有効回答不足で、明示的な判断不明でもない
 */
export type AiAxisState = "judged" | "unknown" | "missing";

export interface AiAxisResult {
  def: AiAxisDef;
  state: AiAxisState;
  /** 0〜100。judged 以外のとき null（割合を無理に算出しない） */
  score: number | null;
  /** 有効回答数 */
  answered: number;
  /** 明示的な判断不明の回答数 */
  unknownAnswers: number;
  /** 判定に必要な最低回答数を満たすか（state === "judged" と同じ） */
  judged: boolean;
  /**
   * 分類に使う側のコード。judged なら得点で決まる側（50点ちょうどは低側）、
   * 16タイプ分類で判断不明の軸なら便宜として低側（E・S・H・O）。
   * U型の判断不明軸と判定保留の軸は null。
   */
  code: string | null;
  /** 判断不明の軸を便宜的に低側として数えたか */
  fallback: boolean;
  /** ちょうど50点の中庸か */
  neutral: boolean;
  /** 45〜55点の境界型か（ちょうど50点を含む） */
  borderline: boolean;
}

export interface AiTypeResult {
  version: number;
  axes: AiAxisResult[];
  /** 判断不明（state === "unknown"）の軸数 */
  unknownAxes: number;
  /** "U"、4文字コード、または判定保留のとき null */
  code: string | null;
  type: AiTypeDef | null;
}

function judgeAxis(
  def: AiAxisDef,
  input: AxisInput,
  minAnswered: number
): AiAxisResult {
  const judged = input.score != null && input.answered >= minAnswered;
  const state: AiAxisState = judged
    ? "judged"
    : input.unknownAnswers > 0
      ? "unknown"
      : "missing";
  const score = judged ? input.score : null;
  return {
    def,
    state,
    score,
    answered: input.answered,
    unknownAnswers: input.unknownAnswers,
    judged,
    code: judged ? (score! > 50 ? def.highCode : def.lowCode) : null,
    fallback: false,
    neutral: judged && Math.abs(score! - 50) < 1e-9,
    borderline: judged && score! >= 45 && score! <= 55,
  };
}

export function diagnoseAiType(answers: FormAnswers): AiTypeResult {
  // 第1軸 R/E: q1 AGI時期, q2 知能爆発, q3 テイクオフ, q4 最も重要な世紀
  const a1 = averageAxis([
    answerOf(answers, "q1", Q1_SCORES),
    answerOf(answers, "q2", LIKERT),
    answerOf(answers, "q3", Q3_SCORES),
    answerOf(answers, "q4", LIKERT),
  ]);
  // 第2軸 A/S: q9 効果的加速主義（重み2）, q17 オープンウェイトAI（重み1）。
  // 片方だけ有効ならその設問で判定する（q9が判断不明でもq17で傾向が分かる場合を含む）。
  const q9 = answerOf(answers, "q9", LIKERT);
  const q17 = answerOf(answers, "q17", LIKERT);
  const a2: AxisInput = {
    score:
      q9.score != null && q17.score != null
        ? (q9.score * 2 + q17.score) / 3
        : (q9.score ?? q17.score),
    answered: (q9.score != null ? 1 : 0) + (q17.score != null ? 1 : 0),
    unknownAnswers:
      (q9.kind === "unknown" ? 1 : 0) + (q17.kind === "unknown" ? 1 : 0),
  };
  // 第3軸 I/H: q8 段階的無力化, q10 トランスヒューマニズム, q12 AIコンパニオン,
  // q14 デジタル不死, q15 ヒューマンメイド認証（逆転）
  const q15 = answerOf(answers, "q15", LIKERT);
  const a3 = averageAxis([
    answerOf(answers, "q8", LIKERT),
    answerOf(answers, "q10", LIKERT),
    answerOf(answers, "q12", LIKERT),
    answerOf(answers, "q14", LIKERT),
    {
      kind: q15.kind,
      score: q15.score == null ? null : 100 - q15.score,
    },
  ]);
  // 第4軸 P/O: q18 人生設計（dont_know_agi は判断不明）
  const a4 = averageAxis([answerOf(answers, "q18", Q18_SCORES)]);

  const axes = [
    judgeAxis(AI_AXES[0], a1, 2),
    judgeAxis(AI_AXES[1], a2, 1),
    judgeAxis(AI_AXES[2], a3, 2),
    judgeAxis(AI_AXES[3], a4, 1),
  ];
  const unknownAxes = axes.filter((a) => a.state === "unknown").length;
  const hasMissing = axes.some((a) => a.state === "missing");

  let code: string | null;
  if (unknownAxes >= 3) {
    // 第17タイプ U（未形成型）。判定できた軸の結果はそのまま表示する。
    code = "U";
  } else if (hasMissing) {
    // 未回答・有効回答不足は判断不明とは区別し、便宜的な分類もしない。
    code = null;
  } else {
    // 判断不明が2軸以下: 既存16タイプに分類する。判断不明の軸は
    // 分類上の便宜として E・S・H・O 側として数える（表示は「判断保留」のまま）。
    for (const axis of axes) {
      if (axis.state === "unknown") {
        axis.code = axis.def.lowCode;
        axis.fallback = true;
      }
    }
    code = axes.map((a) => a.code).join("");
  }
  return {
    version: AI_TYPE_VERSION,
    axes,
    unknownAxes,
    code,
    type: code ? (aiTypeByCode.get(code) ?? null) : null,
  };
}
