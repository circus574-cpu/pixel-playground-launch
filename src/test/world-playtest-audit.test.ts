import { describe, expect, it } from "vitest";
import {
  ANDROID_CRAFT_RECIPES,
  ANDROID_ITEM_CATALOG,
  ANDROID_ITEM_MAP,
  ANDROID_RACES,
  HOME_LAND_BY_RACE,
  applyAndroidAction,
  createInitialAndroidState,
  type AndroidHeroState,
  type AndroidLand,
  type AndroidRace,
} from "../server/godot/economy";
import { createDefaultProgressionBalance, xpNeededFromConfig } from "../game/progressionBalance";
import { RACE_BASE } from "../game/kit/nodes.generated";
import fs from "node:fs";
import path from "node:path";

function makeChar(
  race: AndroidRace = "legend",
  level = 1,
  gold = 500,
): { race: AndroidRace; land: AndroidLand; level: number; gold: number; state: AndroidHeroState } {
  const init = createInitialAndroidState(race, { level, gold });
  return {
    race,
    land: init.land,
    level: init.level,
    gold: init.gold,
    state: init.state,
  };
}

describe("World Playtest, Economy Exploit Fuzzing & Lv.1-20 Progression Pace Audit", () => {
  it("has ZERO buy/sell or craft/sell arbitrage exploits across the entire item catalog", () => {
    const arbitrageIssues: string[] = [];
    for (const item of ANDROID_ITEM_CATALOG) {
      if (item.shopPrice !== null && item.shopPrice > 0 && item.sellPrice >= item.shopPrice) {
        arbitrageIssues.push(
          `BUY/SELL ARBITRAGE: ${item.id} buy=${item.shopPrice} <= sell=${item.sellPrice}`,
        );
      }
      if (item.craftCost !== null && item.craftCost >= 0) {
        const ingValue = (item.craftIngredients ?? []).reduce((sum, ing) => {
          const ref = ANDROID_ITEM_MAP.get(ing.id);
          return sum + (ref?.sellPrice ?? 15) * ing.qty;
        }, 0);
        if (item.sellPrice > item.craftCost + ingValue) {
          arbitrageIssues.push(
            `CRAFT/SELL ARBITRAGE: ${item.id} sell=${item.sellPrice} > craft(${item.craftCost})+ing(${ingValue})`,
          );
        }
      }
    }
    expect(arbitrageIssues).toEqual([]);
    expect(ANDROID_CRAFT_RECIPES.length).toBeGreaterThan(200);
  });

  it("blocks common RPG economy exploits (speed stat allocation, negative qty, duplicate claims, level bypass)", () => {
    const now = 1_700_000_000_000;
    const ch = makeChar("legend", 1, 500);
    ch.state.freeStatPoints = 5;

    // 1. Speed stat allocation MUST remain blocked
    expect(() =>
      applyAndroidAction(
        ch,
        { type: "allocate_stat", stat: "spd" as never },
        { isStaff: false, nowMs: now },
      ),
    ).toThrow();

    // 2. Unknown / extra fields or invalid shop_sell slot MUST be rejected by strict schema
    expect(() =>
      applyAndroidAction(ch, { type: "shop_buy", itemId: "potion_hp_small", qty: -5 } as never, {
        isStaff: false,
        nowMs: now,
      }),
    ).toThrow();
    expect(() =>
      applyAndroidAction(ch, { type: "shop_sell", slotIndex: -1 } as never, {
        isStaff: false,
        nowMs: now,
      }),
    ).toThrow();

    // 3. Unpurchasable pouch_gold exploit MUST stay permanently closed
    expect(() =>
      applyAndroidAction(
        ch,
        { type: "shop_buy", itemId: "pouch_gold" },
        { isStaff: false, nowMs: now },
      ),
    ).toThrow();

    // 4. Buying & selling back strictly loses gold (anti-infinite-gold loop)
    const bought = applyAndroidAction(
      ch,
      { type: "shop_buy", itemId: "potion_hp_small" },
      { isStaff: false, nowMs: now },
    );
    expect(bought.gold).toBeLessThan(ch.gold);
    const slotIdx = bought.state.backpack.findIndex((s) => s?.id === "potion_hp_small");
    expect(slotIdx).toBeGreaterThanOrEqual(0);
    const sold = applyAndroidAction(
      { ...ch, gold: bought.gold, state: bought.state },
      { type: "shop_sell", slotIndex: slotIdx },
      { isStaff: false, nowMs: now + 500 },
    );
    expect(sold.gold).toBeLessThan(ch.gold);

    // 5. Level-gated world event MUST reject under-leveled hero, and duplicate claim inside cooldown MUST be rejected
    const chLv5 = makeChar("legend", 5, 500);
    expect(() =>
      applyAndroidAction(
        ch,
        { type: "complete_world_event", eventId: "event-pyra-salamander-swarm", land: "pyra" },
        { isStaff: false, nowMs: now },
      ),
    ).toThrow();
    const ev1 = applyAndroidAction(
      chLv5,
      { type: "complete_world_event", eventId: "event-pyra-salamander-swarm", land: "pyra" },
      { isStaff: false, nowMs: now },
    );
    expect(ev1.gold).toBeGreaterThan(chLv5.gold);
    expect(() =>
      applyAndroidAction(
        { ...chLv5, level: ev1.level, gold: ev1.gold, state: ev1.state },
        { type: "complete_world_event", eventId: "event-pyra-salamander-swarm", land: "pyra" },
        { isStaff: false, nowMs: now + 5_000 },
      ),
    ).toThrow();
  });

  it("maintains smooth, balanced Lv. 1-20 progression pace across ALL 4 races with zero grind walls", () => {
    const cfg = createDefaultProgressionBalance();
    const questsRaw = JSON.parse(
      fs.readFileSync(path.resolve("ports/godot-isometric-world/data/quests.json"), "utf-8"),
    ) as {
      quests: Array<{
        playableInCurrentRuntime?: boolean;
        continent?: string;
        recommendedLevel?: number;
        reward?: { xp?: number; coins?: number };
      }>;
    };
    const frontierRaw = JSON.parse(
      fs.readFileSync(
        path.resolve("ports/godot-isometric-world/data/quests_wilderness.json"),
        "utf-8",
      ),
    ) as {
      quests: Array<{
        playableInCurrentRuntime?: boolean;
        continent?: string;
        recommendedLevel?: number;
        reward?: { xp?: number; coins?: number };
      }>;
    };
    const allQuests = [...questsRaw.quests, ...frontierRaw.quests].filter(
      (q) => q.playableInCurrentRuntime,
    );

    const totalsByRace: Record<string, { fights: number; maxFightsOneLv: number; gold: number }> =
      {};

    for (const race of ANDROID_RACES) {
      const land = HOME_LAND_BY_RACE[race];
      const landQuests = allQuests.filter((q) => q.continent === land);
      let totalFights = 0;
      let maxFightsOneLv = 0;
      let totalGold = 0;

      for (let lv = 1; lv <= 19; lv++) {
        const xpReq = xpNeededFromConfig(cfg, lv);
        const qXp = landQuests
          .filter((q) => Math.max(1, Math.min(19, q.recommendedLevel ?? 1)) === lv)
          .reduce((s, q) => s + (q.reward?.xp ?? 0), 0);
        const qGold = landQuests
          .filter((q) => Math.max(1, Math.min(19, q.recommendedLevel ?? 1)) === lv)
          .reduce((s, q) => s + (q.reward?.coins ?? 0), 0);
        const monLv = Math.min(18, lv);
        // Live server economy.ts formula: Lv.1-5 exact (18 + 7*lv), Lv.6+ smooth (+6*(lv-5))
        const monXp = 18 + monLv * 7 + Math.max(0, monLv - 5) * 6;
        const monGold = 8 + monLv * 4;
        const remXp = Math.max(0, xpReq - qXp);
        const fights = Math.ceil(remXp / monXp);
        totalFights += fights;
        maxFightsOneLv = Math.max(maxFightsOneLv, fights);
        totalGold += qGold + fights * monGold;
      }

      totalsByRace[race] = { fights: totalFights, maxFightsOneLv, gold: totalGold };
      // Verify no excessive grind wall (>70 fights on any single level) and healthy RPG progression (>500 total fights)
      expect(maxFightsOneLv).toBeLessThanOrEqual(70);
      expect(totalFights).toBeGreaterThanOrEqual(520);
      expect(totalFights).toBeLessThanOrEqual(780);
      expect(totalGold).toBeGreaterThanOrEqual(35_000);
      expect(RACE_BASE[race].base.attack).toBeGreaterThan(10);
    }

    // Verify all 4 races stay tightly balanced within 8% total fight variance
    const fightCounts = Object.values(totalsByRace).map((r) => r.fights);
    const minF = Math.min(...fightCounts);
    const maxF = Math.max(...fightCounts);
    expect(maxF - minF).toBeLessThanOrEqual(Math.ceil(minF * 0.08));
  });
});
