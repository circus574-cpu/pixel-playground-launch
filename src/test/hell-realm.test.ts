// @vitest-environment node
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  HELL_GEYSERS,
  HELL_LAVA_POOLS,
  HELL_REALM_ARRIVAL,
  HELL_REALM_ID,
  HELL_REALM_NAME,
  HELL_REALM_PORTAL_PASSWORD,
  HELL_REALM_SCALE_VS_PYRA,
  HELL_REALM_SPEC,
  HELL_REALM_WORLD_SIZE,
  HELL_SUB_BIOMES,
  HELL_WARRIOR_SPAWN_ZONES,
  PYRA_CONTINENT_WORLD_SIZE,
  isHellRealmLand,
  sampleHellRealmTerrain,
  validateHellPortalPassword,
} from "../game/world/hellRealm";
import {
  AndroidEconomyError,
  applyAndroidAction,
  createInitialAndroidState,
} from "../server/godot/economy";
import { LANDS } from "../server/godot/saveRules";
import {
  androidHellRealmSpec,
  androidHellWarriorSpawns,
  walkableAndroidPoint,
} from "../server/godot/worldData";

const ROOT = resolve(process.cwd());

describe("Piekielny Wymiar (hell-realm) — off-planet 3x Pyra dimension", () => {
  it("is strictly 3x Pyra continent scale and off-planet", () => {
    const pyraJson = JSON.parse(
      readFileSync(
        resolve(ROOT, "ports/godot-isometric-world/regions/pyra/buildings.json"),
        "utf8",
      ),
    ) as { world_size: number };

    expect(PYRA_CONTINENT_WORLD_SIZE).toBe(pyraJson.world_size);
    expect(HELL_REALM_SCALE_VS_PYRA).toBe(3);
    expect(HELL_REALM_WORLD_SIZE).toBe(pyraJson.world_size * 3);
    expect(HELL_REALM_WORLD_SIZE).toBe(12288);
    expect(HELL_REALM_ID).toBe("hell-realm");
    expect(HELL_REALM_NAME).toBe("Piekielny Wymiar");
    expect(HELL_REALM_SPEC.offPlanet).toBe(true);
    expect(HELL_REALM_SPEC.dimension).toBe("infernal");
    expect(isHellRealmLand("hell-realm")).toBe(true);
    expect(isHellRealmLand("pyra")).toBe(false);
    expect(LANDS).toContain("hell-realm");
  });

  it("validates portal password 'hell' case-insensitively with whitespace trimming", () => {
    expect(HELL_REALM_PORTAL_PASSWORD).toBe("hell");
    expect(validateHellPortalPassword("hell")).toBe(true);
    expect(validateHellPortalPassword("HELL")).toBe(true);
    expect(validateHellPortalPassword("  HeLl  ")).toBe(true);
    expect(validateHellPortalPassword("")).toBe(false);
    expect(validateHellPortalPassword("pyra")).toBe(false);
    expect(validateHellPortalPassword("hell123")).toBe(false);
    expect(validateHellPortalPassword(null)).toBe(false);
    expect(validateHellPortalPassword(undefined)).toBe(false);
  });

  it("has 5% walkable arrival sanctuary (1280m), return portal, 14 lava pools, 18 distant warrior arenas (102 anchors), and 80+ hot geysers", () => {
    const arrivalSample = sampleHellRealmTerrain(HELL_REALM_ARRIVAL.x, HELL_REALM_ARRIVAL.z);
    expect(arrivalSample.walkable).toBe(true);
    expect(arrivalSample.isLava).toBe(false);

    // Safe Sanctuary right around the portal must cover ~5% of playable realm area (r=1280m vs 5720m rim -> 5.01%)
    expect(HELL_REALM_ARRIVAL.safeRadius).toBe(1280);
    const sanctuaryAreaRatio =
      (HELL_REALM_ARRIVAL.safeRadius * HELL_REALM_ARRIVAL.safeRadius) / (5720 * 5720);
    expect(sanctuaryAreaRatio).toBeGreaterThanOrEqual(0.048);
    expect(sanctuaryAreaRatio).toBeLessThanOrEqual(0.055);

    const portalSample = sampleHellRealmTerrain(
      HELL_REALM_ARRIVAL.returnPortal.x,
      HELL_REALM_ARRIVAL.returnPortal.z,
    );
    expect(portalSample.walkable).toBe(true);
    expect(portalSample.isLava).toBe(false);

    // Outer abyss beyond the jagged lava rim must be unwalkable lava
    const abyssSample = sampleHellRealmTerrain(120, 120);
    expect(abyssSample.walkable).toBe(false);
    expect(abyssSample.isLava).toBe(true);

    // All 14 volcanic lava pools & magma pits must be unwalkable lava
    expect(HELL_LAVA_POOLS.length).toBe(14);
    for (const pool of HELL_LAVA_POOLS) {
      const s = sampleHellRealmTerrain(pool.x, pool.z);
      expect(s.walkable).toBe(false);
      expect(s.isLava).toBe(true);
    }

    // 12 named vast wasteland sub-biomes
    expect(HELL_SUB_BIOMES.length).toBe(12);

    // 18 prepared warrior spawn zones pushed far away from portal (>= 2500m, well outside 1280m Safe Sanctuary)
    expect(HELL_WARRIOR_SPAWN_ZONES.length).toBe(18);
    expect(androidHellWarriorSpawns().length).toBe(18);
    let totalAnchors = 0;
    for (const zone of HELL_WARRIOR_SPAWN_ZONES) {
      const distFromCenter = Math.hypot(
        zone.x - HELL_REALM_ARRIVAL.x,
        zone.z - HELL_REALM_ARRIVAL.z,
      );
      expect(distFromCenter).toBeGreaterThanOrEqual(2500);
      expect(distFromCenter).toBeGreaterThan(HELL_REALM_ARRIVAL.safeRadius + 1200);
      expect(zone.anchors.length).toBeGreaterThanOrEqual(5);
      for (const anc of zone.anchors) {
        totalAnchors += 1;
        const s = sampleHellRealmTerrain(anc.x, anc.z);
        expect(s.walkable, `${zone.id} anchor (${anc.x}, ${anc.z})`).toBe(true);
        expect(s.isLava, `${zone.id} anchor (${anc.x}, ${anc.z})`).toBe(false);
        expect(walkableAndroidPoint("hell-realm", { x: anc.x, z: anc.z })).toBe(true);
      }
    }
    expect(totalAnchors).toBeGreaterThanOrEqual(90);

    // 80+ active erupting hot geysers with valid deterministic parameters
    expect(HELL_GEYSERS.length).toBeGreaterThanOrEqual(80);
    for (const g of HELL_GEYSERS) {
      expect(g.period).toBeGreaterThanOrEqual(4);
      expect(g.intensity).toBeGreaterThan(0.5);
      expect(sampleHellRealmTerrain(g.x, g.z).walkable).toBe(true);
    }

    // Portal NPC Kharven right inside Arrival Sanctuary + 16 Lv 5 Czarci Struś packs outside 5% Safe Sanctuary
    expect(HELL_REALM_SPEC.portalNpc.name).toBe("Kharven");
    expect(HELL_REALM_SPEC.portalNpc.actorId).toBe("npc.kharven");
    expect(
      sampleHellRealmTerrain(HELL_REALM_SPEC.portalNpc.x, HELL_REALM_SPEC.portalNpc.z).walkable,
    ).toBe(true);
    expect(HELL_REALM_SPEC.strusPacks.length).toBe(16);
    let totalStruses = 0;
    for (const pack of HELL_REALM_SPEC.strusPacks) {
      expect(pack.level).toBe(5);
      expect(pack.actorId).toBe("hell.czarci_strus");
      for (const anc of pack.anchors) {
        totalStruses += 1;
        const d = Math.hypot(anc.x - HELL_REALM_ARRIVAL.x, anc.z - HELL_REALM_ARRIVAL.z);
        expect(d).toBeGreaterThan(HELL_REALM_ARRIVAL.safeRadius + 100);
        expect(sampleHellRealmTerrain(anc.x, anc.z).walkable).toBe(true);
      }
    }
    expect(totalStruses).toBeGreaterThanOrEqual(40);
  });

  it("enforces 'hell' portal password on server travel and validates 12288x12288 walkability", () => {
    const hero = {
      race: "legend" as const,
      ...createInitialAndroidState("legend", { level: 5, gold: 300 }),
    };

    // Blocked without password
    expect(() =>
      applyAndroidAction(hero, { type: "travel", land: "hell-realm" }, { isStaff: false }),
    ).toThrowError(AndroidEconomyError);

    // Blocked with wrong password
    expect(() =>
      applyAndroidAction(
        hero,
        { type: "travel", land: "hell-realm", portalPassword: "wrong" },
        { isStaff: false },
      ),
    ).toThrowError(/poprawnego hasła/i);

    // Succeeds with "hell"
    const entered = applyAndroidAction(
      hero,
      { type: "travel", land: "hell-realm", portalPassword: "hell" },
      { isStaff: false },
    );
    expect(entered.land).toBe("hell-realm");
    expect(entered.notice).toMatch(/Piekielny Wymiar/i);

    // Walkable point validation on server matches 3x Pyra expanse
    expect(
      walkableAndroidPoint("hell-realm", {
        x: HELL_REALM_ARRIVAL.x,
        z: HELL_REALM_ARRIVAL.z,
      }),
    ).toBe(true);
    const firstPool = HELL_LAVA_POOLS[0]!;
    expect(walkableAndroidPoint("hell-realm", { x: firstPool.x, z: firstPool.z })).toBe(false);
    expect(walkableAndroidPoint("hell-realm", { x: 50, z: 50 })).toBe(false);

    // Can return back to Superior without password
    const returned = applyAndroidAction(
      { race: hero.race, ...entered },
      { type: "travel", land: "pyra" },
      { isStaff: false },
    );
    expect(returned.land).toBe("pyra");
  });

  it("keeps Godot hell_realm.json and GDScript portal hooks in sync with canonical spec", () => {
    const godotJson = JSON.parse(
      readFileSync(resolve(ROOT, "ports/godot-isometric-world/data/hell_realm.json"), "utf8"),
    ) as {
      id: string;
      worldSize: number;
      scaleVsPyra: number;
      warriorSpawns: unknown[];
      geysers: unknown[];
      subBiomes: unknown[];
    };

    const serverSpec = androidHellRealmSpec();
    expect(godotJson.id).toBe(serverSpec.id);
    expect(godotJson.worldSize).toBe(serverSpec.worldSize);
    expect(godotJson.scaleVsPyra).toBe(3);
    expect(godotJson.warriorSpawns.length).toBe(serverSpec.warriorSpawns.length);
    expect(godotJson.geysers.length).toBe(serverSpec.geysers.length);
    expect(godotJson.subBiomes.length).toBe(serverSpec.subBiomes.length);

    const dialogueSrc = readFileSync(
      resolve(ROOT, "ports/godot-isometric-world/scripts/dialogue_strip.gd"),
      "utf8",
    );
    expect(dialogueSrc).toContain("🌀 PORTAL");
    expect(dialogueSrc).toContain('entered != "hell"');
    expect(dialogueSrc).toContain("enter_hell_realm");

    const worldSrc = readFileSync(
      resolve(ROOT, "ports/godot-isometric-world/scripts/world.gd"),
      "utf8",
    );
    expect(worldSrc).toContain("func enter_hell_realm(");
    expect(worldSrc).toContain("func leave_hell_realm(");
    expect(worldSrc).toContain("func _load_hell_realm(");
    expect(worldSrc).toContain('"hell-realm"');
    // Must stay off-planet: NOT added to REGION_ORDER
    expect(worldSrc).toContain('const REGION_ORDER := ["pyra", "verdant", "aether", "nexus"]');
  });
});
