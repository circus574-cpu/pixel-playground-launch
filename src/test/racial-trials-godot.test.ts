import { describe, expect, it } from "vitest";
import { DEVELOPMENT_TITLES } from "../game/development/completion";
import { TRIALS } from "../game/development/trials/catalog";
import {
  AndroidEconomyError,
  applyAndroidAction,
  createInitialAndroidState,
  normalizeAndroidState,
  type AndroidRace,
} from "../server/godot/economy";

describe("Godot/Android 48 Canonical Racial Trials (144 Tiers) — Authoritative Server", () => {
  it("normalizes legacy saves without racialTrials cleanly", () => {
    const { state } = createInitialAndroidState("legend", { level: 5 });
    const legacyRaw = { ...state } as Record<string, unknown>;
    delete legacyRaw["racialTrials"];
    const norm = normalizeAndroidState(legacyRaw, "legend", 5);
    expect(norm.racialTrials).toBeDefined();
    expect(norm.racialTrials?.practice).toBe(0);
    expect(norm.racialTrials?.tiers).toEqual({});
    expect(norm.racialTrials?.unlockedVariants).toEqual([]);
    expect(norm.racialTrials?.title).toBeNull();
  });

  it("enforces race isolation, sequential tiers, error limits, and strictly one-time practice payout", () => {
    const init = createInitialAndroidState("planetary", { level: 5 });
    const nowMs = 1_700_000_000_000;

    // Cross-race trial must be rejected
    expect(() =>
      applyAndroidAction(
        {
          race: "planetary",
          land: init.land,
          level: init.level,
          gold: init.gold,
          state: init.state,
        },
        { type: "complete_racial_trial", trialId: "TP01", tier: 1 },
        { isStaff: false, nowMs },
      ),
    ).toThrow(AndroidEconomyError);

    // Skipping tier 1 -> tier 2 must be rejected
    expect(() =>
      applyAndroidAction(
        {
          race: "planetary",
          land: init.land,
          level: init.level,
          gold: init.gold,
          state: init.state,
        },
        { type: "complete_racial_trial", trialId: "TV01", tier: 2 },
        { isStaff: false, nowMs },
      ),
    ).toThrow(AndroidEconomyError);

    // Exceeding maxErrors (TV01 maxErrors = 2) must be rejected
    expect(() =>
      applyAndroidAction(
        {
          race: "planetary",
          land: init.land,
          level: init.level,
          gold: init.gold,
          state: init.state,
        },
        { type: "complete_racial_trial", trialId: "TV01", tier: 1, errors: 3 },
        { isStaff: false, nowMs },
      ),
    ).toThrow(AndroidEconomyError);

    // Tier 1 completion awards 100 practice + 25 gold (0 XP!)
    const r1 = applyAndroidAction(
      {
        race: "planetary",
        land: init.land,
        level: init.level,
        gold: init.gold,
        state: init.state,
      },
      { type: "complete_racial_trial", trialId: "TV01", tier: 1, score: 95, errors: 1 },
      { isStaff: false, nowMs },
    );
    expect(r1.state.racialTrials?.tiers["TV01"]).toBe(1);
    expect(r1.state.racialTrials?.practice).toBe(100);
    expect(r1.gold).toBe(init.gold + 25);
    expect(r1.state.xp).toBe(init.state.xp);
    expect(r1.state.racialTrials?.chronicle.length).toBe(1);

    // Replaying Tier 1 gives 0 duplicate practice and 0 duplicate gold, but logs Chronicle
    const r1Repeat = applyAndroidAction(
      {
        race: "planetary",
        land: r1.land,
        level: r1.level,
        gold: r1.gold,
        state: r1.state,
      },
      { type: "complete_racial_trial", trialId: "TV01", tier: 1, score: 100, errors: 0 },
      { isStaff: false, nowMs: nowMs + 5000 },
    );
    expect(r1Repeat.state.racialTrials?.practice).toBe(100);
    expect(r1Repeat.gold).toBe(r1.gold);
    expect(r1Repeat.state.racialTrials?.chronicle.length).toBe(2);
  });

  it("unlocks canonical Domain Skill Variant at Domain Rank II and lets player activate/deactivate it", () => {
    let cur = createInitialAndroidState("legend", { level: 10 });
    const nowMs = 1_700_000_000_000;
    // Domain "duel" = TP07, TP08, TP09 -> unlocks "mp-cuts" at Rank II
    for (const tid of ["TP07", "TP08", "TP09"] as const) {
      for (const tier of [1, 2] as const) {
        const res = applyAndroidAction(
          {
            race: "legend",
            land: cur.land,
            level: cur.level,
            gold: cur.gold,
            state: cur.state,
          },
          { type: "complete_racial_trial", trialId: tid, tier, errors: 0 },
          { isStaff: false, nowMs },
        );
        cur = { level: res.level, gold: res.gold, land: res.land, state: res.state };
      }
    }
    expect(cur.state.racialTrials?.unlockedVariants).toContain("mp-cuts");
    // Canonical policy: never auto-equipped
    expect(cur.state.racialTrials?.activeVariantId).toBeNull();
    // 3 trials * (100 + 150) = 750 practice
    expect(cur.state.racialTrials?.practice).toBe(750);

    // Equip mp-cuts
    const equipped = applyAndroidAction(
      {
        race: "legend",
        land: cur.land,
        level: cur.level,
        gold: cur.gold,
        state: cur.state,
      },
      { type: "select_racial_variant", variantId: "mp-cuts" },
      { isStaff: false, nowMs },
    );
    expect(equipped.state.racialTrials?.activeVariantId).toBe("mp-cuts");

    // Reject locked variant
    expect(() =>
      applyAndroidAction(
        {
          race: "legend",
          land: equipped.land,
          level: equipped.level,
          gold: equipped.gold,
          state: equipped.state,
        },
        { type: "select_racial_variant", variantId: "mp-burst" },
        { isStaff: false, nowMs },
      ),
    ).toThrow(AndroidEconomyError);
  });

  it("completes all 48 trials (144 tiers) across all 4 races -> 5400 practice, all 12 variants, Android modules, and 4 Master Titles", () => {
    const races: AndroidRace[] = ["planetary", "sage", "android", "legend"];
    const nowMs = 1_700_000_000_000;

    for (const race of races) {
      let cur = createInitialAndroidState(race, { level: 15 });
      const raceTrials = TRIALS.filter((t) => t.race === race);
      expect(raceTrials.length).toBe(12);

      for (const def of raceTrials) {
        for (const tier of [1, 2, 3] as const) {
          const res = applyAndroidAction(
            {
              race,
              land: cur.land,
              level: cur.level,
              gold: cur.gold,
              state: cur.state,
            },
            { type: "complete_racial_trial", trialId: def.id, tier, errors: 0 },
            { isStaff: false, nowMs },
          );
          cur = { level: res.level, gold: res.gold, land: res.land, state: res.state };
        }
      }

      expect(cur.state.racialTrials?.practice).toBe(5400);
      expect(cur.state.racialTrials?.unlockedVariants.length).toBe(3);
      expect(cur.state.racialTrials?.title).toBe(DEVELOPMENT_TITLES[race]);

      if (race === "android") {
        expect(cur.state.racialTrials?.unlockedModules).toEqual(
          expect.arrayContaining(["mn-optics", "mn-routing", "mn-shield", "mn-precision"]),
        );
        // Equip two modules within 10 energy (mn-optics=4 + mn-precision=3 = 7)
        const m1 = applyAndroidAction(
          {
            race,
            land: cur.land,
            level: cur.level,
            gold: cur.gold,
            state: cur.state,
          },
          { type: "toggle_racial_module", moduleId: "mn-optics" },
          { isStaff: false, nowMs },
        );
        const m2 = applyAndroidAction(
          {
            race,
            land: m1.land,
            level: m1.level,
            gold: m1.gold,
            state: m1.state,
          },
          { type: "toggle_racial_module", moduleId: "mn-precision" },
          { isStaff: false, nowMs },
        );
        expect(m2.state.racialTrials?.equippedModuleIds).toEqual(["mn-optics", "mn-precision"]);
      }
    }
  });
});
