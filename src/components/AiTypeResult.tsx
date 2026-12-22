"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import {
  questionByKey,
  selectedKeys,
  type FormAnswers,
} from "@/lib/aiAgiSurvey";
import { AI_TYPES, diagnoseAiType, type AiTypeResult as Result } from "@/lib/aiType";

const SURVEY_URL = "https://enfp-puce.vercel.app/survey/ai-agi";

function labelOf(answers: FormAnswers, qkey: string): string | null {
  const q = questionByKey.get(qkey);
  const keys = selectedKeys(answers, qkey);
  if (!q || keys.length === 0) return null;
  const labels = keys
    .map((k) => q.options.find((o) => o.key === k)?.label)
    .filter((x): x is string => !!x);
  return labels.length > 0 ? labels.join("、") : null;
}

function AxisBar({ axis }: { axis: Result["axes"][number] }) {
  const { def, score, judged, borderline } = axis;
  return (
    <div className="ai-axis">
      <div className="ai-axis-head">
        <span>
          {def.highName}（{def.highCode}）
          {judged && <strong> {Math.round(score!)}</strong>}
        </span>
        <span className="note">{def.title}</span>
        <span>
          {judged && <strong>{100 - Math.round(score!)} </strong>}
          {def.lowName}（{def.lowCode}）
        </span>
      </div>
      {judged ? (
        <div className="ai-axis-bar" aria-label={`${def.title} ${Math.round(score!)}点`}>
          <div className="ai-axis-fill" style={{ width: `${score}%` }} />
          <div className="ai-axis-center" />
        </div>
      ) : (
        <p className="note">判定保留（有効回答が不足しています）</p>
      )}
      <p className="note">
        {def.highName}：{def.highDesc}
        <br />
        {def.lowName}：{def.lowDesc}
        {borderline && (
          <>
            <br />
            ※境界型（45〜55点）：両方の傾向を持っています
          </>
        )}
      </p>
    </div>
  );
}

function wrapText(
  ctx: CanvasRenderingContext2D,
  text: string,
  maxWidth: number
): string[] {
  const lines: string[] = [];
  let cur = "";
  for (const ch of text) {
    if (ctx.measureText(cur + ch).width > maxWidth && cur) {
      lines.push(cur);
      cur = ch;
    } else {
      cur += ch;
    }
  }
  if (cur) lines.push(cur);
  return lines;
}

export default function AiTypeResult({
  answers,
  slug,
}: {
  answers: FormAnswers;
  slug: string;
}) {
  const result = useMemo(() => diagnoseAiType(answers), [answers]);
  const [showAll, setShowAll] = useState(false);
  const [includeMbti, setIncludeMbti] = useState(true);
  const [includeExtra, setIncludeExtra] = useState(false);
  const [imageUrl, setImageUrl] = useState<string | null>(null);
  const [copied, setCopied] = useState(false);

  const mbti = labelOf(answers, "a3");
  const pdoomAnswer = answers["q6"];
  const pdoom =
    pdoomAnswer && "value" in pdoomAnswer
      ? `${pdoomAnswer.value}％`
      : labelOf(answers, "q6");
  const supplements: [string, string | null][] = [
    ["AGIの実現時期の予測", labelOf(answers, "q1")],
    ["AGIからASIへの移行期間の予測", labelOf(answers, "q3")],
    ["p(doom)（2100年までのAIによる人類絶滅確率）", pdoom],
    ["重視する時間軸", labelOf(answers, "q11")],
    ["利用しているAIサービス", labelOf(answers, "b1")],
    ["AIによる自身の職業代替の予測", labelOf(answers, "c1")],
    ["AGIを見据えて変更している人生設計の領域", labelOf(answers, "q18_1")],
  ];

  const shareText = result.type
    ? `私のAIタイプは「${result.type.code}／${result.type.name}」でした！\n\nAI・AGIに関するアンケートに回答して、あなたのAIへの向き合い方を診断してみよう。\n\n#AIタイプ診断\n#性格分析ドットコム\n${SURVEY_URL}`
    : "";

  function makeImage() {
    if (!result.type) return;
    const W = 1125;
    const extraLines: string[] = [];
    if (includeExtra) {
      const agi = labelOf(answers, "q1");
      if (agi) extraLines.push(`AGI実現時期の予測：${agi}`);
      if (pdoom) extraLines.push(`p(doom)：${pdoom}`);
    }
    const H = 1406 + extraLines.length * 52;
    const canvas = document.createElement("canvas");
    canvas.width = W;
    canvas.height = H;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;
    ctx.fillStyle = "#ffffff";
    ctx.fillRect(0, 0, W, H);
    ctx.fillStyle = "#111827";
    ctx.textAlign = "center";
    ctx.font = "bold 40px sans-serif";
    ctx.fillText("性格分析ドットコム", W / 2, 84);
    ctx.font = "36px sans-serif";
    ctx.fillStyle = "#374151";
    ctx.fillText("AIへの向き合い方16タイプ", W / 2, 142);
    ctx.fillStyle = "#1d4ed8";
    ctx.font = "bold 150px sans-serif";
    ctx.fillText(result.type.code, W / 2, 320);
    ctx.fillStyle = "#111827";
    ctx.font = "bold 64px sans-serif";
    ctx.fillText(result.type.name, W / 2, 412);
    let y = 478;
    if (includeMbti && mbti && mbti !== "不明・未診断") {
      ctx.font = "40px sans-serif";
      ctx.fillStyle = "#374151";
      ctx.fillText(`MBTI：${mbti}`, W / 2, y);
      y += 64;
    }
    ctx.font = "36px sans-serif";
    ctx.fillStyle = "#1f2937";
    ctx.textAlign = "left";
    for (const line of wrapText(ctx, result.type.description, W - 160)) {
      ctx.fillText(line, 80, y);
      y += 54;
    }
    y += 30;
    for (const axis of result.axes) {
      const score = Math.round(axis.score ?? 50);
      ctx.font = "bold 36px sans-serif";
      ctx.fillStyle = "#111827";
      ctx.textAlign = "left";
      ctx.fillText(`${axis.def.highName} ${score}`, 80, y);
      ctx.textAlign = "right";
      ctx.fillText(`${100 - score} ${axis.def.lowName}`, W - 80, y);
      y += 24;
      ctx.fillStyle = "#e5e7eb";
      ctx.fillRect(80, y, W - 160, 28);
      ctx.fillStyle = "#2563eb";
      ctx.fillRect(80, y, ((W - 160) * score) / 100, 28);
      ctx.fillStyle = "#6b7280";
      ctx.fillRect(W / 2 - 2, y - 6, 4, 40);
      y += 84;
    }
    if (extraLines.length > 0) {
      ctx.font = "36px sans-serif";
      ctx.fillStyle = "#374151";
      ctx.textAlign = "left";
      for (const line of extraLines) {
        ctx.fillText(line, 80, y);
        y += 52;
      }
      y += 10;
    }
    ctx.textAlign = "center";
    ctx.font = "32px sans-serif";
    ctx.fillStyle = "#4b5563";
    ctx.fillText(SURVEY_URL, W / 2, H - 56);
    setImageUrl(canvas.toDataURL("image/png"));
  }

  return (
    <div>
      <h2>AIへの向き合い方16タイプ診断</h2>
      {result.type ? (
        <div className="card ai-type-card">
          <p className="ai-type-code">{result.type.code}</p>
          <p className="ai-type-name">{result.type.name}</p>
          {mbti && <p className="note">MBTI：{mbti}</p>}
          <p>{result.type.description}</p>
        </div>
      ) : (
        <div className="card">
          <p>
            有効回答が不足している軸があるため、16タイプへの分類は判定保留です。
            判定できた軸だけ表示します。
          </p>
          {mbti && <p className="note">MBTI：{mbti}</p>}
        </div>
      )}

      <div className="card">
        <h3 style={{ marginTop: 0 }}>4つの判定軸</h3>
        {result.axes.map((axis) => (
          <AxisBar key={axis.def.id} axis={axis} />
        ))}
        <p className="note">
          スコアは回答内容をもとに計算された傾向値（0〜100）で、他の回答者との比較順位や確率ではありません。
        </p>
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>あなたの回答から</h3>
        <ul className="ai-supplement">
          {supplements
            .filter(([, v]) => v)
            .map(([k, v]) => (
              <li key={k}>
                <strong>{k}</strong>：{v}
              </li>
            ))}
        </ul>
      </div>

      {result.type && (
        <div className="card">
          <h3 style={{ marginTop: 0 }}>結果を共有する</h3>
          <label className="ai-share-option">
            <input
              type="checkbox"
              checked={includeMbti}
              onChange={(e) => setIncludeMbti(e.target.checked)}
            />
            共有画像にMBTIを載せる
          </label>
          <label className="ai-share-option">
            <input
              type="checkbox"
              checked={includeExtra}
              onChange={(e) => setIncludeExtra(e.target.checked)}
            />
            共有画像にAGI実現時期の予測とp(doom)を載せる
          </label>
          <p className="note">
            年齢・職業・課金額・自由記述は共有画像に掲載されません。
          </p>
          <div className="form-nav">
            <button type="button" className="primary-button form-nav-main" onClick={makeImage}>
              共有画像を作る
            </button>
            <button
              type="button"
              className="secondary-button"
              onClick={async () => {
                try {
                  await navigator.clipboard.writeText(shareText);
                  setCopied(true);
                } catch {
                  setCopied(false);
                }
              }}
            >
              {copied ? "コピーしました" : "投稿文をコピー"}
            </button>
          </div>
          {imageUrl && (
            <div>
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={imageUrl} alt="AIタイプ診断結果" style={{ width: "100%", marginTop: 12 }} />
              <p className="note">
                画像を長押しで保存できます。Xへの画像の自動添付はできないため、保存してから手動で添付してください。
              </p>
              <a href={imageUrl} download={`ai-type-${result.type.code}.png`}>
                画像を保存する
              </a>
            </div>
          )}
        </div>
      )}

      <p>
        <Link href={`/survey/${slug}/results`}>全体・MBTI別の集計を見る</Link>
      </p>
      <p>
        <button type="button" className="secondary-button" onClick={() => setShowAll((v) => !v)}>
          {showAll ? "他のタイプを閉じる" : "他の15タイプを見る"}
        </button>
      </p>
      {showAll && (
        <div>
          {AI_TYPES.filter((t) => t.code !== result.code).map((t) => (
            <div key={t.code} className="card">
              <strong>
                {t.code}／{t.name}
              </strong>
              <p>{t.description}</p>
            </div>
          ))}
        </div>
      )}
      <p className="note">
        本診断は、既存の回答内容を独自の仮説的な分類体系によって整理するものであり、学術的に妥当性が検証された心理検査ではありません（診断ロジック v{result.version}）。
      </p>
    </div>
  );
}
