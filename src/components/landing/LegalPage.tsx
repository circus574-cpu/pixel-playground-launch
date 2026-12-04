import { Link } from "@tanstack/react-router";
import type { ReactNode } from "react";
import "./landing.css";
import "../account/account.css";

/** Frame for the regulations and the privacy policy styled in the Ki Legends anime shell. */
export function LegalPage({ title, children }: { title: string; children: ReactNode }) {
  return (
    <main className="ki-account">
      <header className="ki-shell-topbar">
        <div className="ki-shell-topbar-inner">
          <Link to="/" className="ki-shell-brand">
            <span className="ki-shell-crest" aria-hidden="true">
              KI
            </span>
            <span className="ki-shell-brand-text">KI LEGENDS</span>
            <span className="ki-shell-badge">INFO</span>
          </Link>
          <nav className="ki-shell-nav" aria-label="Nawigacja">
            <Link to="/">🏠 Strona główna</Link>
            <Link to="/mapa">🌍 Mapa 3D</Link>
            <Link to="/konto">👤 Konto</Link>
          </nav>
        </div>
      </header>
      <div className="ki-legal" style={{ minHeight: "auto", background: "transparent" }}>
        <article className="ki-admin-panel" style={{ maxWidth: 820, margin: "24px auto 0" }}>
          <p className="ki-legal-draft" role="note">
            PROJEKT. Ten tekst opisuje, jak działa gra technicznie, i wymaga uzupełnienia danych
            administratora oraz przeglądu prawnego przed publicznym uruchomieniem. Pola w nawiasach
            kwadratowych czekają na decyzję właściciela.
          </p>
          <h1>{title}</h1>
          {children}
          <p style={{ marginTop: 24 }}>
            <Link to="/">← Wróć do strony głównej</Link>
          </p>
        </article>
      </div>
      <footer className="ki-account-footer">
        Gra MMORPG ANIME PvE. Wszelkie prawa zastrzeżone 2026 Maffer.
      </footer>
    </main>
  );
}
