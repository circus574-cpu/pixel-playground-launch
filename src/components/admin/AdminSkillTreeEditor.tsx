import { useMemo, useState } from "react";
import { RotateCcw, Sparkles, Table2, GitBranch, Layers } from "lucide-react";
import {
  cloneProgressionBalance,
  computeSkillNodePointBreakdown,
  createDefaultSkillRankScaling,
  createDefaultSkillTrees,
  PROGRESSION_RACE_META,
  PROGRESSION_RACES,
  SKILL_NODE_TYPES,
  type ProgressionBalanceConfig,
  type ProgressionRace,
  type SkillNodeBalance,
  type SkillNodeKind,
} from "@/game/progressionBalance";

const NODE_TYPE_LABELS: Record<SkillNodeKind, string> = {
  starting: "Startowa",
  active: "Aktywna",
  passive: "Pasywna",
  choice: "Wybór A/B",
  ultimate: "Ultimate",
  "ki-mode": "Forma KI",
};

const NODE_TYPE_BADGE: Record<SkillNodeKind, string> = {
  starting: "border-emerald-400/50 bg-emerald-500/15 text-emerald-200",
  active: "border-sky-400/50 bg-sky-500/15 text-sky-200",
  passive: "border-slate-500/60 bg-slate-700/30 text-slate-200",
  choice: "border-fuchsia-400/50 bg-fuchsia-500/15 text-fuchsia-200",
  ultimate: "border-amber-400/60 bg-amber-500/20 text-amber-200",
  "ki-mode": "border-orange-400/70 bg-orange-500/20 text-orange-200",
};

function parseNum(raw: string, fallback: number, min: number, max: number, integer = false) {
  const cleaned = raw.replace(",", ".").trim();
  if (!cleaned) return fallback;
  const n = Number(cleaned);
  if (!Number.isFinite(n)) return fallback;
  const clamped = Math.max(min, Math.min(max, n));
  return integer ? Math.round(clamped) : Math.round(clamped * 100) / 100;
}

function summarizeNodeEffects(n: SkillNodeBalance): string {
  const parts: string[] = [];
  if (n.damageMult > 0) parts.push(`×${n.damageMult} ATK`);
  if (n.kiCost > 0) parts.push(`${n.kiCost} KI`);
  if (n.cooldownSec > 0) parts.push(`odn. ${n.cooldownSec}s`);
  if (n.healPct > 0) parts.push(`lecz. ${n.healPct}%`);
  if (n.shieldPct > 0) parts.push(`tarcza ${n.shieldPct}%`);
  if (n.hpPct !== 0) parts.push(`${n.hpPct > 0 ? "+" : ""}${n.hpPct}% HP`);
  if (n.kiPct !== 0) parts.push(`${n.kiPct > 0 ? "+" : ""}${n.kiPct}% KI`);
  if (n.atkPct !== 0) parts.push(`${n.atkPct > 0 ? "+" : ""}${n.atkPct}% ATK`);
  if (n.defPct !== 0) parts.push(`${n.defPct > 0 ? "+" : ""}${n.defPct}% DEF`);
  if (n.spdPct !== 0) parts.push(`${n.spdPct > 0 ? "+" : ""}${n.spdPct}% SPD`);
  if (n.critFlat !== 0) parts.push(`${n.critFlat > 0 ? "+" : ""}${n.critFlat}% KRYT`);
  if (n.kiRegenPct !== 0) parts.push(`${n.kiRegenPct > 0 ? "+" : ""}${n.kiRegenPct}% Reg.KI`);
  if (n.kiCostReductionPct > 0) parts.push(`-${n.kiCostReductionPct}% koszt KI`);
  if (n.cooldownReductionPct > 0) parts.push(`-${n.cooldownReductionPct}% CD`);
  return parts.length > 0 ? parts.join(" · ") : "Efekt specjalny / opisowy";
}

type Props = {
  draft: ProgressionBalanceConfig;
  baseline: ProgressionBalanceConfig;
  onChangeDraft: (updater: (prev: ProgressionBalanceConfig) => ProgressionBalanceConfig) => void;
};

export function AdminSkillTreeEditor({ draft, baseline, onChangeDraft }: Props) {
  const [race, setRace] = useState<ProgressionRace>("legend");
  const [selectedNodeId, setSelectedNodeId] = useState<string>("A1");
  const [viewMode, setViewMode] = useState<"tree" | "table">("tree");

  const defaultTrees = useMemo(() => createDefaultSkillTrees(), []);
  const raceMeta = PROGRESSION_RACE_META[race];
  const nodes = draft.skillTrees[race];
  const baselineMap = useMemo(
    () => new Map(baseline.skillTrees[race].map((n) => [n.id, n])),
    [baseline.skillTrees, race],
  );

  const selectedNode = useMemo(
    () => nodes.find((n) => n.id === selectedNodeId) ?? nodes[0]!,
    [nodes, selectedNodeId],
  );

  const raceChangeCounts = useMemo(() => {
    const out = {} as Record<ProgressionRace, number>;
    for (const r of PROGRESSION_RACES) {
      const bMap = new Map(baseline.skillTrees[r].map((n) => [n.id, n]));
      let cnt = 0;
      for (const n of draft.skillTrees[r]) {
        const b = bMap.get(n.id);
        if (!b || JSON.stringify(n) !== JSON.stringify(b)) cnt++;
      }
      out[r] = cnt;
    }
    return out;
  }, [draft.skillTrees, baseline.skillTrees]);

  const breakdownRows = useMemo(
    () => computeSkillNodePointBreakdown(selectedNode, draft.skillRankScaling),
    [selectedNode, draft.skillRankScaling],
  );

  const updateScaling = (
    field: "firstPointPowerPct" | "perExtraPointPct" | "defaultMaxRank",
    raw: string,
    min: number,
    max: number,
    integer = false,
  ) => {
    onChangeDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.skillRankScaling[field] = parseNum(raw, prev.skillRankScaling[field], min, max, integer);
      return next;
    });
  };

  const updateNode = (nodeId: string, patchFn: (node: SkillNodeBalance) => SkillNodeBalance) => {
    onChangeDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.skillTrees[race] = next.skillTrees[race].map((n) => (n.id === nodeId ? patchFn(n) : n));
      return next;
    });
  };

  const resetSelectedNode = () => {
    const defNode = defaultTrees[race].find((n) => n.id === selectedNode.id);
    if (!defNode) return;
    updateNode(selectedNode.id, () => ({ ...defNode, requires: [...defNode.requires] }));
  };

  const resetRaceTree = () => {
    onChangeDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.skillTrees[race] = defaultTrees[race].map((n) => ({
        ...n,
        requires: [...n.requires],
      }));
      return next;
    });
  };

  const resetGlobalScaling = () => {
    onChangeDraft((prev) => {
      const next = cloneProgressionBalance(prev);
      next.skillRankScaling = createDefaultSkillRankScaling();
      return next;
    });
  };

  const coreNodes = nodes.filter((n) => n.branch === "core");
  const branchA = nodes.filter((n) => n.branch === "A");
  const branchB = nodes.filter((n) => n.branch === "B");
  const branchC = nodes.filter((n) => n.branch === "C");
  const kiModeNodes = nodes.filter((n) => n.branch === "ki-mode");

  const scalingSamples = [1, 2, 3, 5, draft.skillRankScaling.defaultMaxRank].filter(
    (v, i, arr) => v >= 1 && arr.indexOf(v) === i,
  );

  const isNodeModified = (n: SkillNodeBalance) => {
    const b = baselineMap.get(n.id);
    return !b || JSON.stringify(n) !== JSON.stringify(b);
  };

  const renderNodeCard = (n: SkillNodeBalance) => {
    const active = n.id === selectedNode.id;
    const dirty = isNodeModified(n);
    return (
      <button
        key={n.id}
        type="button"
        onClick={() => setSelectedNodeId(n.id)}
        className={`w-full rounded-lg border p-2.5 text-left transition ${
          active
            ? "border-amber-400 bg-amber-500/20 shadow-[0_0_0_1px_rgba(251,191,36,0.5)]"
            : dirty
              ? "border-sky-400/70 bg-sky-950/50 hover:border-sky-300"
              : "border-slate-700/80 bg-slate-950/75 hover:border-slate-500"
        }`}
      >
        <div className="flex items-center justify-between gap-1.5">
          <span className="font-mono text-xs font-bold text-amber-300">[{n.id}]</span>
          <span
            className={`rounded border px-1.5 py-0.5 text-[10px] font-semibold ${NODE_TYPE_BADGE[n.type]}`}
          >
            {NODE_TYPE_LABELS[n.type]}
          </span>
        </div>
        <div className="mt-1 truncate text-xs font-bold text-slate-100">{n.name}</div>
        <div className="mt-0.5 flex flex-wrap items-center gap-2 font-mono text-[10px] text-slate-400">
          <span>Poz.{n.minLevel}</span>
          <span>Maks.{n.maxRank} pkt</span>
          {n.perPointBonusPct > 0 && (
            <span className="text-emerald-300">+{n.perPointBonusPct}%/pkt</span>
          )}
          {dirty && <span className="font-semibold text-amber-300">● zmieniono</span>}
        </div>
        <div className="mt-1 truncate font-mono text-[10px] text-sky-300">
          {summarizeNodeEffects(n)}
        </div>
      </button>
    );
  };

  return (
    <div className="space-y-5" data-testid="admin-skill-tree-editor">
      {/* Global Per-Point Skill Scaling Rule */}
      <section className="ki-admin-panel space-y-3">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <div className="flex items-center gap-2 text-amber-300">
              <Sparkles className="h-4 w-4 shrink-0" aria-hidden="true" />
              <h3 className="m-0 text-base font-bold text-amber-200">
                Globalna Reguła Skalowania Punktów Umiejętności (Pkt 1 → Maks.)
              </h3>
            </div>
            <p className="m-0 mt-1 text-xs text-slate-400">
              Określa jak rośnie siła każdej umiejętności wraz z kolejnymi punktami zainwestowanymi
              w drzewku <strong className="text-slate-200">[K]</strong>. Domyślnie: 1. punkt daje
              50% pełnej mocy, a każdy kolejny +10% tej wartości.
            </p>
          </div>
          <button
            type="button"
            onClick={resetGlobalScaling}
            className="min-h-0 px-2.5 py-1.5 text-xs"
          >
            <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
            Domyślna reguła
          </button>
        </div>

        <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
          <label className="m-0 text-xs text-slate-300">
            <span>Moc 1. punktu (%)</span>
            <input
              type="number"
              min={10}
              max={300}
              step={5}
              aria-label="Moc pierwszego punktu umiejętności w procentach"
              value={draft.skillRankScaling.firstPointPowerPct}
              onChange={(e) => updateScaling("firstPointPowerPct", e.target.value, 10, 300)}
              className="mt-1 w-full px-2.5 py-1.5 font-mono text-right text-xs tabular-nums"
            />
          </label>
          <label className="m-0 text-xs text-slate-300">
            <span>Przyrost za każdy kolejny punkt (+%)</span>
            <input
              type="number"
              min={0}
              max={100}
              step={1}
              aria-label="Przyrost mocy za każdy kolejny punkt umiejętności w procentach"
              value={draft.skillRankScaling.perExtraPointPct}
              onChange={(e) => updateScaling("perExtraPointPct", e.target.value, 0, 100)}
              className="mt-1 w-full px-2.5 py-1.5 font-mono text-right text-xs tabular-nums"
            />
          </label>
          <label className="m-0 text-xs text-slate-300">
            <span>Domyślny maks. poziom węzła (pkt)</span>
            <input
              type="number"
              min={1}
              max={20}
              aria-label="Domyślny maksymalny poziom węzła umiejętności"
              value={draft.skillRankScaling.defaultMaxRank}
              onChange={(e) => updateScaling("defaultMaxRank", e.target.value, 1, 20, true)}
              className="mt-1 w-full px-2.5 py-1.5 font-mono text-right text-xs tabular-nums"
            />
          </label>
        </div>

        <div className="flex flex-wrap items-center gap-2 rounded-lg border border-slate-700/70 bg-slate-950/60 px-3 py-2 font-mono text-xs tabular-nums">
          <span className="text-slate-400">Podgląd mocy:</span>
          {scalingSamples.map((r) => {
            const pct =
              Math.round(
                draft.skillRankScaling.firstPointPowerPct *
                  (1 + (draft.skillRankScaling.perExtraPointPct / 100) * (r - 1)) *
                  10,
              ) / 10;
            return (
              <span
                key={r}
                className="rounded-md border border-amber-400/30 bg-amber-500/10 px-2 py-0.5 text-amber-200"
              >
                Pkt {r}: <strong>{pct}%</strong>
              </span>
            );
          })}
        </div>
      </section>

      {/* Race Switcher + Tree/Table View Toggle */}
      <section className="ki-admin-panel space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h3 className="m-0 text-lg font-bold text-amber-200">
              Drzewka Umiejętności — {raceMeta.name} ({raceMeta.continentName}) · {nodes.length}{" "}
              węzłów
            </h3>
            <p className="m-0 mt-1 text-xs text-slate-400">
              Wybierz rasę, kliknij dowolny węzeł w drzewku lub tabeli i edytuj wszystkie parametry,
              koszty, obrażenia, pasywy oraz skalowanie za każdy dodany punkt.
            </p>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <div className="flex items-center gap-1" role="group" aria-label="Tryb widoku drzewka">
              <button
                type="button"
                aria-pressed={viewMode === "tree"}
                onClick={() => setViewMode("tree")}
                className={
                  viewMode === "tree"
                    ? "border-sky-400 bg-sky-500/20 text-sky-100"
                    : "text-slate-300"
                }
              >
                <GitBranch className="h-3.5 w-3.5" aria-hidden="true" />
                Drzewko
              </button>
              <button
                type="button"
                aria-pressed={viewMode === "table"}
                onClick={() => setViewMode("table")}
                className={
                  viewMode === "table"
                    ? "border-sky-400 bg-sky-500/20 text-sky-100"
                    : "text-slate-300"
                }
              >
                <Table2 className="h-3.5 w-3.5" aria-hidden="true" />
                Tabela ({nodes.length})
              </button>
            </div>
            <button type="button" onClick={resetRaceTree} className="min-h-0 px-2.5 py-1.5 text-xs">
              <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
              Domyślne drzewko rasy
            </button>
          </div>
        </div>

        {/* 4 Race Tabs */}
        <div
          className="grid grid-cols-2 gap-2 sm:grid-cols-4"
          role="tablist"
          aria-label="Wybór rasy drzewka umiejętności"
        >
          {PROGRESSION_RACES.map((r) => {
            const meta = PROGRESSION_RACE_META[r];
            const active = r === race;
            const modCount = raceChangeCounts[r];
            return (
              <button
                key={r}
                type="button"
                role="tab"
                aria-selected={active}
                onClick={() => setRace(r)}
                className={`flex items-center justify-between rounded-xl border px-3 py-2 text-left transition ${
                  active
                    ? "border-amber-400 bg-amber-500/20 text-amber-100"
                    : "border-slate-700/80 bg-slate-950/60 text-slate-300 hover:border-slate-500"
                }`}
                style={{ borderLeftWidth: 4, borderLeftColor: meta.accent }}
              >
                <div>
                  <div className="text-xs font-bold">{meta.name}</div>
                  <div className="text-[11px] text-slate-400">{meta.continentName}</div>
                </div>
                {modCount > 0 && (
                  <span className="rounded-full bg-amber-500/25 px-2 py-0.5 font-mono text-[10px] font-bold text-amber-200">
                    {modCount} zm.
                  </span>
                )}
              </button>
            );
          })}
        </div>

        {/* Interactive Tree Grid OR Full 29-Node Table */}
        {viewMode === "tree" ? (
          <div className="grid grid-cols-1 gap-3 md:grid-cols-3 xl:grid-cols-5">
            {/* Core & Ki Mode Column */}
            <div className="space-y-3 rounded-xl border border-slate-700/75 bg-slate-950/50 p-3">
              <div className="text-xs font-bold uppercase tracking-wider text-emerald-300">
                Rdzeń (R) i Forma KI (T)
              </div>
              <div className="space-y-2">
                {coreNodes.map(renderNodeCard)}
                {kiModeNodes.map(renderNodeCard)}
              </div>
            </div>

            {/* Branch A */}
            <div className="space-y-2 rounded-xl border border-slate-700/75 bg-slate-950/50 p-3">
              <div className="text-xs font-bold uppercase tracking-wider text-orange-300">
                Gałąź A — {raceMeta.branches.A}
              </div>
              <div className="space-y-2">{branchA.map(renderNodeCard)}</div>
            </div>

            {/* Branch B */}
            <div className="space-y-2 rounded-xl border border-slate-700/75 bg-slate-950/50 p-3">
              <div className="text-xs font-bold uppercase tracking-wider text-sky-300">
                Gałąź B — {raceMeta.branches.B}
              </div>
              <div className="space-y-2">{branchB.map(renderNodeCard)}</div>
            </div>

            {/* Branch C */}
            <div className="space-y-2 rounded-xl border border-slate-700/75 bg-slate-950/50 p-3">
              <div className="text-xs font-bold uppercase tracking-wider text-fuchsia-300">
                Gałąź C — {raceMeta.branches.C}
              </div>
              <div className="space-y-2">{branchC.map(renderNodeCard)}</div>
            </div>

            {/* Quick Summary / Branch Legend on XL */}
            <div className="space-y-3 rounded-xl border border-amber-400/30 bg-slate-950/70 p-3">
              <div className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-amber-200">
                <Layers className="h-3.5 w-3.5" aria-hidden="true" />
                Wybrany węzeł
              </div>
              <div className="rounded-lg border border-slate-700/80 bg-slate-900/80 p-2.5">
                <div className="font-mono text-xs font-bold text-amber-300">
                  [{selectedNode.id}] {selectedNode.name}
                </div>
                <div className="mt-1 text-[11px] text-slate-300">{selectedNode.description}</div>
                <dl className="mt-2.5 grid grid-cols-2 gap-1.5 border-t border-slate-800 pt-2 font-mono text-[11px]">
                  <div>
                    <dt className="text-slate-500">Min. poz.</dt>
                    <dd className="m-0 text-slate-100">{selectedNode.minLevel}</dd>
                  </div>
                  <div>
                    <dt className="text-slate-500">Maks. pkt</dt>
                    <dd className="m-0 text-slate-100">{selectedNode.maxRank}</dd>
                  </div>
                  <div>
                    <dt className="text-slate-500">Wymaga</dt>
                    <dd className="m-0 text-slate-200">
                      {selectedNode.requires.length > 0 ? selectedNode.requires.join(", ") : "—"}
                    </dd>
                  </div>
                  <div>
                    <dt className="text-slate-500">Wyklucza</dt>
                    <dd className="m-0 text-rose-300">{selectedNode.excludes ?? "—"}</dd>
                  </div>
                </dl>
              </div>
              <p className="m-0 text-[11px] text-slate-400">
                Pełny edytor wybranego węzła oraz symulator efektów po dodaniu każdego punktu (Pkt 1
                → {selectedNode.maxRank}) znajduje się bezpośrednio poniżej.
              </p>
            </div>
          </div>
        ) : (
          <div className="ki-table-scroll max-h-[520px] overflow-y-auto rounded-xl border border-slate-700/75">
            <table className="ki-admin-table font-mono text-xs tabular-nums">
              <thead>
                <tr>
                  <th>ID</th>
                  <th>Nazwa</th>
                  <th>Typ</th>
                  <th className="text-right">Min. Poz.</th>
                  <th className="text-right">Maks. Pkt</th>
                  <th className="text-right">KI</th>
                  <th className="text-right">CD (s)</th>
                  <th className="text-right">DMG (×)</th>
                  <th className="text-right">+%/pkt</th>
                  <th>Efekty / Pasywy</th>
                  <th className="text-right">Edycja</th>
                </tr>
              </thead>
              <tbody>
                {nodes.map((n) => {
                  const active = n.id === selectedNode.id;
                  const dirty = isNodeModified(n);
                  return (
                    <tr
                      key={n.id}
                      className={
                        active
                          ? "bg-amber-500/15"
                          : dirty
                            ? "bg-sky-500/10 hover:bg-sky-500/15"
                            : "hover:bg-slate-800/50"
                      }
                    >
                      <td className="font-bold text-amber-300">{n.id}</td>
                      <td className="font-sans font-semibold text-slate-100">{n.name}</td>
                      <td>
                        <span
                          className={`rounded border px-1.5 py-0.5 text-[10px] ${NODE_TYPE_BADGE[n.type]}`}
                        >
                          {NODE_TYPE_LABELS[n.type]}
                        </span>
                      </td>
                      <td className="text-right">
                        <input
                          type="number"
                          min={1}
                          max={50}
                          aria-label={`${n.id} minimalny poziom`}
                          value={n.minLevel}
                          onChange={(e) =>
                            updateNode(n.id, (cur) => ({
                              ...cur,
                              minLevel: parseNum(e.target.value, cur.minLevel, 1, 50, true),
                            }))
                          }
                          className="w-14 px-1.5 py-0.5 text-right text-xs"
                        />
                      </td>
                      <td className="text-right">
                        <input
                          type="number"
                          min={1}
                          max={20}
                          aria-label={`${n.id} maksymalny poziom`}
                          value={n.maxRank}
                          onChange={(e) =>
                            updateNode(n.id, (cur) => ({
                              ...cur,
                              maxRank: parseNum(e.target.value, cur.maxRank, 1, 20, true),
                            }))
                          }
                          className="w-14 px-1.5 py-0.5 text-right text-xs"
                        />
                      </td>
                      <td className="text-right">
                        <input
                          type="number"
                          min={0}
                          max={500}
                          aria-label={`${n.id} koszt KI`}
                          value={n.kiCost}
                          onChange={(e) =>
                            updateNode(n.id, (cur) => ({
                              ...cur,
                              kiCost: parseNum(e.target.value, cur.kiCost, 0, 500),
                            }))
                          }
                          className="w-16 px-1.5 py-0.5 text-right text-xs"
                        />
                      </td>
                      <td className="text-right">
                        <input
                          type="number"
                          min={0}
                          max={600}
                          step={0.5}
                          aria-label={`${n.id} czas odnowienia`}
                          value={n.cooldownSec}
                          onChange={(e) =>
                            updateNode(n.id, (cur) => ({
                              ...cur,
                              cooldownSec: parseNum(e.target.value, cur.cooldownSec, 0, 600),
                            }))
                          }
                          className="w-16 px-1.5 py-0.5 text-right text-xs"
                        />
                      </td>
                      <td className="text-right">
                        <input
                          type="number"
                          min={0}
                          max={50}
                          step={0.1}
                          aria-label={`${n.id} mnożnik obrażeń`}
                          value={n.damageMult}
                          onChange={(e) =>
                            updateNode(n.id, (cur) => ({
                              ...cur,
                              damageMult: parseNum(e.target.value, cur.damageMult, 0, 50),
                            }))
                          }
                          className="w-16 px-1.5 py-0.5 text-right text-xs"
                        />
                      </td>
                      <td className="text-right">
                        <input
                          type="number"
                          min={0}
                          max={200}
                          aria-label={`${n.id} przyrost pasywny na punkt`}
                          value={n.perPointBonusPct}
                          onChange={(e) =>
                            updateNode(n.id, (cur) => ({
                              ...cur,
                              perPointBonusPct: parseNum(
                                e.target.value,
                                cur.perPointBonusPct,
                                0,
                                200,
                              ),
                            }))
                          }
                          className="w-16 px-1.5 py-0.5 text-right text-xs"
                        />
                      </td>
                      <td className="max-w-[240px] truncate text-sky-300">
                        {summarizeNodeEffects(n)}
                      </td>
                      <td className="text-right">
                        <button
                          type="button"
                          onClick={() => setSelectedNodeId(n.id)}
                          className="min-h-0 px-2 py-1 text-[11px]"
                        >
                          Szczegóły
                        </button>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>

      {/* FULL NODE EDITOR + LIVE PER-POINT BREAKDOWN SIMULATOR */}
      <section
        className="ki-admin-panel space-y-5"
        style={{ borderLeftWidth: 4, borderLeftColor: raceMeta.accent }}
        data-testid="admin-skill-node-detail"
      >
        <div className="flex flex-wrap items-start justify-between gap-3 border-b border-slate-700/70 pb-3">
          <div>
            <div className="flex flex-wrap items-center gap-2">
              <span className="rounded-md bg-amber-500/20 px-2 py-0.5 font-mono text-xs font-bold text-amber-300">
                {raceMeta.name} · [{selectedNode.id}]
              </span>
              <h3 className="m-0 text-lg font-bold text-slate-100">{selectedNode.name}</h3>
              <span
                className={`rounded border px-2 py-0.5 text-xs font-semibold ${NODE_TYPE_BADGE[selectedNode.type]}`}
              >
                {NODE_TYPE_LABELS[selectedNode.type]}
              </span>
            </div>
            <p className="m-0 mt-1 text-xs text-slate-400">
              Wszystkie pola tego węzła są całkowicie edytowalne i natychmiast przeliczają tabelę
              progresji punktów poniżej.
            </p>
          </div>
          <button
            type="button"
            onClick={resetSelectedNode}
            className="min-h-0 px-2.5 py-1.5 text-xs"
          >
            <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
            Przywróć domyślny węzeł [{selectedNode.id}]
          </button>
        </div>

        {/* Group 1: Identity & Tree Prerequisites */}
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-6">
          <label className="m-0 text-xs text-slate-300 lg:col-span-2">
            <span>Nazwa umiejętności</span>
            <input
              type="text"
              maxLength={80}
              aria-label="Nazwa umiejętności"
              value={selectedNode.name}
              onChange={(e) =>
                updateNode(selectedNode.id, (cur) => ({
                  ...cur,
                  name: e.target.value.slice(0, 80) || cur.name,
                }))
              }
              className="mt-1 w-full px-2.5 py-1.5 text-xs"
            />
          </label>
          <label className="m-0 text-xs text-slate-300">
            <span>Typ węzła</span>
            <select
              aria-label="Typ węzła umiejętności"
              value={selectedNode.type}
              onChange={(e) =>
                updateNode(selectedNode.id, (cur) => ({
                  ...cur,
                  type: e.target.value as SkillNodeKind,
                }))
              }
              className="mt-1 w-full rounded-lg border border-slate-700 bg-slate-900 px-2 py-1.5 text-xs text-slate-100"
            >
              {SKILL_NODE_TYPES.map((t) => (
                <option key={t} value={t}>
                  {NODE_TYPE_LABELS[t]}
                </option>
              ))}
            </select>
          </label>
          <label className="m-0 text-xs text-slate-300">
            <span>Min. poziom postaci</span>
            <input
              type="number"
              min={1}
              max={50}
              aria-label="Minimalny poziom postaci dla węzła"
              value={selectedNode.minLevel}
              onChange={(e) =>
                updateNode(selectedNode.id, (cur) => ({
                  ...cur,
                  minLevel: parseNum(e.target.value, cur.minLevel, 1, 50, true),
                }))
              }
              className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
            />
          </label>
          <label className="m-0 text-xs text-amber-200">
            <span>Maks. pkt (ranga)</span>
            <input
              type="number"
              min={1}
              max={20}
              aria-label="Maksymalna liczba punktów w węźle"
              value={selectedNode.maxRank}
              onChange={(e) =>
                updateNode(selectedNode.id, (cur) => ({
                  ...cur,
                  maxRank: parseNum(e.target.value, cur.maxRank, 1, 20, true),
                }))
              }
              className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
            />
          </label>
          <label className="m-0 text-xs text-slate-300">
            <span>Wymaga / Wyklucza</span>
            <div className="mt-1 grid grid-cols-2 gap-1.5">
              <input
                type="text"
                placeholder="np. A1"
                aria-label="Wymagane węzły oddzielone przecinkiem"
                value={selectedNode.requires.join(",")}
                onChange={(e) => {
                  const reqs = e.target.value
                    .split(",")
                    .map((s) => s.trim().toUpperCase())
                    .filter((s) => s.length > 0 && s.length <= 12)
                    .slice(0, 6);
                  updateNode(selectedNode.id, (cur) => ({ ...cur, requires: reqs }));
                }}
                className="w-full px-2 py-1.5 font-mono text-xs"
              />
              <input
                type="text"
                placeholder="wykl."
                aria-label="Wykluczany węzeł"
                value={selectedNode.excludes ?? ""}
                onChange={(e) => {
                  const val = e.target.value.trim().toUpperCase().slice(0, 12);
                  updateNode(selectedNode.id, (cur) => ({ ...cur, excludes: val || null }));
                }}
                className="w-full px-2 py-1.5 font-mono text-xs"
              />
            </div>
          </label>
        </div>

        {/* Group 2: Combat / Active Parameters */}
        <div>
          <div className="mb-1.5 text-[11px] font-semibold uppercase tracking-wider text-sky-300">
            Parametry bojowe i aktywne
          </div>
          <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-4 lg:grid-cols-8">
            <label className="m-0 text-xs text-slate-300">
              <span>Koszt KI</span>
              <input
                type="number"
                min={0}
                max={500}
                step={1}
                value={selectedNode.kiCost}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    kiCost: parseNum(e.target.value, cur.kiCost, 0, 500),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-slate-300">
              <span>Odn. (s)</span>
              <input
                type="number"
                min={0}
                max={600}
                step={0.5}
                value={selectedNode.cooldownSec}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    cooldownSec: parseNum(e.target.value, cur.cooldownSec, 0, 600),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-orange-200">
              <span>Mnożnik DMG (×)</span>
              <input
                type="number"
                min={0}
                max={50}
                step={0.1}
                value={selectedNode.damageMult}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    damageMult: parseNum(e.target.value, cur.damageMult, 0, 50),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-orange-200">
              <span>+DMG % / pkt</span>
              <input
                type="number"
                min={0}
                max={200}
                step={1}
                value={selectedNode.perPointDamagePct}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    perPointDamagePct: parseNum(e.target.value, cur.perPointDamagePct, 0, 200),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-slate-300">
              <span>Czas trwania (s)</span>
              <input
                type="number"
                min={0}
                max={300}
                step={0.5}
                value={selectedNode.durationSec}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    durationSec: parseNum(e.target.value, cur.durationSec, 0, 300),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-slate-300">
              <span>Zasięg / Promień</span>
              <input
                type="number"
                min={0}
                max={2000}
                step={10}
                value={selectedNode.radius}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    radius: parseNum(e.target.value, cur.radius, 0, 2000),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-emerald-200">
              <span>Leczenie (%)</span>
              <input
                type="number"
                min={0}
                max={200}
                step={1}
                value={selectedNode.healPct}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    healPct: parseNum(e.target.value, cur.healPct, 0, 200),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
            <label className="m-0 text-xs text-cyan-200">
              <span>Tarcza / Osłona (%)</span>
              <input
                type="number"
                min={0}
                max={300}
                step={1}
                value={selectedNode.shieldPct}
                onChange={(e) =>
                  updateNode(selectedNode.id, (cur) => ({
                    ...cur,
                    shieldPct: parseNum(e.target.value, cur.shieldPct, 0, 300),
                  }))
                }
                className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
              />
            </label>
          </div>
        </div>

        {/* Group 3: Passive Stat Modifiers & Per-Point Bonus Scaling */}
        <div>
          <div className="mb-1.5 text-[11px] font-semibold uppercase tracking-wider text-emerald-300">
            Premie pasywne i przyrost za każdy dodatkowy punkt (wdrażane na żywo w statystykach
            postaci)
          </div>
          <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-5 lg:grid-cols-10">
            {(
              [
                ["hpPct", "+HP (%)", -50, 200, 1],
                ["kiPct", "+KI (%)", -50, 200, 1],
                ["atkPct", "+Atak (%)", -50, 200, 1],
                ["defPct", "+Obrona (%)", -50, 200, 1],
                ["spdPct", "+Szybkość (%)", -50, 200, 1],
                ["critFlat", "+Krytyk (pp)", -50, 100, 0.5],
                ["kiRegenPct", "+Regen KI (%)", -50, 300, 1],
                ["kiCostReductionPct", "-Koszt KI (%)", 0, 90, 1],
                ["cooldownReductionPct", "-Cooldown (%)", 0, 90, 1],
                ["perPointBonusPct", "+Premia % / pkt", 0, 200, 1],
              ] as const
            ).map(([key, label, min, max, step]) => (
              <label
                key={key}
                className={`m-0 text-xs ${
                  key === "perPointBonusPct" ? "text-amber-200" : "text-slate-300"
                }`}
              >
                <span>{label}</span>
                <input
                  type="number"
                  min={min}
                  max={max}
                  step={step}
                  aria-label={`${selectedNode.id} ${label}`}
                  value={selectedNode[key]}
                  onChange={(e) =>
                    updateNode(selectedNode.id, (cur) => ({
                      ...cur,
                      [key]: parseNum(e.target.value, cur[key], min, max),
                    }))
                  }
                  className="mt-1 w-full px-2 py-1.5 font-mono text-right text-xs tabular-nums"
                />
              </label>
            ))}
          </div>
        </div>

        {/* Description */}
        <label className="m-0 block text-xs text-slate-300">
          <span>Opis umiejętności w drzewku [K] (maks. 400 znaków)</span>
          <textarea
            rows={2}
            maxLength={400}
            value={selectedNode.description}
            onChange={(e) =>
              updateNode(selectedNode.id, (cur) => ({
                ...cur,
                description: e.target.value.slice(0, 400),
              }))
            }
            className="mt-1 w-full rounded-lg border border-slate-700 bg-slate-950/80 px-2.5 py-2 text-xs text-slate-100"
          />
        </label>

        {/* LIVE SIMULATOR: WHAT HAPPENS AFTER ADDING EACH POINT (Pt 1 .. maxRank) */}
        <div className="space-y-2">
          <div className="flex flex-wrap items-baseline justify-between gap-2">
            <h4 className="m-0 text-sm font-bold text-amber-200">
              Symulacja: Co się dzieje po dodaniu każdego punktu do [{selectedNode.id}]{" "}
              {selectedNode.name} (Pkt 1 → {selectedNode.maxRank})
            </h4>
            <span className="font-mono text-[11px] text-slate-400">
              Pkt 1 bazuje na regule {draft.skillRankScaling.firstPointPowerPct}% · +
              {draft.skillRankScaling.perExtraPointPct}% mocy/pkt · pasywy +
              {selectedNode.perPointBonusPct}%/pkt
            </span>
          </div>

          <div className="ki-table-scroll rounded-xl border border-slate-700/75">
            <table className="ki-admin-table font-mono text-xs tabular-nums">
              <thead>
                <tr>
                  <th>Punkt</th>
                  <th className="text-right">Moc globalna</th>
                  <th className="text-right">Obrażenia (×ATK)</th>
                  <th className="text-right">Leczenie</th>
                  <th className="text-right">Tarcza</th>
                  <th className="text-right">+HP / +KI</th>
                  <th className="text-right">+ATK / +DEF</th>
                  <th className="text-right">+SPD / +KRYT</th>
                  <th className="text-right">+Regen KI</th>
                </tr>
              </thead>
              <tbody>
                {breakdownRows.map((row, idx) => {
                  const prev = idx > 0 ? breakdownRows[idx - 1] : null;
                  const dmgDelta =
                    prev && row.damageMult > 0
                      ? Math.round((row.damageMult - prev.damageMult) * 100) / 100
                      : 0;
                  return (
                    <tr
                      key={row.rank}
                      className={row.rank === 1 ? "bg-amber-500/[0.06]" : "hover:bg-sky-500/10"}
                    >
                      <td className="font-bold text-amber-300">
                        Pkt {row.rank}/{selectedNode.maxRank}
                      </td>
                      <td className="text-right text-sky-300">{row.powerPct}%</td>
                      <td className="text-right text-orange-300">
                        {row.damageMult > 0 ? (
                          <>
                            ×{row.damageMult}
                            {dmgDelta > 0 && (
                              <span className="ml-1 text-[10px] text-emerald-300">
                                (+{dmgDelta})
                              </span>
                            )}
                          </>
                        ) : (
                          "—"
                        )}
                      </td>
                      <td className="text-right text-emerald-300">
                        {row.healPct > 0 ? `${row.healPct}%` : "—"}
                      </td>
                      <td className="text-right text-cyan-300">
                        {row.shieldPct > 0 ? `${row.shieldPct}%` : "—"}
                      </td>
                      <td className="text-right text-slate-200">
                        {row.hpPct !== 0 || row.kiPct !== 0
                          ? `${row.hpPct ? `+${row.hpPct}% HP` : ""}${row.hpPct && row.kiPct ? " · " : ""}${row.kiPct ? `+${row.kiPct}% KI` : ""}`
                          : "—"}
                      </td>
                      <td className="text-right text-slate-200">
                        {row.atkPct !== 0 || row.defPct !== 0
                          ? `${row.atkPct ? `+${row.atkPct}% ATK` : ""}${row.atkPct && row.defPct ? " · " : ""}${row.defPct ? `+${row.defPct}% DEF` : ""}`
                          : "—"}
                      </td>
                      <td className="text-right text-amber-200">
                        {row.spdPct !== 0 || row.critFlat !== 0
                          ? `${row.spdPct ? `+${row.spdPct}% SPD` : ""}${row.spdPct && row.critFlat ? " · " : ""}${row.critFlat ? `+${row.critFlat}% KRYT` : ""}`
                          : "—"}
                      </td>
                      <td className="text-right text-indigo-300">
                        {row.kiRegenPct !== 0 ? `+${row.kiRegenPct}%` : "—"}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </div>
      </section>
    </div>
  );
}
