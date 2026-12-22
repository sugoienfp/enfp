import { selectedKeys, type FormAnswers } from "./aiAgiSurvey";

/**
 * AIへの向き合い方16タイプ診断（診断ロジック v1）
 * 既存アンケート「AI・AGI時代に関する意識調査」の保存済み回答から、
 * 決定的なスコアリングで判定する。属性（MBTI・年齢・職業・専攻）は使わない。
 * 集計用に supabase/survey_ai_type.sql の ai_type_scores() が同じロジックを持つ。
 * 点数・重みを変える場合は両方を更新し、AI_TYPE_VERSION を上げること。
 */
export const AI_TYPE_VERSION = 1;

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
];

export const aiTypeByCode = new Map(AI_TYPES.map((t) => [t.code, t]));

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

function scoreOf(
  answers: FormAnswers,
  qkey: string,
  table: Record<string, number>
): number | null {
  const key = selectedKeys(answers, qkey)[0];
  if (!key || !(key in table)) return null;
  return table[key];
}

function average(values: (number | null)[]): { score: number | null; n: number } {
  const valid = values.filter((v): v is number => v != null);
  if (valid.length === 0) return { score: null, n: 0 };
  return {
    score: valid.reduce((a, b) => a + b, 0) / valid.length,
    n: valid.length,
  };
}

export interface AiAxisResult {
  def: AiAxisDef;
  /** 0〜100。判定保留のとき null */
  score: number | null;
  /** 有効回答数 */
  answered: number;
  /** 判定に必要な最低回答数を満たすか */
  judged: boolean;
  /** 判定された側のコード。判定保留のとき null */
  code: string | null;
  /** 45〜55点の境界型か（ちょうど50点を含む） */
  borderline: boolean;
}

export interface AiTypeResult {
  version: number;
  axes: AiAxisResult[];
  /** 4軸すべて判定できたときだけ 4文字コード。それ以外 null */
  code: string | null;
  type: AiTypeDef | null;
}

function judgeAxis(
  def: AiAxisDef,
  score: number | null,
  answered: number,
  minAnswered: number
): AiAxisResult {
  const judged = score != null && answered >= minAnswered;
  return {
    def,
    score: judged ? score : null,
    answered,
    judged,
    code: judged ? (score! > 50 ? def.highCode : def.lowCode) : null,
    borderline: judged && score! >= 45 && score! <= 55,
  };
}

export function diagnoseAiType(answers: FormAnswers): AiTypeResult {
  // 第1軸 R/E: q1 AGI時期, q2 知能爆発, q3 テイクオフ, q4 最も重要な世紀
  const a1 = average([
    scoreOf(answers, "q1", Q1_SCORES),
    scoreOf(answers, "q2", LIKERT),
    scoreOf(answers, "q3", Q3_SCORES),
    scoreOf(answers, "q4", LIKERT),
  ]);
  // 第2軸 A/S: q9 効果的加速主義（重み2）, q17 オープンウェイトAI（重み1）
  const q9 = scoreOf(answers, "q9", LIKERT);
  const q17 = scoreOf(answers, "q17", LIKERT);
  const a2score =
    q9 == null
      ? null
      : q17 == null
        ? q9
        : (q9 * 2 + q17) / 3;
  const a2n = (q9 != null ? 1 : 0) + (q17 != null ? 1 : 0);
  // 第3軸 I/H: q8 段階的無力化, q10 トランスヒューマニズム, q12 AIコンパニオン,
  // q14 デジタル不死, q15 ヒューマンメイド認証（逆転）
  const q15 = scoreOf(answers, "q15", LIKERT);
  const a3 = average([
    scoreOf(answers, "q8", LIKERT),
    scoreOf(answers, "q10", LIKERT),
    scoreOf(answers, "q12", LIKERT),
    scoreOf(answers, "q14", LIKERT),
    q15 == null ? null : 100 - q15,
  ]);
  // 第4軸 P/O: q18 人生設計
  const q18 = scoreOf(answers, "q18", Q18_SCORES);

  const axes = [
    judgeAxis(AI_AXES[0], a1.score, a1.n, 2),
    judgeAxis(AI_AXES[1], a2score, a2n, 1),
    judgeAxis(AI_AXES[2], a3.score, a3.n, 2),
    judgeAxis(AI_AXES[3], q18, q18 == null ? 0 : 1, 1),
  ];
  const code = axes.every((a) => a.code) ? axes.map((a) => a.code).join("") : null;
  return {
    version: AI_TYPE_VERSION,
    axes,
    code,
    type: code ? (aiTypeByCode.get(code) ?? null) : null,
  };
}
