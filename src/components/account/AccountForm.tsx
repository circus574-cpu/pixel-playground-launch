import { Link } from "@tanstack/react-router";
import { useEffect, useState, type FormEvent } from "react";
import {
  AuthError,
  confirmEmail,
  forgotPassword,
  login,
  register,
  resendActivation,
  resetPassword,
} from "@/game/account/vpsAuth";
import type { SiteLang } from "@/lib/siteLang";

type Mode = "login" | "register" | "forgot" | "reset";

const FORM_COPY: Record<
  SiteLang,
  {
    titles: Record<Mode, string>;
    aria: string;
    tabLogin: string;
    tabRegister: string;
    nickLabel: string;
    emailLabel: string;
    passwordLabel: string;
    newPasswordLabel: string;
    consentPre: string;
    terms: string;
    consentAnd: string;
    privacy: string;
    resend: string;
    submitLogin: string;
    submitRegister: string;
    submitForgot: string;
    submitReset: string;
    forgotBtn: string;
    backLogin: string;
    hint: string;
    errNick: string;
    errPass: string;
    errConsent: string;
    okActivated: string;
    okPasswordChanged: string;
  }
> = {
  pl: {
    titles: {
      login: "Zaloguj się",
      register: "Załóż konto",
      forgot: "Nie pamiętasz hasła?",
      reset: "Ustaw nowe hasło",
    },
    aria: "Konto gracza",
    tabLogin: "Logowanie",
    tabRegister: "Rejestracja",
    nickLabel: "Nick w grze",
    emailLabel: "E-mail",
    passwordLabel: "Hasło",
    newPasswordLabel: "Nowe hasło",
    consentPre: "Akceptuję",
    terms: "regulamin",
    consentAnd: "i",
    privacy: "politykę prywatności",
    resend: "Wyślij ponownie link aktywacyjny",
    submitLogin: "Zaloguj",
    submitRegister: "Załóż konto",
    submitForgot: "Wyślij link",
    submitReset: "Zapisz hasło",
    forgotBtn: "Nie pamiętasz hasła?",
    backLogin: "← Wróć do logowania",
    hint: "Jedno konto działa w głównej grze na Androidzie oraz w przeglądarkowym Prototypie beta. Po rejestracji kliknij link aktywacyjny z e-maila.",
    errNick: "Nick: 3–20 znaków, litery, cyfry, - lub _.",
    errPass: "Hasło musi mieć co najmniej 8 znaków.",
    errConsent: "Aby założyć konto, zaakceptuj regulamin i politykę prywatności.",
    okActivated: "Konto aktywne. Witaj w Ki Legends!",
    okPasswordChanged: "Hasło zmienione. Jesteś zalogowany.",
  },
  en: {
    titles: {
      login: "Sign In",
      register: "Create Account",
      forgot: "Forgot password?",
      reset: "Set a new password",
    },
    aria: "Player account",
    tabLogin: "Sign In",
    tabRegister: "Register",
    nickLabel: "In-game nickname",
    emailLabel: "Email",
    passwordLabel: "Password",
    newPasswordLabel: "New password",
    consentPre: "I accept the",
    terms: "Terms of Service",
    consentAnd: "and",
    privacy: "Privacy Policy",
    resend: "Resend activation link",
    submitLogin: "Sign In",
    submitRegister: "Create Account",
    submitForgot: "Send reset link",
    submitReset: "Save password",
    forgotBtn: "Forgot password?",
    backLogin: "← Back to sign in",
    hint: "One account works for the flagship Android game and the Browser Beta Prototype. After signing up, click the activation link sent to your email.",
    errNick: "Nickname: 3–20 characters (letters, digits, - or _).",
    errPass: "Password must be at least 8 characters.",
    errConsent: "Please accept the Terms of Service and Privacy Policy to register.",
    okActivated: "Account activated. Welcome to Ki Legends!",
    okPasswordChanged: "Password updated. You are now signed in.",
  },
};

/**
 * Sign-in, sign-up and password recovery for players. Used by /konto and by the home page for visitors, so both show the
 * same form. E-mail links (?aktywacja=…, ?nowe-haslo=…) are handled wherever the form is mounted.
 */
export function AccountForm({
  initialMode = "login",
  headingLevel = 1,
  lang = "pl",
  onMessage,
}: {
  initialMode?: "login" | "register";
  headingLevel?: 1 | 2;
  lang?: SiteLang;
  /** Reports results that arrive together with a sign-in (activation, password reset): the form unmounts right after. */
  onMessage?: (kind: "notice" | "error", text: string) => void;
}) {
  const [mode, setMode] = useState<Mode>(initialMode);
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState("");
  const [error, setError] = useState("");
  const [unconfirmed, setUnconfirmed] = useState("");
  const [resetToken, setResetToken] = useState("");
  const Heading = headingLevel === 1 ? "h1" : "h2";
  const t = FORM_COPY[lang];

  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const activation = params.get("aktywacja");
    const reset = params.get("nowe-haslo");
    if (activation || reset) window.history.replaceState(null, "", window.location.pathname);
    if (reset) {
      setResetToken(reset);
      setMode("reset");
    }
    if (activation) {
      setBusy(true);
      confirmEmail(activation)
        .then(() => {
          setNotice(t.okActivated);
          onMessage?.("notice", t.okActivated);
        })
        .catch((e: unknown) => {
          const text = e instanceof Error ? e.message : String(e);
          setError(text);
          onMessage?.("error", text);
        })
        .finally(() => setBusy(false));
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps -- runs once on mount, like the page it came from
  }, []);

  const submit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const email = String(form.get("email") ?? "").trim();
    const password = String(form.get("password") ?? "");
    const nick = String(form.get("nick") ?? "").trim();
    setError("");
    setNotice("");
    setUnconfirmed("");
    if (mode === "register" && !/^[\p{L}\p{N}_-]{3,20}$/u.test(nick)) {
      setError(t.errNick);
      return;
    }
    if (mode !== "forgot" && password.length < 8) {
      setError(t.errPass);
      return;
    }
    if (mode === "register" && form.get("zgoda") !== "on") {
      setError(t.errConsent);
      return;
    }
    setBusy(true);
    try {
      if (mode === "register") {
        setNotice((await register(email, password, nick)).message);
        setMode("login");
      } else if (mode === "forgot") {
        setNotice((await forgotPassword(email)).message);
        setMode("login");
      } else if (mode === "reset") {
        await resetPassword(resetToken, password);
        setNotice(t.okPasswordChanged);
        onMessage?.("notice", t.okPasswordChanged);
      } else {
        await login(email, password);
      }
    } catch (cause) {
      if (cause instanceof AuthError && cause.code === "EMAIL_NOT_CONFIRMED") setUnconfirmed(email);
      setError(cause instanceof Error ? cause.message : String(cause));
    } finally {
      setBusy(false);
    }
  };

  const resend = async () => {
    setBusy(true);
    try {
      setNotice((await resendActivation(unconfirmed)).message);
      setError("");
      setUnconfirmed("");
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : String(cause));
    } finally {
      setBusy(false);
    }
  };

  return (
    <section className="ki-account-card" aria-label={t.aria}>
      <Heading>{t.titles[mode]}</Heading>
      {(mode === "login" || mode === "register") && (
        <div className="ki-account-tabs" role="tablist">
          <button role="tab" aria-selected={mode === "login"} onClick={() => setMode("login")}>
            {t.tabLogin}
          </button>
          <button
            role="tab"
            aria-selected={mode === "register"}
            onClick={() => setMode("register")}
          >
            {t.tabRegister}
          </button>
        </div>
      )}
      <form onSubmit={(e) => void submit(e)}>
        {mode === "register" && (
          <label>
            {t.nickLabel}
            <input name="nick" autoComplete="nickname" required minLength={3} maxLength={20} />
          </label>
        )}
        {mode !== "reset" && (
          <label>
            {t.emailLabel}
            <input name="email" type="email" autoComplete="email" required />
          </label>
        )}
        {mode !== "forgot" && (
          <label>
            {mode === "reset" ? t.newPasswordLabel : t.passwordLabel}
            <input
              name="password"
              type="password"
              autoComplete={mode === "login" ? "current-password" : "new-password"}
              required
              minLength={8}
            />
          </label>
        )}
        {mode === "register" && (
          <label className="ki-account-consent">
            <input name="zgoda" type="checkbox" required />
            <span>
              {t.consentPre} <Link to="/regulamin">{t.terms}</Link> {t.consentAnd}{" "}
              <Link to="/prywatnosc">{t.privacy}</Link>.
            </span>
          </label>
        )}
        {notice && (
          <p className="ki-account-ok" role="status">
            {notice}
          </p>
        )}
        {error && (
          <p className="ki-account-error" role="alert">
            {error}
          </p>
        )}
        {unconfirmed && (
          <button type="button" onClick={() => void resend()} disabled={busy}>
            {t.resend}
          </button>
        )}
        <button type="submit" className="ki-account-primary" disabled={busy}>
          {mode === "login"
            ? t.submitLogin
            : mode === "register"
              ? t.submitRegister
              : mode === "forgot"
                ? t.submitForgot
                : t.submitReset}
        </button>
      </form>
      {mode === "login" && (
        <button type="button" className="ki-account-link" onClick={() => setMode("forgot")}>
          {t.forgotBtn}
        </button>
      )}
      {(mode === "forgot" || mode === "reset") && (
        <button type="button" className="ki-account-link" onClick={() => setMode("login")}>
          {t.backLogin}
        </button>
      )}
      <p className="ki-account-hint">{t.hint}</p>
    </section>
  );
}
