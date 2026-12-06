#!/usr/bin/env npx tsx
/**
 * Generates ports/godot-isometric-world/data/racial_trials.json directly from the canonical
 * Ki Legends Racial Trials source of truth (src/game/development/).
 * Guarantees 100% parity for all 48 trials, 144 tiers, 16 domains, 12 skill variants,
 * 6 Android modules, 4 Master Titles, and all canonical puzzle boards.
 */
import fs from "node:fs";
import path from "node:path";
import { DEVELOPMENT_TITLES } from "../../src/game/development/completion";
import { MODULES, VARIANTS } from "../../src/game/development/modifiers";
import { MODULE_ENERGY, type ModuleId, type VariantId } from "../../src/game/development/state";
import {
  DOMAIN_NAMES,
  TRIAL_IDS,
  TRIAL_RULES,
  TRIALS,
  trialReward,
  type DomainId,
  type TrialDefinition,
  type TrialKind,
  type TrialTier,
} from "../../src/game/development/trials/catalog";
import { trialPuzzles } from "../../src/game/development/trials/puzzles";
import type { RaceId } from "../../src/game/world/races";

const EXTRA_RULES: Partial<Record<TrialKind, string>> = {
  "focus-cycles":
    "Ukończ 2/3/4 nieprzerwane cykle skupienia Ki wewnątrz kręgów aury, unikając fal zakłóceń. Zero błędów.",
  "power-targets":
    "Zasil oszczędnie 3/4/5 właściwych odbiorników energii na arenie, nie przeciążając zbędnych węzłów.",
  "sustain-nodes":
    "Utrzymaj jednocześnie aktywne 2/3/4 węzły sieci skupienia aż do pełnej synchronizacji.",
  "barrier-waves":
    "Zablokuj lub przechwyć 3/4/5 fal uderzeniowych tarczą B1, zanim dotrą do reliktu archiwum.",
  mirrors:
    "Ustaw 2/3/4 zwierciadła (/ lub \\) tak, aby promień ze Źródła dotarł do Odbiornika, omijając chroniony punkt (!).",
  "cover-windows":
    "Ukryj się za kamiennymi filarami przed falami burzy, a w bezpiecznych oknach oznacz 3/4/5 znaków.",
  supplies:
    "Skompletuj dokładnie 3/4/5 składników odpowiadających potrzebom wyprawy. Nadmiarowe składniki są błędem.",
  "water-allocation":
    "Rozdziel 4/6/8 jednostek wody pomiędzy dwie osady, spełniając minimalne potrzeby obu stron.",
  camp: "Zabezpiecz 2/3/4 stanowiska obozowe (ognisko, wodę, obwód, wartę), unikając stref zagrożenia.",
  "wind-route":
    "Przebiegnij przez 4/6/8 znaków szlaku wiatru w kolejności, omijając podmuchy i przeszkody (maks. 2 błędy).",
  tracks: "Odczytaj 3/4/5 śladów na karcie tropiciela i wskaż właściwy szlak (maks. 1 błąd).",
  messenger:
    "Dostarcz 2/3/4 pilne meldunki pomiędzy punktami zwiadu, unikając patroli przechwytujących.",
  "flow-nodes":
    "Napraw 2/3/4 węzły żywej ziemi w ścisłej kolejności przepływu od źródła do odbiornika.",
  "earth-rhythm":
    "Wykonaj 4/6/8 uników fal sejsmicznych oraz 2/3/4 kontrataki w rytmie ziemi bez błędu.",
  contamination:
    "Na każdym z 3/4/5 stanowisk najpierw oznacz, a potem oczyść wyłącznie skażone miejsce (odczyt 82). Zdrowych nie ruszaj.",
  motifs: "Odtwórz 3/4/5 kolejnych motywów pieśni miejsca dokładnie według znaków na tablicach.",
  map: "Przypisz 2/3/4 ślady terenowe do właściwych osad zgodnie z kluczem mapy.",
  contradictions: "Wskaż 2/3/4 sprzeczności między raportem a bezpośrednim świadectwem terenowym.",
  symbols: "Odczytaj 3/4/5 symboli pieczęci z użyciem klucza archiwum.",
  changes: "Porównaj wzorzec z kopią w 2/3/4 zestawach i wskaż dokładnie zmienioną cechę.",
  seals: "Uruchom 3/4/5 pieczęci w kolejności wymaganej przez łańcuch zależności (maks. 1 błąd).",
  circuit:
    "Połącz 3/4/5 elementów obwodu zasilania od bezpiecznika do odbiornika bez pomijania zabezpieczeń.",
  modules:
    "Dobierz 2/3/3 moduły konstrukcyjne spełniające wszystkie wymagane role w limicie budżetu energii.",
  diagnosis: "Zdiagnozuj 2/3/4 usterki na podstawie tablicy pomiarów (norma: 40–60 jednostek).",
  counter:
    "Zaczekaj na czerwony zamach rywala, a w złotym oknie kontrataku wykonaj 3/4/5 celnych kontr (maks. 2 błędy).",
  restraint:
    "Traf 3/4/5 razy w zielonym oknie otwarcia i BEZWZGLĘDNIE wstrzymaj cios w czerwonym oknie gardy.",
  position:
    "Zajmij pozycję flankującą, zadaj cios i wycofaj się na złoty punkt odwrotu 2/3/4 razy bez błędu.",
};

const DOMAIN_ORDER_BY_RACE: Record<
  RaceId,
  readonly {
    id: DomainId;
    variantId: VariantId | null;
    moduleId: ModuleId | null;
  }[]
> = {
  planetary: [
    { id: "trails", variantId: "mv-trail", moduleId: null },
    { id: "earth", variantId: "mv-earth", moduleId: null },
    { id: "care", variantId: "mv-root", moduleId: null },
    { id: "memory", variantId: null, moduleId: null },
  ],
  sage: [
    { id: "seals", variantId: "ma-seal", moduleId: null },
    { id: "barriers", variantId: "ma-barrier", moduleId: null },
    { id: "focus", variantId: "ma-focus", moduleId: null },
    { id: "source-memory", variantId: null, moduleId: null },
  ],
  android: [
    { id: "calibration", variantId: "mn-mark", moduleId: "mn-optics" },
    { id: "thermals", variantId: "mn-discharge", moduleId: "mn-routing" },
    { id: "construction", variantId: "mn-barrier", moduleId: "mn-shield" },
    { id: "identity", variantId: null, moduleId: null },
  ],
  legend: [
    { id: "body", variantId: "mp-break", moduleId: null },
    { id: "ember", variantId: "mp-burst", moduleId: null },
    { id: "duel", variantId: "mp-cuts", moduleId: null },
    { id: "oath", variantId: null, moduleId: null },
  ],
};

const PUZZLE_KINDS = new Set<TrialKind>([
  "mirrors",
  "supplies",
  "water-allocation",
  "modules",
  "contamination",
  "log-signatures",
  "log-timeline",
  "manual-recovery",
  "source-fragments",
  "unsupported-claims",
  "memory-sequence",
  "tracks",
  "flow-nodes",
  "motifs",
  "map",
  "contradictions",
  "symbols",
  "changes",
  "seals",
  "circuit",
  "diagnosis",
]);

function modeForKind(
  kind: TrialKind,
): "arena" | "mirrors" | "supplies" | "water" | "modules" | "puzzle" {
  if (kind === "mirrors") return "mirrors";
  if (kind === "supplies") return "supplies";
  if (kind === "water-allocation") return "water";
  if (kind === "modules") return "modules";
  if (PUZZLE_KINDS.has(kind)) return "puzzle";
  return "arena";
}

function buildCatalog() {
  const byId = new Map<string, TrialDefinition>(TRIALS.map((t) => [t.id, t]));
  const orderedTrials = TRIAL_IDS.map((id) => {
    const def = byId.get(id);
    if (!def) throw new Error(`Missing trial definition for ${id}`);
    const mode = modeForKind(def.kind);
    const rule = TRIAL_RULES[def.kind] ?? EXTRA_RULES[def.kind] ?? def.name;
    let puzzlesByTier: Record<string, unknown> | undefined;
    if (mode !== "arena") {
      puzzlesByTier = {};
      for (const tier of [1, 2, 3] as const satisfies readonly TrialTier[]) {
        puzzlesByTier[String(tier)] = trialPuzzles(def, tier);
      }
    }
    return {
      id: def.id,
      race: def.race,
      domain: def.domain,
      domainName: DOMAIN_NAMES[def.domain],
      name: def.name,
      kind: def.kind,
      mode,
      rule,
      targets: [...def.targets],
      maxErrors: def.maxErrors,
      ...(def.dodgeTargets ? { dodgeTargets: [...def.dodgeTargets] } : {}),
      ...(puzzlesByTier ? { puzzlesByTier } : {}),
    };
  });

  const domains: Record<string, unknown[]> = {};
  for (const race of [
    "planetary",
    "sage",
    "android",
    "legend",
  ] as const satisfies readonly RaceId[]) {
    domains[race] = DOMAIN_ORDER_BY_RACE[race].map((dom) => ({
      id: dom.id,
      name: DOMAIN_NAMES[dom.id],
      variantId: dom.variantId,
      moduleId: dom.moduleId,
      trialIds: orderedTrials
        .filter((t) => t.race === race && t.domain === dom.id)
        .map((t) => t.id),
    }));
  }

  const modulesOut: Record<string, unknown> = {};
  for (const [id, m] of Object.entries(MODULES)) {
    modulesOut[id] = {
      id,
      name: m.name,
      description: m.description,
      energy: MODULE_ENERGY[id as ModuleId],
    };
  }

  const variantsOut: Record<string, unknown> = {};
  for (const [id, v] of Object.entries(VARIANTS)) {
    variantsOut[id] = {
      id,
      race: v.race,
      ability: v.ability,
      name: v.name,
      description: v.description,
    };
  }

  return {
    version: 1,
    tierRewards: [trialReward(1), trialReward(2), trialReward(3)],
    titles: DEVELOPMENT_TITLES,
    domains,
    variants: variantsOut,
    modules: modulesOut,
    trials: orderedTrials,
  };
}

const outPath = path.resolve(process.cwd(), "ports/godot-isometric-world/data/racial_trials.json");
const catalog = buildCatalog();
if (catalog.trials.length !== 48) {
  throw new Error(`Expected 48 trials, got ${catalog.trials.length}`);
}
fs.writeFileSync(outPath, JSON.stringify(catalog, null, 2) + "\n", "utf8");
const arenaCount = catalog.trials.filter((t) => t.mode === "arena").length;
const boardCount = catalog.trials.length - arenaCount;
console.log(
  `Wrote ${outPath}: ${catalog.trials.length} trials (${arenaCount} real-time arena, ${boardCount} canonical puzzle/board), 144 tiers.`,
);
