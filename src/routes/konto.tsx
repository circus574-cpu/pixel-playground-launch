import { createFileRoute, Link } from "@tanstack/react-router";
import { useState } from "react";
import { logout } from "@/game/account/vpsAuth";
import { useAccount } from "@/components/account/useAccount";
import { AccountForm } from "@/components/account/AccountForm";
import { useSiteLang } from "@/lib/siteLang";
import "@/components/account/account.css";

export const Route = createFileRoute("/konto")({
  head: () => ({
    meta: [
      { title: "Konto · Ki Legends" },
      {
        name: "description",
        content: "Konto gracza Ki Legends: logowanie i serwerowy zapis postaci.",
      },
      { name: "robots", content: "noindex" },
    ],
  }),
  component: AccountPage,
});

function AccountPage() {
  const account = useAccount();
  const [lang, setLang] = useSiteLang();
  const [message, setMessage] = useState<{ kind: "notice" | "error"; text: string } | null>(null);

  const topbar = (
    <header className="ki-shell-topbar">
      <div className="ki-shell-topbar-inner">
        <Link to="/" className="ki-shell-brand">
          <span className="ki-shell-crest" aria-hidden="true">
            KI
          </span>
          <span className="ki-shell-brand-text">KI LEGENDS</span>
          <span className="ki-shell-badge">{lang === "pl" ? "KONTO" : "ACCOUNT"}</span>
        </Link>
        <nav
          className="ki-shell-nav"
          aria-label={lang === "pl" ? "Nawigacja konta" : "Account navigation"}
        >
          <Link to="/">{lang === "pl" ? "Strona główna" : "Home"}</Link>
          <Link to="/mapa">{lang === "pl" ? "Mapa 3D" : "3D Map"}</Link>
          {account.roles.length > 0 && (
            <Link to="/admin">{lang === "pl" ? "Panel Admina" : "Admin Panel"}</Link>
          )}
          <button
            type="button"
            onClick={() => setLang(lang === "pl" ? "en" : "pl")}
            aria-label="Przełącz język"
          >
            {lang === "pl" ? "PL → EN" : "EN → PL"}
          </button>
        </nav>
      </div>
    </header>
  );

  const footer = (
    <footer className="ki-account-footer">
      {lang === "pl"
        ? "Gra MMORPG ANIME PvE. Wszelkie prawa zastrzeżone 2026 Maffer."
        : "MMORPG ANIME PvE Game. All rights reserved 2026 Maffer."}
    </footer>
  );

  if (!account.ready) {
    return (
      <main className="ki-account">
        {topbar}
        <div className="ki-account-wrap">
          <section className="ki-account-card">
            <h1>{lang === "pl" ? "Wczytywanie konta…" : "Loading account…"}</h1>
          </section>
        </div>
        {footer}
      </main>
    );
  }

  if (account.session) {
    const nick = account.profile?.nick ?? account.session.user.email ?? "Gracz";
    const initial = nick.trim().charAt(0).toUpperCase() || "K";
    const roleLabel =
      account.roles.length > 0
        ? account.roles.map((r) => (r === "admin" ? "Administrator" : "Game Master")).join(" · ")
        : lang === "pl"
          ? "Gracz Ki Legends"
          : "Ki Legends Player";

    return (
      <main className="ki-account">
        {topbar}
        <div className="ki-account-wrap">
          <section className="ki-account-card">
            <div className="ki-profile-head">
              <div className="ki-profile-identity">
                <div className="ki-profile-avatar" aria-hidden="true">
                  {initial}
                </div>
                <div>
                  <h1 style={{ margin: 0 }}>{lang === "pl" ? "Twoje konto" : "Your Account"}</h1>
                  <span
                    className="ki-shell-badge"
                    style={{ marginTop: 4, display: "inline-block" }}
                  >
                    {roleLabel}
                  </span>
                </div>
              </div>
            </div>

            <div className="ki-profile-meta-grid">
              <div className="ki-profile-stat">
                <span>{lang === "pl" ? "Nick gracza" : "Player Nick"}</span>
                <strong>{account.profile?.nick ?? "—"}</strong>
              </div>
              <div className="ki-profile-stat">
                <span>E-mail</span>
                <strong>{account.session.user.email}</strong>
              </div>
            </div>

            <div className="ki-profile-platforms">
              <div className="ki-profile-plat-pill">
                <small>ANDROID · GODOT 4</small>
                <p>
                  {lang === "pl"
                    ? "Główna pełna wersja gry na telefonie z chmurowym zapisem postaci."
                    : "Flagship full game on Android with automatic cloud save sync."}
                </p>
              </div>
              <div className="ki-profile-plat-pill is-beta">
                <small>
                  {lang === "pl" ? "PRZEGLĄDARKA · PROTOTYP BETA" : "BROWSER · BETA PROTOTYPE"}
                </small>
                <p>
                  {lang === "pl"
                    ? "Lekki podgląd świata i testowanie postaci prosto w przeglądarce."
                    : "Lightweight browser preview directly on this same account."}
                </p>
              </div>
            </div>

            {message && (
              <p
                className={message.kind === "notice" ? "ki-account-ok" : "ki-account-error"}
                role="status"
              >
                {message.text}
              </p>
            )}

            <div className="ki-account-actions">
              <a
                href="/downloads/ki-legends.apk"
                download="ki-legends.apk"
                className="ki-account-primary"
              >
                {lang === "pl"
                  ? "📥 Pobierz aplikację Android (APK · 76 MB)"
                  : "📥 Download Android App (APK · 76 MB)"}
              </a>
              <a href="/?graj=1">
                {lang === "pl"
                  ? "🌐 Graj w przeglądarce (Prototyp beta)"
                  : "🌐 Play in Browser (Beta Prototype)"}
              </a>
              <Link to="/">{lang === "pl" ? "🏠 Strona główna" : "🏠 Home Page"}</Link>
              <Link to="/mapa">{lang === "pl" ? "🌍 Mapa 3D" : "🌍 3D World Map"}</Link>
              {account.roles.length > 0 && (
                <Link to="/admin">
                  {lang === "pl" ? "⚙️ Panel administracyjny" : "⚙️ Admin Panel"}
                </Link>
              )}
              <button type="button" onClick={() => void logout()}>
                {lang === "pl" ? "🚪 Wyloguj" : "🚪 Sign Out"}
              </button>
            </div>
          </section>
        </div>
        {footer}
      </main>
    );
  }

  return (
    <main className="ki-account">
      {topbar}
      <div className="ki-account-wrap">
        <AccountForm lang={lang} onMessage={(kind, text) => setMessage({ kind, text })} />
        <p className="ki-account-back">
          <Link to="/">{lang === "pl" ? "← Wróć do strony głównej" : "← Back to home page"}</Link>
        </p>
      </div>
      {footer}
    </main>
  );
}
