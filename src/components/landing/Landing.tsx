import { Link } from "@tanstack/react-router";
import { useEffect, useState } from "react";
import { AccountForm } from "../account/AccountForm";
import { RACES, RACE_IDS, type RaceId } from "../../game/world/races";
import { WORLDS } from "../../game/world/worlds";
import { RACE_LORE } from "../../game/world/raceLore";
import { useSiteLang } from "../../lib/siteLang";
import { BOSS_SHOWCASE, EN_RACES, LANDING_COPY } from "./landingCopy";
import "../account/account.css";
import "./landing.css";

const ORIGIN_ART: Record<RaceId, string> = {
  planetary: "/game/assets/origins-v1/planetary-960.webp",
  sage: "/game/assets/origins-v1/sage-960.webp",
  android: "/game/assets/origins-v1/android-960.webp",
  legend: "/game/assets/origins-v1/legend-960.webp",
};

const ORIGIN_ART_FOCUS: Record<RaceId, string> = {
  planetary: "50% 18%",
  sage: "68% 16%",
  android: "68% 16%",
  legend: "68% 16%",
};

const RACE_ACCENT: Record<RaceId, string> = {
  planetary: "#34d399",
  sage: "#2dd4bf",
  android: "#38bdf8",
  legend: "#ff6b35",
};

const ANDROID_APK_URL = "/downloads/ki-legends.apk";

type LiveStatus = { online: number; activeVersion: string };

type LandingProps = {
  signedIn?: {
    nick: string;
    email?: string | undefined;
    isStaff?: boolean | undefined;
  } | null;
  onEnterBrowserBeta?: (() => void) | undefined;
  onLogout?: (() => void) | undefined;
};

/** Home page: anime/manga showcase, Android-first + Browser Beta Prototype, PL/EN, 4 origins & account panel (for both visitors and signed-in players). */
export function Landing({ signedIn = null, onEnterBrowserBeta, onLogout }: LandingProps = {}) {
  const [lang, setLang] = useSiteLang();
  const [open, setOpen] = useState<RaceId | null>(null);
  const [menuOpen, setMenuOpen] = useState(false);
  const [live, setLive] = useState<LiveStatus | null>(null);
  const copy = LANDING_COPY[lang];

  useEffect(() => {
    let cancelled = false;
    if (typeof fetch !== "function") return;
    fetch("/ws/godot/status", { cache: "no-store" })
      .then((r) => (r.ok ? r.json() : null))
      .then((data: { online?: number; activeVersion?: string } | null) => {
        if (!cancelled && data && typeof data.online === "number" && data.activeVersion) {
          setLive({ online: data.online, activeVersion: data.activeVersion });
        }
      })
      .catch(() => {
        // Ignore offline/test environment
      });
    return () => {
      cancelled = true;
    };
  }, []);

  const closeMenu = () => setMenuOpen(false);

  return (
    <div className="ki-landing">
      {/* Sticky Anime/Manga Top Bar */}
      <nav
        className="ki-topbar"
        aria-label={lang === "pl" ? "Nawigacja główna" : "Main navigation"}
      >
        <div className="ki-topbar-inner">
          <a href="#top" className="ki-brand-logo" onClick={closeMenu}>
            <span className="ki-brand-crest" aria-hidden="true">
              KI
            </span>
            <span className="ki-brand-name">KI LEGENDS</span>
          </a>

          <div className="ki-topbar-links">
            <a href="#swiat">{copy.navWorld}</a>
            <a href="#rasy">{copy.navRaces}</a>
            <a href="#bossowie">{copy.navBosses}</a>
            <Link to="/mapa">{copy.navMap}</Link>
            <a href="#konto">{copy.navAccount}</a>
          </div>

          <div className="ki-topbar-right">
            <div
              className="ki-lang-switch"
              role="group"
              aria-label={lang === "pl" ? "Wybierz język" : "Choose language"}
            >
              <button type="button" aria-pressed={lang === "pl"} onClick={() => setLang("pl")}>
                PL
              </button>
              <button type="button" aria-pressed={lang === "en"} onClick={() => setLang("en")}>
                EN
              </button>
            </div>

            <a
              className="ki-topbar-cta ki-topbar-apk"
              href={ANDROID_APK_URL}
              download="ki-legends.apk"
            >
              <span className="ki-apk-full">
                {lang === "pl" ? "📥 Pobierz APK" : "📥 Download APK"}
              </span>
              <span className="ki-apk-short" aria-hidden="true">
                📥 APK
              </span>
            </a>

            {signedIn ? (
              <div className="ki-topbar-auth-desktop">
                <Link className="ki-topbar-ghost ki-topbar-user" to="/konto">
                  👤 {signedIn.nick}
                </Link>
                {signedIn.isStaff && (
                  <Link className="ki-topbar-admin" to="/admin">
                    Admin
                  </Link>
                )}
              </div>
            ) : (
              <div className="ki-topbar-auth-desktop">
                <a className="ki-topbar-ghost" href="#konto">
                  {copy.navCta}
                </a>
              </div>
            )}

            <button
              type="button"
              className="ki-menu-toggle"
              aria-expanded={menuOpen}
              aria-controls="ki-mobile-drawer"
              aria-label={
                menuOpen
                  ? lang === "pl"
                    ? "Zamknij menu"
                    : "Close menu"
                  : lang === "pl"
                    ? "Otwórz menu"
                    : "Open menu"
              }
              onClick={() => setMenuOpen((prev) => !prev)}
            >
              {menuOpen ? "✕" : "☰"}
            </button>
          </div>
        </div>

        {menuOpen && (
          <div id="ki-mobile-drawer" className="ki-mobile-drawer">
            <div className="ki-mobile-drawer-links">
              <a href="#swiat" onClick={closeMenu}>
                {copy.navWorld}
              </a>
              <a href="#rasy" onClick={closeMenu}>
                {copy.navRaces}
              </a>
              <a href="#bossowie" onClick={closeMenu}>
                {copy.navBosses}
              </a>
              <Link to="/mapa" onClick={closeMenu}>
                {copy.navMap}
              </Link>
              <a href="#konto" onClick={closeMenu}>
                {copy.navAccount}
              </a>
            </div>
            <div className="ki-mobile-drawer-actions">
              <a
                className="ki-topbar-cta"
                href={ANDROID_APK_URL}
                download="ki-legends.apk"
                onClick={closeMenu}
              >
                {lang === "pl" ? "📥 Pobierz APK (Android)" : "📥 Download APK (Android)"}
              </a>
              {signedIn ? (
                <>
                  <Link className="ki-topbar-ghost" to="/konto" onClick={closeMenu}>
                    👤 {signedIn.nick}
                  </Link>
                  {signedIn.isStaff && (
                    <Link className="ki-topbar-admin" to="/admin" onClick={closeMenu}>
                      ⚙️ {lang === "pl" ? "Panel Admina" : "Admin Panel"}
                    </Link>
                  )}
                </>
              ) : (
                <a className="ki-topbar-ghost" href="#konto" onClick={closeMenu}>
                  {copy.navCta}
                </a>
              )}
            </div>
          </div>
        )}
      </nav>

      {/* Full-Bleed Cinematic Anime Hero */}
      <header className="ki-hero" id="top">
        <div className="ki-hero-bg" aria-hidden="true">
          <img src="/game/assets/brand/loading-wide.webp" alt="" />
        </div>
        <div className="ki-hero-scrim" aria-hidden="true" />
        <div className="ki-hero-halftone" aria-hidden="true" />

        <div className="ki-hero-grid">
          <div className="ki-hero-content">
            <p className="ki-hero-kicker">{copy.heroTag}</p>
            <h1 className="ki-hero-title">{copy.heroTitle}</h1>
            <p className="ki-hero-subtitle">{copy.heroSubtitle}</p>
            <p className="ki-hero-lead">{copy.heroLead}</p>

            <div className="ki-hero-live-strip">
              <span className="ki-live-pulse" aria-hidden="true" />
              <span>
                {live ? copy.liveOnline(live.online, live.activeVersion) : copy.liveFallback}
              </span>
            </div>

            <div className="ki-hero-platforms">
              <div className="ki-platform-tile ki-platform-android">
                <span className="ki-platform-tag">{copy.androidBadge}</span>
                <strong>{copy.androidTitle}</strong>
                <p>{copy.androidDesc}</p>
                <a className="ki-btn-primary" href={ANDROID_APK_URL} download="ki-legends.apk">
                  {lang === "pl"
                    ? "📥 Pobierz APK na Androida (76 MB)"
                    : "📥 Download Android APK (76 MB)"}
                </a>
              </div>
              <div className="ki-platform-tile ki-platform-browser">
                <span className="ki-platform-tag">{copy.browserBadge}</span>
                <strong>{copy.browserTitle}</strong>
                <p>{copy.browserDesc}</p>
                {signedIn && onEnterBrowserBeta ? (
                  <button type="button" className="ki-btn-secondary" onClick={onEnterBrowserBeta}>
                    {lang === "pl"
                      ? "Uruchom Prototyp Beta w przeglądarce →"
                      : "Launch Browser Beta Prototype →"}
                  </button>
                ) : (
                  <a className="ki-btn-secondary" href="#konto">
                    {copy.browserBtn}
                  </a>
                )}
              </div>
            </div>

            <div className="ki-hero-sublinks">
              <a href="#rasy">{copy.exploreRaces} ↓</a>
              <Link to="/mapa">{copy.exploreMap} →</Link>
            </div>
          </div>

          <figure className="ki-hero-poster">
            <div className="ki-poster-frame">
              <img
                src="/game/assets/brand/key-art.webp"
                alt="Ki Legends — cztery pochodzenia planety Superior"
              />
              <span className="ki-poster-ribbon">ANDROID · GODOT 4</span>
            </div>
          </figure>
        </div>
      </header>

      {/* Manga World & Features Visual Showcase */}
      <section className="ki-section ki-section-world" id="swiat" aria-labelledby="o-grze">
        <div className="ki-section-head">
          <p className="ki-section-kicker">{copy.worldKicker}</p>
          <h2 id="o-grze">{copy.worldHeading}</h2>
          <p className="ki-section-sub">{copy.worldSub}</p>
        </div>

        <div className="ki-manga-grid">
          {copy.features.map((feat) => (
            <article
              key={feat.title}
              className="ki-manga-card"
              style={{ ["--card-accent" as string]: feat.accent }}
            >
              <div className="ki-manga-card-art">
                <img src={feat.image} alt={feat.title} loading="lazy" />
                <span className="ki-manga-tag">{feat.tag}</span>
              </div>
              <div className="ki-manga-card-body">
                <h3>{feat.title}</h3>
                <p>{feat.text}</p>
                {feat.linkTo && feat.linkLabel && (
                  <Link className="ki-manga-link" to={feat.linkTo}>
                    {feat.linkLabel}
                  </Link>
                )}
              </div>
            </article>
          ))}
        </div>
      </section>

      {/* Four Origins Full-Color Anime Showcase */}
      <section className="ki-section ki-section-races" id="rasy" aria-labelledby="rasy-h">
        <div className="ki-section-head">
          <p className="ki-section-kicker">{copy.racesKicker}</p>
          <h2 id="rasy-h">{copy.racesHeading}</h2>
          <p className="ki-section-sub">{copy.racesSub}</p>
        </div>

        <div className="ki-races-grid">
          {RACE_IDS.map((id) => {
            const race = RACES[id];
            const lore = RACE_LORE[id];
            const world = WORLDS[race.world];
            const en = EN_RACES[id];
            const accent = RACE_ACCENT[id];
            const expanded = open === id;

            const name = lang === "pl" ? race.name : en.name;
            const worldLabel =
              lang === "pl"
                ? `${world.name} · ${lore.settlement}`
                : `${en.worldName} · ${en.settlement}`;
            const title = lang === "pl" ? race.title : en.title;
            const description = lang === "pl" ? race.description : en.description;
            const role = lang === "pl" ? lore.role : en.role;
            const mechanic = lang === "pl" ? lore.mechanic : en.mechanic;
            const principle = lang === "pl" ? lore.principle : en.principle;
            const starterName = lang === "pl" ? lore.starter.name : en.starterName;
            const starterText = lang === "pl" ? lore.starter.text : en.starterText;
            const biography = lang === "pl" ? lore.biography : en.biography;

            return (
              <article
                key={id}
                className="ki-race-card"
                style={{ ["--race-accent" as string]: accent }}
                data-race={id}
              >
                <div className="ki-race-artwork">
                  <img
                    src={ORIGIN_ART[id]}
                    alt={lang === "pl" ? `Postać rasy ${race.name}` : `${en.name} hero`}
                    loading="lazy"
                    width="480"
                    height="560"
                    style={{ objectPosition: ORIGIN_ART_FOCUS[id] }}
                    onError={(e) => {
                      (e.currentTarget as HTMLImageElement).src = race.portrait;
                    }}
                  />
                  <div className="ki-race-artwork-overlay" />
                  <span className="ki-race-world-chip">{worldLabel}</span>
                  <div className="ki-race-banner-title">
                    <h3>{name}</h3>
                    <p className="ki-race-quote">„{title}”</p>
                  </div>
                </div>

                <div className="ki-race-body">
                  <p className="ki-race-desc">{description}</p>
                  <dl className="ki-race-specs">
                    <div>
                      <dt>{copy.roleLabel}</dt>
                      <dd>{role}</dd>
                    </div>
                    <div>
                      <dt>{copy.mechanicLabel}</dt>
                      <dd>{mechanic}</dd>
                    </div>
                    <div>
                      <dt>{copy.principleLabel}</dt>
                      <dd>{principle}</dd>
                    </div>
                  </dl>
                  <div className="ki-race-starter">
                    <span className="ki-starter-label">{copy.starterLabel}</span>
                    <strong>{starterName}</strong>
                    <p>{starterText}</p>
                  </div>

                  <button
                    type="button"
                    className="ki-race-bio-btn"
                    aria-expanded={expanded}
                    aria-controls={`bio-${id}`}
                    onClick={() => setOpen(expanded ? null : id)}
                  >
                    {expanded ? copy.hideBio : copy.readBio}
                  </button>
                  <div id={`bio-${id}`} className="ki-race-bio" hidden={!expanded}>
                    {biography.map((paragraph) => (
                      <p key={paragraph.slice(0, 24)}>{paragraph}</p>
                    ))}
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      </section>

      {/* World Bosses Anime Gallery */}
      <section className="ki-section ki-section-bosses" id="bossowie" aria-labelledby="bossowie-h">
        <div className="ki-section-head">
          <p className="ki-section-kicker">{copy.bossesKicker}</p>
          <h2 id="bossowie-h">{copy.bossesHeading}</h2>
          <p className="ki-section-sub">{copy.bossesSub}</p>
        </div>

        <div className="ki-bosses-grid">
          {BOSS_SHOWCASE.map((boss) => (
            <article
              key={boss.id}
              className="ki-boss-card"
              style={{ ["--boss-accent" as string]: boss.accent }}
            >
              <div className="ki-boss-art">
                <img src={boss.image} alt={boss.name} loading="lazy" />
                <span className="ki-boss-lv">{copy.bossLevel(boss.level)}</span>
              </div>
              <div className="ki-boss-info">
                <h3>{boss.name}</h3>
                <p>{lang === "pl" ? boss.continentPl : boss.continentEn}</p>
              </div>
            </article>
          ))}
        </div>
      </section>

      {/* Android Main Game vs Browser Beta Prototype Comparison */}
      <section className="ki-section ki-section-platforms" aria-labelledby="platformy-h">
        <div className="ki-section-head">
          <p className="ki-section-kicker">{copy.platformKicker}</p>
          <h2 id="platformy-h">{copy.platformHeading}</h2>
          <p className="ki-section-sub">{copy.platformSub}</p>
        </div>

        <div className="ki-compare-grid">
          <article className="ki-compare-card ki-compare-android">
            <span className="ki-compare-badge">{copy.androidCardTag}</span>
            <h3>{copy.androidCardTitle}</h3>
            <ul>
              {copy.androidBullets.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
            <a
              className="ki-btn-primary"
              style={{ marginTop: 18 }}
              href={ANDROID_APK_URL}
              download="ki-legends.apk"
            >
              {lang === "pl"
                ? "📥 Pobierz Ki Legends APK (Android · 76 MB)"
                : "📥 Download Ki Legends APK (Android · 76 MB)"}
            </a>
          </article>
          <article className="ki-compare-card ki-compare-browser">
            <span className="ki-compare-badge">{copy.webCardTag}</span>
            <h3>{copy.webCardTitle}</h3>
            <ul>
              {copy.webBullets.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
          </article>
        </div>
      </section>

      {/* Join & Account Panel over Anime Backdrop */}
      <section className="ki-section-join" id="konto" aria-labelledby="konto-h">
        <div className="ki-join-bg" aria-hidden="true">
          <img src="/game/assets/brand/roster-path.webp" alt="" loading="lazy" />
        </div>
        <div className="ki-join-inner">
          <div className="ki-section-head">
            <p className="ki-section-kicker">{copy.joinKicker}</p>
            <h2 id="konto-h">{copy.joinHeading}</h2>
            <p className="ki-section-sub">{copy.joinSub}</p>
          </div>
          <div className="ki-account ki-account-embedded">
            {signedIn ? (
              <section className="ki-account-card" aria-label="Aktywne konto">
                <h2>{lang === "pl" ? `Witaj, ${signedIn.nick}!` : `Welcome, ${signedIn.nick}!`}</h2>
                <p className="ki-account-ok" role="status">
                  {lang === "pl"
                    ? "Twoje konto Ki Legends jest aktywne i gotowe do gry."
                    : "Your Ki Legends account is active and ready to play."}
                </p>
                <p className="ki-account-hint">
                  {lang === "pl"
                    ? "Pobierz aplikację Android i zaloguj się tym samym e-mailem oraz hasłem — wszystkie postacie i postępy zapisują się w chmurze."
                    : "Download the Android app and sign in with this same email and password — all characters and progress sync in the cloud."}
                </p>
                <div className="ki-account-actions">
                  <a
                    href={ANDROID_APK_URL}
                    download="ki-legends.apk"
                    className="ki-account-primary"
                  >
                    {lang === "pl"
                      ? "📥 Pobierz APK na Androida (76 MB)"
                      : "📥 Download Android APK (76 MB)"}
                  </a>
                  {onEnterBrowserBeta && (
                    <button type="button" onClick={onEnterBrowserBeta}>
                      {lang === "pl"
                        ? "🌐 Prototyp Beta w przeglądarce"
                        : "🌐 Browser Beta Prototype"}
                    </button>
                  )}
                  <Link to="/konto">{lang === "pl" ? "👤 Panel konta" : "👤 Account Panel"}</Link>
                  <Link to="/mapa">{lang === "pl" ? "🌍 Mapa 3D" : "🌍 3D World Map"}</Link>
                  {signedIn.isStaff && (
                    <Link to="/admin">
                      {lang === "pl" ? "⚙️ Panel administracyjny" : "⚙️ Admin Panel"}
                    </Link>
                  )}
                  {onLogout && (
                    <button type="button" onClick={onLogout}>
                      {lang === "pl" ? "Wyloguj" : "Sign Out"}
                    </button>
                  )}
                </div>
              </section>
            ) : (
              <AccountForm initialMode="register" headingLevel={2} lang={lang} />
            )}
          </div>
        </div>
      </section>

      <footer className="ki-landing-footer">
        <div className="ki-footer-inner">
          <nav aria-label={lang === "pl" ? "Informacje" : "Information"}>
            <Link to="/regulamin">{copy.footerTerms}</Link>
            <Link to="/prywatnosc">{copy.footerPrivacy}</Link>
            <Link to="/mapa">{copy.footerMap}</Link>
            <Link to="/konto">{copy.footerAccount}</Link>
          </nav>
          <p>{copy.footerNote}</p>
        </div>
      </footer>
    </div>
  );
}
