"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { getAnonId } from "@/lib/anon";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import {
  MATRIX_VALUES,
  groupMatrixItemsIntoPages,
  loadMatrixStructure,
  loadMyMatrixResponse,
  matrixValueMeta,
  type MatrixItem,
  type MatrixSurvey,
  type MyMatrixResponse,
} from "@/lib/matrixSurvey";
import MatrixPublicAggregate from "@/components/MatrixPublicAggregate";

const SITE_URL = "https://enfp-puce.vercel.app/survey/ureshii-koto";
/** 画像1枚に入れる項目数の上限 */
const IMAGE_MAX_ITEMS = 36;

/**
 * 「すごく嬉しい」（無ければ「嬉しい」）項目だけを集めた画像を Canvas で描く。
 * 幅1125px、高さは項目数に応じて可変。自己分析の程度は載せない。
 */
function drawListImage(
  chunk: MatrixItem[],
  value: number,
  totalCount: number,
  chunkIndex: number,
  chunkCount: number,
  mine: MyMatrixResponse
): string {
  const W = 1125;
  const padX = 72;
  const rowH = 68;
  const headerH = 300;
  const footerH = 168;
  const H = headerH + chunk.length * rowH + footerH;
  const canvas = document.createElement("canvas");
  canvas.width = W;
  canvas.height = H;
  const ctx = canvas.getContext("2d");
  if (!ctx) return "";
  const font = (size: number, weight = 400) =>
    `${weight} ${size}px "Hiragino Sans", "Hiragino Kaku Gothic ProN", "Noto Sans JP", sans-serif`;
  const meta = matrixValueMeta(value);

  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, W, H);
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";

  // タイトル
  ctx.fillStyle = "#222222";
  ctx.font = font(60, 700);
  ctx.fillText("私の嬉しいことリスト", W / 2, 92);

  // サブタイトル（すごく嬉しいこと n件／複数枚のときは何枚目か）
  ctx.fillStyle = meta.bg;
  ctx.font = font(38, 700);
  const subtitle =
    `${meta.label}こと ${totalCount}件` +
    (chunkCount > 1 ? `（${chunkIndex + 1}/${chunkCount}枚目）` : "");
  ctx.fillText(subtitle, W / 2, 164);

  // 属性（回答している場合のみ。自己分析の程度は載せない）
  const attrs: string[] = [];
  if (mine.mbti) attrs.push(mine.mbti);
  if (mine.enneagram) attrs.push(`エニアグラム ${mine.enneagram}`);
  if (attrs.length > 0) {
    ctx.fillStyle = "#555555";
    ctx.font = font(34, 600);
    ctx.fillText(attrs.join("　／　"), W / 2, 228);
  }

  // 項目リスト
  const badgeW = 284;
  const badgeH = 52;
  const badgeX = W - padX - badgeW;
  const labelMaxW = badgeX - padX - 28;

  chunk.forEach((it, i) => {
    const cy = headerH + i * rowH + rowH / 2;

    if (i > 0) {
      ctx.strokeStyle = "#f0f0f0";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(padX, headerH + i * rowH);
      ctx.lineTo(W - padX, headerH + i * rowH);
      ctx.stroke();
    }

    // 項目名（収まらなければ縮小）
    ctx.fillStyle = "#222222";
    ctx.textAlign = "left";
    let size = 36;
    ctx.font = font(size, 600);
    while (ctx.measureText(it.label).width > labelMaxW && size > 24) {
      size -= 2;
      ctx.font = font(size, 600);
    }
    ctx.fillText(it.label, padX, cy);

    // 回答バッジ
    ctx.fillStyle = meta.bg;
    const by = cy - badgeH / 2;
    ctx.beginPath();
    if (typeof ctx.roundRect === "function") {
      ctx.roundRect(badgeX, by, badgeW, badgeH, badgeH / 2);
    } else {
      ctx.rect(badgeX, by, badgeW, badgeH);
    }
    ctx.fill();
    ctx.fillStyle = meta.fg;
    ctx.textAlign = "center";
    ctx.font = font(31, 700);
    ctx.fillText(meta.label, badgeX + badgeW / 2, cy + 1);
  });

  // フッター
  const footerY = headerH + chunk.length * rowH;
  ctx.fillStyle = "#222222";
  ctx.textAlign = "center";
  ctx.font = font(38, 700);
  ctx.fillText("性格分析ドットコム", W / 2, footerY + 64);
  ctx.fillStyle = "#888888";
  ctx.font = font(29);
  ctx.fillText(SITE_URL, W / 2, footerY + 118);

  return canvas.toDataURL("image/png");
}

/**
 * マトリクス型アンケート結果画面。
 * 「私の嬉しいことリスト」（本人の136項目の回答を色分け表示し、
 * 「すごく嬉しい」項目の画像保存・Xシェアができる）と
 * 「みんなの集計」（全体／MBTI別／エニアグラム別の公開集計）の2タブ。
 * 点数化・診断コメントは行わない。未回答でも集計タブは見られる。
 */
export default function MatrixSurveyResult({
  survey,
}: {
  survey: MatrixSurvey;
}) {
  const slug = survey.slug;
  const [loading, setLoading] = useState(true);
  const [items, setItems] = useState<MatrixItem[]>([]);
  const [mine, setMine] = useState<MyMatrixResponse | null>(null);
  const [imageUrls, setImageUrls] = useState<string[]>([]);
  /** null の間は回答有無で初期タブを決める（未回答なら「みんなの集計」） */
  const [tab, setTab] = useState<"mine" | "public" | null>(null);

  useEffect(() => {
    (async () => {
      const [structure, my] = await Promise.all([
        loadMatrixStructure(survey.id),
        loadMyMatrixResponse(survey.id, getAnonId()),
      ]);
      setItems(structure.items);
      setMine(my);
      setLoading(false);
    })();
  }, [survey.id]);

  const answeredAll = useMemo(
    () =>
      mine != null &&
      items.length > 0 &&
      items.every((it) => mine.answers[String(it.id)] != null),
    [items, mine]
  );

  const pages = useMemo(() => groupMatrixItemsIntoPages(items), [items]);

  /** 4択ごとの件数 */
  const counts = useMemo(() => {
    const c: Record<number, number> = { 4: 0, 3: 0, 2: 0, 1: 0 };
    if (mine) {
      for (const it of items) {
        const v = mine.answers[String(it.id)];
        if (v != null && c[v] != null) c[v] += 1;
      }
    }
    return c;
  }, [items, mine]);

  /** 画像対象: 「すごく嬉しい」項目。0件なら「嬉しい」項目で代替 */
  const imageTarget = useMemo(() => {
    if (!mine || !answeredAll) return null;
    const top = items.filter((it) => mine.answers[String(it.id)] === 4);
    if (top.length > 0) return { value: 4, items: top, fallback: false };
    const second = items.filter((it) => mine.answers[String(it.id)] === 3);
    return { value: 3, items: second, fallback: true };
  }, [items, mine, answeredAll]);

  useEffect(() => {
    if (!imageTarget || !mine || imageTarget.items.length === 0) {
      setImageUrls([]);
      return;
    }
    const chunks: MatrixItem[][] = [];
    for (let i = 0; i < imageTarget.items.length; i += IMAGE_MAX_ITEMS) {
      chunks.push(imageTarget.items.slice(i, i + IMAGE_MAX_ITEMS));
    }
    setImageUrls(
      chunks.map((chunk, i) =>
        drawListImage(
          chunk,
          imageTarget.value,
          imageTarget.items.length,
          i,
          chunks.length,
          mine
        )
      )
    );
  }, [imageTarget, mine]);

  if (loading) return <p>読み込み中…</p>;

  const activeTab = tab ?? (mine && answeredAll ? "mine" : "public");

  const tabs = (
    <div className="chip-row" role="tablist" aria-label="結果の切り替え">
      <button
        type="button"
        className={activeTab === "mine" ? "chip selected" : "chip"}
        onClick={() => setTab("mine")}
      >
        私の嬉しいことリスト
      </button>
      <button
        type="button"
        className={activeTab === "public" ? "chip selected" : "chip"}
        onClick={() => setTab("public")}
      >
        みんなの集計
      </button>
    </div>
  );

  if (activeTab === "public") {
    return (
      <div>
        <h1>人から何をされると嬉しい？：みんなの集計</h1>
        {tabs}
        <MatrixPublicAggregate surveyId={survey.id} />
        <p style={{ marginTop: 16 }}>
          <Link href={`/survey/${slug}`}>
            {mine && answeredAll ? "回答を変更する" : "アンケートに回答する"}
          </Link>
        </p>
      </div>
    );
  }

  if (!mine || !answeredAll) {
    return (
      <div>
        <h1>私の嬉しいことリスト</h1>
        {tabs}
        <div className="card">
          <p>まだ回答がありません。まずはアンケートに答えてみてください。</p>
          <Link href={`/survey/${slug}`}>アンケートに回答する</Link>
        </div>
      </div>
    );
  }

  const shareText = `私の嬉しいことリスト！\n#嬉しいことリスト #性格分析ドットコム\n${SITE_URL}`;
  const shareHref = `https://twitter.com/intent/tweet?text=${encodeURIComponent(
    shareText
  )}`;

  return (
    <div>
      <h1>私の嬉しいことリスト</h1>
      {tabs}
      {(mine.mbti || mine.enneagram) && (
        <p className="note">
          {[mine.mbti, mine.enneagram ? `エニアグラム ${mine.enneagram}` : null]
            .filter(Boolean)
            .join("　／　")}
        </p>
      )}

      <div className="mx-summary">
        {MATRIX_VALUES.map((v) => (
          <span
            key={v.value}
            className="mx-badge"
            style={{ background: v.bg, color: v.fg }}
          >
            {v.label} {counts[v.value]}件
          </span>
        ))}
      </div>

      {pages.map((p) => (
        <div key={p.index}>
          <p className="mx-page-head">
            ページ {p.index + 1}/{pages.length}（項目{p.from}〜{p.to}）
          </p>
          <div className="card mx-result-list">
            {p.items.map((it) => {
              const meta = matrixValueMeta(mine.answers[String(it.id)]);
              return (
                <div key={it.id} className="mx-result-row">
                  <span className="mx-result-label">
                    {it.sort_order}. {it.label}
                  </span>
                  <span
                    className="mx-badge"
                    style={{ background: meta.bg, color: meta.fg }}
                  >
                    {meta.label}
                  </span>
                </div>
              );
            })}
          </div>
        </div>
      ))}

      <p style={{ fontWeight: 700, marginTop: 20 }}>
        画像を貼ってツイートしてくれたら嬉しい！
      </p>
      <p className="note">
        画像は「すごく嬉しい」と答えた項目だけを集めたものです。
        {imageTarget?.fallback &&
          imageTarget.items.length > 0 &&
          "「すごく嬉しい」が0件のため、「嬉しい」項目で作成しています。"}
        {imageTarget != null &&
          imageTarget.items.length === 0 &&
          "「すごく嬉しい」「嬉しい」が0件のため、画像はありません。"}
        {imageUrls.length > 1 &&
          `項目が多いため${imageUrls.length}枚に分かれています。`}
        Xへの画像の自動添付はできないため、画像を保存してから手動で添付してください。
      </p>

      {imageUrls.map((url, i) => (
        <div key={i} style={{ marginBottom: 16 }}>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img
            src={url}
            alt={`私の嬉しいことリスト${imageUrls.length > 1 ? ` ${i + 1}枚目` : ""}`}
            style={{
              width: "100%",
              maxWidth: 480,
              border: "1px solid #e5e5e5",
              borderRadius: 12,
              display: "block",
            }}
          />
          <p className="note">画像を長押ししても保存できます。</p>
          <a
            className="primary-button mx-action-button"
            href={url}
            download={
              imageUrls.length > 1
                ? `ureshii-koto-list-${i + 1}.png`
                : "ureshii-koto-list.png"
            }
          >
            画像を保存する{imageUrls.length > 1 ? `（${i + 1}枚目）` : ""}
          </a>
        </div>
      ))}

      <div className="mx-actions">
        <a
          className="secondary-button mx-action-button"
          href={shareHref}
          target="_blank"
          rel="noopener noreferrer"
        >
          Xでシェアする
        </a>
      </div>

      <p style={{ marginTop: 16 }}>
        <Link href={`/survey/${slug}`}>回答を変更する</Link>
      </p>
      <p className="note">{SURVEY_DISCLAIMER}</p>
    </div>
  );
}
