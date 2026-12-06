import { z } from "zod";
import { BRANCH_NAMES, KIT_NODES, RACE_BASE } from "./kit/nodes.generated";
import earlyQuestsRaw from "./earlyQuests.generated.json";

export const PROGRESSION_RACES = ["legend", "planetary", "sage", "android"] as const;
export type ProgressionRace = (typeof PROGRESSION_RACES)[number];

export const PROGRESSION_LEVEL_MAX = 50;

export const SKILL_NODE_TYPES = [
  "starting",
  "active",
  "passive",
  "choice",
  "ultimate",
  "ki-mode",
] as const;
export type SkillNodeKind = (typeof SKILL_NODE_TYPES)[number];

export const SKILL_BRANCH_KEYS = ["core", "A", "B", "C", "ki-mode"] as const;
export type SkillBranchKey = (typeof SKILL_BRANCH_KEYS)[number];

export type RaceMeta = {
  id: ProgressionRace;
  name: string;
  continent: "pyra" | "verdant" | "aether" | "nexus";
  continentName: string;
  role: string;
  accent: string;
  branches: Record<"A" | "B" | "C", string>;
};

export const PROGRESSION_RACE_META: Record<ProgressionRace, RaceMeta> = {
  legend: {
    id: "legend",
    name: "Legendy",
    continent: "pyra",
    continentName: "Pyra",
    role: RACE_BASE.legend.role,
    accent: "#f97316",
    branches: BRANCH_NAMES.legend,
  },
  planetary: {
    id: "planetary",
    name: "Planetarianie",
    continent: "verdant",
    continentName: "Verdantia",
    role: RACE_BASE.planetary.role,
    accent: "#22c55e",
    branches: BRANCH_NAMES.planetary,
  },
  sage: {
    id: "sage",
    name: "Mędrcy",
    continent: "aether",
    continentName: "Aetheria",
    role: RACE_BASE.sage.role,
    accent: "#38bdf8",
    branches: BRANCH_NAMES.sage,
  },
  android: {
    id: "android",
    name: "Androidy",
    continent: "nexus",
    continentName: "Nexus-9",
    role: RACE_BASE.android.role,
    accent: "#a855f7",
    branches: BRANCH_NAMES.android,
  },
};

export const CONTINENT_TO_RACE: Record<"pyra" | "verdant" | "aether" | "nexus", ProgressionRace> = {
  pyra: "legend",
  verdant: "planetary",
  aether: "sage",
  nexus: "android",
};

/** Canonical Lv.1..20 XP curve (+100% jump from Lv.3+ applied). */
const CANONICAL_XP_1_20: readonly number[] = [
  180, // 1 -> 2
  300, // 2 -> 3
  1080, // 3 -> 4 (+100%)
  1480, // 4 -> 5 (+100%)
  1960, // 5 -> 6 (+100%)
  2500, // 6 -> 7 (+100%)
  3080, // 7 -> 8 (+100%)
  3700, // 8 -> 9 (+100%)
  4360, // 9 -> 10 (+100%)
  5080, // 10 -> 11 (+100%)
  5860, // 11 -> 12 (+100%)
  6680, // 12 -> 13 (+100%)
  7540, // 13 -> 14 (+100%)
  8440, // 14 -> 15 (+100%)
  9400, // 15 -> 16 (+100%)
  10420, // 16 -> 17 (+100%)
  11480, // 17 -> 18 (+100%)
  12580, // 18 -> 19 (+100%)
  13720, // 19 -> 20 (+100%)
  14880, // 20 -> 21 (+100%)
];

export const DEFAULT_XP_BY_LEVEL_50: readonly number[] = Array.from(
  { length: PROGRESSION_LEVEL_MAX },
  (_, index) => {
    const level = index + 1;
    if (level <= CANONICAL_XP_1_20.length) return CANONICAL_XP_1_20[level - 1]!;
    return 14880 + (level - 20) * 1560;
  },
);

export const RaceProgressionSpecSchema = z
  .object({
    base: z
      .object({
        hp: z.number().finite().min(10).max(100_000),
        ki: z.number().finite().min(0).max(100_000),
        attack: z.number().finite().min(1).max(10_000),
        defense: z.number().finite().min(0).max(10_000),
        speed: z.number().finite().min(10).max(2_000),
        kiRegen: z.number().finite().min(0).max(1_000),
        critPct: z.number().finite().min(0).max(100),
      })
      .strict(),
    perLevel: z
      .object({
        hp: z.number().finite().min(0).max(5_000),
        ki: z.number().finite().min(0).max(5_000),
        attack: z.number().finite().min(0).max(1_000),
        defense: z.number().finite().min(0).max(1_000),
        /** Percentage of base movement speed gained per level (e.g., 5 = +5% / level). */
        speedBonusPct: z.number().finite().min(0).max(50),
        /** Level at which movement speed % growth stops (default 20 = +95% cap). */
        speedCapLevel: z.number().int().min(1).max(PROGRESSION_LEVEL_MAX),
        kiRegen: z.number().finite().min(0).max(100),
        /** Percentage points of crit chance gained per level (e.g., 0.3 = +0.3% / level). */
        critPct: z.number().finite().min(0).max(20),
        freeStatPoints: z.number().int().min(0).max(50),
        skillPoints: z.number().int().min(0).max(20),
      })
      .strict(),
  })
  .strict();

export type RaceProgressionSpec = z.infer<typeof RaceProgressionSpecSchema>;

export const EarlyQuestBalanceSchema = z
  .object({
    /** Multiplier in PERCENT for Lv.1-5 quest XP rewards (100 = 100% base). */
    xpScalePct: z.number().finite().min(10).max(500),
    /** Multiplier in PERCENT for Lv.1-5 quest gold rewards (100 = 100% base). */
    goldScalePct: z.number().finite().min(10).max(500),
  })
  .strict();

export type EarlyQuestBalance = z.infer<typeof EarlyQuestBalanceSchema>;

/** What 1 free Stat Point grants when allocated on the Character Sheet [I]. */
export const StatPointGainsSchema = z
  .object({
    hp: z.number().finite().min(0).max(500),
    ki: z.number().finite().min(0).max(500),
    atk: z.number().finite().min(0).max(200),
    def: z.number().finite().min(0).max(200),
    spd: z.number().finite().min(0).max(200),
    crit: z.number().finite().min(0).max(25),
  })
  .strict();

export type StatPointGains = z.infer<typeof StatPointGainsSchema>;

/** Global per-point scaling rule for skill ranks (canonical owner rule: 50% at Pt 1, +10% per extra point). */
export const SkillRankScalingSchema = z
  .object({
    firstPointPowerPct: z.number().finite().min(10).max(300),
    perExtraPointPct: z.number().finite().min(0).max(100),
    defaultMaxRank: z.number().int().min(1).max(20),
  })
  .strict();

export type SkillRankScaling = z.infer<typeof SkillRankScalingSchema>;

/** Fully editable definition of a single skill tree node (all 29 nodes × 4 races = 116 nodes). */
export const SkillNodeBalanceSchema = z
  .object({
    id: z.string().min(1).max(12),
    branch: z.enum(SKILL_BRANCH_KEYS),
    name: z.string().min(1).max(80),
    type: z.enum(SKILL_NODE_TYPES),
    minLevel: z.number().int().min(1).max(PROGRESSION_LEVEL_MAX),
    maxRank: z.number().int().min(1).max(20),
    requires: z.array(z.string().min(1).max(12)).max(6),
    excludes: z.string().min(1).max(12).nullable(),
    // Combat / active parameters
    kiCost: z.number().finite().min(0).max(500),
    cooldownSec: z.number().finite().min(0).max(600),
    damageMult: z.number().finite().min(0).max(50),
    perPointDamagePct: z.number().finite().min(0).max(200),
    durationSec: z.number().finite().min(0).max(300),
    radius: z.number().finite().min(0).max(2_000),
    healPct: z.number().finite().min(0).max(200),
    shieldPct: z.number().finite().min(0).max(300),
    // Passive / stat modifiers applied per rank
    hpPct: z.number().finite().min(-50).max(200),
    kiPct: z.number().finite().min(-50).max(200),
    atkPct: z.number().finite().min(-50).max(200),
    defPct: z.number().finite().min(-50).max(200),
    spdPct: z.number().finite().min(-50).max(200),
    critFlat: z.number().finite().min(-50).max(100),
    kiRegenPct: z.number().finite().min(-50).max(300),
    kiCostReductionPct: z.number().finite().min(0).max(90),
    cooldownReductionPct: z.number().finite().min(0).max(90),
    perPointBonusPct: z.number().finite().min(0).max(200),
    description: z.string().max(400),
  })
  .strict();

export type SkillNodeBalance = z.infer<typeof SkillNodeBalanceSchema>;

export const TrainingMasteryTierSchema = z
  .object({
    minAllStats: z.number().int().min(1).max(300),
    title: z.string().min(1).max(40),
    hpBonus: z.number().finite().min(0).max(5_000),
    atkBonus: z.number().finite().min(0).max(500),
    defBonus: z.number().finite().min(0).max(500),
    oocRegenPct: z.number().finite().min(0).max(200),
  })
  .strict();

export type TrainingMasteryTier = z.infer<typeof TrainingMasteryTierSchema>;

/** Complete editable City Training System (Arena + Hall/Sanctuary). */
export const TrainingBalanceSchema = z
  .object({
    enabled: z.boolean(),
    /** XP granted per training session (canonical default: 0 — boosts stats without leveling). */
    grantsXp: z.number().int().min(0).max(5_000),
    /** Cooldown in seconds between training sessions ("co ile czasu trening"). */
    cooldownSec: z.number().int().min(0).max(3_600),
    /** Number of FREE sessions per stat before gold cost begins. */
    freeSessionsPerStat: z.number().int().min(0).max(50),
    /** Gold cost of the first paid session after free sessions. */
    baseGoldCost: z.number().int().min(0).max(50_000),
    /** Additional gold cost per subsequent paid session. */
    goldCostStep: z.number().int().min(0).max(10_000),
    /** Max training sessions per stat at Level 1. */
    capBase: z.number().int().min(1).max(100),
    /** Additional max sessions per stat unlocked with each hero level. */
    capPerLevel: z.number().int().min(0).max(20),
    /** Bonus HP & KI restore % granted when completing a Perfect Focus Drill series. */
    perfectDrillHealPct: z.number().finite().min(0).max(100),
    /** Permanent stat gain granted by 1 training session of each discipline. */
    perSession: z
      .object({
        hp: z.number().finite().min(0).max(1_000),
        ki: z.number().finite().min(0).max(1_000),
        kiRegen: z.number().finite().min(0).max(20),
        atk: z.number().finite().min(0).max(200),
        def: z.number().finite().min(0).max(200),
        spd: z.number().finite().min(0).max(200),
        crit: z.number().finite().min(0).max(20),
      })
      .strict(),
    /** 4 City Mastery Rank thresholds & permanent bonuses (unlocked when ALL 6 stats reach minAllStats). */
    masteryTiers: z.array(TrainingMasteryTierSchema).length(4),
    /** Sanctuary / Hall City Blessings configuration. */
    blessings: z
      .object({
        durationMin: z.number().int().min(1).max(240),
        marchSpeedPct: z.number().finite().min(0).max(100),
        mightAtkDefPct: z.number().finite().min(0).max(100),
        focusKiRegenPct: z.number().finite().min(0).max(200),
      })
      .strict(),
  })
  .strict();

export type TrainingBalance = z.infer<typeof TrainingBalanceSchema>;

export const ProgressionBalanceConfigSchema = z
  .object({
    version: z.literal(1),
    xpByLevel: z.array(z.number().int().min(10).max(5_000_000)).length(PROGRESSION_LEVEL_MAX),
    startingFreeStatPoints: z.number().int().min(0).max(100),
    startingSkillPoints: z.number().int().min(0).max(50),
    statPointGains: StatPointGainsSchema,
    races: z
      .object({
        legend: RaceProgressionSpecSchema,
        planetary: RaceProgressionSpecSchema,
        sage: RaceProgressionSpecSchema,
        android: RaceProgressionSpecSchema,
      })
      .strict(),
    earlyQuests: z
      .object({
        legend: EarlyQuestBalanceSchema,
        planetary: EarlyQuestBalanceSchema,
        sage: EarlyQuestBalanceSchema,
        android: EarlyQuestBalanceSchema,
      })
      .strict(),
    skillRankScaling: SkillRankScalingSchema,
    skillTrees: z
      .object({
        legend: z.array(SkillNodeBalanceSchema).min(1).max(40),
        planetary: z.array(SkillNodeBalanceSchema).min(1).max(40),
        sage: z.array(SkillNodeBalanceSchema).min(1).max(40),
        android: z.array(SkillNodeBalanceSchema).min(1).max(40),
      })
      .strict(),
    training: TrainingBalanceSchema,
  })
  .strict();

export type ProgressionBalanceConfig = z.infer<typeof ProgressionBalanceConfigSchema>;

export type StoredProgressionBalance = {
  config: ProgressionBalanceConfig;
  updatedAt: string | null;
  updatedBy: string | null;
  revision: number;
};

function defaultRaceSpec(race: ProgressionRace): RaceProgressionSpec {
  const src = RACE_BASE[race];
  return {
    base: {
      hp: src.base.hp,
      ki: src.base.ki,
      attack: src.base.attack,
      defense: src.base.defense,
      speed: src.base.speed,
      kiRegen: src.base.kiRegen,
      critPct: src.base.criticalChancePercent,
    },
    perLevel: {
      hp: src.perLevel.hp,
      ki: src.perLevel.ki,
      attack: src.perLevel.attack,
      defense: src.perLevel.defense,
      speedBonusPct: 5,
      speedCapLevel: 20,
      kiRegen: src.perLevel.kiRegen,
      critPct: src.perLevel.criticalChancePercent,
      freeStatPoints: 3,
      skillPoints: 1,
    },
  };
}

export function createDefaultStatPointGains(): StatPointGains {
  return {
    hp: 25,
    ki: 15,
    atk: 5,
    def: 4,
    spd: 15,
    crit: 2,
  };
}

export function createDefaultSkillRankScaling(): SkillRankScaling {
  return {
    firstPointPowerPct: 50,
    perExtraPointPct: 10,
    defaultMaxRank: 10,
  };
}

export function createDefaultTrainingBalance(): TrainingBalance {
  return {
    enabled: true,
    grantsXp: 0,
    cooldownSec: 8,
    freeSessionsPerStat: 3,
    baseGoldCost: 25,
    goldCostStep: 10,
    capBase: 3,
    capPerLevel: 2,
    perfectDrillHealPct: 20,
    perSession: {
      hp: 12,
      ki: 8,
      kiRegen: 0.08,
      atk: 2,
      def: 1.5,
      spd: 6,
      crit: 0.6,
    },
    masteryTiers: [
      {
        minAllStats: 3,
        title: "Adept Miasta",
        hpBonus: 0,
        atkBonus: 0,
        defBonus: 0,
        oocRegenPct: 5,
      },
      {
        minAllStats: 6,
        title: "Wojownik Miasta",
        hpBonus: 10,
        atkBonus: 2,
        defBonus: 2,
        oocRegenPct: 10,
      },
      {
        minAllStats: 10,
        title: "Weteran Stolicy",
        hpBonus: 25,
        atkBonus: 4,
        defBonus: 4,
        oocRegenPct: 15,
      },
      {
        minAllStats: 15,
        title: "Mistrz Ki",
        hpBonus: 50,
        atkBonus: 8,
        defBonus: 6,
        oocRegenPct: 20,
      },
    ],
    blessings: {
      durationMin: 15,
      marchSpeedPct: 15,
      mightAtkDefPct: 10,
      focusKiRegenPct: 25,
    },
  };
}

type CanonicalPassivePatch = Partial<
  Pick<
    SkillNodeBalance,
    | "hpPct"
    | "kiPct"
    | "atkPct"
    | "defPct"
    | "spdPct"
    | "critFlat"
    | "kiRegenPct"
    | "kiCostReductionPct"
    | "cooldownReductionPct"
  >
>;

/** Canonical passive stat values matching economy.ts + rpg_hud.gd (annex 22.10.2026). */
const CANONICAL_NODE_PASSIVES: Record<ProgressionRace, Record<string, CanonicalPassivePatch>> = {
  planetary: {
    A2: { spdPct: 6 },
    A6: { critFlat: 5 },
    A8: { cooldownReductionPct: 30 },
    B2: { kiRegenPct: 15 },
    B3: { defPct: 8 },
    C2: { hpPct: 10 },
  },
  sage: {
    A3: { cooldownReductionPct: 20 },
    A6: { critFlat: 8 },
    B2: { defPct: 10 },
    C2: { kiPct: 15 },
    C3: { kiRegenPct: 12, kiCostReductionPct: 8 },
  },
  android: {
    A2: { critFlat: 6 },
    B2: { defPct: 8 },
    B8: { cooldownReductionPct: 35 },
    C5: { kiPct: 12 },
    C6: { kiCostReductionPct: 20 },
  },
  legend: {
    A5: { atkPct: 8 },
    A6: { critFlat: 6 },
    B2: { defPct: 8 },
    B3: { hpPct: 10 },
    C6: { kiRegenPct: 25 },
  },
};

function parseNum(raw: string | undefined): number {
  if (!raw) return 0;
  const n = Number(raw.replace(",", "."));
  return Number.isFinite(n) ? n : 0;
}

function branchForNodeId(id: string): SkillBranchKey {
  if (id === "R") return "core";
  if (id === "T") return "ki-mode";
  if (id.startsWith("A")) return "A";
  if (id.startsWith("B")) return "B";
  return "C";
}

function defaultSkillTreeForRace(race: ProgressionRace): SkillNodeBalance[] {
  const nodes = KIT_NODES[race];
  const passives = CANONICAL_NODE_PASSIVES[race];
  return nodes.map((n) => {
    const t = n.text;
    const kiCost = parseNum(/(\d+(?:[.,]\d+)?)\s*Ki\b/i.exec(t)?.[1]);
    const cooldownSec = parseNum(/odn\.\s*(\d+(?:[.,]\d+)?)\s*s\b/i.exec(t)?.[1]);
    const damageMult = parseNum(/×(\d+(?:[.,]\d+)?)/i.exec(t)?.[1]);
    const durationSec = parseNum(
      /(?:przez|na|trwa|kanałowanie|^)\s*(\d+(?:[.,]\d+)?)\s*s\b/i.exec(t)?.[1],
    );
    const radius = parseNum(
      /(?:promień|zasięg|zryw[^0-9]*|doskok[^0-9]*)\s*(\d+)\s*j\./i.exec(t)?.[1],
    );
    const healPct = parseNum(/lecz\w*\s+(?:o\s+)?(\d+(?:[.,]\d+)?)%/i.exec(t)?.[1]);
    const shieldPct = parseNum(
      /(?:osłon|tarcz|barier)\w*[^0-9]{0,24}(\d+(?:[.,]\d+)?)%/i.exec(t)?.[1],
    );
    const p = passives[n.id] ?? {};
    const isSinglePoint = n.type === "starting" || n.type === "choice";

    return {
      id: n.id,
      branch: branchForNodeId(n.id),
      name: n.name,
      type: n.type,
      minLevel: n.minLevel,
      maxRank: isSinglePoint ? 1 : 10,
      requires: [...n.requires],
      excludes: n.excludes ?? null,
      kiCost,
      cooldownSec,
      damageMult,
      perPointDamagePct: damageMult > 0 ? 10 : 0,
      durationSec,
      radius,
      healPct,
      shieldPct,
      hpPct: p.hpPct ?? 0,
      kiPct: p.kiPct ?? 0,
      atkPct: p.atkPct ?? 0,
      defPct: p.defPct ?? 0,
      spdPct: p.spdPct ?? 0,
      critFlat: p.critFlat ?? 0,
      kiRegenPct: p.kiRegenPct ?? 0,
      kiCostReductionPct: p.kiCostReductionPct ?? 0,
      cooldownReductionPct: p.cooldownReductionPct ?? 0,
      perPointBonusPct: isSinglePoint ? 0 : 10,
      description: n.text,
    };
  });
}

export function createDefaultSkillTrees(): Record<ProgressionRace, SkillNodeBalance[]> {
  return {
    legend: defaultSkillTreeForRace("legend"),
    planetary: defaultSkillTreeForRace("planetary"),
    sage: defaultSkillTreeForRace("sage"),
    android: defaultSkillTreeForRace("android"),
  };
}

export function createDefaultProgressionBalance(): ProgressionBalanceConfig {
  return {
    version: 1,
    xpByLevel: [...DEFAULT_XP_BY_LEVEL_50],
    startingFreeStatPoints: 5,
    startingSkillPoints: 1,
    statPointGains: createDefaultStatPointGains(),
    races: {
      legend: defaultRaceSpec("legend"),
      planetary: defaultRaceSpec("planetary"),
      sage: defaultRaceSpec("sage"),
      android: defaultRaceSpec("android"),
    },
    earlyQuests: {
      legend: { xpScalePct: 100, goldScalePct: 100 },
      planetary: { xpScalePct: 100, goldScalePct: 100 },
      sage: { xpScalePct: 100, goldScalePct: 100 },
      android: { xpScalePct: 100, goldScalePct: 100 },
    },
    skillRankScaling: createDefaultSkillRankScaling(),
    skillTrees: createDefaultSkillTrees(),
    training: createDefaultTrainingBalance(),
  };
}

/**
 * Backward-compatible validator/normalizer: fills missing new sections (`statPointGains`,
 * `skillRankScaling`, `skillTrees`, `training`) with canonical defaults for older persisted
 * `progression-balance.json` files while still strictly rejecting malformed payloads.
 */
export function normalizeProgressionBalanceConfig(raw: unknown): ProgressionBalanceConfig {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) {
    return ProgressionBalanceConfigSchema.parse(raw);
  }
  const obj = raw as Record<string, unknown>;
  const defaults = createDefaultProgressionBalance();
  const merged = {
    ...obj,
    statPointGains: obj["statPointGains"] ?? defaults.statPointGains,
    skillRankScaling: obj["skillRankScaling"] ?? defaults.skillRankScaling,
    skillTrees: obj["skillTrees"] ?? defaults.skillTrees,
    training: obj["training"] ?? defaults.training,
  };
  return ProgressionBalanceConfigSchema.parse(merged);
}

export function cloneProgressionBalance(
  config: ProgressionBalanceConfig,
): ProgressionBalanceConfig {
  return normalizeProgressionBalanceConfig(JSON.parse(JSON.stringify(config)));
}

export function xpNeededFromConfig(config: ProgressionBalanceConfig, level: number): number {
  const lv = Math.max(1, Math.min(100, Math.floor(level)));
  if (lv <= config.xpByLevel.length) return config.xpByLevel[lv - 1]!;
  const last = config.xpByLevel[config.xpByLevel.length - 1]!;
  const prev = config.xpByLevel[config.xpByLevel.length - 2] ?? last - 1560;
  const step = Math.max(100, last - prev);
  return Math.round(last + (lv - config.xpByLevel.length) * step);
}

export type SkillPointBreakdownRow = {
  rank: number;
  powerPct: number;
  damageMult: number;
  healPct: number;
  shieldPct: number;
  hpPct: number;
  kiPct: number;
  atkPct: number;
  defPct: number;
  spdPct: number;
  critFlat: number;
  kiRegenPct: number;
};

/** Computes exact per-point effect progression (Point 1 .. maxRank) for a skill node. */
export function computeSkillNodePointBreakdown(
  node: SkillNodeBalance,
  scaling: SkillRankScaling,
): SkillPointBreakdownRow[] {
  const rows: SkillPointBreakdownRow[] = [];
  const maxR = Math.max(1, Math.min(20, Math.floor(node.maxRank)));
  const r2 = (v: number) => Math.round(v * 100) / 100;

  for (let rank = 1; rank <= maxR; rank++) {
    const extraSteps = rank - 1;
    const powerFactor =
      (scaling.firstPointPowerPct / 100) * (1 + (scaling.perExtraPointPct / 100) * extraSteps);
    const dmgScale = 1 + (node.perPointDamagePct / 100) * extraSteps;
    const bonusScale = 1 + (node.perPointBonusPct / 100) * extraSteps;
    const effectiveDamage =
      node.damageMult > 1
        ? r2(1 + (node.damageMult - 1) * powerFactor * dmgScale)
        : r2(node.damageMult * powerFactor * dmgScale);

    rows.push({
      rank,
      powerPct: r2(powerFactor * 100),
      damageMult: node.damageMult > 0 ? effectiveDamage : 0,
      healPct: r2(node.healPct * bonusScale),
      shieldPct: r2(node.shieldPct * bonusScale),
      hpPct: r2(node.hpPct * bonusScale),
      kiPct: r2(node.kiPct * bonusScale),
      atkPct: r2(node.atkPct * bonusScale),
      defPct: r2(node.defPct * bonusScale),
      spdPct: r2(node.spdPct * bonusScale),
      critFlat: r2(node.critFlat * bonusScale),
      kiRegenPct: r2(node.kiRegenPct * bonusScale),
    });
  }
  return rows;
}

export type TrainingSessionPreviewRow = {
  session: number;
  goldCost: number;
  cumulativeGold: number;
  minHeroLevel: number;
  cumulativeWaitSec: number;
  hpTotal: number;
  kiTotal: number;
  kiRegenTotal: number;
  atkTotal: number;
  defTotal: number;
  spdTotal: number;
  critTotal: number;
  masteryTitle: string;
};

/** Computes session-by-session City Training costs, time, required level & cumulative gains. */
export function computeTrainingSessionPreview(
  training: TrainingBalance,
  maxSessions = 20,
): TrainingSessionPreviewRow[] {
  const rows: TrainingSessionPreviewRow[] = [];
  let cumulativeGold = 0;
  const r2 = (v: number) => Math.round(v * 100) / 100;
  const sortedTiers = [...training.masteryTiers].sort((a, b) => b.minAllStats - a.minAllStats);

  for (let s = 1; s <= maxSessions; s++) {
    const prevCount = s - 1;
    const goldCost =
      prevCount < training.freeSessionsPerStat
        ? 0
        : training.baseGoldCost +
          (prevCount - training.freeSessionsPerStat) * training.goldCostStep;
    cumulativeGold += goldCost;
    const minHeroLevel =
      s <= training.capBase
        ? 1
        : training.capPerLevel <= 0
          ? PROGRESSION_LEVEL_MAX
          : Math.min(
              PROGRESSION_LEVEL_MAX,
              1 + Math.ceil((s - training.capBase) / training.capPerLevel),
            );
    const tier = sortedTiers.find((t) => s >= t.minAllStats);
    const mHp = tier?.hpBonus ?? 0;
    const mAtk = tier?.atkBonus ?? 0;
    const mDef = tier?.defBonus ?? 0;

    rows.push({
      session: s,
      goldCost,
      cumulativeGold,
      minHeroLevel,
      cumulativeWaitSec: Math.max(0, s - 1) * training.cooldownSec,
      hpTotal: Math.round(s * training.perSession.hp + mHp),
      kiTotal: Math.round(s * training.perSession.ki),
      kiRegenTotal: r2(s * training.perSession.kiRegen),
      atkTotal: Math.round(s * training.perSession.atk + mAtk),
      defTotal: Math.ceil(s * training.perSession.def) + Math.round(mDef),
      spdTotal: Math.round(s * training.perSession.spd),
      critTotal: r2(s * training.perSession.crit),
      masteryTitle: tier?.title ?? "Rekrut",
    });
  }
  return rows;
}

export type ProgressionLevelRow = {
  level: number;
  transitionLabel: string;
  xpNeeded: number;
  cumulativeXpToReach: number;
  hp: number;
  hpDelta: number;
  ki: number;
  kiDelta: number;
  attack: number;
  attackDelta: number;
  defense: number;
  defenseDelta: number;
  speedBase: number;
  speedBonusPct: number;
  speedStepPct: number;
  speedEffective: number;
  kiRegen: number;
  kiRegenDelta: number;
  critPct: number;
  critDeltaPct: number;
  freeStatPointsTotal: number;
  freeStatPointsDelta: number;
  skillPointsTotal: number;
  skillPointsDelta: number;
};

const round1 = (n: number) => Math.round(n * 10) / 10;
const round2 = (n: number) => Math.round(n * 100) / 100;

/** Computes the complete Lv.1..50 stat & XP progression table for a race. */
export function computeRaceProgressionTable(
  config: ProgressionBalanceConfig,
  race: ProgressionRace,
): ProgressionLevelRow[] {
  const spec = config.races[race];
  const rows: ProgressionLevelRow[] = [];
  let cumulativeXp = 0;

  for (let level = 1; level <= PROGRESSION_LEVEL_MAX; level++) {
    const lvOff = level - 1;
    const speedSteps = Math.min(lvOff, Math.max(0, spec.perLevel.speedCapLevel - 1));
    const speedBonusPct = round2(speedSteps * spec.perLevel.speedBonusPct);
    const prevSpeedSteps = Math.min(
      Math.max(0, lvOff - 1),
      Math.max(0, spec.perLevel.speedCapLevel - 1),
    );
    const speedStepPct =
      level === 1 ? 0 : round2((speedSteps - prevSpeedSteps) * spec.perLevel.speedBonusPct);

    const hp = Math.round(spec.base.hp + spec.perLevel.hp * lvOff);
    const ki = Math.round(spec.base.ki + spec.perLevel.ki * lvOff);
    const attack = round1(spec.base.attack + spec.perLevel.attack * lvOff);
    const defense = round1(spec.base.defense + spec.perLevel.defense * lvOff);
    const speedEffective = Math.round(spec.base.speed * (1 + speedBonusPct / 100));
    const kiRegen = round2(spec.base.kiRegen + spec.perLevel.kiRegen * lvOff);
    const critPct = round2(Math.min(100, spec.base.critPct + spec.perLevel.critPct * lvOff));
    const freeStatPointsTotal =
      config.startingFreeStatPoints + lvOff * spec.perLevel.freeStatPoints;
    const skillPointsTotal = config.startingSkillPoints + lvOff * spec.perLevel.skillPoints;
    const xpNeeded = config.xpByLevel[level - 1]!;

    rows.push({
      level,
      transitionLabel:
        level < PROGRESSION_LEVEL_MAX ? `Poziom ${level}→${level + 1}` : `Poziom ${level}→51`,
      xpNeeded,
      cumulativeXpToReach: cumulativeXp,
      hp,
      hpDelta: level === 1 ? 0 : round1(spec.perLevel.hp),
      ki,
      kiDelta: level === 1 ? 0 : round1(spec.perLevel.ki),
      attack,
      attackDelta: level === 1 ? 0 : round1(spec.perLevel.attack),
      defense,
      defenseDelta: level === 1 ? 0 : round1(spec.perLevel.defense),
      speedBase: spec.base.speed,
      speedBonusPct,
      speedStepPct,
      speedEffective,
      kiRegen,
      kiRegenDelta: level === 1 ? 0 : round2(spec.perLevel.kiRegen),
      critPct,
      critDeltaPct: level === 1 ? 0 : round2(spec.perLevel.critPct),
      freeStatPointsTotal,
      freeStatPointsDelta: level === 1 ? 0 : spec.perLevel.freeStatPoints,
      skillPointsTotal,
      skillPointsDelta: level === 1 ? 0 : spec.perLevel.skillPoints,
    });

    cumulativeXp += xpNeeded;
  }

  return rows;
}

type Stage4QuestEntry = {
  id: string;
  title: string;
  continent: string;
  category: string;
  minLevel: number;
  xp: number;
  coins: number;
};

const STAGE4_EARLY_QUESTS: readonly Stage4QuestEntry[] =
  earlyQuestsRaw as readonly Stage4QuestEntry[];

export type EarlyLevelRaceCell = {
  questCount: number;
  prologueCount: number;
  questXp: number;
  prologueXp: number;
  questGold: number;
  prologueGold: number;
  xpCoveragePct: number;
};

export type EarlyLevelComparisonRow = {
  level: 1 | 2 | 3 | 4 | 5;
  label: string;
  transitionLabel: string;
  xpRequired: number;
  cumulativeXpToReach: number;
  byRace: Record<ProgressionRace, EarlyLevelRaceCell>;
};

export type EarlyRaceSummary = {
  race: ProgressionRace;
  name: string;
  continent: "pyra" | "verdant" | "aether" | "nexus";
  continentName: string;
  accent: string;
  xpToReachLv5: number;
  xpThroughLv5: number;
  totalQuestsLv1to5: number;
  prologueQuestsCount: number;
  totalQuestXpLv1to5: number;
  prologueXp: number;
  totalQuestGoldLv1to5: number;
  prologueGold: number;
  xpCoverageToLv5Pct: number;
  avgGoldPerQuest: number;
  xpScalePct: number;
  goldScalePct: number;
};

export type EarlyBalanceDashboard = {
  levels: EarlyLevelComparisonRow[];
  raceSummaries: EarlyRaceSummary[];
  maxLevelXp: number;
  maxLevelGold: number;
};

/** Computes real-time Lv.1–5 XP requirements vs quest XP & gold rewards across all 4 races. */
export function computeEarlyBalanceDashboard(
  config: ProgressionBalanceConfig,
): EarlyBalanceDashboard {
  const levels: EarlyLevelComparisonRow[] = [];
  let cumulative = 0;
  let maxLevelXp = 1;
  let maxLevelGold = 1;

  for (const level of [1, 2, 3, 4, 5] as const) {
    const xpRequired = config.xpByLevel[level - 1]!;
    maxLevelXp = Math.max(maxLevelXp, xpRequired);
    const byRace = {} as Record<ProgressionRace, EarlyLevelRaceCell>;

    for (const race of PROGRESSION_RACES) {
      const meta = PROGRESSION_RACE_META[race];
      const scale = config.earlyQuests[race];
      const matching = STAGE4_EARLY_QUESTS.filter(
        (q) => q.continent === meta.continent && q.minLevel === level,
      );
      const prologue = matching.filter((q) => q.id.startsWith("O-"));
      const rawXp = matching.reduce((s, q) => s + q.xp, 0);
      const rawGold = matching.reduce((s, q) => s + q.coins, 0);
      const rawPrologueXp = prologue.reduce((s, q) => s + q.xp, 0);
      const rawPrologueGold = prologue.reduce((s, q) => s + q.coins, 0);

      const questXp = Math.round((rawXp * scale.xpScalePct) / 100);
      const questGold = Math.round((rawGold * scale.goldScalePct) / 100);
      const prologueXp = Math.round((rawPrologueXp * scale.xpScalePct) / 100);
      const prologueGold = Math.round((rawPrologueGold * scale.goldScalePct) / 100);
      const xpCoveragePct = xpRequired > 0 ? round1((questXp / xpRequired) * 100) : 0;

      maxLevelXp = Math.max(maxLevelXp, questXp);
      maxLevelGold = Math.max(maxLevelGold, questGold);

      byRace[race] = {
        questCount: matching.length,
        prologueCount: prologue.length,
        questXp,
        prologueXp,
        questGold,
        prologueGold,
        xpCoveragePct,
      };
    }

    levels.push({
      level,
      label: `Poz. ${level}`,
      transitionLabel: `Poz. ${level}→${level + 1}`,
      xpRequired,
      cumulativeXpToReach: cumulative,
      byRace,
    });
    cumulative += xpRequired;
  }

  const xpToReachLv5 = config.xpByLevel.slice(0, 4).reduce((s, x) => s + x, 0);
  const xpThroughLv5 = config.xpByLevel.slice(0, 5).reduce((s, x) => s + x, 0);

  const raceSummaries: EarlyRaceSummary[] = PROGRESSION_RACES.map((race) => {
    const meta = PROGRESSION_RACE_META[race];
    const scale = config.earlyQuests[race];
    let totalQuestsLv1to5 = 0;
    let prologueQuestsCount = 0;
    let totalQuestXpLv1to5 = 0;
    let prologueXp = 0;
    let totalQuestGoldLv1to5 = 0;
    let prologueGold = 0;

    for (const row of levels) {
      const cell = row.byRace[race];
      totalQuestsLv1to5 += cell.questCount;
      prologueQuestsCount += cell.prologueCount;
      totalQuestXpLv1to5 += cell.questXp;
      prologueXp += cell.prologueXp;
      totalQuestGoldLv1to5 += cell.questGold;
      prologueGold += cell.prologueGold;
    }

    return {
      race,
      name: meta.name,
      continent: meta.continent,
      continentName: meta.continentName,
      accent: meta.accent,
      xpToReachLv5,
      xpThroughLv5,
      totalQuestsLv1to5,
      prologueQuestsCount,
      totalQuestXpLv1to5,
      prologueXp,
      totalQuestGoldLv1to5,
      prologueGold,
      xpCoverageToLv5Pct: xpToReachLv5 > 0 ? round1((totalQuestXpLv1to5 / xpToReachLv5) * 100) : 0,
      avgGoldPerQuest:
        totalQuestsLv1to5 > 0 ? Math.round(totalQuestGoldLv1to5 / totalQuestsLv1to5) : 0,
      xpScalePct: scale.xpScalePct,
      goldScalePct: scale.goldScalePct,
    };
  });

  return { levels, raceSummaries, maxLevelXp, maxLevelGold };
}

/** Scales XP requirements from a starting level (1-based) by a percentage delta (e.g. +20 => *1.2, -10 => *0.9). */
export function scaleXpCurveFromLevel(
  config: ProgressionBalanceConfig,
  fromLevel: number,
  deltaPct: number,
): ProgressionBalanceConfig {
  const next = cloneProgressionBalance(config);
  const mult = Math.max(0.1, 1 + deltaPct / 100);
  for (let i = Math.max(0, fromLevel - 1); i < next.xpByLevel.length; i++) {
    next.xpByLevel[i] = Math.max(10, Math.min(5_000_000, Math.round(next.xpByLevel[i]! * mult)));
  }
  return next;
}

/** Counts modified skill-tree fields (rank scaling + all 4 races × 29 nodes). */
export function countSkillTreeChanges(
  draft: ProgressionBalanceConfig,
  baseline: ProgressionBalanceConfig,
): number {
  let changes = 0;
  if (draft.skillRankScaling.firstPointPowerPct !== baseline.skillRankScaling.firstPointPowerPct)
    changes++;
  if (draft.skillRankScaling.perExtraPointPct !== baseline.skillRankScaling.perExtraPointPct)
    changes++;
  if (draft.skillRankScaling.defaultMaxRank !== baseline.skillRankScaling.defaultMaxRank) changes++;
  for (const race of PROGRESSION_RACES) {
    const aList = draft.skillTrees[race];
    const bMap = new Map(baseline.skillTrees[race].map((n) => [n.id, n]));
    for (const an of aList) {
      const bn = bMap.get(an.id);
      if (!bn) {
        changes++;
        continue;
      }
      if (JSON.stringify(an) !== JSON.stringify(bn)) {
        for (const k of Object.keys(an) as (keyof SkillNodeBalance)[]) {
          if (JSON.stringify(an[k]) !== JSON.stringify(bn[k])) changes++;
        }
      }
    }
  }
  return changes;
}

/** Counts modified City Training & Blessings fields. */
export function countTrainingChanges(
  draft: ProgressionBalanceConfig,
  baseline: ProgressionBalanceConfig,
): number {
  let changes = 0;
  const a = draft.training;
  const b = baseline.training;
  const scalars: (keyof TrainingBalance)[] = [
    "enabled",
    "grantsXp",
    "cooldownSec",
    "freeSessionsPerStat",
    "baseGoldCost",
    "goldCostStep",
    "capBase",
    "capPerLevel",
    "perfectDrillHealPct",
  ];
  for (const k of scalars) {
    if (a[k] !== b[k]) changes++;
  }
  for (const k of Object.keys(a.perSession) as (keyof TrainingBalance["perSession"])[]) {
    if (a.perSession[k] !== b.perSession[k]) changes++;
  }
  for (let i = 0; i < a.masteryTiers.length; i++) {
    const at = a.masteryTiers[i]!;
    const bt = b.masteryTiers[i];
    if (!bt) {
      changes++;
      continue;
    }
    for (const k of Object.keys(at) as (keyof TrainingMasteryTier)[]) {
      if (at[k] !== bt[k]) changes++;
    }
  }
  for (const k of Object.keys(a.blessings) as (keyof TrainingBalance["blessings"])[]) {
    if (a.blessings[k] !== b.blessings[k]) changes++;
  }
  return changes;
}

/** Counts all modified values between draft and baseline configs. */
export function countProgressionChanges(
  draft: ProgressionBalanceConfig,
  baseline: ProgressionBalanceConfig,
): number {
  let changes = 0;
  if (draft.startingFreeStatPoints !== baseline.startingFreeStatPoints) changes++;
  if (draft.startingSkillPoints !== baseline.startingSkillPoints) changes++;
  for (const k of Object.keys(draft.statPointGains) as (keyof StatPointGains)[]) {
    if (draft.statPointGains[k] !== baseline.statPointGains[k]) changes++;
  }
  for (let i = 0; i < PROGRESSION_LEVEL_MAX; i++) {
    if (draft.xpByLevel[i] !== baseline.xpByLevel[i]) changes++;
  }
  for (const race of PROGRESSION_RACES) {
    const a = draft.races[race];
    const b = baseline.races[race];
    for (const k of Object.keys(a.base) as (keyof typeof a.base)[]) {
      if (a.base[k] !== b.base[k]) changes++;
    }
    for (const k of Object.keys(a.perLevel) as (keyof typeof a.perLevel)[]) {
      if (a.perLevel[k] !== b.perLevel[k]) changes++;
    }
    if (draft.earlyQuests[race].xpScalePct !== baseline.earlyQuests[race].xpScalePct) changes++;
    if (draft.earlyQuests[race].goldScalePct !== baseline.earlyQuests[race].goldScalePct) changes++;
  }
  changes += countSkillTreeChanges(draft, baseline);
  changes += countTrainingChanges(draft, baseline);
  return changes;
}
