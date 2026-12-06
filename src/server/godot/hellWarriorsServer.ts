import {
  HELL_WARRIORS,
  getHellWarriorById,
  getHellWarriorForArena,
  scaleHellWarriorForParty,
  type HellWarriorSpec,
} from "../../game/world/hellWarriors";

export interface HellWarriorKillReward {
  readonly warriorId: string;
  readonly warriorName: string;
  readonly tier: number;
  readonly partySize: number;
  readonly xp: number;
  readonly gold: number;
  readonly trophyId: string;
  readonly guaranteedLoot: string;
  readonly bonusLootPool: readonly string[];
}

export interface HellWarriorEncounterSnapshot {
  readonly warriorId: string;
  readonly tier: number;
  readonly name: string;
  readonly title: string;
  readonly minTrainedLevel: number;
  readonly partySize: number;
  readonly scaledHp: number;
  readonly scaledAtk: number;
  readonly scaledDef: number;
  readonly scaledStagger: number;
  readonly xpPerPlayer: number;
  readonly goldPerPlayer: number;
  readonly levelAdvisory: "ready" | "underleveled" | "overleveled";
}

export function buildHellWarriorEncounterSnapshot(
  warriorId: string,
  partySize: number,
  playerLevel: number,
): HellWarriorEncounterSnapshot | null {
  const spec = getHellWarriorById(warriorId);
  if (!spec) return null;
  const scaled = scaleHellWarriorForParty(spec, partySize);
  let levelAdvisory: "ready" | "underleveled" | "overleveled" = "ready";
  if (playerLevel < spec.minTrainedLevel) {
    levelAdvisory = "underleveled";
  } else if (playerLevel > spec.recommendedLevelRange[1] + 4) {
    levelAdvisory = "overleveled";
  }
  return {
    warriorId: spec.id,
    tier: spec.tier,
    name: spec.name,
    title: spec.title,
    minTrainedLevel: spec.minTrainedLevel,
    partySize: scaled.partySize,
    scaledHp: scaled.hp,
    scaledAtk: scaled.atk,
    scaledDef: scaled.def,
    scaledStagger: scaled.staggerThreshold,
    xpPerPlayer: scaled.xpPerPlayer,
    goldPerPlayer: scaled.goldPerPlayer,
    levelAdvisory,
  };
}

export function computeHellWarriorKillReward(
  warriorId: string,
  partySize: number,
  firstKillOfDay = false,
): HellWarriorKillReward | null {
  const spec = getHellWarriorById(warriorId);
  if (!spec) return null;
  const scaled = scaleHellWarriorForParty(spec, partySize);
  const dailyMult = firstKillOfDay ? 1.25 : 1.0;
  return {
    warriorId: spec.id,
    warriorName: `${spec.name}, ${spec.title}`,
    tier: spec.tier,
    partySize: scaled.partySize,
    xp: Math.round(scaled.xpPerPlayer * dailyMult),
    gold: Math.round(scaled.goldPerPlayer * dailyMult),
    trophyId: `trophy-${spec.id}`,
    guaranteedLoot: spec.signatureLoot[0] ?? `Pieczęć ${spec.name}`,
    bonusLootPool: spec.signatureLoot.slice(1),
  };
}

export function listHellArenaWarriors(): ReadonlyArray<{
  readonly arenaId: string;
  readonly warrior: HellWarriorSpec;
}> {
  const out: Array<{ arenaId: string; warrior: HellWarriorSpec }> = [];
  for (const w of HELL_WARRIORS) {
    for (const arenaId of w.arenaIds) {
      out.push({ arenaId, warrior: w });
    }
  }
  return out;
}

export { getHellWarriorById, getHellWarriorForArena };
