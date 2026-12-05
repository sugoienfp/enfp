// ニュース（リンク集）
// TODO: 将来的に links テーブルを作成して DB 管理に移行する。
//      現時点ではこの静的配列にリンクを追加すればニュースページに表示される。
export interface NewsLink {
  title: string;
  url: string;
  note?: string;
}

export const NEWS_LINKS: NewsLink[] = [
  // 例:
  // { title: "アンケートにご協力ください", url: "https://example.com/form", note: "〇月〇日まで" },
];
