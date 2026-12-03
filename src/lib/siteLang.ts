import { useEffect, useState } from "react";

export type SiteLang = "pl" | "en";

const STORAGE_KEY = "ki-legends:site-lang-v1";
const EVENT_NAME = "ki-site-lang-change";

export function readSiteLang(): SiteLang {
  if (typeof window === "undefined") return "pl";
  try {
    const saved = window.localStorage.getItem(STORAGE_KEY);
    if (saved === "pl" || saved === "en") return saved;
  } catch {
    // Ignore storage restriction
  }
  return "pl";
}

export function writeSiteLang(lang: SiteLang): void {
  if (typeof window === "undefined") return;
  try {
    window.localStorage.setItem(STORAGE_KEY, lang);
  } catch {
    // Ignore storage restriction
  }
  document.documentElement.lang = lang;
  window.dispatchEvent(new CustomEvent<SiteLang>(EVENT_NAME, { detail: lang }));
}

export function useSiteLang(): [SiteLang, (next: SiteLang) => void] {
  const [lang, setLangState] = useState<SiteLang>(() => readSiteLang());

  useEffect(() => {
    const onChange = (event: Event) => {
      const custom = event as CustomEvent<SiteLang>;
      if (custom.detail === "pl" || custom.detail === "en") setLangState(custom.detail);
      else setLangState(readSiteLang());
    };
    window.addEventListener(EVENT_NAME, onChange);
    window.addEventListener("storage", onChange);
    return () => {
      window.removeEventListener(EVENT_NAME, onChange);
      window.removeEventListener("storage", onChange);
    };
  }, []);

  const setLang = (next: SiteLang) => {
    setLangState(next);
    writeSiteLang(next);
  };

  return [lang, setLang];
}
