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

  if (!account.ready)
    return <main className="ki-account">{lang === "pl" ? "Wczytywanie…" : "Loading…"}</main>;

  if (account.session)
    return (
      <main className="ki-account">
        <section className="ki-account-card">
          <div
            style={{
              display: "flex",
              justifyContent: "space-between",
              alignItems: "center",
              gap: 8,
            }}
          >
            <h1>{lang === "pl" ? "Twoje konto" : "Your Account"}</h1>
            <button
              type="button"
              style={{ padding: "4px 10px", fontSize: "0.78rem", fontWeight: 700 }}
              onClick={() => setLang(lang === "pl" ? "en" : "pl")}
            >
              {lang === "pl" ? "EN" : "PL"}
            </button>
          </div>
          <p>
            {lang === "pl" ? "Nick" : "Nickname"}: <b>{account.profile?.nick ?? "—"}</b>
            <br />
            E-mail: {account.session.user.email}
            {account.roles.length > 0 && (
              <>
                <br />
                {lang === "pl" ? "Rola" : "Role"}:{" "}
                {account.roles
                  .map((r) => (r === "admin" ? "administrator" : "game master"))
                  .join(", ")}
              </>
            )}
          </p>
          <p className="ki-account-hint">
            {lang === "pl"
              ? "Główna gra działa na Androidzie (Godot 4) z tym samym kontem i zapisem na serwerze. W przeglądarce uruchomisz lekki Prototyp beta."
              : "The flagship game runs on Android (Godot 4) with this same cloud account. In your browser you can launch the lightweight Beta Prototype."}
          </p>
          {message && (
            <p
              className={message.kind === "notice" ? "ki-account-ok" : "ki-account-error"}
              role="status"
            >
              {message.text}
            </p>
          )}
          <div className="ki-account-actions">
            <a href="/?graj=1" className="ki-account-primary">
              {lang === "pl"
                ? "Graj w przeglądarce (Prototyp beta)"
                : "Play in Browser (Beta Prototype)"}
            </a>
            <Link to="/">{lang === "pl" ? "Strona główna" : "Home Page"}</Link>
            {account.roles.length > 0 && (
              <Link to="/admin">{lang === "pl" ? "Panel administracyjny" : "Admin Panel"}</Link>
            )}
            <button onClick={() => void logout()}>{lang === "pl" ? "Wyloguj" : "Sign Out"}</button>
          </div>
        </section>
      </main>
    );

  return (
    <main className="ki-account">
      <AccountForm lang={lang} onMessage={(kind, text) => setMessage({ kind, text })} />
      <p className="ki-account-back">
        <Link to="/">{lang === "pl" ? "← Wróć do strony głównej" : "← Back to home page"}</Link>
      </p>
    </main>
  );
}
