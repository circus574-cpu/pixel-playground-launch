import { z } from "zod";
import { RACE_BASE } from "./kit/nodes.generated";
import earlyQuestsRaw from "./earlyQuests.generated.json";

export const PROGRESSION_RACES = ["legend", "planetary", "sage", "android"] as const;
export type ProgressionRace = (typeof PROGRESSION_RACES)[number];

export const PROGRESSION_LEVEL_MAX = 50;

export type RaceMeta = {
  id: ProgressionRace;
  name: string;
  continent: "pyra" | "verdant" | "aether" | "nexus";
  continentName: string;
  role: string;
  accent: string;
};

export const PROGRESSION_RACE_META: Record<ProgressionRace, RaceMeta> = {
  legend: {
    id: "legend",
    name: "Legendy",
    continent: "pyra",
    continentName: "Pyra",
    role: RACE_BASE.legend.role,
    accent: "#f97316",
  },
  planetary: {
    id: "planetary",
    name: "Planetarianie",
    continent: "verdant",
    continentName: "Verdantia",
    role: RACE_BASE.planetary.role,
    accent: "#22c55e",
  },
  sage: {
    id: "sage",
    name: "Mędrcy",
    continent: "aether",
    continentName: "Aetheria",
    role: RACE_BASE.sage.role,
    accent: "#38bdf8",
  },
  android: {
    id: "android",
    name: "Androidy",
    continent: "nexus",
    continentName: "Nexus-9",
    role: RACE_BASE.android.role,
    accent: "#a855f7",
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

export const ProgressionBalanceConfigSchema = z
  .object({
    version: z.literal(1),
    xpByLevel: z.array(z.number().int().min(10).max(5_000_000)).length(PROGRESSION_LEVEL_MAX),
    startingFreeStatPoints: z.number().int().min(0).max(100),
    startingSkillPoints: z.number().int().min(0).max(50),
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

export function createDefaultProgressionBalance(): ProgressionBalanceConfig {
  return {
    version: 1,
    xpByLevel: [...DEFAULT_XP_BY_LEVEL_50],
    startingFreeStatPoints: 5,
    startingSkillPoints: 1,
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
  };
}

export function cloneProgressionBalance(
  config: ProgressionBalanceConfig,
): ProgressionBalanceConfig {
  return ProgressionBalanceConfigSchema.parse(JSON.parse(JSON.stringify(config)));
}

export function xpNeededFromConfig(config: ProgressionBalanceConfig, level: number): number {
  const lv = Math.max(1, Math.min(100, Math.floor(level)));
  if (lv <= config.xpByLevel.length) return config.xpByLevel[lv - 1]!;
  const last = config.xpByLevel[config.xpByLevel.length - 1]!;
  const prev = config.xpByLevel[config.xpByLevel.length - 2] ?? last - 1560;
  const step = Math.max(100, last - prev);
  return Math.round(last + (lv - config.xpByLevel.length) * step);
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

/** Counts modified scalar values between draft and baseline configs. */
export function countProgressionChanges(
  draft: ProgressionBalanceConfig,
  baseline: ProgressionBalanceConfig,
): number {
  let changes = 0;
  if (draft.startingFreeStatPoints !== baseline.startingFreeStatPoints) changes++;
  if (draft.startingSkillPoints !== baseline.startingSkillPoints) changes++;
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
  return changes;
}
