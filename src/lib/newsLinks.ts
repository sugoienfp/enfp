// ニュース（お知らせ・リンク集）
// TODO: 将来的に links テーブルを作成して DB 管理に移行する。
//      現時点ではこの静的配列に追加すればニュースページに表示される。
export interface NewsLinkItem {
  label: string;
  url: string;
}

export interface NewsLink {
  heading?: string;
  title: string;
  url?: string;
  body?: string;
  links?: NewsLinkItem[];
  note?: string;
}

export const NEWS_LINKS: NewsLink[] = [
  {
    heading: "知らない人の似顔絵、描き合おう",
    title: "似顔絵マッチング（登録なし・写真なし）",
    url: "/nigaoe.html",
    body: "匿名でマッチングして、チャットで「どんな顔？」と聞きながら似顔絵を描き合うサイト。15分で描いて同時交換！",
  },
  {
    heading: "性格分析バーの宣伝",
    title: "性格分析バーって知ってる❓",
    body: "X, insta ＠barcharact\n店長 X, insta ＠sugoienfp",
    links: [
      { label: "X ＠barcharact", url: "https://x.com/barcharact" },
      { label: "Instagram ＠barcharact", url: "https://www.instagram.com/barcharact" },
      { label: "店長X ＠sugoienfp", url: "https://x.com/sugoienfp" },
      { label: "店長Instagram ＠sugoienfp", url: "https://www.instagram.com/sugoienfp" },
    ],
  },
  {
    heading: "AIやシンギュラリティに興味ある？",
    title:
      "AI活用やシンギュラリティに興味ある人はLINEのオープンチャット（匿名参加可能）に入ってね！100人集まったらイベントとかする予定",
    url: "https://line.me/ti/g2/lXU5_t_KWUfPlG73cdSgV3qi1jCVKews1VsPZA?utm_source=invitation&utm_medium=link_copy&utm_campaign=default",
  },
];
