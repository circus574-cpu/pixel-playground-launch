// @vitest-environment node
import { mkdtemp, rm } from "node:fs/promises";
import http from "node:http";
import type { AddressInfo } from "node:net";
import { tmpdir } from "node:os";
import path from "node:path";
import { afterEach, describe, expect, it } from "vitest";
import {
  cloneProgressionBalance,
  computeEarlyBalanceDashboard,
  computeRaceProgressionTable,
  countProgressionChanges,
  createDefaultProgressionBalance,
  PROGRESSION_LEVEL_MAX,
  PROGRESSION_RACES,
  scaleXpCurveFromLevel,
} from "../game/progressionBalance";
import {
  applyAndroidAction,
  computeAndroidStats,
  createInitialAndroidState,
  getActiveProgressionBalance,
  resetActiveProgressionBalance,
  setActiveProgressionBalance,
  xpNeededForLevel,
} from "../server/godot/economy";
import { ContentFiles } from "../server/godot/contentFiles";
import { godotHttp } from "../server/godot/http";
import { GodotStore } from "../server/godot/store";
import type { AccountService } from "../server/accounts/service";

afterEach(() => {
  resetActiveProgressionBalance();
});

describe("Progression Balance Model (Levels 1–50 & Lv.1–5 Dashboard)", () => {
  it("computes all 50 levels with percentage speed (+5%/lv capped at Lv.20 = +95%) and crit %", () => {
    const cfg = createDefaultProgressionBalance();
    for (const race of PROGRESSION_RACES) {
      const rows = computeRaceProgressionTable(cfg, race);
      expect(rows).toHaveLength(PROGRESSION_LEVEL_MAX);
      expect(rows[0]!.level).toBe(1);
      expect(rows[0]!.speedBonusPct).toBe(0);
      expect(rows[0]!.xpNeeded).toBe(180);
      expect(rows[1]!.xpNeeded).toBe(300);
      expect(rows[2]!.xpNeeded).toBe(1080);
      expect(rows[3]!.xpNeeded).toBe(1480);
      expect(rows[4]!.xpNeeded).toBe(1960);

      // Lv.20 hits exact +95% speed bonus and remains capped at +95% through Lv.50
      expect(rows[19]!.speedBonusPct).toBe(95);
      expect(rows[49]!.speedBonusPct).toBe(95);
      expect(rows[49]!.speedEffective).toBe(Math.round(cfg.races[race].base.speed * 1.95));
      expect(rows[49]!.critPct).toBeGreaterThan(rows[0]!.critPct);
      expect(rows[49]!.cumulativeXpToReach).toBeGreaterThan(200_000);
    }
  });

  it("recalculates Lv.1–50 stats and Lv.1–5 dashboard live when percentage parameters change", () => {
    const base = createDefaultProgressionBalance();
    const dashBefore = computeEarlyBalanceDashboard(base);
    expect(dashBefore.levels).toHaveLength(5);
    expect(dashBefore.raceSummaries).toHaveLength(4);

    // All 4 races share exact equalized 6-quest Origin Prologue (250 XP, 280 gold) at 100% scale
    for (const s of dashBefore.raceSummaries) {
      expect(s.xpToReachLv5).toBe(3040);
      expect(s.prologueXp).toBe(250);
      expect(s.prologueGold).toBe(280);
    }

    const edited = scaleXpCurveFromLevel(base, 3, 25);
    edited.races.legend.perLevel.speedBonusPct = 8;
    edited.races.legend.perLevel.speedCapLevel = 15;
    edited.earlyQuests.legend.xpScalePct = 150;
    edited.earlyQuests.legend.goldScalePct = 120;

    expect(countProgressionChanges(edited, base)).toBeGreaterThan(40);

    const legendRows = computeRaceProgressionTable(edited, "legend");
    // 14 steps * 8% = +112% at Lv.15 and capped at Lv.50
    expect(legendRows[14]!.speedBonusPct).toBe(112);
    expect(legendRows[49]!.speedBonusPct).toBe(112);
    expect(legendRows[2]!.xpNeeded).toBe(1350); // 1080 * 1.25

    const dashAfter = computeEarlyBalanceDashboard(edited);
    const legendSummary = dashAfter.raceSummaries.find((s) => s.race === "legend")!;
    expect(legendSummary.prologueXp).toBe(375); // 250 * 1.5
    expect(legendSummary.prologueGold).toBe(336); // 280 * 1.2
    expect(legendSummary.xpToReachLv5).toBe(180 + 300 + 1350 + 1850);
  });
});

describe("Live Server Economy Deployment of Progression Balance", () => {
  it("immediately applies deployed XP curve, % speed/crit growth, level-up points, and Lv.1-5 quest scales", () => {
    const custom = createDefaultProgressionBalance();
    custom.xpByLevel[0] = 250; // Lv.1 -> 2
    custom.races.legend.base.attack = 20;
    custom.races.legend.perLevel.attack = 10;
    custom.races.legend.perLevel.speedBonusPct = 10;
    custom.races.legend.perLevel.speedCapLevel = 10;
    custom.races.legend.perLevel.critPct = 1.5;
    custom.races.legend.perLevel.freeStatPoints = 5;
    custom.races.legend.perLevel.skillPoints = 2;
    custom.earlyQuests.legend.xpScalePct = 200;
    custom.earlyQuests.legend.goldScalePct = 150;

    setActiveProgressionBalance(custom);
    expect(xpNeededForLevel(1)).toBe(250);

    const init = createInitialAndroidState("legend", { level: 1, gold: 100 });
    const statsLv10 = computeAndroidStats("legend", 10, init.state);
    expect(statsLv10.attack).toBe(20 + 9 * 10);
    // base speed 170 * (1 + 9 * 10% = 1.9) = 323
    expect(statsLv10.speed).toBe(Math.round(170 * 1.9));
    // base crit 6 + 9 * 1.5 = 19.5%
    expect(statsLv10.critChance).toBe(19.5);

    // Completing Lv.1 prologue quest O-P01 (base 20 XP, 48 gold) applies 200% XP (=40) & 150% gold (=72)
    const afterQuest = applyAndroidAction(
      { race: "legend", land: "pyra", level: 1, gold: 100, state: init.state },
      { type: "quest_sync_progress", questId: "O-P01", stage: 1, progress: {}, complete: true },
      { isStaff: false },
    );
    expect(afterQuest.gold).toBe(172);
    expect(afterQuest.state.xp).toBe(40);

    resetActiveProgressionBalance();
    expect(xpNeededForLevel(1)).toBe(180);
    expect(getActiveProgressionBalance().races.legend.perLevel.speedBonusPct).toBe(5);
  });
});

describe("Admin HTTP Progression Endpoints & Persistence", () => {
  it("enforces admin/GM auth, validates payload, deploys live, and persists atomically", async () => {
    const dir = await mkdtemp(path.join(tmpdir(), "ki-prog-"));
    const fakeSql = {} as never;
    const store = new GodotStore(fakeSql, new ContentFiles(dir));
    const audits: Array<{ actor: string; action: string }> = [];
    const accounts = {
      subjectOf: (token?: string) =>
        token === "admin-tok"
          ? "00000000-0000-4000-8000-000000000001"
          : token === "gm-tok"
            ? "00000000-0000-4000-8000-000000000002"
            : null,
      roles: async (sub: string) =>
        sub.endsWith("1") ? ["admin"] : sub.endsWith("2") ? ["gm"] : [],
      audit: async (actor: string, action: string) => {
        audits.push({ actor, action });
      },
    } as unknown as AccountService;

    const srv = http.createServer((req, res) => {
      void godotHttp(req, res, {
        store,
        accounts,
        online: () => ({ count: 0, byLand: {} }),
      });
    });

    await new Promise<void>((r) => srv.listen(0, "127.0.0.1", r));
    const { port } = srv.address() as AddressInfo;
    const baseUrl = `http://127.0.0.1:${port}/ws/godot`;

    try {
      // Unauthenticated blocked (401)
      const unauth = await fetch(`${baseUrl}/admin/progression`);
      expect(unauth.status).toBe(401);

      // GM can read (200), cannot deploy (403)
      const gmRead = await fetch(`${baseUrl}/admin/progression`, {
        headers: { Authorization: "Bearer gm-tok" },
      });
      expect(gmRead.status).toBe(200);
      const gmWrite = await fetch(`${baseUrl}/admin/progression`, {
        method: "PUT",
        headers: { Authorization: "Bearer gm-tok", "Content-Type": "application/json" },
        body: JSON.stringify({ config: createDefaultProgressionBalance() }),
      });
      expect(gmWrite.status).toBe(403);

      // Admin invalid payload rejected (400)
      const badWrite = await fetch(`${baseUrl}/admin/progression`, {
        method: "PUT",
        headers: { Authorization: "Bearer admin-tok", "Content-Type": "application/json" },
        body: JSON.stringify({ config: { version: 1, xpByLevel: [1] } }),
      });
      expect(badWrite.status).toBe(400);

      // Admin valid deploy succeeds (200), activates live, persists on disk
      const nextCfg = cloneProgressionBalance(createDefaultProgressionBalance());
      nextCfg.xpByLevel[2] = 1500;
      nextCfg.earlyQuests.sage.goldScalePct = 135;
      const okWrite = await fetch(`${baseUrl}/admin/progression`, {
        method: "PUT",
        headers: { Authorization: "Bearer admin-tok", "Content-Type": "application/json" },
        body: JSON.stringify({ config: nextCfg }),
      });
      expect(okWrite.status).toBe(200);
      const savedJson = (await okWrite.json()) as {
        revision: number;
        config: { xpByLevel: number[]; earlyQuests: { sage: { goldScalePct: number } } };
      };
      expect(savedJson.revision).toBe(1);
      expect(savedJson.config.xpByLevel[2]).toBe(1500);
      expect(xpNeededForLevel(3)).toBe(1500);
      expect(audits.some((a) => a.action === "GODOT_PROGRESSION_BALANCE")).toBe(true);

      // Reset via admin endpoint restores canonical defaults
      const resetRes = await fetch(`${baseUrl}/admin/progression/reset`, {
        method: "POST",
        headers: { Authorization: "Bearer admin-tok", "Content-Type": "application/json" },
        body: JSON.stringify({}),
      });
      expect(resetRes.status).toBe(200);
      expect(xpNeededForLevel(3)).toBe(1080);
      expect(audits.some((a) => a.action === "GODOT_PROGRESSION_RESET")).toBe(true);
    } finally {
      await new Promise<void>((r) => srv.close(() => r()));
      await rm(dir, { recursive: true, force: true });
    }
  });
});
