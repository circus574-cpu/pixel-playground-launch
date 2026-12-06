import fs from "node:fs";
import path from "node:path";
import { describe, expect, it } from "vitest";
import { HELL_REALM_SPEC } from "@/game/world/hellRealm";
import {
  HELL_PARTY_SCALING,
  HELL_WARRIORS,
  evaluateHellWarriorBalance,
  getHellWarriorById,
  getHellWarriorForArena,
  scaleHellWarriorForParty,
  simulateWellTrainedHero,
  type RaceKey,
} from "@/game/world/hellWarriors";

import {
  buildHellWarriorEncounterSnapshot,
  computeHellWarriorKillReward,
  listHellArenaWarriors,
} from "@/server/godot/hellWarriorsServer";

describe("10 Humanoid Hell Warriors — Canonical Balance, Party Scaling & Asset Parity", () => {
  it("defines exactly 10 humanoid warriors spanning trained Lv 10 to Lv 40 with strict monotonic progression", () => {
    expect(HELL_WARRIORS).toHaveLength(10);
    expect(HELL_WARRIORS[0]?.minTrainedLevel).toBe(10);
    expect(HELL_WARRIORS[9]?.minTrainedLevel).toBe(40);

    const uniqueIds = new Set<string>();
    const uniqueArchetypes = new Set<string>();
    const uniqueMechanics = new Set<string>();

    let prev: (typeof HELL_WARRIORS)[number] | undefined;
    for (const [i, w] of HELL_WARRIORS.entries()) {
      expect(w.tier).toBe(i + 1);
      uniqueIds.add(w.id);
      uniqueArchetypes.add(w.archetype);
      uniqueMechanics.add(w.partyMechanic);

      expect(w.skills.length).toBeGreaterThanOrEqual(3);
      expect(w.phases.length).toBeGreaterThanOrEqual(2);
      expect(w.combo.hits).toBeGreaterThanOrEqual(3);
      expect(w.combo.multipliers).toHaveLength(w.combo.hits);
      expect(Object.keys(w.weaknesses).length).toBeGreaterThanOrEqual(2);

      if (prev) {
        expect(w.minTrainedLevel).toBeGreaterThan(prev.minTrainedLevel);
        expect(w.stats.hp).toBeGreaterThan(prev.stats.hp);
        expect(w.stats.atk).toBeGreaterThan(prev.stats.atk);
        expect(w.stats.def).toBeGreaterThan(prev.stats.def);
        expect(w.stats.xp).toBeGreaterThan(prev.stats.xp);
        expect(w.stats.gold).toBeGreaterThan(prev.stats.gold);
      }
      prev = w;
    }

    expect(uniqueIds.size).toBe(10);
    expect(uniqueArchetypes.size).toBe(10);
    expect(uniqueMechanics.size).toBe(10);
  });

  it("maps cleanly across all 18 Hell Realm warrior arenas with no orphans or duplicate assignments", () => {
    const assigned = new Set<string>();
    for (const w of HELL_WARRIORS) {
      expect(w.arenaIds.length).toBeGreaterThanOrEqual(1);
      for (const aid of w.arenaIds) {
        expect(assigned.has(aid)).toBe(false);
        assigned.add(aid);
        expect(getHellWarriorForArena(aid)?.id).toBe(w.id);
      }
      expect(getHellWarriorById(w.id)?.name).toBe(w.name);
    }

    expect(assigned.size).toBe(HELL_REALM_SPEC.warriorSpawns.length);
    for (const spawn of HELL_REALM_SPEC.warriorSpawns) {
      expect(assigned.has(spawn.id)).toBe(true);
    }
  });

  it("maintains fair, lethal, strictly scaling TTK & damage windows for well-trained players (Lv 10-40) across all 4 races", () => {
    const races: readonly RaceKey[] = ["planetary", "sage", "android", "legend"];
    for (const lv of [10, 20, 30, 40]) {
      for (const r of races) {
        const h = simulateWellTrainedHero(lv, r);
        expect(h.hp).toBeGreaterThan(900);
        expect(h.atk).toBeGreaterThan(100);
        expect(h.sustainedDps).toBeGreaterThan(250);
      }
    }

    let prevTtk = 0;
    for (const w of HELL_WARRIORS) {
      const rep = evaluateHellWarriorBalance(w, w.recommendedPartyMin, w.minTrainedLevel);
      const under = evaluateHellWarriorBalance(
        w,
        w.recommendedPartyMin,
        Math.max(1, w.minTrainedLevel - 4),
      );

      // Basic hit lands cleanly in 6.5% - 12% of a well-trained hero's HP
      expect(rep.basicHitPercentOfHeroHp).toBeGreaterThanOrEqual(6.5);
      expect(rep.basicHitPercentOfHeroHp).toBeLessThanOrEqual(12.5);

      // Heavy telegraphed skill threatens 14% - 48% HP (punishing if un-dodged)
      expect(rep.heavySkillPercentOfHeroHp).toBeGreaterThanOrEqual(14.0);
      expect(rep.heavySkillPercentOfHeroHp).toBeLessThanOrEqual(48.0);

      // Under-leveled heroes (-4 lv) suffer significantly heavier percentage hits
      expect(under.heavySkillPercentOfHeroHp).toBeGreaterThan(rep.heavySkillPercentOfHeroHp + 3.0);

      // Party TTK scales monotonically from ~30s duel to ~88s raid climax
      expect(rep.estimatedPartyTtkSec).toBeGreaterThanOrEqual(28);
      expect(rep.estimatedPartyTtkSec).toBeLessThanOrEqual(98);
      expect(rep.estimatedPartyTtkSec).toBeGreaterThan(prevTtk);
      prevTtk = rep.estimatedPartyTtkSec;
    }
  });

  it("scales party encounters deterministically for 1 to 5 players", () => {
    const samael = HELL_WARRIORS[9];
    expect(samael).toBeDefined();
    if (!samael) return;
    const p1 = scaleHellWarriorForParty(samael, 1);
    const p4 = scaleHellWarriorForParty(samael, 4);
    const p5 = scaleHellWarriorForParty(samael, 5);
    const clamped = scaleHellWarriorForParty(samael, 99);

    expect(p1.hp).toBe(samael.stats.hp);
    expect(p4.hp).toBe(Math.round(samael.stats.hp * (1 + HELL_PARTY_SCALING.hpPerExtraPlayer * 3)));
    expect(p5.hp).toBeGreaterThan(p4.hp);
    expect(p5.staggerThreshold).toBeGreaterThan(p1.staggerThreshold * 2.5);
    expect(clamped.partySize).toBe(5);
    expect(clamped.hp).toBe(p5.hp);
  });

  it("keeps ports/godot-isometric-world/data/hell_warriors.json and all 10 reference art files 100% synced", () => {
    const jsonPath = path.resolve(
      process.cwd(),
      "ports/godot-isometric-world/data/hell_warriors.json",
    );
    expect(fs.existsSync(jsonPath)).toBe(true);
    const parsed = JSON.parse(fs.readFileSync(jsonPath, "utf8")) as {
      realm: string;
      warriors: typeof HELL_WARRIORS;
    };
    expect(parsed.realm).toBe("hell-realm");
    expect(parsed.warriors).toHaveLength(10);
    expect(parsed.warriors).toEqual(HELL_WARRIORS);

    for (const w of HELL_WARRIORS) {
      const artPath = path.resolve(process.cwd(), w.referenceArt);
      expect(fs.existsSync(artPath)).toBe(true);
      expect(fs.statSync(artPath).size).toBeGreaterThan(50_000);
    }
  });

  it("exports 10 individual per-warrior Godot JSON files + index.json with complete animation contracts", () => {
    const dir = path.resolve(process.cwd(), "ports/godot-isometric-world/data/hell_warriors");
    const idxPath = path.join(dir, "index.json");
    expect(fs.existsSync(idxPath)).toBe(true);
    const idx = JSON.parse(fs.readFileSync(idxPath, "utf8")) as {
      count: number;
      warriors: Array<{ id: string; slug: string; file: string }>;
    };
    expect(idx.count).toBe(10);
    expect(idx.warriors).toHaveLength(10);

    for (const entry of idx.warriors) {
      const filePath = path.join(dir, `${entry.slug}.json`);
      expect(fs.existsSync(filePath)).toBe(true);
      const doc = JSON.parse(fs.readFileSync(filePath, "utf8")) as {
        id: string;
        partyScalingTable: Array<{ partySize: number; hp: number }>;
        skills: Array<{ animationClip: string; vfxPreset: string; sfxKey: string }>;
        assets: { assetDir: string; animations: Array<{ clip: string }> };
      };
      expect(doc.id).toBe(entry.id);
      expect(doc.partyScalingTable).toHaveLength(5);
      expect(doc.skills.length).toBeGreaterThanOrEqual(3);
      for (const sk of doc.skills) {
        expect(sk.animationClip).toMatch(/^skill_\d+$/);
        expect(sk.vfxPreset.length).toBeGreaterThan(3);
        expect(sk.sfxKey).toContain(entry.slug);
      }
      expect(doc.assets.assetDir).toBe(`res://assets/hell_warriors/${entry.slug}/`);
      expect(doc.assets.animations.length).toBeGreaterThanOrEqual(13);
    }
  });

  it("computes authoritative server encounter snapshots & party kill rewards", () => {
    const snap = buildHellWarriorEncounterSnapshot("hell-warrior-10-samael", 4, 40);
    expect(snap).not.toBeNull();
    expect(snap?.levelAdvisory).toBe("ready");
    expect(snap?.scaledHp).toBe(594080);

    const underSnap = buildHellWarriorEncounterSnapshot("hell-warrior-10-samael", 4, 34);
    expect(underSnap?.levelAdvisory).toBe("underleveled");

    const reward = computeHellWarriorKillReward("hell-warrior-10-samael", 4, true);
    expect(reward).not.toBeNull();
    expect(reward?.trophyId).toBe("trophy-hell-warrior-10-samael");
    expect(reward?.xp).toBeGreaterThan(10_000);
    expect(listHellArenaWarriors()).toHaveLength(18);
  });
});
