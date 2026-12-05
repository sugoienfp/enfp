import { NEWS_LINKS } from "@/lib/newsLinks";

// ニュース（お知らせ・リンク集）
// TODO: links テーブルを作成したら、ここを DB からの取得に置き換える。
//      それまでは src/lib/newsLinks.ts の静的配列 NEWS_LINKS に追加する。
export default function NewsPage() {
  return (
    <div>
      <h1>ニュース</h1>
      <p className="note">お知らせ・アンケートなどのリンク集です。</p>
      {NEWS_LINKS.length === 0 ? (
        <p>まだリンクはありません。</p>
      ) : (
        NEWS_LINKS.map((link, i) => (
          <div key={i}>
            {link.heading && <div className="news-heading">{link.heading}</div>}
            <div className="card">
            {link.url ? (
              <a href={link.url} target="_blank" rel="noopener noreferrer">
                {link.title}
              </a>
            ) : (
              <div>
                <strong>{link.title}</strong>
              </div>
            )}
            {link.body &&
              link.body.split("\n").map((line, j) => <div key={j}>{line}</div>)}
            {link.links &&
              link.links.map((l) => (
                <div key={l.url}>
                  <a href={l.url} target="_blank" rel="noopener noreferrer">
                    {l.label}
                  </a>
                </div>
              ))}
            {link.note && <p className="note">{link.note}</p>}
            </div>
          </div>
        ))
      )}
    </div>
  );
}
