import { useMemo } from "react";
import { CheckCircle2, Clock, Dumbbell, RotateCcw, Sparkles, Trophy } from "lucide-react";
import {
  cloneProgressionBalance,
  computeTrainingSessionPreview,
  createDefaultTrainingBalance,
  type ProgressionBalanceConfig,
  type TrainingBalance,
  type TrainingMasteryTier,
} from "@/game/progressionBalance";

function parseNum(raw: string, fallback: number, min: number, max: number, integer = false) {
  const cleaned = raw.replace(",", ".").trim();
  if (!cleaned) return fallback;
  const n = Number(cleaned);
  if (!Number.isFinite(n)) return fallback;
  const clamped = Math.max(min, Math.min(max, n));
  return integer ? Math.round(clamped) : Math.round(clamped * 100) / 100;
}

function fmtDuration(totalSec: number): string {
  if (totalSec <= 0) return "0 s";
  if (totalSec < 60) return `${totalSec} s`;
  const m = Math.floor(totalSec / 60);
  const s = totalSec % 60;
  return s > 0 ? `${m} min ${s} s` : `${m} min`;
}

type Props = {
  draft: ProgressionBalanceConfig;
  baseline: ProgressionBalanceConfig;
  onChangeDraft: (updater: (prev: ProgressionBalanceConfig) => ProgressionBalanceConfig) => void;
};

export function AdminTrainingEditor({ draft, baseline, onChangeDraft }: Props) {
  const tr = draft.training;
  const baseTr = baseline.training;

  const previewRows = useMemo(() => computeTrainingSessionPreview(tr, 20), [tr]);

  const updateTraining = (patchFn: (cur: TrainingBalance) => TrainingBalance) => {
    onChangeDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.training = patchFn(next.training);
      return next;
    });
  };

  const updateMasteryTier = (
    index: number,
    patchFn: (cur: TrainingMasteryTier) => TrainingMasteryTier,
  ) => {
    updateTraining((cur) => ({
      ...cur,
      masteryTiers: cur.masteryTiers.map((tier, i) => (i === index ? patchFn(tier) : tier)),
    }));
  };

  const resetTraining = () => {
    onChangeDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.training = createDefaultTrainingBalance();
      return next;
    });
  };

  const capLv1 = tr.capBase;
  const capLv10 = tr.capBase + 9 * tr.capPerLevel;
  const capLv50 = tr.capBase + 49 * tr.capPerLevel;

  return (
    <div className="space-y-5" data-testid="admin-training-editor">
      {/* Status Banner confirming live implementation */}
      <section className="ki-admin-panel space-y-4">
        <div className="flex flex-wrap items-start justify-between gap-3 border-b border-sky-400/20 pb-3">
          <div>
            <div className="flex items-center gap-2 text-emerald-300">
              <Dumbbell className="h-5 w-5 shrink-0" aria-hidden="true" />
              <h3 className="m-0 text-lg font-bold text-amber-200">
                System Treningu Miejskiego (Arena + Sala / Sanktuarium)
              </h3>
            </div>
            <p className="m-0 mt-1 text-xs text-slate-300">
              System treningowy jest{" "}
              <strong className="text-emerald-300">wdrożony i aktywny</strong> w grze (autorytatywna
              akcja serwera <code>city_train</code> + interaktywny Trening Skupienia 3-uderzeniowy w
              Arenie i Sali/Sanktuarium stolicy). Wszystkie parametry poniżej działają natychmiast
              po wdrożeniu.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <label className="m-0 flex cursor-pointer items-center gap-2 rounded-lg border border-slate-700 bg-slate-950/70 px-3 py-1.5 text-xs font-semibold text-slate-100">
              <input
                type="checkbox"
                checked={tr.enabled}
                onChange={(e) => updateTraining((cur) => ({ ...cur, enabled: e.target.checked }))}
              />
              <span className={tr.enabled ? "text-emerald-300" : "text-rose-300"}>
                {tr.enabled ? "Trening WŁĄCZONY" : "Trening WYŁĄCZONY"}
              </span>
            </label>
            <button type="button" onClick={resetTraining} className="min-h-0 px-2.5 py-1.5 text-xs">
              <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
              Przywróć domyślny trening
            </button>
          </div>
        </div>

        {/* Core Timing, Cooldown, Costs & Caps */}
        <div>
          <div className="mb-2 flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-wider text-sky-300">
            <Clock className="h-3.5 w-3.5" aria-hidden="true" />
            Czas między sesjami (Cooldown), Koszty w Złocie i Limity Poziomowe
          </div>
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-4 lg:grid-cols-8">
            <label className="m-0 text-xs text-amber-200">
              <span>Co ile sekund trening</span>
              <input
                type="number"
                min={0}
                max={3600}
                aria-label="Cooldown między sesjami treningowymi w sekundach"
                value={tr.cooldownSec}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    cooldownSec: parseNum(e.target.value, cur.cooldownSec, 0, 3600, true),
                  }))
                }
                className={`mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums ${
                  tr.cooldownSec !== baseTr.cooldownSec ? "border-amber-400 text-amber-200" : ""
                }`}
              />
            </label>
            <label className="m-0 text-xs text-slate-300">
              <span>PD za sesję (0 = brak)</span>
              <input
                type="number"
                min={0}
                max={5000}
                aria-label="PD za sesję treningową"
                value={tr.grantsXp}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    grantsXp: parseNum(e.target.value, cur.grantsXp, 0, 5000, true),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-emerald-200">
              <span>Darmowe sesje / stat.</span>
              <input
                type="number"
                min={0}
                max={50}
                aria-label="Liczba darmowych sesji treningowych na statystykę"
                value={tr.freeSessionsPerStat}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    freeSessionsPerStat: parseNum(
                      e.target.value,
                      cur.freeSessionsPerStat,
                      0,
                      50,
                      true,
                    ),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-amber-200">
              <span>1. płatna sesja (zł)</span>
              <input
                type="number"
                min={0}
                max={50000}
                step={5}
                aria-label="Koszt pierwszej płatnej sesji treningowej w złocie"
                value={tr.baseGoldCost}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    baseGoldCost: parseNum(e.target.value, cur.baseGoldCost, 0, 50000, true),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-amber-200">
              <span>Krok kosztu (+zł)</span>
              <input
                type="number"
                min={0}
                max={10000}
                step={5}
                aria-label="Wzrost kosztu na kolejną płatną sesję treningową"
                value={tr.goldCostStep}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    goldCostStep: parseNum(e.target.value, cur.goldCostStep, 0, 10000, true),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-sky-200">
              <span>Limit Poz. 1 (baz.)</span>
              <input
                type="number"
                min={1}
                max={100}
                aria-label="Limit sesji treningowych na statystykę na poziomie 1"
                value={tr.capBase}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    capBase: parseNum(e.target.value, cur.capBase, 1, 100, true),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-sky-200">
              <span>+Limit / poziom</span>
              <input
                type="number"
                min={0}
                max={20}
                aria-label="Dodatkowy limit sesji treningowych za każdy poziom postaci"
                value={tr.capPerLevel}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    capPerLevel: parseNum(e.target.value, cur.capPerLevel, 0, 20, true),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-emerald-200">
              <span>Perf. seria +HP/KI%</span>
              <input
                type="number"
                min={0}
                max={100}
                step={5}
                aria-label="Bonus odnowy HP i KI za perfekcyjną serię treningu"
                value={tr.perfectDrillHealPct}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    perfectDrillHealPct: parseNum(e.target.value, cur.perfectDrillHealPct, 0, 100),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
          </div>

          <div className="mt-3 flex flex-wrap items-center gap-4 rounded-lg border border-slate-700/70 bg-slate-950/60 px-3 py-2 font-mono text-xs tabular-nums text-slate-300">
            <span>
              Częstotliwość: <strong className="text-amber-300">co {tr.cooldownSec} s</strong>
            </span>
            <span>
              Limity na statystykę: Poz.1 = <strong className="text-sky-300">{capLv1}</strong> ·
              Poz.10 = <strong className="text-sky-300">{capLv10}</strong> · Poz.50 ={" "}
              <strong className="text-sky-300">{capLv50}</strong>
            </span>
            <span>
              Darmowe sesje:{" "}
              <strong className="text-emerald-300">1..{tr.freeSessionsPerStat}</strong> · Płatne od{" "}
              {tr.freeSessionsPerStat + 1}. ({tr.baseGoldCost} zł, +{tr.goldCostStep} zł/sesję)
            </span>
          </div>
        </div>
      </section>

      {/* Per-Session Stat Gains (6 Disciplines) */}
      <section className="ki-admin-panel space-y-3">
        <div className="flex items-center gap-2 text-emerald-300">
          <CheckCircle2 className="h-4 w-4 shrink-0" aria-hidden="true" />
          <h3 className="m-0 text-base font-bold text-amber-200">
            Co Daje 1 Sesja Treningowa (Stały Przyrost Statystyk — 6 Dyscyplin)
          </h3>
        </div>
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">
          <div className="rounded-xl border border-emerald-500/30 bg-slate-950/70 p-3">
            <div className="flex items-baseline justify-between">
              <span className="text-xs font-bold text-emerald-300">Żywotność (HP)</span>
              <span className="font-mono text-[10px] text-slate-400">Arena Stolicy</span>
            </div>
            <label className="m-0 mt-2 block text-xs text-slate-300">
              <span>+HP za 1 sesję</span>
              <input
                type="number"
                min={0}
                max={1000}
                step={1}
                aria-label="Przyrost HP za jedną sesję treningową"
                value={tr.perSession.hp}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    perSession: {
                      ...cur.perSession,
                      hp: parseNum(e.target.value, cur.perSession.hp, 0, 1000),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <div className="mt-1.5 font-mono text-[11px] text-slate-400">
              Po 10 sesjach:{" "}
              <strong className="text-emerald-300">+{Math.round(tr.perSession.hp * 10)} HP</strong>
            </div>
          </div>

          <div className="rounded-xl border border-sky-500/30 bg-slate-950/70 p-3">
            <div className="flex items-baseline justify-between">
              <span className="text-xs font-bold text-sky-300">Energia KI + Regen KI</span>
              <span className="font-mono text-[10px] text-slate-400">Sala / Sanktuarium</span>
            </div>
            <div className="mt-2 grid grid-cols-2 gap-2">
              <label className="m-0 text-xs text-slate-300">
                <span>+KI / sesję</span>
                <input
                  type="number"
                  min={0}
                  max={1000}
                  step={1}
                  aria-label="Przyrost KI za jedną sesję treningową"
                  value={tr.perSession.ki}
                  onChange={(e) =>
                    updateTraining((cur) => ({
                      ...cur,
                      perSession: {
                        ...cur.perSession,
                        ki: parseNum(e.target.value, cur.perSession.ki, 0, 1000),
                      },
                    }))
                  }
                  className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                />
              </label>
              <label className="m-0 text-xs text-slate-300">
                <span>+KI/s / sesję</span>
                <input
                  type="number"
                  min={0}
                  max={20}
                  step={0.01}
                  aria-label="Przyrost regeneracji KI za jedną sesję treningową"
                  value={tr.perSession.kiRegen}
                  onChange={(e) =>
                    updateTraining((cur) => ({
                      ...cur,
                      perSession: {
                        ...cur.perSession,
                        kiRegen: parseNum(e.target.value, cur.perSession.kiRegen, 0, 20),
                      },
                    }))
                  }
                  className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                />
              </label>
            </div>
            <div className="mt-1.5 font-mono text-[11px] text-slate-400">
              Po 10 sesjach:{" "}
              <strong className="text-sky-300">
                +{Math.round(tr.perSession.ki * 10)} KI · +
                {Math.round(tr.perSession.kiRegen * 1000) / 100} KI/s
              </strong>
            </div>
          </div>

          <div className="rounded-xl border border-orange-500/30 bg-slate-950/70 p-3">
            <div className="flex items-baseline justify-between">
              <span className="text-xs font-bold text-orange-300">Siła Ataku (ATK)</span>
              <span className="font-mono text-[10px] text-slate-400">Arena Stolicy</span>
            </div>
            <label className="m-0 mt-2 block text-xs text-slate-300">
              <span>+ATK za 1 sesję</span>
              <input
                type="number"
                min={0}
                max={200}
                step={0.5}
                aria-label="Przyrost Ataku za jedną sesję treningową"
                value={tr.perSession.atk}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    perSession: {
                      ...cur.perSession,
                      atk: parseNum(e.target.value, cur.perSession.atk, 0, 200),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <div className="mt-1.5 font-mono text-[11px] text-slate-400">
              Po 10 sesjach:{" "}
              <strong className="text-orange-300">+{Math.round(tr.perSession.atk * 10)} ATK</strong>
            </div>
          </div>

          <div className="rounded-xl border border-slate-500/40 bg-slate-950/70 p-3">
            <div className="flex items-baseline justify-between">
              <span className="text-xs font-bold text-slate-200">Obrona (DEF)</span>
              <span className="font-mono text-[10px] text-slate-400">Arena Stolicy</span>
            </div>
            <label className="m-0 mt-2 block text-xs text-slate-300">
              <span>+DEF za 1 sesję</span>
              <input
                type="number"
                min={0}
                max={200}
                step={0.5}
                aria-label="Przyrost Obrony za jedną sesję treningową"
                value={tr.perSession.def}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    perSession: {
                      ...cur.perSession,
                      def: parseNum(e.target.value, cur.perSession.def, 0, 200),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <div className="mt-1.5 font-mono text-[11px] text-slate-400">
              Po 10 sesjach:{" "}
              <strong className="text-slate-100">+{Math.ceil(tr.perSession.def * 10)} DEF</strong>
            </div>
          </div>

          <div className="rounded-xl border border-cyan-500/30 bg-slate-950/70 p-3">
            <div className="flex items-baseline justify-between">
              <span className="text-xs font-bold text-cyan-300">Szybkość Ruchu (SPD)</span>
              <span className="font-mono text-[10px] text-slate-400">Arena Stolicy</span>
            </div>
            <label className="m-0 mt-2 block text-xs text-slate-300">
              <span>+SPD (j/s) za 1 sesję</span>
              <input
                type="number"
                min={0}
                max={200}
                step={1}
                aria-label="Przyrost Szybkości za jedną sesję treningową"
                value={tr.perSession.spd}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    perSession: {
                      ...cur.perSession,
                      spd: parseNum(e.target.value, cur.perSession.spd, 0, 200),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <div className="mt-1.5 font-mono text-[11px] text-slate-400">
              Po 10 sesjach:{" "}
              <strong className="text-cyan-300">+{Math.round(tr.perSession.spd * 10)} SPD</strong>
            </div>
          </div>

          <div className="rounded-xl border border-amber-500/30 bg-slate-950/70 p-3">
            <div className="flex items-baseline justify-between">
              <span className="text-xs font-bold text-amber-300">Szansa Krytyczna (KRYT)</span>
              <span className="font-mono text-[10px] text-slate-400">Sala / Sanktuarium</span>
            </div>
            <label className="m-0 mt-2 block text-xs text-slate-300">
              <span>+KRYT (%) za 1 sesję</span>
              <input
                type="number"
                min={0}
                max={20}
                step={0.1}
                aria-label="Przyrost Krytyka za jedną sesję treningową"
                value={tr.perSession.crit}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    perSession: {
                      ...cur.perSession,
                      crit: parseNum(e.target.value, cur.perSession.crit, 0, 20),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <div className="mt-1.5 font-mono text-[11px] text-slate-400">
              Po 10 sesjach:{" "}
              <strong className="text-amber-300">
                +{Math.round(tr.perSession.crit * 100) / 10}% KRYT
              </strong>
            </div>
          </div>
        </div>
      </section>

      {/* Mastery Tiers & City Blessings */}
      <div className="grid grid-cols-1 gap-5 xl:grid-cols-12">
        {/* 4 Mastery Ranks */}
        <section className="ki-admin-panel space-y-3 xl:col-span-8">
          <div className="flex items-center gap-2 text-amber-300">
            <Trophy className="h-4 w-4 shrink-0" aria-hidden="true" />
            <h3 className="m-0 text-base font-bold text-amber-200">
              Rangi Mistrzostwa Treningowego (4 Progi)
            </h3>
          </div>
          <p className="m-0 text-xs text-slate-400">
            Ranga odblokowuje się automatycznie, gdy WSZYSTKIE 6 statystyk treningowych osiągną
            wymagany próg sesji.
          </p>
          <div className="ki-table-scroll rounded-xl border border-slate-700/75">
            <table className="ki-admin-table font-mono text-xs tabular-nums">
              <thead>
                <tr>
                  <th>Próg (wsz. 6 stat.)</th>
                  <th>Tytuł rangi</th>
                  <th className="text-right">+HP</th>
                  <th className="text-right">+ATK</th>
                  <th className="text-right">+DEF</th>
                  <th className="text-right">+Regen OOC (%)</th>
                </tr>
              </thead>
              <tbody>
                {tr.masteryTiers.map((tier, idx) => (
                  <tr key={idx}>
                    <td>
                      <input
                        type="number"
                        min={1}
                        max={300}
                        aria-label={`Próg rangi ${idx + 1}`}
                        value={tier.minAllStats}
                        onChange={(e) =>
                          updateMasteryTier(idx, (cur) => ({
                            ...cur,
                            minAllStats: parseNum(e.target.value, cur.minAllStats, 1, 300, true),
                          }))
                        }
                        className="w-16 px-2 py-1 text-right text-xs"
                      />
                    </td>
                    <td>
                      <input
                        type="text"
                        maxLength={40}
                        aria-label={`Tytuł rangi ${idx + 1}`}
                        value={tier.title}
                        onChange={(e) =>
                          updateMasteryTier(idx, (cur) => ({
                            ...cur,
                            title: e.target.value.slice(0, 40) || cur.title,
                          }))
                        }
                        className="w-40 px-2 py-1 font-sans text-xs"
                      />
                    </td>
                    <td className="text-right">
                      <input
                        type="number"
                        min={0}
                        max={5000}
                        aria-label={`Bonus HP rangi ${idx + 1}`}
                        value={tier.hpBonus}
                        onChange={(e) =>
                          updateMasteryTier(idx, (cur) => ({
                            ...cur,
                            hpBonus: parseNum(e.target.value, cur.hpBonus, 0, 5000),
                          }))
                        }
                        className="w-16 px-2 py-1 text-right text-xs"
                      />
                    </td>
                    <td className="text-right">
                      <input
                        type="number"
                        min={0}
                        max={500}
                        aria-label={`Bonus ATK rangi ${idx + 1}`}
                        value={tier.atkBonus}
                        onChange={(e) =>
                          updateMasteryTier(idx, (cur) => ({
                            ...cur,
                            atkBonus: parseNum(e.target.value, cur.atkBonus, 0, 500),
                          }))
                        }
                        className="w-16 px-2 py-1 text-right text-xs"
                      />
                    </td>
                    <td className="text-right">
                      <input
                        type="number"
                        min={0}
                        max={500}
                        aria-label={`Bonus DEF rangi ${idx + 1}`}
                        value={tier.defBonus}
                        onChange={(e) =>
                          updateMasteryTier(idx, (cur) => ({
                            ...cur,
                            defBonus: parseNum(e.target.value, cur.defBonus, 0, 500),
                          }))
                        }
                        className="w-16 px-2 py-1 text-right text-xs"
                      />
                    </td>
                    <td className="text-right">
                      <input
                        type="number"
                        min={0}
                        max={200}
                        aria-label={`Bonus regeneracji poza walką rangi ${idx + 1}`}
                        value={tier.oocRegenPct}
                        onChange={(e) =>
                          updateMasteryTier(idx, (cur) => ({
                            ...cur,
                            oocRegenPct: parseNum(e.target.value, cur.oocRegenPct, 0, 200),
                          }))
                        }
                        className="w-16 px-2 py-1 text-right text-xs"
                      />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>

        {/* City Blessings */}
        <section className="ki-admin-panel space-y-3 xl:col-span-4">
          <div className="flex items-center gap-2 text-sky-300">
            <Sparkles className="h-4 w-4 shrink-0" aria-hidden="true" />
            <h3 className="m-0 text-base font-bold text-amber-200">Błogosławieństwa Sanktuarium</h3>
          </div>
          <p className="m-0 text-xs text-slate-400">
            Czasowe wzmocnienia z Sali/Sanktuarium (<code>city_blessing</code>) odnawiające przy
            okazji 100% HP i KI.
          </p>
          <div className="space-y-2.5">
            <label className="m-0 block text-xs text-slate-300">
              <span>Czas trwania (minuty)</span>
              <input
                type="number"
                min={1}
                max={240}
                aria-label="Czas trwania błogosławieństwa w minutach"
                value={tr.blessings.durationMin}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    blessings: {
                      ...cur.blessings,
                      durationMin: parseNum(
                        e.target.value,
                        cur.blessings.durationMin,
                        1,
                        240,
                        true,
                      ),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 block text-xs text-cyan-200">
              <span>Marsz: +Szybkość ruchu (%)</span>
              <input
                type="number"
                min={0}
                max={100}
                aria-label="Błogosławieństwo Marszu procent szybkości"
                value={tr.blessings.marchSpeedPct}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    blessings: {
                      ...cur.blessings,
                      marchSpeedPct: parseNum(e.target.value, cur.blessings.marchSpeedPct, 0, 100),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 block text-xs text-orange-200">
              <span>Hart: +Atak i Obrona (%)</span>
              <input
                type="number"
                min={0}
                max={100}
                aria-label="Błogosławieństwo Hartu procent ataku i obrony"
                value={tr.blessings.mightAtkDefPct}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    blessings: {
                      ...cur.blessings,
                      mightAtkDefPct: parseNum(
                        e.target.value,
                        cur.blessings.mightAtkDefPct,
                        0,
                        100,
                      ),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 block text-xs text-indigo-200">
              <span>Skupienie: +Regen KI (%)</span>
              <input
                type="number"
                min={0}
                max={200}
                aria-label="Błogosławieństwo Skupienia procent regeneracji KI"
                value={tr.blessings.focusKiRegenPct}
                onChange={(e) =>
                  updateTraining((cur) => ({
                    ...cur,
                    blessings: {
                      ...cur.blessings,
                      focusKiRegenPct: parseNum(
                        e.target.value,
                        cur.blessings.focusKiRegenPct,
                        0,
                        200,
                      ),
                    },
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
          </div>
        </section>
      </div>

      {/* Live Session-by-Session Training Simulator (Sessions 1 .. 20) */}
      <section className="ki-admin-panel space-y-3">
        <div>
          <h3 className="m-0 text-base font-bold text-amber-200">
            Symulator Sesji Treningowych (Sesja 1 → 20 na statystykę)
          </h3>
          <p className="m-0 mt-1 text-xs text-slate-400">
            Dokładny koszt każdej sesji, łączny czas przy obecnym cooldownie ({tr.cooldownSec} s),
            minimalny poziom postaci oraz skumulowane premie (z uwzględnieniem rangi mistrzostwa
            przy równomiernym treningu).
          </p>
        </div>

        <div className="ki-table-scroll max-h-[500px] overflow-y-auto rounded-xl border border-slate-700/75">
          <table className="ki-admin-table font-mono text-xs tabular-nums">
            <thead>
              <tr>
                <th>Sesja</th>
                <th className="text-right">Koszt</th>
                <th className="text-right">Suma złota</th>
                <th className="text-right">Min. Poz.</th>
                <th className="text-right">Łączny czas</th>
                <th className="text-right">+HP</th>
                <th className="text-right">+KI (+KI/s)</th>
                <th className="text-right">+ATK</th>
                <th className="text-right">+DEF</th>
                <th className="text-right">+SPD</th>
                <th className="text-right">+KRYT</th>
                <th>Ranga (6/6)</th>
              </tr>
            </thead>
            <tbody>
              {previewRows.map((row) => (
                <tr
                  key={row.session}
                  className={
                    row.goldCost === 0
                      ? "bg-emerald-500/[0.05] hover:bg-sky-500/10"
                      : "hover:bg-sky-500/10"
                  }
                >
                  <td className="font-bold text-slate-100">Sesja #{row.session}</td>
                  <td className="text-right">
                    {row.goldCost === 0 ? (
                      <span className="rounded bg-emerald-500/20 px-1.5 py-0.5 text-[10px] font-bold text-emerald-300">
                        DARMOWA
                      </span>
                    ) : (
                      <span className="text-amber-300">{row.goldCost} zł</span>
                    )}
                  </td>
                  <td className="text-right text-slate-300">{row.cumulativeGold} zł</td>
                  <td className="text-right text-sky-300">Poz. {row.minHeroLevel}</td>
                  <td className="text-right text-slate-300">
                    {fmtDuration(row.cumulativeWaitSec)}
                  </td>
                  <td className="text-right text-emerald-300">+{row.hpTotal}</td>
                  <td className="text-right text-sky-300">
                    +{row.kiTotal}{" "}
                    <span className="text-[10px] text-slate-400">(+{row.kiRegenTotal})</span>
                  </td>
                  <td className="text-right text-orange-300">+{row.atkTotal}</td>
                  <td className="text-right text-slate-200">+{row.defTotal}</td>
                  <td className="text-right text-cyan-300">+{row.spdTotal}</td>
                  <td className="text-right text-amber-300">+{row.critTotal}%</td>
                  <td className="font-sans text-xs font-semibold text-amber-200">
                    {row.masteryTitle}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
