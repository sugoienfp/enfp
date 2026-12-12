"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { getAnonId } from "@/lib/anon";
import { SURVEY_DISCLAIMER } from "@/lib/survey";
import {
  loadMatrixStructure,
  loadMyMatrixResponse,
  matrixValueMeta,
  type MatrixItem,
  type MatrixSurvey,
  type MyMatrixResponse,
} from "@/lib/matrixSurvey";

const SITE_URL = "https://enfp-puce.vercel.app/survey/ureshii-koto";

/** 「私の嬉しいことリスト」を Canvas で 1125×1500 のPNGにする */
function drawResultImage(
  items: MatrixItem[],
  mine: MyMatrixResponse
): string {
  const W = 1125;
  const H = 1500;
  const canvas = document.createElement("canvas");
  canvas.width = W;
  canvas.height = H;
  const ctx = canvas.getContext("2d");
  if (!ctx) return "";
  const font = (size: number, weight = 400) =>
    `${weight} ${size}px "Hiragino Sans", "Hiragino Kaku Gothic ProN", "Noto Sans JP", sans-serif`;

  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, W, H);

  // タイトル
  ctx.fillStyle = "#222222";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.font = font(60, 700);
  ctx.fillText("私の嬉しいことリスト", W / 2, 104);

  // 属性（回答している場合のみ。自己分析の程度は載せない）
  const attrs: string[] = [];
  if (mine.mbti) attrs.push(mine.mbti);
  if (mine.enneagram) attrs.push(`エニアグラム タイプ${mine.enneagram}`);
  if (attrs.length > 0) {
    ctx.fillStyle = "#555555";
    ctx.font = font(34, 600);
    ctx.fillText(attrs.join("　／　"), W / 2, 178);
  }

  // 項目リスト
  const padX = 72;
  const badgeW = 284;
  const badgeH = 56;
  const badgeX = W - padX - badgeW;
  const labelMaxW = badgeX - padX - 28;
  const rowH = 76;
  const startY = 248;

  items.forEach((it, i) => {
    const cy = startY + i * rowH + rowH / 2;
    const value = mine.answers[String(it.id)];
    const meta = matrixValueMeta(value ?? 0);

    // 区切り線
    if (i > 0) {
      ctx.strokeStyle = "#f0f0f0";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(padX, startY + i * rowH);
      ctx.lineTo(W - padX, startY + i * rowH);
      ctx.stroke();
    }

    // 項目名（収まらなければ縮小）
    ctx.fillStyle = "#222222";
    ctx.textAlign = "left";
    let size = 37;
    ctx.font = font(size, 600);
    while (ctx.measureText(it.label).width > labelMaxW && size > 24) {
      size -= 2;
      ctx.font = font(size, 600);
    }
    ctx.fillText(it.label, padX, cy);

    // 回答バッジ
    ctx.fillStyle = meta.bg;
    const r = badgeH / 2;
    const by = cy - badgeH / 2;
    ctx.beginPath();
    if (typeof ctx.roundRect === "function") {
      ctx.roundRect(badgeX, by, badgeW, badgeH, r);
    } else {
      ctx.rect(badgeX, by, badgeW, badgeH);
    }
    ctx.fill();
    ctx.fillStyle = meta.fg;
    ctx.textAlign = "center";
    ctx.font = font(32, 700);
    ctx.fillText(meta.label, badgeX + badgeW / 2, cy + 1);
  });

  // フッター
  ctx.fillStyle = "#222222";
  ctx.textAlign = "center";
  ctx.font = font(38, 700);
  ctx.fillText("性格分析ドットコム", W / 2, 1408);
  ctx.fillStyle = "#888888";
  ctx.font = font(29);
  ctx.fillText(SITE_URL, W / 2, 1456);

  return canvas.toDataURL("image/png");
}

/**
 * マトリクス型アンケート結果画面。
 * 本人の回答を「私の嬉しいことリスト」として色分け表示し、画像保存・Xシェアができる。
 * ランキング・点数化・診断コメントは行わない。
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
  const [imageUrl, setImageUrl] = useState<string>("");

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

  useEffect(() => {
    if (answeredAll && mine) {
      setImageUrl(drawResultImage(items, mine));
    }
  }, [answeredAll, items, mine]);

  if (loading) return <p>読み込み中…</p>;

  if (!mine || !answeredAll) {
    return (
      <div>
        <h1>私の嬉しいことリスト</h1>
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
      {(mine.mbti || mine.enneagram) && (
        <p className="note">
          {[mine.mbti, mine.enneagram ? `エニアグラム タイプ${mine.enneagram}` : null]
            .filter(Boolean)
            .join("　／　")}
        </p>
      )}

      <div className="card mx-result-list">
        {items.map((it) => {
          const meta = matrixValueMeta(mine.answers[String(it.id)]);
          return (
            <div key={it.id} className="mx-result-row">
              <span className="mx-result-label">{it.label}</span>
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

      <p style={{ fontWeight: 700, marginTop: 20 }}>
        画像を貼ってツイートしてくれたら嬉しい！
      </p>
      <p className="note">
        Xへの画像の自動添付はできないため、画像を保存してから手動で添付してください。
      </p>

      {imageUrl && (
        <div>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img
            src={imageUrl}
            alt="私の嬉しいことリスト"
            style={{
              width: "100%",
              maxWidth: 480,
              border: "1px solid #e5e5e5",
              borderRadius: 12,
              display: "block",
            }}
          />
          <p className="note">画像を長押ししても保存できます。</p>
        </div>
      )}

      <div className="mx-actions">
        {imageUrl && (
          <a
            className="primary-button mx-action-button"
            href={imageUrl}
            download="ureshii-koto-list.png"
          >
            画像を保存する
          </a>
        )}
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
