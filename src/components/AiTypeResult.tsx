"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import {
  questionByKey,
  selectedKeys,
  type FormAnswers,
} from "@/lib/aiAgiSurvey";
import { AI_TYPES, diagnoseAiType, type AiTypeDef, type AiTypeResult as Result } from "@/lib/aiType";
import { getSupabase } from "@/lib/supabase";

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
  const [contents, setContents] = useState<Map<string, { aruaru: string[]; mbtiImage: string[] }>>(new Map());
  useEffect(() => {
    (async () => {
      try {
        const supabase = getSupabase();
        const { data } = await supabase
          .from("ai_type_contents")
          .select("code, aruaru, mbti_image");
        if (data) {
          setContents(new Map(data.map((r: { code: string; aruaru: string[]; mbti_image: string[] }) =>
            [r.code, { aruaru: r.aruaru ?? [], mbtiImage: r.mbti_image ?? [] }])));
        }
      } catch {
        // 取得できない場合は固定データで表示する
      }
    })();
  }, []);
  const contentOf = (t: AiTypeDef) => contents.get(t.code) ?? { aruaru: t.aruaru, mbtiImage: t.mbtiImage };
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
    const content = contentOf(result.type);
    // 説明文・あるあるの行数を測ってから高さを決める（見切れ防止）
    const measure = document.createElement("canvas").getContext("2d")!;
    measure.font = "36px sans-serif";
    const descLines = wrapText(measure, result.type.description, W - 160).length;
    measure.font = "34px sans-serif";
    const aruaruLines = content.aruaru.reduce(
      (n, a) => n + wrapText(measure, `・${a}`, W - 160).length, 0);
    const mbtiOwnH = includeMbti && mbti && mbti !== "不明・未診断" ? 64 : 0;
    const H = 478 + mbtiOwnH + descLines * 54 + 30 + 4 * 108
      + extraLines.length * 52 + (extraLines.length ? 10 : 0)
      + 70 + aruaruLines * 50 + 30 + 70 + 96 + 54 + 110;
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
      ctx.fillText(`回答者のMBTI：${mbti}`, W / 2, y);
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
    // あるある3選
    y += 20;
    ctx.textAlign = "left";
    ctx.font = "bold 38px sans-serif";
    ctx.fillStyle = "#111827";
    ctx.fillText("あなたのタイプあるある3選", 80, y);
    y += 56;
    ctx.font = "34px sans-serif";
    ctx.fillStyle = "#1f2937";
    for (const a of content.aruaru) {
      for (const line of wrapText(ctx, `・${a}`, W - 160)) {
        ctx.fillText(line, 80, y);
        y += 50;
      }
    }
    y += 16;
    ctx.font = "bold 38px sans-serif";
    ctx.fillStyle = "#111827";
    ctx.fillText("MBTIで例えると……このタイプっぽいかも？", 80, y);
    y += 28;
    // MBTIチップ
    ctx.font = "bold 44px sans-serif";
    const chipWidths = content.mbtiImage.map((m) => ctx.measureText(m).width + 56);
    const chipsTotal = chipWidths.reduce((a, b) => a + b, 0) + (chipWidths.length - 1) * 24;
    let chipX = (W - chipsTotal) / 2;
    content.mbtiImage.forEach((m, i) => {
      ctx.fillStyle = "#1d4ed8";
      ctx.beginPath();
      ctx.roundRect(chipX, y, chipWidths[i], 76, 38);
      ctx.fill();
      ctx.fillStyle = "#ffffff";
      ctx.textAlign = "center";
      ctx.fillText(m, chipX + chipWidths[i] / 2, y + 54);
      chipX += chipWidths[i] + 24;
    });
    y += 76 + 48;
    ctx.textAlign = "center";
    ctx.font = "26px sans-serif";
    ctx.fillStyle = "#6b7280";
    ctx.fillText("※イメージ上の類似性であり、統計データに基づくものではありません", W / 2, y);
    ctx.font = "bold 34px sans-serif";
    ctx.fillStyle = "#374151";
    ctx.fillText("性格分析ドットコム", W / 2, H - 104);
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
          <div className="ai-aruaru">
            <h3>あなたのタイプあるある3選</h3>
            <ul>
              {contentOf(result.type).aruaru.map((a) => (
                <li key={a}>{a}</li>
              ))}
            </ul>
          </div>
          <div className="ai-mbti-image">
            <h3>MBTIで例えると……このタイプっぽいかも？</h3>
            <div className="ai-mbti-chips">
              {contentOf(result.type).mbtiImage.map((m) => (
                <span key={m} className="ai-mbti-chip">{m}</span>
              ))}
            </div>
            <p className="note">
              ※タイプの特徴から考えたイメージ上の類似性であり、実際の統計データに基づくものではありません。
            </p>
          </div>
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
          <div className="form-nav" style={{ flexDirection: "column" }}>
            <button type="button" className="primary-button form-nav-main" onClick={makeImage}>
              共有画像を作る
            </button>
            <button
              type="button"
              className="secondary-button"
              style={{ width: "100%" }}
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
            <a
              className="primary-button form-nav-main"
              style={{ display: "flex", alignItems: "center", justifyContent: "center", textDecoration: "none", boxSizing: "border-box" }}
              href={`https://x.com/intent/post?text=${encodeURIComponent(shareText)}`}
              target="_blank"
              rel="noopener noreferrer"
            >
              Xに投稿する（保存した画像を貼ってね）
            </a>
          </div>
          <p className="note">
            投稿画面が開いたら、先に作って保存した共有画像を添付してね。
          </p>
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
              <ul className="ai-aruaru-list">
                {contentOf(t).aruaru.map((a) => (
                  <li key={a}>{a}</li>
                ))}
              </ul>
              <p className="note">
                MBTIで例えると……{contentOf(t).mbtiImage.join("・")}
                （イメージ上の類似性です）
              </p>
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
