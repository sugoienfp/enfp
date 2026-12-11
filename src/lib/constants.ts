/** 初期カテゴリー（現在はDBの categories テーブルで管理。多対多＋親子関係） */
export const CATEGORY_NAMES = ["物", "動物", "文字", "数字", "時刻"] as const;

/** 管理者アカウントのユーザーID（表示の出し分け用。実際の権限はDB側で制御） */
export const OWNER_USER_ID = "d614de3e-12b7-4a5e-89aa-27d24a552338";

export const MBTI_TYPES = [
  "INTJ", "INTP", "ENTJ", "ENTP",
  "INFJ", "INFP", "ENFJ", "ENFP",
  "ISTJ", "ISFJ", "ESTJ", "ESFJ",
  "ISTP", "ISFP", "ESTP", "ESFP",
] as const;

/** 年代（マイページのプロフィール用） */
export const AGE_RANGES = [
  "10代未満", "10代", "20代", "30代", "40代", "50代", "60代", "70代以上",
] as const;

/** 血液型（マイページのプロフィール用） */
export const BLOOD_TYPES = ["A型", "B型", "O型", "AB型", "わからない"] as const;

/** エニアグラムは数字のみ表示する（日本語通称は付けない） */
export const ENNEAGRAM_NUMBERS = [1, 2, 3, 4, 5, 6, 7, 8, 9] as const;

/** ウィングは 1w9〜9w1 の18択 */
export const WINGS = [
  "1w9", "1w2",
  "2w1", "2w3",
  "3w2", "3w4",
  "4w3", "4w5",
  "5w4", "5w6",
  "6w5", "6w7",
  "7w6", "7w8",
  "8w7", "8w9",
  "9w8", "9w1",
] as const;

/** MBTI投票の4軸 */
export const AXES = [
  { axis: "IE", left: "I", right: "E", label: "I / E" },
  { axis: "NS", left: "N", right: "S", label: "N / S" },
  { axis: "FT", left: "F", right: "T", label: "F / T" },
  { axis: "JP", left: "J", right: "P", label: "J / P" },
] as const;

/** 50音の並び（文字カテゴリーの表示順・絞り込み用。カテゴリーではない） */
export const GOJUON =
  "あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわをん";

export const GOJUON_ROWS: { label: string; kana: string[] }[] = [
  { label: "あ行", kana: ["あ", "い", "う", "え", "お"] },
  { label: "か行", kana: ["か", "き", "く", "け", "こ"] },
  { label: "さ行", kana: ["さ", "し", "す", "せ", "そ"] },
  { label: "た行", kana: ["た", "ち", "つ", "て", "と"] },
  { label: "な行", kana: ["な", "に", "ぬ", "ね", "の"] },
  { label: "は行", kana: ["は", "ひ", "ふ", "へ", "ほ"] },
  { label: "ま行", kana: ["ま", "み", "む", "め", "も"] },
  { label: "や行", kana: ["や", "ゆ", "よ"] },
  { label: "ら行", kana: ["ら", "り", "る", "れ", "ろ"] },
  { label: "わ行", kana: ["わ", "を", "ん"] },
];

/**
 * 文字カテゴリーの1文字の対象は「あ（「あ」という文字そのもの）」、
 * 数字カテゴリーの対象は「1（「1」という数字そのもの）」と表示する
 */
export function displaySubjectName(
  name: string,
  categoryName?: string | null
): string {
  if (categoryName === "文字" && name.length === 1) {
    return `${name}（「${name}」という文字そのもの）`;
  }
  if (categoryName === "数字") {
    return `${name}（「${name}」という数字そのもの）`;
  }
  return name;
}

export function gojuonIndex(name: string): number {
  const first = name.charAt(0);
  const idx = GOJUON.indexOf(first);
  return idx === -1 ? Number.MAX_SAFE_INTEGER : idx;
}

/** 時刻カテゴリーの並び順（午前0時 → 午後11時半）。「午前0時半」のような名前を分に換算する */
export function timeIndex(name: string): number {
  const m = name.match(/^(午前|午後)(\d+)時(半)?$/);
  if (!m) return Number.MAX_SAFE_INTEGER;
  const hour = Number(m[2]) % 12;
  return (m[1] === "午後" ? 12 : 0) * 60 + hour * 60 + (m[3] ? 30 : 0);
}

/**
 * 投票から現在のタイプを組み立てる（詳細ページと同じルール）。
 * 各軸は多数派の文字（同数は左側）、投票なしの軸は「?」。
 * ウィングは最多票（同数は WINGS の並び順で先のもの）。
 */
export function computeSubjectType(
  axisVotes: { axis: string; choice: string }[],
  wingVotes: { wing: string }[]
): { type: string; wing: string | null } {
  const type = AXES.map(({ axis, left, right }) => {
    const votes = axisVotes.filter((v) => v.axis === axis);
    if (votes.length === 0) return "?";
    const leftCount = votes.filter((v) => v.choice === left).length;
    const rightCount = votes.length - leftCount;
    return leftCount >= rightCount ? left : right;
  }).join("");
  let wing: string | null = null;
  let best = 0;
  for (const w of WINGS) {
    const c = wingVotes.filter((v) => v.wing === w).length;
    if (c > best) {
      best = c;
      wing = w;
    }
  }
  return { type, wing };
}
