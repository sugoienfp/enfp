"use client";

/**
 * アンケート表示言語（日本語 / English）。
 * 優先順位: URLの ?lang= > 前回手動で選んだ言語（localStorage） > ブラウザ言語
 * （英語ブラウザなら自動で英語、それ以外は日本語）。
 * 回答データ自体は言語によらず同じIDで保存され、集計は合流する。
 */
import { useCallback, useEffect, useState } from "react";

export type Lang = "ja" | "en";

const STORAGE_KEY = "survey_lang";

export function useSurveyLang(): [Lang, (l: Lang) => void] {
  const [lang, setLangState] = useState<Lang>("ja");

  useEffect(() => {
    try {
      const param = new URLSearchParams(window.location.search).get("lang");
      if (param === "en" || param === "ja") {
        setLangState(param);
        return;
      }
      const stored = window.localStorage.getItem(STORAGE_KEY);
      if (stored === "en" || stored === "ja") {
        setLangState(stored);
        return;
      }
      const nav = (navigator.language || "").toLowerCase();
      if (nav.startsWith("en")) setLangState("en");
    } catch {
      /* 判定できない環境では日本語のまま */
    }
  }, []);

  const setLang = useCallback((l: Lang) => {
    setLangState(l);
    try {
      window.localStorage.setItem(STORAGE_KEY, l);
      const url = new URL(window.location.href);
      url.searchParams.set("lang", l);
      window.history.replaceState(null, "", url.toString());
    } catch {
      /* ignore */
    }
  }, []);

  return [lang, setLang];
}

/** lang に応じて日本語/英語のどちらかを返す */
export function t(lang: Lang, ja: string, en: string): string {
  return lang === "en" ? en : ja;
}

/** 内部リンクに言語を引き継ぐためのサフィックス（日本語は付けない） */
export function langSuffix(lang: Lang): string {
  return lang === "en" ? "?lang=en" : "";
}

export function LangToggle({
  lang,
  setLang,
}: {
  lang: Lang;
  setLang: (l: Lang) => void;
}) {
  return (
    <div
      style={{
        display: "flex",
        gap: 6,
        justifyContent: "flex-end",
        margin: "4px 0 10px",
      }}
      aria-label="Language / 言語"
    >
      {(
        [
          ["ja", "日本語"],
          ["en", "English"],
        ] as const
      ).map(([l, label]) => (
        <button
          key={l}
          type="button"
          onClick={() => setLang(l)}
          aria-pressed={lang === l}
          style={{
            padding: "4px 12px",
            borderRadius: 999,
            border: "1px solid #bbb",
            background: lang === l ? "#333" : "#fff",
            color: lang === l ? "#fff" : "#333",
            fontSize: 13,
            cursor: "pointer",
          }}
        >
          {label}
        </button>
      ))}
    </div>
  );
}
