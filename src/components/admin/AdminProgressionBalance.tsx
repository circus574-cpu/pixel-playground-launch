import { useCallback, useEffect, useMemo, useState } from "react";
import {
  Bar,
  BarChart,
  CartesianGrid,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import {
  CheckCircle2,
  Dumbbell,
  GitBranch,
  RotateCcw,
  Save,
  SlidersHorizontal,
  TrendingUp,
  AlertTriangle,
} from "lucide-react";
import {
  cloneProgressionBalance,
  computeEarlyBalanceDashboard,
  computeRaceProgressionTable,
  countProgressionChanges,
  countSkillTreeChanges,
  countTrainingChanges,
  createDefaultProgressionBalance,
  PROGRESSION_RACE_META,
  PROGRESSION_RACES,
  scaleXpCurveFromLevel,
  type ProgressionBalanceConfig,
  type ProgressionRace,
  type RaceProgressionSpec,
  type StatPointGains,
} from "@/game/progressionBalance";
import {
  godotGetProgression,
  godotResetProgression,
  godotSaveProgression,
} from "@/game/account/godotAdmin";
import { AdminSkillTreeEditor } from "./AdminSkillTreeEditor";
import { AdminTrainingEditor } from "./AdminTrainingEditor";

const fmtInt = (n: number) => Math.round(n).toLocaleString("pl-PL");
const fmtDec = (n: number, digits = 1) =>
  n.toLocaleString("pl-PL", { minimumFractionDigits: digits, maximumFractionDigits: digits });
const fmtPct = (n: number, digits = 1) => `${fmtDec(n, digits)}%`;
const fmtWhen = (iso: string | null) => (iso ? new Date(iso).toLocaleString("pl-PL") : "domyślne");

type BalanceSubTab = "progression" | "skills" | "training";
type LevelRangeFilter = "all" | "1-10" | "11-30" | "31-50";
type QuestScopeFilter = "all" | "prologue";

function parseFinite(raw: string, fallback: number, min: number, max: number, integer = false) {
  const normalized = raw.replace(",", ".").trim();
  if (!normalized) return fallback;
  const num = Number(normalized);
  if (!Number.isFinite(num)) return fallback;
  const clamped = Math.max(min, Math.min(max, num));
  return integer ? Math.round(clamped) : Math.round(clamped * 100) / 100;
}

export function AdminProgressionBalance({ isAdmin }: { isAdmin: boolean }) {
  const [baseline, setBaseline] = useState<ProgressionBalanceConfig>(() =>
    createDefaultProgressionBalance(),
  );
  const [draft, setDraft] = useState<ProgressionBalanceConfig>(() =>
    createDefaultProgressionBalance(),
  );
  const [revision, setRevision] = useState(0);
  const [updatedAt, setUpdatedAt] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [serverConnected, setServerConnected] = useState(true);
  const [notice, setNotice] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const [subTab, setSubTab] = useState<BalanceSubTab>("progression");
  const [selectedRace, setSelectedRace] = useState<ProgressionRace>("legend");
  const [rangeFilter, setRangeFilter] = useState<LevelRangeFilter>("all");
  const [questScope, setQuestScope] = useState<QuestScopeFilter>("all");

  const loadFromServer = useCallback(async () => {
    setLoading(true);
    try {
      const res = await godotGetProgression();
      setBaseline(cloneProgressionBalance(res.config));
      setDraft(cloneProgressionBalance(res.config));
      setRevision(res.revision);
      setUpdatedAt(res.updatedAt);
      setServerConnected(true);
      setError(null);
    } catch (e) {
      setServerConnected(false);
      setError(
        e instanceof Error
          ? `Tryb podglądu lokalnego (${e.message})`
          : "Tryb podglądu lokalnego — brak połączenia z serwerem gry.",
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadFromServer();
  }, [loadFromServer]);

  const changeCount = useMemo(() => countProgressionChanges(draft, baseline), [draft, baseline]);
  const skillChangeCount = useMemo(() => countSkillTreeChanges(draft, baseline), [draft, baseline]);
  const trainingChangeCount = useMemo(
    () => countTrainingChanges(draft, baseline),
    [draft, baseline],
  );
  const progressionChangeCount = Math.max(0, changeCount - skillChangeCount - trainingChangeCount);

  const handleDraftChange = useCallback(
    (updater: (prev: ProgressionBalanceConfig) => ProgressionBalanceConfig) => {
      setNotice(null);
      setDraft(updater);
    },
    [],
  );

  const updateStatPointGain = <K extends keyof StatPointGains>(
    key: K,
    raw: string,
    max: number,
  ) => {
    setNotice(null);
    setDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.statPointGains[key] = parseFinite(raw, prev.statPointGains[key], 0, max, false);
      return next;
    });
  };
  const dashboard = useMemo(() => computeEarlyBalanceDashboard(draft), [draft]);
  const progressionRows = useMemo(
    () => computeRaceProgressionTable(draft, selectedRace),
    [draft, selectedRace],
  );

  const filteredRows = useMemo(() => {
    if (rangeFilter === "1-10") return progressionRows.filter((r) => r.level <= 10);
    if (rangeFilter === "11-30")
      return progressionRows.filter((r) => r.level >= 11 && r.level <= 30);
    if (rangeFilter === "31-50") return progressionRows.filter((r) => r.level >= 31);
    return progressionRows;
  }, [progressionRows, rangeFilter]);

  const xpChartData = useMemo(
    () =>
      dashboard.levels.map((row) => ({
        name: row.transitionLabel,
        Wymagane: row.xpRequired,
        Legendy:
          questScope === "prologue" ? row.byRace.legend.prologueXp : row.byRace.legend.questXp,
        Planetarianie:
          questScope === "prologue"
            ? row.byRace.planetary.prologueXp
            : row.byRace.planetary.questXp,
        Mędrcy: questScope === "prologue" ? row.byRace.sage.prologueXp : row.byRace.sage.questXp,
        Androidy:
          questScope === "prologue" ? row.byRace.android.prologueXp : row.byRace.android.questXp,
      })),
    [dashboard, questScope],
  );

  const goldChartData = useMemo(
    () =>
      dashboard.levels.map((row) => ({
        name: row.label,
        Legendy:
          questScope === "prologue" ? row.byRace.legend.prologueGold : row.byRace.legend.questGold,
        Planetarianie:
          questScope === "prologue"
            ? row.byRace.planetary.prologueGold
            : row.byRace.planetary.questGold,
        Mędrcy:
          questScope === "prologue" ? row.byRace.sage.prologueGold : row.byRace.sage.questGold,
        Androidy:
          questScope === "prologue"
            ? row.byRace.android.prologueGold
            : row.byRace.android.questGold,
      })),
    [dashboard, questScope],
  );

  const updateXpLevel = (levelIndex: number, raw: string) => {
    setNotice(null);
    setDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.xpByLevel[levelIndex] = parseFinite(
        raw,
        prev.xpByLevel[levelIndex]!,
        10,
        5_000_000,
        true,
      );
      return next;
    });
  };

  const updateEarlyQuestScale = (
    race: ProgressionRace,
    field: "xpScalePct" | "goldScalePct",
    raw: string,
  ) => {
    setNotice(null);
    setDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.earlyQuests[race][field] = parseFinite(
        raw,
        prev.earlyQuests[race][field],
        10,
        500,
        true,
      );
      return next;
    });
  };

  const updateRaceBase = <K extends keyof RaceProgressionSpec["base"]>(
    race: ProgressionRace,
    key: K,
    raw: string,
    min: number,
    max: number,
  ) => {
    setNotice(null);
    setDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.races[race].base[key] = parseFinite(raw, prev.races[race].base[key], min, max, false);
      return next;
    });
  };

  const updateRacePerLevel = <K extends keyof RaceProgressionSpec["perLevel"]>(
    race: ProgressionRace,
    key: K,
    raw: string,
    min: number,
    max: number,
    integer = false,
  ) => {
    setNotice(null);
    setDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.races[race].perLevel[key] = parseFinite(
        raw,
        prev.races[race].perLevel[key],
        min,
        max,
        integer,
      );
      return next;
    });
  };

  const handleScaleXpFromLv3 = (deltaPct: number) => {
    setNotice(null);
    setDraft((prev) => scaleXpCurveFromLevel(prev, 3, deltaPct));
  };

  const handleDeploy = async () => {
    if (!isAdmin) return;
    setSaving(true);
    setNotice(null);
    setError(null);
    try {
      const saved = await godotSaveProgression(draft);
      setBaseline(cloneProgressionBalance(saved.config));
      setDraft(cloneProgressionBalance(saved.config));
      setRevision(saved.revision);
      setUpdatedAt(saved.updatedAt);
      setServerConnected(true);
      setNotice(
        `Wdrożono na żywo (rewizja #${saved.revision}) — nowy balans PD, statystyk, drzewek umiejętności (4 rasy) i treningu miejskiego obowiązuje natychmiast na serwerze.`,
      );
    } catch (e) {
      setError(
        e instanceof Error
          ? `Nie udało się wdrożyć balansu: ${e.message}`
          : "Nie udało się wdrożyć balansu na serwer.",
      );
    } finally {
      setSaving(false);
    }
  };

  const handleResetDefaults = async () => {
    setSaving(true);
    setNotice(null);
    setError(null);
    try {
      if (isAdmin && serverConnected) {
        const saved = await godotResetProgression();
        setBaseline(cloneProgressionBalance(saved.config));
        setDraft(cloneProgressionBalance(saved.config));
        setRevision(saved.revision);
        setUpdatedAt(saved.updatedAt);
        setNotice(
          `Przywrócono i wdrożono kanoniczny balans domyślny (rewizja #${saved.revision}).`,
        );
      } else {
        const def = createDefaultProgressionBalance();
        setDraft(def);
        setNotice("Przywrócono domyślne wartości w szkicu kalkulatora.");
      }
    } catch (e) {
      setError(
        e instanceof Error
          ? `Błąd przywracania domyślnych: ${e.message}`
          : "Nie udało się przywrócić domyślnych wartości.",
      );
    } finally {
      setSaving(false);
    }
  };

  const activeRaceSpec = draft.races[selectedRace];
  const activeRaceMeta = PROGRESSION_RACE_META[selectedRace];
  const lv50Row = progressionRows[progressionRows.length - 1]!;

  return (
    <div className="space-y-5" data-testid="admin-progression-dashboard">
      {/* Top Deployment Header */}
      <section className="ki-admin-panel">
        <div className="flex flex-wrap items-start justify-between gap-4 border-b border-sky-400/20 pb-4">
          <div className="space-y-1">
            <div className="flex items-center gap-2 text-amber-300">
              <TrendingUp className="h-5 w-5 shrink-0" aria-hidden="true" />
              <h2 className="m-0 text-xl font-bold tracking-tight text-amber-200">
                Balans i Progres — Poziomy 1–50, Drzewka Umiejętności i Trening
              </h2>
            </div>
            <p className="m-0 text-sm text-slate-300">
              Pełna edycja na żywo: progi PD i statystyki Poz. 1–50, wszystkie 4 drzewka
              umiejętności rasowych (116 węzłów + skalowanie punktów) oraz system treningu
              miejskiego.
            </p>
            <div className="flex flex-wrap items-center gap-4 pt-1 font-mono text-xs tabular-nums text-slate-400">
              <span>
                Rewizja live: <strong className="text-slate-100">#{revision}</strong>
              </span>
              <span>
                Ostatnie wdrożenie: <strong className="text-slate-100">{fmtWhen(updatedAt)}</strong>
              </span>
              <span className={changeCount > 0 ? "text-amber-300" : "text-emerald-400"}>
                {changeCount > 0
                  ? `Niezapisane zmiany w szkicu: ${changeCount}`
                  : "Szkic zgodny z aktywnym balansem"}
              </span>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            {changeCount > 0 && (
              <button
                type="button"
                onClick={() => {
                  setDraft(cloneProgressionBalance(baseline));
                  setNotice(null);
                }}
                disabled={saving}
                className="whitespace-nowrap shrink-0"
              >
                Cofnij szkic
              </button>
            )}
            <button
              type="button"
              onClick={() => void handleResetDefaults()}
              disabled={saving || (!isAdmin && serverConnected)}
              className="whitespace-nowrap shrink-0"
            >
              <RotateCcw className="h-4 w-4" aria-hidden="true" />
              Przywróć domyślne
            </button>
            <button
              type="button"
              onClick={() => void handleDeploy()}
              disabled={!isAdmin || saving || loading}
              className="ki-account-primary whitespace-nowrap shrink-0"
            >
              <Save className="h-4 w-4" aria-hidden="true" />
              {saving ? "Wdrażanie…" : "Zatwierdź i wdróż balans"}
            </button>
          </div>
        </div>

        {/* 3-Tab Sub-Navigation */}
        <div
          className="mt-4 grid grid-cols-1 gap-2 sm:grid-cols-3"
          role="tablist"
          aria-label="Sekcje Balansu i Progresu"
        >
          <button
            type="button"
            role="tab"
            aria-selected={subTab === "progression"}
            onClick={() => setSubTab("progression")}
            className={`flex items-center justify-between rounded-xl border px-3.5 py-2.5 text-left transition ${
              subTab === "progression"
                ? "border-amber-400 bg-amber-500/20 font-bold text-amber-100"
                : "border-slate-700/80 bg-slate-950/60 text-slate-300 hover:border-slate-500"
            }`}
          >
            <span className="flex items-center gap-2 text-xs sm:text-sm">
              <TrendingUp className="h-4 w-4 shrink-0 text-amber-300" aria-hidden="true" />
              Progresja 1–50 i Statystyki
            </span>
            {progressionChangeCount > 0 && (
              <span className="rounded-full bg-amber-500/30 px-2 py-0.5 font-mono text-[10px] font-bold text-amber-200">
                {progressionChangeCount} zm.
              </span>
            )}
          </button>

          <button
            type="button"
            role="tab"
            aria-selected={subTab === "skills"}
            onClick={() => setSubTab("skills")}
            className={`flex items-center justify-between rounded-xl border px-3.5 py-2.5 text-left transition ${
              subTab === "skills"
                ? "border-amber-400 bg-amber-500/20 font-bold text-amber-100"
                : "border-slate-700/80 bg-slate-950/60 text-slate-300 hover:border-slate-500"
            }`}
          >
            <span className="flex items-center gap-2 text-xs sm:text-sm">
              <GitBranch className="h-4 w-4 shrink-0 text-sky-300" aria-hidden="true" />
              Drzewka Umiejętności (4 Rasy · 116)
            </span>
            {skillChangeCount > 0 && (
              <span className="rounded-full bg-amber-500/30 px-2 py-0.5 font-mono text-[10px] font-bold text-amber-200">
                {skillChangeCount} zm.
              </span>
            )}
          </button>

          <button
            type="button"
            role="tab"
            aria-selected={subTab === "training"}
            onClick={() => setSubTab("training")}
            className={`flex items-center justify-between rounded-xl border px-3.5 py-2.5 text-left transition ${
              subTab === "training"
                ? "border-amber-400 bg-amber-500/20 font-bold text-amber-100"
                : "border-slate-700/80 bg-slate-950/60 text-slate-300 hover:border-slate-500"
            }`}
          >
            <span className="flex items-center gap-2 text-xs sm:text-sm">
              <Dumbbell className="h-4 w-4 shrink-0 text-emerald-300" aria-hidden="true" />
              System Treningowy (Arena i Sala)
            </span>
            {trainingChangeCount > 0 && (
              <span className="rounded-full bg-amber-500/30 px-2 py-0.5 font-mono text-[10px] font-bold text-amber-200">
                {trainingChangeCount} zm.
              </span>
            )}
          </button>
        </div>

        {notice && (
          <div className="ki-account-ok mt-3 flex items-center gap-2 text-sm" role="status">
            <CheckCircle2 className="h-4 w-4 shrink-0" aria-hidden="true" />
            <span>{notice}</span>
          </div>
        )}
        {error && (
          <div className="ki-account-error mt-3 flex items-center gap-2 text-sm" role="alert">
            <AlertTriangle className="h-4 w-4 shrink-0" aria-hidden="true" />
            <span>{error}</span>
          </div>
        )}
        {!isAdmin && (
          <p className="mt-3 text-xs text-amber-300">
            Rola GM ma tryb podglądu i symulacji kalkulatora. Wdrożenie zmian na serwer wymaga roli
            administratora.
          </p>
        )}

        {/* Quick Global Balance Toolbar + Stat Point Gains (shown on Progression tab) */}
        {subTab === "progression" && (
          <div className="mt-4 space-y-3">
            <div className="flex flex-wrap items-end justify-between gap-4 rounded-xl border border-slate-700/70 bg-slate-950/60 p-3">
              <div className="flex flex-wrap items-center gap-2">
                <span className="flex items-center gap-1.5 text-xs font-semibold uppercase tracking-wider text-slate-300">
                  <SlidersHorizontal className="h-3.5 w-3.5 text-sky-400" aria-hidden="true" />
                  Szybka korekta krzywej PD (od Poz. 3):
                </span>
                {([-20, 20, 50, 100] as const).map((pct) => (
                  <button
                    key={pct}
                    type="button"
                    onClick={() => handleScaleXpFromLv3(pct)}
                    className="min-h-0 px-2.5 py-1.5 font-mono text-xs tabular-nums"
                  >
                    {pct > 0 ? `+${pct}%` : `${pct}%`}
                  </button>
                ))}
              </div>

              <div className="flex flex-wrap items-center gap-3">
                <label className="m-0 flex items-center gap-2 text-xs text-slate-300">
                  <span>Startowe pkt stat.:</span>
                  <input
                    type="number"
                    min={0}
                    max={100}
                    aria-label="Startowe punkty statystyk"
                    value={draft.startingFreeStatPoints}
                    onChange={(e) =>
                      setDraft((prev) => ({
                        ...cloneProgressionBalance(prev),
                        startingFreeStatPoints: parseFinite(
                          e.target.value,
                          prev.startingFreeStatPoints,
                          0,
                          100,
                          true,
                        ),
                      }))
                    }
                    className="w-20 px-2 py-1 font-mono text-right text-xs tabular-nums"
                  />
                </label>
                <label className="m-0 flex items-center gap-2 text-xs text-slate-300">
                  <span>Startowe pkt tal.:</span>
                  <input
                    type="number"
                    min={0}
                    max={50}
                    aria-label="Startowe punkty talentów"
                    value={draft.startingSkillPoints}
                    onChange={(e) =>
                      setDraft((prev) => ({
                        ...cloneProgressionBalance(prev),
                        startingSkillPoints: parseFinite(
                          e.target.value,
                          prev.startingSkillPoints,
                          0,
                          50,
                          true,
                        ),
                      }))
                    }
                    className="w-20 px-2 py-1 font-mono text-right text-xs tabular-nums"
                  />
                </label>
              </div>
            </div>

            {/* Editable Value of 1 Free Stat Point */}
            <div className="rounded-xl border border-slate-700/70 bg-slate-950/60 p-3">
              <div className="mb-2 text-[11px] font-semibold uppercase tracking-wider text-amber-200">
                Wartość 1 Wolnego Punktu Statystyk (Karta Postaci [I]) — co daje każdy dodany punkt
              </div>
              <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-3 lg:grid-cols-6">
                {(
                  [
                    ["hp", "+HP / pkt", 500, 1],
                    ["ki", "+KI / pkt", 500, 1],
                    ["atk", "+ATK / pkt", 200, 0.5],
                    ["def", "+DEF / pkt", 200, 0.5],
                    ["spd", "+SPD / pkt", 200, 1],
                    ["crit", "+KRYT (%) / pkt", 25, 0.25],
                  ] as const
                ).map(([key, label, max, step]) => (
                  <label key={key} className="m-0 text-xs text-slate-300">
                    <span>{label}</span>
                    <input
                      type="number"
                      min={0}
                      max={max}
                      step={step}
                      aria-label={`Wartość jednego punktu statystyk: ${label}`}
                      value={draft.statPointGains[key]}
                      onChange={(e) => updateStatPointGain(key, e.target.value, max)}
                      className="mt-1 w-full px-2 py-1 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                ))}
              </div>
            </div>
          </div>
        )}
      </section>

      {subTab === "skills" && (
        <AdminSkillTreeEditor draft={draft} baseline={baseline} onChangeDraft={handleDraftChange} />
      )}

      {subTab === "training" && (
        <AdminTrainingEditor draft={draft} baseline={baseline} onChangeDraft={handleDraftChange} />
      )}

      {subTab === "progression" && (
        <>
          {/* SECTION 1: Visual Data Dashboard (Levels 1–5 XP & Gold Comparison) */}
          <section className="ki-admin-panel space-y-5">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <h3 className="m-0 text-lg font-bold text-amber-200">
                  Dashboard Balansu Startowego (Poziomy 1–5) — Porównanie 4 Ras
                </h3>
                <p className="m-0 mt-1 text-xs text-slate-400">
                  Wykresy i podsumowania aktualizują się na żywo po zmianie wymagań PD lub mnożników
                  procentowych zadań poniżej.
                </p>
              </div>
              <div className="flex items-center gap-1.5" role="group" aria-label="Zakres zadań">
                <button
                  type="button"
                  aria-pressed={questScope === "all"}
                  onClick={() => setQuestScope("all")}
                  className={
                    questScope === "all"
                      ? "border-amber-400 bg-amber-500/20 text-amber-100"
                      : "text-slate-300"
                  }
                >
                  Wszystkie zadania (1–5)
                </button>
                <button
                  type="button"
                  aria-pressed={questScope === "prologue"}
                  onClick={() => setQuestScope("prologue")}
                  className={
                    questScope === "prologue"
                      ? "border-amber-400 bg-amber-500/20 text-amber-100"
                      : "text-slate-300"
                  }
                >
                  Tylko Prolog (O-01..O-06)
                </button>
              </div>
            </div>

            {/* 4-Race Live Comparison Summary Strip */}
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-4">
              {dashboard.raceSummaries.map((s) => {
                const shownXp = questScope === "prologue" ? s.prologueXp : s.totalQuestXpLv1to5;
                const shownGold =
                  questScope === "prologue" ? s.prologueGold : s.totalQuestGoldLv1to5;
                const shownCount =
                  questScope === "prologue" ? s.prologueQuestsCount : s.totalQuestsLv1to5;
                const coveragePct = s.xpToReachLv5 > 0 ? (shownXp / s.xpToReachLv5) * 100 : 0;

                return (
                  <div
                    key={s.race}
                    className="rounded-xl border border-slate-700/80 bg-slate-950/75 p-3.5"
                    style={{ borderTopWidth: 3, borderTopColor: s.accent }}
                  >
                    <div className="flex items-baseline justify-between gap-2">
                      <div>
                        <div className="text-sm font-bold text-slate-100">{s.name}</div>
                        <div className="text-xs text-slate-400">
                          {s.continentName} · {shownCount} zad.
                        </div>
                      </div>
                      <div className="text-right font-mono text-xs tabular-nums text-amber-300">
                        {fmtPct(coveragePct, 1)} PD
                      </div>
                    </div>

                    <dl className="mt-3 grid grid-cols-2 gap-x-3 gap-y-1.5 border-y border-slate-800 py-2.5 font-mono text-xs tabular-nums">
                      <div>
                        <dt className="text-[11px] text-slate-400">Wymagane PD (1→5)</dt>
                        <dd className="m-0 font-bold text-slate-100">
                          {fmtInt(s.xpToReachLv5)} PD
                        </dd>
                      </div>
                      <div>
                        <dt className="text-[11px] text-slate-400">PD z zadań</dt>
                        <dd className="m-0 font-bold text-sky-300">{fmtInt(shownXp)} PD</dd>
                      </div>
                      <div>
                        <dt className="text-[11px] text-slate-400">Złoto z zadań</dt>
                        <dd className="m-0 font-bold text-amber-300">{fmtInt(shownGold)} zł</dd>
                      </div>
                      <div>
                        <dt className="text-[11px] text-slate-400">Prolog (O-01..06)</dt>
                        <dd className="m-0 text-slate-200">
                          {fmtInt(s.prologueXp)} PD · {fmtInt(s.prologueGold)} zł
                        </dd>
                      </div>
                    </dl>

                    {/* Live % Multipliers for this Race's Lv.1-5 Quests */}
                    <div className="mt-2.5 grid grid-cols-2 gap-2">
                      <label className="m-0 text-[11px] text-slate-300">
                        <span>Skala PD (%)</span>
                        <input
                          type="number"
                          min={10}
                          max={500}
                          step={5}
                          aria-label={`${s.name} skala PD zadań w procentach`}
                          value={s.xpScalePct}
                          onChange={(e) =>
                            updateEarlyQuestScale(s.race, "xpScalePct", e.target.value)
                          }
                          className="mt-1 w-full px-2 py-1 font-mono text-right text-xs tabular-nums"
                        />
                      </label>
                      <label className="m-0 text-[11px] text-slate-300">
                        <span>Skala złota (%)</span>
                        <input
                          type="number"
                          min={10}
                          max={500}
                          step={5}
                          aria-label={`${s.name} skala złota zadań w procentach`}
                          value={s.goldScalePct}
                          onChange={(e) =>
                            updateEarlyQuestScale(s.race, "goldScalePct", e.target.value)
                          }
                          className="mt-1 w-full px-2 py-1 font-mono text-right text-xs tabular-nums"
                        />
                      </label>
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Two Side-by-Side Visual Charts */}
            <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
              <div className="rounded-xl border border-slate-700/75 bg-slate-950/70 p-4">
                <h4 className="m-0 mb-1 text-sm font-bold text-slate-100">
                  Wymagane PD vs PD z zadań (Poz. 1–5)
                </h4>
                <p className="m-0 mb-3 text-xs text-slate-400">
                  Złoty słupek to próg awansu na kolejny poziom; kolorowe słupki to suma PD z zadań
                  każdej rasy.
                </p>
                <div className="h-72 w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <BarChart data={xpChartData} margin={{ top: 8, right: 12, left: 0, bottom: 4 }}>
                      <CartesianGrid strokeDasharray="3 3" stroke="rgba(148,163,184,0.16)" />
                      <XAxis dataKey="name" stroke="#94a3b8" fontSize={12} />
                      <YAxis stroke="#94a3b8" fontSize={12} />
                      <Tooltip
                        contentStyle={{
                          backgroundColor: "#0b1526",
                          border: "1px solid rgba(56,189,248,0.4)",
                          borderRadius: 10,
                          color: "#f8fafc",
                          fontSize: 12,
                        }}
                      />
                      <Legend wrapperStyle={{ fontSize: 12 }} />
                      <Bar dataKey="Wymagane" fill="#fbbf24" radius={[4, 4, 0, 0]} />
                      <Bar
                        dataKey="Legendy"
                        fill={PROGRESSION_RACE_META.legend.accent}
                        radius={[4, 4, 0, 0]}
                      />
                      <Bar
                        dataKey="Planetarianie"
                        fill={PROGRESSION_RACE_META.planetary.accent}
                        radius={[4, 4, 0, 0]}
                      />
                      <Bar
                        dataKey="Mędrcy"
                        fill={PROGRESSION_RACE_META.sage.accent}
                        radius={[4, 4, 0, 0]}
                      />
                      <Bar
                        dataKey="Androidy"
                        fill={PROGRESSION_RACE_META.android.accent}
                        radius={[4, 4, 0, 0]}
                      />
                    </BarChart>
                  </ResponsiveContainer>
                </div>
              </div>

              <div className="rounded-xl border border-slate-700/75 bg-slate-950/70 p-4">
                <h4 className="m-0 mb-1 text-sm font-bold text-slate-100">
                  Nagrody Złota z zadań wg Rasy (Poz. 1–5)
                </h4>
                <p className="m-0 mb-3 text-xs text-slate-400">
                  Bezpośrednie porównanie przypływu złota na startowych poziomach między wszystkimi
                  4 kontynentami.
                </p>
                <div className="h-72 w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <BarChart
                      data={goldChartData}
                      margin={{ top: 8, right: 12, left: 0, bottom: 4 }}
                    >
                      <CartesianGrid strokeDasharray="3 3" stroke="rgba(148,163,184,0.16)" />
                      <XAxis dataKey="name" stroke="#94a3b8" fontSize={12} />
                      <YAxis stroke="#94a3b8" fontSize={12} />
                      <Tooltip
                        contentStyle={{
                          backgroundColor: "#0b1526",
                          border: "1px solid rgba(251,191,36,0.4)",
                          borderRadius: 10,
                          color: "#f8fafc",
                          fontSize: 12,
                        }}
                      />
                      <Legend wrapperStyle={{ fontSize: 12 }} />
                      <Bar
                        dataKey="Legendy"
                        fill={PROGRESSION_RACE_META.legend.accent}
                        radius={[4, 4, 0, 0]}
                      />
                      <Bar
                        dataKey="Planetarianie"
                        fill={PROGRESSION_RACE_META.planetary.accent}
                        radius={[4, 4, 0, 0]}
                      />
                      <Bar
                        dataKey="Mędrcy"
                        fill={PROGRESSION_RACE_META.sage.accent}
                        radius={[4, 4, 0, 0]}
                      />
                      <Bar
                        dataKey="Androidy"
                        fill={PROGRESSION_RACE_META.android.accent}
                        radius={[4, 4, 0, 0]}
                      />
                    </BarChart>
                  </ResponsiveContainer>
                </div>
              </div>
            </div>

            {/* Exact Lv.1–5 Comparison Matrix */}
            <div className="ki-table-scroll">
              <table className="ki-admin-table font-mono text-xs tabular-nums">
                <thead>
                  <tr>
                    <th>Poziom</th>
                    <th className="text-right">Wymagane PD</th>
                    {PROGRESSION_RACES.map((race) => (
                      <th key={race} className="text-right">
                        {PROGRESSION_RACE_META[race].name} (PD / Złoto)
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {dashboard.levels.map((row) => (
                    <tr key={row.level}>
                      <td className="font-semibold text-slate-100">{row.transitionLabel}</td>
                      <td className="text-right font-bold text-amber-300">
                        {fmtInt(row.xpRequired)} PD
                      </td>
                      {PROGRESSION_RACES.map((race) => {
                        const cell = row.byRace[race];
                        const xp = questScope === "prologue" ? cell.prologueXp : cell.questXp;
                        const gold = questScope === "prologue" ? cell.prologueGold : cell.questGold;
                        const pct = row.xpRequired > 0 ? (xp / row.xpRequired) * 100 : 0;
                        return (
                          <td key={race} className="text-right">
                            <span className="text-sky-300">{fmtInt(xp)} PD</span>{" "}
                            <span className="text-slate-400">({fmtPct(pct, 0)})</span>
                            <span className="mx-1.5 text-slate-600">·</span>
                            <span className="text-amber-200">{fmtInt(gold)} zł</span>
                          </td>
                        );
                      })}
                    </tr>
                  ))}
                  <tr className="bg-slate-900/90 font-bold">
                    <td className="text-amber-200">RAZEM (Poz. 1→5 / 1–5)</td>
                    <td className="text-right text-amber-300">
                      {fmtInt(dashboard.raceSummaries[0]!.xpToReachLv5)} PD
                    </td>
                    {dashboard.raceSummaries.map((s) => {
                      const xp = questScope === "prologue" ? s.prologueXp : s.totalQuestXpLv1to5;
                      const gold =
                        questScope === "prologue" ? s.prologueGold : s.totalQuestGoldLv1to5;
                      const pct = s.xpToReachLv5 > 0 ? (xp / s.xpToReachLv5) * 100 : 0;
                      return (
                        <td key={s.race} className="text-right">
                          <span className="text-sky-200">{fmtInt(xp)} PD</span>{" "}
                          <span className="text-slate-400">({fmtPct(pct, 1)})</span>
                          <span className="mx-1.5 text-slate-600">·</span>
                          <span className="text-amber-300">{fmtInt(gold)} zł</span>
                        </td>
                      );
                    })}
                  </tr>
                </tbody>
              </table>
            </div>
          </section>

          {/* SECTION 2: Full Editable Player Progression (Levels 1–50) */}
          <section className="ki-admin-panel space-y-4">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <h3 className="m-0 text-lg font-bold text-amber-200">
                  Pełny Edytowalny Przebieg Progresu Graczy (Poziomy 1–50)
                </h3>
                <p className="m-0 mt-1 text-xs text-slate-400">
                  Edytuj wartości bazowe, przyrosty na poziom (w tym statystyki procentowe w{" "}
                  <strong className="text-slate-200">%</strong>) oraz indywidualne progi PD każdego
                  poziomu — wszystkie 50 wierszy przeliczają się automatycznie.
                </p>
              </div>

              <div
                className="flex flex-wrap items-center gap-1.5"
                role="tablist"
                aria-label="Wybór rasy"
              >
                {PROGRESSION_RACES.map((race) => {
                  const meta = PROGRESSION_RACE_META[race];
                  const active = selectedRace === race;
                  return (
                    <button
                      key={race}
                      type="button"
                      role="tab"
                      aria-selected={active}
                      onClick={() => setSelectedRace(race)}
                      className={
                        active
                          ? "border-amber-400 bg-amber-500/25 font-bold text-amber-100"
                          : "text-slate-300"
                      }
                    >
                      {meta.name}
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Editable Base + Per-Level Growth Formula Panel for Selected Race */}
            <div
              className="rounded-xl border border-slate-700/80 bg-slate-950/75 p-4"
              style={{ borderLeftWidth: 4, borderLeftColor: activeRaceMeta.accent }}
            >
              <div className="mb-3 flex flex-wrap items-baseline justify-between gap-2">
                <div>
                  <span className="text-sm font-bold text-slate-100">
                    Parametry wzrostu: {activeRaceMeta.name} ({activeRaceMeta.continentName})
                  </span>
                  <span className="ml-2 text-xs text-slate-400">{activeRaceMeta.role}</span>
                </div>
                <div className="font-mono text-xs tabular-nums text-slate-300">
                  Poz. 50: <strong className="text-emerald-300">{fmtInt(lv50Row.hp)} HP</strong> ·{" "}
                  <strong className="text-sky-300">{fmtInt(lv50Row.ki)} KI</strong> ·{" "}
                  <strong className="text-orange-300">{fmtDec(lv50Row.attack, 1)} ATK</strong> ·{" "}
                  <strong className="text-slate-100">{fmtDec(lv50Row.defense, 1)} DEF</strong> ·{" "}
                  <strong className="text-cyan-300">
                    +{fmtDec(lv50Row.speedBonusPct, 1)}% SPD
                  </strong>{" "}
                  · <strong className="text-amber-300">{fmtDec(lv50Row.critPct, 2)}% KRYT</strong>
                </div>
              </div>

              {/* Row 1: Base Stats (Lv.1) */}
              <div className="mb-3">
                <div className="mb-1.5 text-[11px] font-semibold uppercase tracking-wider text-slate-400">
                  Statystyki bazowe (Poziom 1)
                </div>
                <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-4 lg:grid-cols-7">
                  <label className="m-0 text-xs text-slate-300">
                    <span>HP baz.</span>
                    <input
                      type="number"
                      min={10}
                      max={100000}
                      value={activeRaceSpec.base.hp}
                      onChange={(e) =>
                        updateRaceBase(selectedRace, "hp", e.target.value, 10, 100000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>KI baz.</span>
                    <input
                      type="number"
                      min={0}
                      max={100000}
                      value={activeRaceSpec.base.ki}
                      onChange={(e) =>
                        updateRaceBase(selectedRace, "ki", e.target.value, 0, 100000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>Atak baz.</span>
                    <input
                      type="number"
                      step={0.5}
                      min={1}
                      max={10000}
                      value={activeRaceSpec.base.attack}
                      onChange={(e) =>
                        updateRaceBase(selectedRace, "attack", e.target.value, 1, 10000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>Obrona baz.</span>
                    <input
                      type="number"
                      step={0.5}
                      min={0}
                      max={10000}
                      value={activeRaceSpec.base.defense}
                      onChange={(e) =>
                        updateRaceBase(selectedRace, "defense", e.target.value, 0, 10000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>Szybkość baz. (j/s)</span>
                    <input
                      type="number"
                      min={10}
                      max={2000}
                      value={activeRaceSpec.base.speed}
                      onChange={(e) =>
                        updateRaceBase(selectedRace, "speed", e.target.value, 10, 2000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>Regen KI (/s)</span>
                    <input
                      type="number"
                      step={0.1}
                      min={0}
                      max={1000}
                      value={activeRaceSpec.base.kiRegen}
                      onChange={(e) =>
                        updateRaceBase(selectedRace, "kiRegen", e.target.value, 0, 1000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-amber-200">
                    <span>Krytyk baz. (%)</span>
                    <input
                      type="number"
                      step={0.5}
                      min={0}
                      max={100}
                      value={activeRaceSpec.base.critPct}
                      onChange={(e) =>
                        updateRaceBase(selectedRace, "critPct", e.target.value, 0, 100)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                </div>
              </div>

              {/* Row 2: Per-Level Growth */}
              <div>
                <div className="mb-1.5 text-[11px] font-semibold uppercase tracking-wider text-slate-400">
                  Przyrost na każdy awans poziomu (statystyki procentowe w %)
                </div>
                <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-5 lg:grid-cols-10">
                  <label className="m-0 text-xs text-slate-300">
                    <span>+HP / poz.</span>
                    <input
                      type="number"
                      min={0}
                      max={5000}
                      value={activeRaceSpec.perLevel.hp}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "hp", e.target.value, 0, 5000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>+KI / poz.</span>
                    <input
                      type="number"
                      min={0}
                      max={5000}
                      value={activeRaceSpec.perLevel.ki}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "ki", e.target.value, 0, 5000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>+Atak / poz.</span>
                    <input
                      type="number"
                      step={0.2}
                      min={0}
                      max={1000}
                      value={activeRaceSpec.perLevel.attack}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "attack", e.target.value, 0, 1000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>+Obrona / poz.</span>
                    <input
                      type="number"
                      step={0.2}
                      min={0}
                      max={1000}
                      value={activeRaceSpec.perLevel.defense}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "defense", e.target.value, 0, 1000)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-cyan-200">
                    <span>+Szybkość (%)</span>
                    <input
                      type="number"
                      step={0.5}
                      min={0}
                      max={50}
                      aria-label="Przyrost szybkości ruchu na poziom w procentach"
                      value={activeRaceSpec.perLevel.speedBonusPct}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "speedBonusPct", e.target.value, 0, 50)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-cyan-200">
                    <span>Limit poz. SPD</span>
                    <input
                      type="number"
                      min={1}
                      max={50}
                      aria-label="Limit poziomu wzrostu szybkości"
                      value={activeRaceSpec.perLevel.speedCapLevel}
                      onChange={(e) =>
                        updateRacePerLevel(
                          selectedRace,
                          "speedCapLevel",
                          e.target.value,
                          1,
                          50,
                          true,
                        )
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>+Regen KI</span>
                    <input
                      type="number"
                      step={0.01}
                      min={0}
                      max={100}
                      value={activeRaceSpec.perLevel.kiRegen}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "kiRegen", e.target.value, 0, 100)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-amber-200">
                    <span>+Krytyk (%)</span>
                    <input
                      type="number"
                      step={0.05}
                      min={0}
                      max={20}
                      aria-label="Przyrost szansy krytycznej na poziom w procentach"
                      value={activeRaceSpec.perLevel.critPct}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "critPct", e.target.value, 0, 20)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>+Pkt Stat.</span>
                    <input
                      type="number"
                      min={0}
                      max={50}
                      value={activeRaceSpec.perLevel.freeStatPoints}
                      onChange={(e) =>
                        updateRacePerLevel(
                          selectedRace,
                          "freeStatPoints",
                          e.target.value,
                          0,
                          50,
                          true,
                        )
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                  <label className="m-0 text-xs text-slate-300">
                    <span>+Pkt Tal.</span>
                    <input
                      type="number"
                      min={0}
                      max={20}
                      value={activeRaceSpec.perLevel.skillPoints}
                      onChange={(e) =>
                        updateRacePerLevel(selectedRace, "skillPoints", e.target.value, 0, 20, true)
                      }
                      className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                    />
                  </label>
                </div>
              </div>
            </div>

            {/* Range Filter Bar */}
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div
                className="flex flex-wrap items-center gap-1.5"
                role="group"
                aria-label="Zakres poziomów"
              >
                {(
                  [
                    ["all", "Wszystkie (1–50)"],
                    ["1-10", "Start (1–10)"],
                    ["11-30", "Środek (11–30)"],
                    ["31-50", "Endgame (31–50)"],
                  ] as const
                ).map(([id, label]) => (
                  <button
                    key={id}
                    type="button"
                    aria-pressed={rangeFilter === id}
                    onClick={() => setRangeFilter(id)}
                    className={
                      rangeFilter === id
                        ? "border-sky-400 bg-sky-500/20 text-sky-100"
                        : "text-slate-300"
                    }
                  >
                    {label}
                  </button>
                ))}
              </div>
              <span className="font-mono text-xs tabular-nums text-slate-400">
                Wyświetlono wierszy: {filteredRows.length} / 50
              </span>
            </div>

            {/* Full 50-Level Scrollable Progression Table */}
            <div className="ki-table-scroll max-h-[620px] overflow-y-auto rounded-xl border border-slate-700/75">
              <table className="ki-admin-table font-mono text-xs tabular-nums">
                <thead>
                  <tr>
                    <th>Poziom</th>
                    <th className="text-right">PD do awansu</th>
                    <th className="text-right">Suma PD</th>
                    <th className="text-right">HP</th>
                    <th className="text-right">KI</th>
                    <th className="text-right">Atak</th>
                    <th className="text-right">Obrona</th>
                    <th className="text-right">Szybkość (%)</th>
                    <th className="text-right">Krytyk (%)</th>
                    <th className="text-right">Regen KI</th>
                    <th className="text-right">Pkt Stat.</th>
                    <th className="text-right">Pkt Tal.</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredRows.map((row) => {
                    const xpChanged =
                      draft.xpByLevel[row.level - 1] !== baseline.xpByLevel[row.level - 1];
                    return (
                      <tr
                        key={row.level}
                        className={
                          row.level <= 5
                            ? "bg-amber-500/[0.04] hover:bg-sky-500/10"
                            : "hover:bg-sky-500/10"
                        }
                      >
                        <td className="whitespace-nowrap font-semibold text-slate-100">
                          {row.transitionLabel}
                        </td>
                        <td className="text-right">
                          <input
                            type="number"
                            min={10}
                            max={5000000}
                            step={10}
                            aria-label={`Wymagane PD dla ${row.transitionLabel}`}
                            value={row.xpNeeded}
                            onChange={(e) => updateXpLevel(row.level - 1, e.target.value)}
                            className={`w-28 px-2 py-1 text-right font-mono text-xs tabular-nums ${
                              xpChanged ? "border-amber-400 text-amber-200" : ""
                            }`}
                          />
                        </td>
                        <td className="text-right text-slate-300">
                          {fmtInt(row.cumulativeXpToReach)}
                        </td>
                        <td className="text-right text-emerald-300">
                          {fmtInt(row.hp)}
                          {row.hpDelta > 0 && (
                            <span className="ml-1 text-[10px] text-slate-500">+{row.hpDelta}</span>
                          )}
                        </td>
                        <td className="text-right text-sky-300">
                          {fmtInt(row.ki)}
                          {row.kiDelta > 0 && (
                            <span className="ml-1 text-[10px] text-slate-500">+{row.kiDelta}</span>
                          )}
                        </td>
                        <td className="text-right text-orange-300">
                          {fmtDec(row.attack, 1)}
                          {row.attackDelta > 0 && (
                            <span className="ml-1 text-[10px] text-slate-500">
                              +{row.attackDelta}
                            </span>
                          )}
                        </td>
                        <td className="text-right text-slate-200">
                          {fmtDec(row.defense, 1)}
                          {row.defenseDelta > 0 && (
                            <span className="ml-1 text-[10px] text-slate-500">
                              +{row.defenseDelta}
                            </span>
                          )}
                        </td>
                        <td className="whitespace-nowrap text-right text-cyan-300">
                          +{fmtDec(row.speedBonusPct, 1)}%{" "}
                          <span className="text-[10px] text-slate-400">
                            ({row.speedEffective} j/s)
                          </span>
                        </td>
                        <td className="whitespace-nowrap text-right text-amber-300">
                          {fmtDec(row.critPct, 2)}%
                          {row.critDeltaPct > 0 && (
                            <span className="ml-1 text-[10px] text-slate-500">
                              +{fmtDec(row.critDeltaPct, 2)}%
                            </span>
                          )}
                        </td>
                        <td className="text-right text-indigo-300">{fmtDec(row.kiRegen, 2)}/s</td>
                        <td className="text-right text-slate-200">{row.freeStatPointsTotal}</td>
                        <td className="text-right text-amber-200">{row.skillPointsTotal}</td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </section>
        </>
      )}
    </div>
  );
}

export default AdminProgressionBalance;
