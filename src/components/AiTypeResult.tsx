"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import {
  localizedQuestion,
  questionByKey,
  selectedKeys,
  type FormAnswers,
} from "@/lib/aiAgiSurvey";
import {
  AI_TYPES,
  AI_TYPE_JUDGMENT_TEXT,
  diagnoseAiType,
  localizedAxis,
  localizedType,
  type AiTypeDef,
  type AiTypeResult as Result,
} from "@/lib/aiType";
import {
  LangToggle,
  langSuffix,
  t,
  useSurveyLang,
  type Lang,
} from "@/lib/i18n";
import { getSupabase } from "@/lib/supabase";

const SURVEY_URL = "https://enfp-puce.vercel.app/survey/ai-agi";

function labelOf(
  answers: FormAnswers,
  qkey: string,
  lang: Lang
): string | null {
  const raw = questionByKey.get(qkey);
  const q = raw ? localizedQuestion(raw, lang) : undefined;
  const keys = selectedKeys(answers, qkey);
  if (!q || keys.length === 0) return null;
  const labels = keys
    .map((k) => {
      const opt = q.options.find((o) => o.key === k);
      return opt?.label;
    })
    .filter((x): x is string => !!x);
  return labels.length > 0 ? labels.join(lang === "en" ? ", " : "、") : null;
}

function AxisBar({
  axis,
  lang,
}: {
  axis: Result["axes"][number];
  lang: Lang;
}) {
  const { score, judged, borderline, neutral, state, fallback } = axis;
  const def = localizedAxis(axis.def, lang);
  const sep = lang === "en" ? ": " : "：";
  return (
    <div className="ai-axis">
      <div className="ai-axis-head">
        <span>
          {def.highName}
          {lang === "en" ? ` (${def.highCode})` : `（${def.highCode}）`}
          {judged && <strong> {Math.round(score!)}</strong>}
        </span>
        <span className="note">{def.title}</span>
        <span>
          {judged && <strong>{100 - Math.round(score!)} </strong>}
          {def.lowName}
          {lang === "en" ? ` (${def.lowCode})` : `（${def.lowCode}）`}
        </span>
      </div>
      {judged ? (
        <div
          className="ai-axis-bar"
          aria-label={
            lang === "en"
              ? `${def.title}: ${Math.round(score!)} points`
              : `${def.title} ${Math.round(score!)}点`
          }
        >
          <div className="ai-axis-fill" style={{ width: `${score}%` }} />
          <div className="ai-axis-center" />
        </div>
      ) : (
        <p className="note">
          <strong>
            {state === "unknown"
              ? AI_TYPE_JUDGMENT_TEXT[lang].unknownAxis
              : AI_TYPE_JUDGMENT_TEXT[lang].missingAxis}
          </strong>
          {fallback &&
            t(
              lang,
              `（分類上は${def.lowName}（${def.lowCode}）側として数えています）`,
              ` (counted as ${def.lowName} (${def.lowCode}) for classification)`
            )}
        </p>
      )}
      <p className="note">
        {def.highName}
        {sep}
        {def.highDesc}
        <br />
        {def.lowName}
        {sep}
        {def.lowDesc}
        {neutral ? (
          <>
            <br />
            {t(
              lang,
              `※中庸（50点）：分類上は${def.lowName}（${def.lowCode}）側として数えています`,
              `Neutral (50 points): counted as ${def.lowName} (${def.lowCode}) for classification.`
            )}
          </>
        ) : (
          borderline && (
            <>
              <br />
              {AI_TYPE_JUDGMENT_TEXT[lang].borderline}
            </>
          )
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
  // 英語など空白区切りの文は単語単位で折り返し、単語の途中では切らない。
  // 空白のない日本語は従来どおり1文字ずつ折り返す。
  const units = text.includes(" ") ? text.split(" ") : [...text];
  const joiner = text.includes(" ") ? " " : "";
  const lines: string[] = [];
  let cur = "";
  for (const unit of units) {
    const next = cur ? cur + joiner + unit : unit;
    if (ctx.measureText(next).width > maxWidth && cur) {
      lines.push(cur);
      cur = unit;
    } else {
      cur = next;
    }
  }
  if (cur) lines.push(cur);
  return lines;
}

export default function AiTypeResult({
  answers,
  slug,
  lang: langProp,
  setLang: setLangProp,
}: {
  answers: FormAnswers;
  slug: string;
  /** 埋め込み時（回答完了画面）は親フォームから渡される。無ければ自前で判定する */
  lang?: Lang;
  setLang?: (l: Lang) => void;
}) {
  const [ownLang, ownSetLang] = useSurveyLang();
  const lang = langProp ?? ownLang;
  const setLang = setLangProp ?? ownSetLang;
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
  // DBの管理画面編集内容（あるある）は日本語のみのため、英語表示では固定英訳を使う。
  // MBTIイメージはタイプコードなので言語によらずDB側を優先する。
  const contentOf = (typeDef: AiTypeDef) => {
    const db = contents.get(typeDef.code);
    const localized = localizedType(typeDef, lang);
    return {
      aruaru:
        lang === "en" ? localized.aruaru : (db?.aruaru ?? localized.aruaru),
      mbtiImage: db?.mbtiImage ?? localized.mbtiImage,
    };
  };
  const [showAll, setShowAll] = useState(false);
  const [includeMbti, setIncludeMbti] = useState(true);
  const [includeExtra, setIncludeExtra] = useState(false);
  const [imageUrl, setImageUrl] = useState<string | null>(null);
  const [copied, setCopied] = useState(false);

  const type = result.type ? localizedType(result.type, lang) : null;
  const mbti = labelOf(answers, "a3", lang);
  const mbtiKnown =
    !!mbti && selectedKeys(answers, "a3")[0] !== "unknown";
  const pdoomAnswer = answers["q6"];
  const pdoom =
    pdoomAnswer && "value" in pdoomAnswer
      ? lang === "en"
        ? `${pdoomAnswer.value}%`
        : `${pdoomAnswer.value}％`
      : labelOf(answers, "q6", lang);
  const supplements: [string, string | null][] = [
    [
      t(lang, "AGIの実現時期の予測", "Predicted timing of AGI"),
      labelOf(answers, "q1", lang),
    ],
    [
      t(
        lang,
        "AGIからASIへの移行期間の予測",
        "Predicted AGI-to-ASI transition period"
      ),
      labelOf(answers, "q3", lang),
    ],
    [
      t(
        lang,
        "p(doom)（2100年までのAIによる人類絶滅確率）",
        "p(doom) (probability of human extinction from AI by 2100)"
      ),
      pdoom,
    ],
    [t(lang, "重視する時間軸", "Time horizon you prioritize"), labelOf(answers, "q11", lang)],
    [t(lang, "利用しているAIサービス", "AI services you use"), labelOf(answers, "b1", lang)],
    [
      t(lang, "AIによる自身の職業代替の予測", "Will AI replace your job?"),
      labelOf(answers, "c1", lang),
    ],
    [
      t(
        lang,
        "AGIを見据えて変更している人生設計の領域",
        "Life-planning areas you're changing with AGI in mind"
      ),
      labelOf(answers, "q18_1", lang),
    ],
  ];

  const surveyUrl = SURVEY_URL + langSuffix(lang);
  const shareText = type
    ? lang === "en"
      ? `My AI type is "${type.code} / ${type.name}"!\n\nAnswer the survey on AI and AGI to find out your own stance toward AI.\n\nCreated by @sugoienfp\n🔗${surveyUrl}`
      : `私のAIタイプは「${type.code}／${type.name}」でした！\n\nAI・AGIに関するアンケートに回答して、あなたのAIへの向き合い方を診断してみよう。\n\n作成者@sugoienfp\n🔗${surveyUrl}`
    : "";

  function makeImage() {
    if (!type) return;
    const W = 1125;
    const sep = lang === "en" ? ": " : "：";
    const siteName = t(lang, "性格分析ドットコム", "Personality Analysis .com");
    const extraLines: string[] = [];
    if (includeExtra) {
      const agi = labelOf(answers, "q1", lang);
      if (agi)
        extraLines.push(
          `${t(lang, "AGI実現時期の予測", "Predicted timing of AGI")}${sep}${agi}`
        );
      if (pdoom) extraLines.push(`p(doom)${sep}${pdoom}`);
    }
    const content = contentOf(result.type!);
    const bullet = lang === "en" ? "• " : "・";
    // 説明文・あるあるの行数を測ってから高さを決める（見切れ防止）
    const measure = document.createElement("canvas").getContext("2d")!;
    measure.font = "36px sans-serif";
    const descLines = wrapText(measure, type.description, W - 160).length;
    measure.font = "34px sans-serif";
    const aruaruLines = content.aruaru.reduce(
      (n, a) => n + wrapText(measure, `${bullet}${a}`, W - 160).length, 0);
    const mbtiOwnH = includeMbti && mbtiKnown ? 64 : 0;
    const hasMbtiImage = content.mbtiImage.length > 0;
    const mbtiImageH = hasMbtiImage ? 70 + 96 + 54 : 0;
    const H = 478 + mbtiOwnH + descLines * 54 + 30 + 4 * 108
      + extraLines.length * 52 + (extraLines.length ? 10 : 0)
      + 70 + aruaruLines * 50 + 30 + mbtiImageH + 110;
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
    ctx.fillText(siteName, W / 2, 84);
    ctx.font = "36px sans-serif";
    ctx.fillStyle = "#374151";
    ctx.fillText(
      t(lang, "AIへの向き合い方17タイプ", "17 Types: Your Stance Toward AI"),
      W / 2,
      142
    );
    ctx.fillStyle = "#1d4ed8";
    ctx.font = "bold 150px sans-serif";
    ctx.fillText(type.code, W / 2, 320);
    ctx.fillStyle = "#111827";
    ctx.font = "bold 64px sans-serif";
    // 英語タイプ名は長くなりやすいので、収まるまでフォントを縮める
    let nameFont = 64;
    while (ctx.measureText(type.name).width > W - 120 && nameFont > 32) {
      nameFont -= 4;
      ctx.font = `bold ${nameFont}px sans-serif`;
    }
    ctx.fillText(type.name, W / 2, 412);
    let y = 478;
    if (includeMbti && mbtiKnown) {
      ctx.font = "40px sans-serif";
      ctx.fillStyle = "#374151";
      ctx.fillText(
        `${t(lang, "回答者のMBTI", "Respondent's MBTI")}${sep}${mbti}`,
        W / 2,
        y
      );
      y += 64;
    }
    ctx.font = "36px sans-serif";
    ctx.fillStyle = "#1f2937";
    ctx.textAlign = "left";
    for (const line of wrapText(ctx, type.description, W - 160)) {
      ctx.fillText(line, 80, y);
      y += 54;
    }
    y += 30;
    for (const axis of result.axes) {
      const def = localizedAxis(axis.def, lang);
      ctx.font = "bold 36px sans-serif";
      ctx.fillStyle = "#111827";
      if (axis.judged && axis.score != null) {
        const score = Math.round(axis.score);
        ctx.textAlign = "left";
        ctx.fillText(`${def.highName} ${score}`, 80, y);
        ctx.textAlign = "right";
        ctx.fillText(`${100 - score} ${def.lowName}`, W - 80, y);
        y += 24;
        ctx.fillStyle = "#e5e7eb";
        ctx.fillRect(80, y, W - 160, 28);
        ctx.fillStyle = "#2563eb";
        ctx.fillRect(80, y, ((W - 160) * score) / 100, 28);
        ctx.fillStyle = "#6b7280";
        ctx.fillRect(W / 2 - 2, y - 6, 4, 40);
        y += 84;
      } else {
        // 判断保留・判定保留の軸は割合を算出せず、その旨だけを表示する
        ctx.textAlign = "left";
        ctx.fillText(`${def.title}${sep}${def.highName}／${def.lowName}`, 80, y);
        ctx.textAlign = "right";
        ctx.fillText(
          axis.state === "unknown"
            ? AI_TYPE_JUDGMENT_TEXT[lang].unknownAxis
            : AI_TYPE_JUDGMENT_TEXT[lang].missingAxis,
          W - 80,
          y
        );
        y += 108;
      }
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
    ctx.fillText(
      t(lang, "あなたのタイプあるある3選", "3 things that ring true for your type"),
      80,
      y
    );
    y += 56;
    ctx.font = "34px sans-serif";
    ctx.fillStyle = "#1f2937";
    for (const a of content.aruaru) {
      for (const line of wrapText(ctx, `${bullet}${a}`, W - 160)) {
        ctx.fillText(line, 80, y);
        y += 50;
      }
    }
    y += 16;
    if (hasMbtiImage) {
    ctx.font = "bold 38px sans-serif";
    ctx.fillStyle = "#111827";
    ctx.fillText(
      t(
        lang,
        "MBTIで例えると……このタイプっぽいかも？",
        "In MBTI terms, maybe like these types?"
      ),
      80,
      y
    );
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
    ctx.fillText(
      t(
        lang,
        "※イメージ上の類似性であり、統計データに基づくものではありません",
        "An impression-based similarity, not based on statistical data."
      ),
      W / 2,
      y
    );
    }
    ctx.font = "bold 34px sans-serif";
    ctx.fillStyle = "#374151";
    ctx.fillText(siteName, W / 2, H - 104);
    ctx.font = "32px sans-serif";
    ctx.fillStyle = "#4b5563";
    ctx.fillText(surveyUrl, W / 2, H - 56);
    setImageUrl(canvas.toDataURL("image/png"));
  }

  return (
    <div>
      <LangToggle lang={lang} setLang={setLang} />
      <h2>
        {t(
          lang,
          "AIへの向き合い方17タイプ診断",
          "17 Types: Your Stance Toward AI"
        )}
      </h2>
      {type ? (
        <div className="card ai-type-card">
          <p className="ai-type-code">{type.code}</p>
          <p className="ai-type-name">{type.name}</p>
          {mbti && (
            <p className="note">
              MBTI{lang === "en" ? ": " : "："}
              {mbti}
            </p>
          )}
          <p>{type.description}</p>
          <div className="ai-aruaru">
            <h3>
              {t(
                lang,
                "あなたのタイプあるある3選",
                "3 things that ring true for your type"
              )}
            </h3>
            <ul>
              {contentOf(result.type!).aruaru.map((a) => (
                <li key={a}>{a}</li>
              ))}
            </ul>
          </div>
          {contentOf(result.type!).mbtiImage.length > 0 && (
          <div className="ai-mbti-image">
            <h3>
              {t(
                lang,
                "MBTIで例えると……このタイプっぽいかも？",
                "In MBTI terms, maybe like these types?"
              )}
            </h3>
            <div className="ai-mbti-chips">
              {contentOf(result.type!).mbtiImage.map((m) => (
                <span key={m} className="ai-mbti-chip">{m}</span>
              ))}
            </div>
            <p className="note">
              {t(
                lang,
                "※タイプの特徴から考えたイメージ上の類似性であり、実際の統計データに基づくものではありません。",
                "This is an impression-based similarity drawn from the type's traits, not based on actual statistical data."
              )}
            </p>
          </div>
          )}
        </div>
      ) : (
        <div className="card">
          <p>{AI_TYPE_JUDGMENT_TEXT[lang].pendingType}</p>
          {mbti && (
            <p className="note">
              MBTI{lang === "en" ? ": " : "："}
              {mbti}
            </p>
          )}
        </div>
      )}

      <div className="card">
        <h3 style={{ marginTop: 0 }}>
          {t(lang, "4つの判定軸", "The 4 axes")}
        </h3>
        {result.axes.map((axis) => (
          <AxisBar key={axis.def.id} axis={axis} lang={lang} />
        ))}
        <p className="note">
          {t(
            lang,
            "スコアは回答内容をもとに計算された傾向値（0〜100）で、他の回答者との比較順位や確率ではありません。",
            "Scores are tendency values (0–100) calculated from your answers — not a ranking against other respondents or a probability."
          )}
        </p>
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>
          {t(lang, "あなたの回答から", "From your answers")}
        </h3>
        <ul className="ai-supplement">
          {supplements
            .filter(([, v]) => v)
            .map(([k, v]) => (
              <li key={k}>
                <strong>{k}</strong>
                {lang === "en" ? ": " : "："}
                {v}
              </li>
            ))}
        </ul>
      </div>

      {type && (
        <div className="card">
          <h3 style={{ marginTop: 0 }}>
            {t(lang, "結果を共有する", "Share your result")}
          </h3>
          <label className="ai-share-option">
            <input
              type="checkbox"
              checked={includeMbti}
              onChange={(e) => setIncludeMbti(e.target.checked)}
            />
            {t(
              lang,
              "共有画像にMBTIを載せる",
              "Include your MBTI in the share image"
            )}
          </label>
          <label className="ai-share-option">
            <input
              type="checkbox"
              checked={includeExtra}
              onChange={(e) => setIncludeExtra(e.target.checked)}
            />
            {t(
              lang,
              "共有画像にAGI実現時期の予測とp(doom)を載せる",
              "Include your AGI timing prediction and p(doom) in the share image"
            )}
          </label>
          <p className="note">
            {t(
              lang,
              "年齢・職業・課金額・自由記述は共有画像に掲載されません。",
              "Your age, occupation, spending, and free-text answers are not included in the share image."
            )}
          </p>
          <div className="form-nav" style={{ flexDirection: "column" }}>
            <button type="button" className="primary-button form-nav-main" onClick={makeImage}>
              {t(lang, "共有画像を作る", "Create share image")}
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
              {copied
                ? t(lang, "コピーしました", "Copied!")
                : t(lang, "投稿文をコピー", "Copy post text")}
            </button>
            <a
              className="primary-button form-nav-main"
              style={{ display: "flex", alignItems: "center", justifyContent: "center", textDecoration: "none", boxSizing: "border-box" }}
              href={`https://x.com/intent/post?text=${encodeURIComponent(shareText)}`}
              target="_blank"
              rel="noopener noreferrer"
            >
              {t(
                lang,
                "Xに投稿する（保存した画像を貼ってね）",
                "Post to X (attach your saved image)"
              )}
            </a>
          </div>
          <p className="note">
            {t(
              lang,
              "投稿画面が開いたら、先に作って保存した共有画像を添付してね。",
              "When the post screen opens, attach the share image you created and saved first."
            )}
          </p>
          {imageUrl && (
            <div>
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src={imageUrl}
                alt={t(lang, "AIタイプ診断結果", "Your AI type result")}
                style={{ width: "100%", marginTop: 12 }}
              />
              <p className="note">
                {t(
                  lang,
                  "画像を長押しで保存できます。Xへの画像の自動添付はできないため、保存してから手動で添付してください。",
                  "Long-press the image to save it. Images can't be attached to X automatically, so save it first and attach it manually."
                )}
              </p>
              <a href={imageUrl} download={`ai-type-${type.code}.png`}>
                {t(lang, "画像を保存する", "Save image")}
              </a>
            </div>
          )}
        </div>
      )}

      <p>
        <Link href={`/survey/${slug}/results${langSuffix(lang)}`}>
          {t(
            lang,
            "全体・MBTI別の集計を見る",
            "See overall and by-MBTI results"
          )}
        </Link>
      </p>
      <p>
        <button type="button" className="secondary-button" onClick={() => setShowAll((v) => !v)}>
          {showAll
            ? t(lang, "他のタイプを閉じる", "Hide the other types")
            : t(lang, "他の16タイプを見る", "See the other 16 types")}
        </button>
      </p>
      {showAll && (
        <div>
          {AI_TYPES.filter((x) => x.code !== result.code).map((x) => {
            const lt = localizedType(x, lang);
            return (
              <div key={x.code} className="card">
                <strong>
                  {lt.code}
                  {lang === "en" ? " / " : "／"}
                  {lt.name}
                </strong>
                <p>{lt.description}</p>
                <ul className="ai-aruaru-list">
                  {contentOf(x).aruaru.map((a) => (
                    <li key={a}>{a}</li>
                  ))}
                </ul>
                {contentOf(x).mbtiImage.length > 0 && (
                <p className="note">
                  {lang === "en" ? (
                    <>
                      In MBTI terms, maybe like{" "}
                      {contentOf(x).mbtiImage.join(" / ")} (an
                      impression-based similarity)
                    </>
                  ) : (
                    <>
                      MBTIで例えると……{contentOf(x).mbtiImage.join("・")}
                      （イメージ上の類似性です）
                    </>
                  )}
                </p>
                )}
              </div>
            );
          })}
        </div>
      )}
      <p className="note">
        {lang === "en"
          ? `This diagnosis organizes your existing answers using an original, hypothetical classification system; it is not a psychological test with academically validated reliability (diagnosis logic v${result.version}).`
          : `本診断は、既存の回答内容を独自の仮説的な分類体系によって整理するものであり、学術的に妥当性が検証された心理検査ではありません（診断ロジック v${result.version}）。`}
      </p>
    </div>
  );
}
