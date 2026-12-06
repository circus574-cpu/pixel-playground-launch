/**
 * Canonical definition of the off-planet infernal dimension: "Piekielny Wymiar" (`hell-realm`).
 *
 * - Off-planet location in another dimension (not part of planet Superior).
 * - Size: exact 3x the current Pyra continent (`4096 * 3 = 12288` m side length).
 * - Test access: strictly via the Guide NPC "Portal" dialogue option + password `"hell"`.
 * - Vast dark wasteland with hot geysers, flowing lava pools/rivers, ash, volcanic dust,
 *   and 18 prepared Warrior Spawn Grounds (102 verified walkable spawn anchors) for future battles.
 */

export const HELL_REALM_ID = "hell-realm" as const;
export const HELL_REALM_NAME = "Piekielny Wymiar";
export const HELL_REALM_TITLE = "Piekielny Wymiar — Mroczne Pustkowie Popiołu i Lawy";
export const HELL_REALM_PORTAL_PASSWORD = "hell";

export const PYRA_CONTINENT_WORLD_SIZE = 4096;
export const HELL_REALM_SCALE_VS_PYRA = 3;
export const HELL_REALM_WORLD_SIZE = PYRA_CONTINENT_WORLD_SIZE * HELL_REALM_SCALE_VS_PYRA; // 12288 m
export const HELL_REALM_GRID_SIZE = 512;

export const HELL_REALM_ARRIVAL = {
  x: HELL_REALM_WORLD_SIZE * 0.5, // 6144
  z: HELL_REALM_WORLD_SIZE * 0.5, // 6144
  safeRadius: 1280, // ~5.0% of playable realm area (pi * 1280^2 / pi * 5720^2 = 5.01%)
  returnPortal: {
    x: HELL_REALM_WORLD_SIZE * 0.5 - 28,
    z: HELL_REALM_WORLD_SIZE * 0.5 + 18,
  },
} as const;

export type HellSubBiome = {
  id: string;
  name: string;
  x: number;
  z: number;
  radius: number;
  mood: "sanctuary" | "ash_plains" | "geyser_basin" | "lava_chasm" | "obsidian_waste" | "crater";
};

export type HellLavaPool = {
  id: string;
  name: string;
  x: number;
  z: number;
  rx: number;
  rz: number;
  rot: number;
};

export type HellGeyserNode = {
  id: string;
  x: number;
  z: number;
  period: number;
  phase: number;
  intensity: number;
  radius: number;
};

export type HellWarriorSpawnAnchor = {
  slotId: string;
  x: number;
  z: number;
  facingDeg: number;
};

export type HellWarriorSpawnZone = {
  id: string;
  name: string;
  sectorId: string;
  x: number;
  z: number;
  radius: number;
  minLevel: number;
  maxLevel: number;
  maxWarriors: number;
  archetypes: readonly string[];
  anchors: readonly HellWarriorSpawnAnchor[];
};

export type HellTerrainSample = {
  height: number;
  walkable: boolean;
  isLava: boolean;
  isRoad: boolean;
  ashWeight: number;
};

/** Validates the test portal password ("hell", trimmed & case-insensitive). */
export function validateHellPortalPassword(raw: string | null | undefined): boolean {
  return typeof raw === "string" && raw.trim().toLowerCase() === HELL_REALM_PORTAL_PASSWORD;
}

export function isHellRealmLand(land: string): boolean {
  return land === HELL_REALM_ID;
}

export const HELL_SUB_BIOMES: readonly HellSubBiome[] = [
  {
    id: "brama_szczeliny",
    name: "Brama Szczeliny (Sanktuarium Portalu)",
    x: 6144,
    z: 6144,
    radius: 420,
    mood: "sanctuary",
  },
  {
    id: "popielna_rownina",
    name: "Popielna Równina Ciszy",
    x: 3450,
    z: 3650,
    radius: 1750,
    mood: "ash_plains",
  },
  {
    id: "pole_gejzerow",
    name: "Pole Wrzących Gejzerów",
    x: 6250,
    z: 2750,
    radius: 1650,
    mood: "geyser_basin",
  },
  {
    id: "rozpadlina_magmy",
    name: "Rozpadlina Magmy",
    x: 9150,
    z: 3450,
    radius: 1700,
    mood: "lava_chasm",
  },
  {
    id: "obsydianowe_pustkowie",
    name: "Obsydianowe Pustkowie",
    x: 2450,
    z: 6350,
    radius: 1850,
    mood: "obsidian_waste",
  },
  {
    id: "krwawy_krater",
    name: "Krwawy Krater",
    x: 9650,
    z: 6350,
    radius: 1750,
    mood: "crater",
  },
  {
    id: "dolina_czarnego_pylu",
    name: "Dolina Czarnego Pyłu",
    x: 3350,
    z: 9150,
    radius: 1800,
    mood: "ash_plains",
  },
  {
    id: "cmentarzysko_tytanow",
    name: "Cmentarzysko Tytanów",
    x: 6250,
    z: 9350,
    radius: 1750,
    mood: "obsidian_waste",
  },
  {
    id: "ognisty_row_otchlani",
    name: "Ognisty Rów Otchłani",
    x: 9250,
    z: 9050,
    radius: 1750,
    mood: "lava_chasm",
  },
  {
    id: "polnocny_kres_mroku",
    name: "Północny Kres Mroku",
    x: 6144,
    z: 1180,
    radius: 1300,
    mood: "obsidian_waste",
  },
  {
    id: "wschodnie_wrota_zaru",
    name: "Wschodnie Wrota Żaru",
    x: 10980,
    z: 5950,
    radius: 1200,
    mood: "lava_chasm",
  },
  {
    id: "kres_popiolow",
    name: "Kres Popiołów",
    x: 6144,
    z: 11040,
    radius: 1250,
    mood: "ash_plains",
  },
];

/** Glowing volcanic lava calderas & magma lakes — positioned cleanly away from spawn arenas. */
export const HELL_LAVA_POOLS: readonly HellLavaPool[] = [
  // 6 Major Volcanic Calderas
  {
    id: "lava_caldera_ne",
    name: "Jezioro Wrzącej Magmy",
    x: 8420,
    z: 3820,
    rx: 410,
    rz: 270,
    rot: 0.35,
  },
  {
    id: "lava_caldera_e",
    name: "Oko Krwawego Krateru",
    x: 10120,
    z: 6820,
    rx: 380,
    rz: 310,
    rot: -0.22,
  },
  { id: "lava_caldera_se", name: "Otchłań Żaru", x: 8560, z: 8520, rx: 430, rz: 260, rot: 0.52 },
  {
    id: "lava_caldera_sw",
    name: "Rozlewisko Bazaltu",
    x: 4120,
    z: 8420,
    rx: 350,
    rz: 240,
    rot: -0.44,
  },
  { id: "lava_caldera_nw", name: "Kocioł Siarki", x: 3920, z: 4220, rx: 320, rz: 220, rot: 0.28 },
  {
    id: "lava_caldera_n",
    name: "Północna Szczelina Lawy",
    x: 5450,
    z: 2250,
    rx: 310,
    rz: 190,
    rot: 0.12,
  },
  // 8 Scenic Lava Pits & Chasms flanking Sanctuary rim and Ash Highways (always clear of roads & arenas!)
  {
    id: "lava_pit_sanc_nw",
    name: "Szczelina Zachodniej Bramy",
    x: 5620,
    z: 5620,
    rx: 165,
    rz: 110,
    rot: -0.48,
  },
  {
    id: "lava_pit_sanc_ne",
    name: "Niecka Wschodniego Żaru",
    x: 6680,
    z: 5620,
    rx: 175,
    rz: 115,
    rot: 0.42,
  },
  {
    id: "lava_pit_sanc_sw",
    name: "Kocioł Popielnego Progu",
    x: 4980,
    z: 7310,
    rx: 180,
    rz: 120,
    rot: 0.36,
  },
  {
    id: "lava_pit_sanc_se",
    name: "Ognisty Krąg Południa",
    x: 7310,
    z: 7310,
    rx: 190,
    rz: 125,
    rot: -0.34,
  },
  {
    id: "lava_pit_trail_n",
    name: "Wulkaniczny Rów Północy",
    x: 5620,
    z: 4180,
    rx: 160,
    rz: 105,
    rot: 0.18,
  },
  {
    id: "lava_pit_trail_e",
    name: "Koryto Wrzącego Obsydianu",
    x: 7860,
    z: 5640,
    rx: 185,
    rz: 115,
    rot: -0.25,
  },
  {
    id: "lava_pit_trail_w",
    name: "Rozpadlina Popiołu",
    x: 4380,
    z: 5680,
    rx: 175,
    rz: 110,
    rot: 0.29,
  },
  {
    id: "lava_pit_trail_s",
    name: "Jezioro Kości Tytanów",
    x: 5580,
    z: 7940,
    rx: 180,
    rz: 115,
    rot: -0.21,
  },
];

/**
 * Deterministic terrain & walkability model shared identically between Node.js server
 * (`worldData.ts`) and Godot client (`world.gd`).
 */
export function sampleHellRealmTerrain(x: number, z: number): HellTerrainSample {
  const ws = HELL_REALM_WORLD_SIZE;
  const cx = ws * 0.5;
  const cz = ws * 0.5;
  const dx = x - cx;
  const dz = z - cz;
  const dist = Math.hypot(dx, dz);
  const ang = Math.atan2(dz, dx);

  // Jagged abyssal wasteland perimeter (~5720m radius across 12288x12288 map)
  const rimR =
    5720 +
    Math.sin(ang * 5 + 0.7) * 145 +
    Math.cos(ang * 9 - 1.2) * 85 +
    Math.sin(ang * 13 + 2.1) * 42;

  if (x < 48 || z < 48 || x > ws - 48 || z > ws - 48 || dist >= rimR) {
    return { height: -6.0, walkable: false, isLava: true, isRoad: false, ashWeight: 0 };
  }

  // Central Portal Arrival Plaza (always flat, solid dark obsidian)
  const inSanctuaryPlaza = dist <= 320;

  // Cardinal obsidian-ash highways + Sanctuary 5% perimeter ring road (1280m) + Inner Arena ring trail (2680m)
  const onAxisNS = Math.abs(dx - Math.sin(dz * 0.0009) * 180) < 64 && Math.abs(dz) < 5350;
  const onAxisEW = Math.abs(dz - Math.cos(dx * 0.0009) * 180) < 64 && Math.abs(dx) < 5350;
  const onSanctuaryRing = Math.abs(dist - HELL_REALM_ARRIVAL.safeRadius) < 44;
  const onArenaRing = Math.abs(dist - 2680) < 38;
  const isRoad = !inSanctuaryPlaza && (onAxisNS || onAxisEW || onSanctuaryRing || onArenaRing);

  // Check volcanic lava lakes (except on safe bridges/roads or sanctuary plaza)
  let inLavaPool = false;
  if (!inSanctuaryPlaza && !isRoad) {
    for (const pool of HELL_LAVA_POOLS) {
      const lx = x - pool.x;
      const lz = z - pool.z;
      const ca = Math.cos(pool.rot);
      const sa = Math.sin(pool.rot);
      const rx = (lx * ca - lz * sa) / pool.rx;
      const rz = (lx * sa + lz * ca) / pool.rz;
      const wobble = 1.0 + Math.sin(Math.atan2(rz, rx) * 4 + pool.rot * 3) * 0.12;
      if (rx * rx + rz * rz < wobble * wobble) {
        inLavaPool = true;
        break;
      }
    }
  }

  // Winding magma fissures/rivers in outer wasteland (narrow enough to navigate around, crossed by cardinal trails)
  let inMagmaRiver = false;
  if (!inSanctuaryPlaza && !isRoad && dist > 1520 && dist < 5250) {
    const r1 = Math.abs(dz - (1650 + Math.sin(dx * 0.0011) * 520)) < 62 && dx > 720 && dx < 4600;
    const r2 = Math.abs(dx - (-1980 + Math.cos(dz * 0.0012) * 480)) < 58 && dz > -3400 && dz < 3200;
    inMagmaRiver = r1 || r2;
  }

  const isLava = inLavaPool || inMagmaRiver;
  if (isLava) {
    return { height: -2.8, walkable: false, isLava: true, isRoad: false, ashWeight: 0 };
  }

  // Rolling dark wasteland dunes, basalt ridges, and wide flat battle plains
  const edgeFade = Math.max(0, Math.min(1, (rimR - dist) / 260));
  const sanctuaryFlat = Math.max(0, Math.min(1, (dist - 240) / 260));
  const undulation =
    (Math.sin(x * 0.0019 + 0.5) * Math.cos(z * 0.0017 - 0.3) + 1.0) * 3.8 +
    Math.sin(x * 0.0052 - z * 0.0044) * 1.4;
  let h = (2.6 + undulation * sanctuaryFlat) * edgeFade - 1.2 * (1 - edgeFade);
  if (isRoad) {
    h = h * 0.45 + 2.8 * 0.55;
  }

  const ashWeight = Math.max(0.2, Math.min(1.0, 0.55 + 0.35 * Math.sin(x * 0.0023 + z * 0.0019)));
  return { height: h, walkable: true, isLava: false, isRoad, ashWeight };
}

type RawSpawnSpec = {
  id: string;
  name: string;
  sectorId: string;
  x: number;
  z: number;
  radius: number;
  minLevel: number;
  maxLevel: number;
  maxWarriors: number;
  archetypes: readonly string[];
};

const RAW_WARRIOR_SPAWNS: readonly RawSpawnSpec[] = [
  // First Ring — Distant Wasteland Vanguard (~2580–2810 m from Portal, well beyond 1280 m Safe Sanctuary!)
  {
    id: "hell_spawn_01",
    name: "Krąg Popielnej Straży",
    sectorId: "popielna_rownina",
    x: 4520,
    z: 3960,
    radius: 210,
    minLevel: 10,
    maxLevel: 15,
    maxWarriors: 5,
    archetypes: ["ash_vanguard", "cinder_scout"],
  },
  {
    id: "hell_spawn_02",
    name: "Polana Gorących Wyziewów",
    sectorId: "pole_gejzerow",
    x: 6420,
    z: 3420,
    radius: 220,
    minLevel: 10,
    maxLevel: 15,
    maxWarriors: 5,
    archetypes: ["ash_vanguard", "steam_striker"],
  },
  {
    id: "hell_spawn_03",
    name: "Próg Rozpadliny Magmy",
    sectorId: "rozpadlina_magmy",
    x: 8560,
    z: 4720,
    radius: 210,
    minLevel: 13,
    maxLevel: 18,
    maxWarriors: 5,
    archetypes: ["magma_duelist", "cinder_lancer"],
  },
  {
    id: "hell_spawn_04",
    name: "Płaskowyż Czarnego Pyłu",
    sectorId: "dolina_czarnego_pylu",
    x: 4820,
    z: 8360,
    radius: 220,
    minLevel: 13,
    maxLevel: 18,
    maxWarriors: 5,
    archetypes: ["ash_vanguard", "dust_reaver"],
  },
  {
    id: "hell_spawn_05",
    name: "Brama Kości Tytanów",
    sectorId: "cmentarzysko_tytanow",
    x: 6460,
    z: 8820,
    radius: 230,
    minLevel: 17,
    maxLevel: 22,
    maxWarriors: 6,
    archetypes: ["obsidian_berserker", "ash_vanguard"],
  },
  {
    id: "hell_spawn_06",
    name: "Bastion Żarzących Popiołów",
    sectorId: "ognisty_row_otchlani",
    x: 8420,
    z: 7420,
    radius: 220,
    minLevel: 17,
    maxLevel: 22,
    maxWarriors: 5,
    archetypes: ["magma_duelist", "obsidian_berserker"],
  },

  // Mid Wasteland — Deep Dark Battlegrounds (Lv. 20–35)
  {
    id: "hell_spawn_07",
    name: "Równina Popielnych Legionów",
    sectorId: "popielna_rownina",
    x: 2950,
    z: 3250,
    radius: 260,
    minLevel: 20,
    maxLevel: 26,
    maxWarriors: 6,
    archetypes: ["obsidian_berserker", "cinder_lancer", "ash_vanguard"],
  },
  {
    id: "hell_spawn_08",
    name: "Kotlina Wielkich Gejzerów",
    sectorId: "pole_gejzerow",
    x: 6850,
    z: 2850,
    radius: 260,
    minLevel: 20,
    maxLevel: 26,
    maxWarriors: 6,
    archetypes: ["steam_striker", "magma_duelist"],
  },
  {
    id: "hell_spawn_09",
    name: "Żelazny Szaniec Lawy",
    sectorId: "rozpadlina_magmy",
    x: 9420,
    z: 3150,
    radius: 260,
    minLevel: 24,
    maxLevel: 30,
    maxWarriors: 6,
    archetypes: ["magma_duelist", "obsidian_berserker", "cinder_lancer"],
  },
  {
    id: "hell_spawn_10",
    name: "Arena Obsydianowych Ostrzy",
    sectorId: "obsydianowe_pustkowie",
    x: 2420,
    z: 6280,
    radius: 280,
    minLevel: 24,
    maxLevel: 30,
    maxWarriors: 6,
    archetypes: ["obsidian_berserker", "dust_reaver"],
  },
  {
    id: "hell_spawn_11",
    name: "Korona Krwawego Krateru",
    sectorId: "krwawy_krater",
    x: 9220,
    z: 6180,
    radius: 270,
    minLevel: 27,
    maxLevel: 33,
    maxWarriors: 6,
    archetypes: ["magma_duelist", "abyss_champion"],
  },
  {
    id: "hell_spawn_12",
    name: "Wąwóz Burzy Pyłu",
    sectorId: "dolina_czarnego_pylu",
    x: 2880,
    z: 9380,
    radius: 260,
    minLevel: 27,
    maxLevel: 33,
    maxWarriors: 6,
    archetypes: ["dust_reaver", "cinder_lancer"],
  },
  {
    id: "hell_spawn_13",
    name: "Ołtarz Poległych Wojowników",
    sectorId: "cmentarzysko_tytanow",
    x: 6240,
    z: 9520,
    radius: 280,
    minLevel: 30,
    maxLevel: 36,
    maxWarriors: 6,
    archetypes: ["obsidian_berserker", "abyss_champion"],
  },
  {
    id: "hell_spawn_14",
    name: "Skraj Ognistego Rowu",
    sectorId: "ognisty_row_otchlani",
    x: 9520,
    z: 9320,
    radius: 260,
    minLevel: 34,
    maxLevel: 40,
    maxWarriors: 6,
    archetypes: ["magma_duelist", "abyss_champion"],
  },

  // Outer Abyssal Reaches — Endgame Warrior Grounds (Lv. 34–50)
  {
    id: "hell_spawn_15",
    name: "Północna Cytadela Mroku",
    sectorId: "polnocny_kres_mroku",
    x: 6180,
    z: 1320,
    radius: 300,
    minLevel: 34,
    maxLevel: 40,
    maxWarriors: 6,
    archetypes: ["abyss_champion", "obsidian_berserker"],
  },
  {
    id: "hell_spawn_16",
    name: "Wschodnie Wrota Żaru",
    sectorId: "wschodnie_wrota_zaru",
    x: 10820,
    z: 5620,
    radius: 300,
    minLevel: 37,
    maxLevel: 45,
    maxWarriors: 6,
    archetypes: ["abyss_champion", "magma_duelist"],
  },
  {
    id: "hell_spawn_17",
    name: "Zachodni Kres Obsydianu",
    sectorId: "obsydianowe_pustkowie",
    x: 1460,
    z: 5820,
    radius: 300,
    minLevel: 37,
    maxLevel: 45,
    maxWarriors: 5,
    archetypes: ["abyss_champion", "dust_reaver"],
  },
  {
    id: "hell_spawn_18",
    name: "Tron Popiołów (Kres Wymiaru)",
    sectorId: "kres_popiolow",
    x: 6144,
    z: 10860,
    radius: 320,
    minLevel: 40,
    maxLevel: 50,
    maxWarriors: 6,
    archetypes: ["abyss_champion", "obsidian_berserker", "magma_duelist"],
  },
];

function buildWarriorSpawnZones(): readonly HellWarriorSpawnZone[] {
  return RAW_WARRIOR_SPAWNS.map((spec, zIdx) => {
    const anchors: HellWarriorSpawnAnchor[] = [];
    const ringR = Math.round(spec.radius * 0.56);
    for (let i = 0; i < spec.maxWarriors; i++) {
      const ang = (i / spec.maxWarriors) * Math.PI * 2 + zIdx * 0.37;
      const r = ringR * (0.78 + (i % 2) * 0.24);
      let ax = Math.round(spec.x + Math.cos(ang) * r);
      let az = Math.round(spec.z + Math.sin(ang) * r);
      if (!sampleHellRealmTerrain(ax, az).walkable) {
        ax = spec.x;
        az = spec.z;
      }
      anchors.push({
        slotId: `${spec.id}_w${String(i + 1).padStart(2, "0")}`,
        x: ax,
        z: az,
        facingDeg: Math.round(((ang + Math.PI) * 180) / Math.PI) % 360,
      });
    }
    return { ...spec, anchors };
  });
}

export const HELL_WARRIOR_SPAWN_ZONES: readonly HellWarriorSpawnZone[] = buildWarriorSpawnZones();

function buildHotGeysers(): readonly HellGeyserNode[] {
  const out: HellGeyserNode[] = [];
  // Rich clusters of active volcanic geysers around Sanctuary outer gates, ash highways, lava lakes, and arenas
  const seeds: Array<[number, number, number]> = [
    // Pole Wrzących Gejzerów (dense dramatic geyser field in the north)
    [5750, 3150, 1.25],
    [6080, 2940, 1.35],
    [6480, 2650, 1.3],
    [6780, 3260, 1.2],
    [5420, 3620, 1.15],
    [6220, 3680, 1.22],
    [6960, 2420, 1.35],
    [5880, 2480, 1.28],
    [7280, 3050, 1.18],
    [5260, 2860, 1.24],
    // Sanctuary scenic volcanic vents (visible right inside & around the 5% Safe Sanctuary perimeter!)
    [5940, 6020, 1.05],
    [6350, 6010, 1.1],
    [5960, 6290, 1.08],
    [6340, 6280, 1.12],
    [5740, 5860, 1.08],
    [6540, 5820, 1.12],
    [5840, 6560, 1.1],
    [6520, 6480, 1.14],
    [6020, 4960, 1.18],
    [6290, 4960, 1.16],
    [6020, 7320, 1.18],
    [6290, 7320, 1.2],
    [4960, 6010, 1.16],
    [4960, 6280, 1.18],
    [7320, 6010, 1.2],
    [7320, 6280, 1.18],
    // Highway-side volcanic geysers (N/S/E/W ash trails)
    [6010, 4320, 1.22],
    [6290, 4120, 1.24],
    [6010, 7960, 1.22],
    [6290, 8160, 1.2],
    [4220, 6020, 1.18],
    [4420, 6290, 1.2],
    [7960, 6020, 1.24],
    [8160, 6290, 1.22],
    // Flanking each major Warrior Arena (dramatic live background steam & fire!)
    [4420, 3860, 1.2],
    [4620, 4050, 1.18],
    [6330, 3330, 1.26],
    [6520, 3510, 1.24],
    [8460, 4630, 1.28],
    [8660, 4810, 1.26],
    [4730, 8260, 1.2],
    [4920, 8450, 1.22],
    [6360, 8720, 1.25],
    [6560, 8910, 1.24],
    [8320, 7330, 1.28],
    [8520, 7510, 1.26],
    [2850, 3160, 1.24],
    [3050, 3340, 1.22],
    [6760, 2760, 1.3],
    [6940, 2940, 1.28],
    [9320, 3060, 1.32],
    [9520, 3240, 1.3],
    [2320, 6190, 1.24],
    [2520, 6370, 1.26],
    [9120, 6090, 1.32],
    [9320, 6270, 1.3],
    [2780, 9290, 1.24],
    [2980, 9470, 1.26],
    [6140, 9430, 1.3],
    [6340, 9610, 1.28],
    [9420, 9230, 1.34],
    [9620, 9410, 1.32],
    [6080, 1230, 1.3],
    [6280, 1410, 1.32],
    [10720, 5530, 1.34],
    [10920, 5710, 1.32],
    [1360, 5730, 1.28],
    [1560, 5910, 1.3],
    [6040, 10760, 1.38],
    [6250, 10760, 1.38],
    [6040, 10960, 1.36],
    [6250, 10960, 1.36],
    // Outer wastelands
    [4380, 4620, 1.15],
    [3520, 3980, 1.2],
    [2680, 4420, 1.1],
    [3360, 2620, 1.25],
    [7920, 4380, 1.3],
    [8860, 4420, 1.28],
    [8980, 2720, 1.32],
    [10020, 4120, 1.22],
    [3480, 6080, 1.14],
    [1980, 5320, 1.22],
    [2180, 7260, 1.18],
    [3920, 6820, 1.1],
    [8420, 5880, 1.26],
    [9640, 5420, 1.34],
    [10480, 6220, 1.3],
    [9480, 7420, 1.24],
    [4520, 7960, 1.16],
    [3580, 9680, 1.22],
    [2540, 8420, 1.18],
    [4680, 9560, 1.15],
    [5680, 8640, 1.2],
    [6820, 8680, 1.24],
    [5840, 10240, 1.28],
    [6740, 10320, 1.26],
  ];

  for (let i = 0; i < seeds.length; i++) {
    const [gx, gz, intensity] = seeds[i]!;
    if (!sampleHellRealmTerrain(gx, gz).walkable) continue;
    out.push({
      id: `hell_geyser_${String(i + 1).padStart(2, "0")}`,
      x: gx,
      z: gz,
      period: Number((4.8 + ((i * 1.37) % 4.6)).toFixed(2)),
      phase: Number(((i * 1.91) % 6.28).toFixed(2)),
      intensity,
      radius: Math.round(42 + intensity * 24),
    });
  }
  return out;
}

export const HELL_GEYSERS: readonly HellGeyserNode[] = buildHotGeysers();

export type HellPortalNpcSpec = {
  id: string;
  name: string;
  role: string;
  actorId: string;
  x: number;
  z: number;
  patrolRadius: number;
};

export const HELL_PORTAL_NPC: HellPortalNpcSpec = {
  id: "hell_npc_kharven",
  name: "Kharven",
  role: "Strażnik Szczeliny i Przewodnik Otchłani",
  actorId: "npc.kharven",
  x: HELL_REALM_ARRIVAL.x + 26,
  z: HELL_REALM_ARRIVAL.z + 14,
  patrolRadius: 16,
};

export type HellStrusPack = {
  id: string;
  name: string;
  level: number;
  actorId: string;
  x: number;
  z: number;
  count: number;
  radius: number;
  anchors: readonly { x: number; z: number }[];
};

function buildStrusPacks(): readonly HellStrusPack[] {
  const cx = HELL_REALM_ARRIVAL.x;
  const cz = HELL_REALM_ARRIVAL.z;
  // 16 packs of Lv 5 "Czarci Struś" prowling outside the 5% Safe Sanctuary (r > 1420m)
  // along all 4 Ash Highways and intermediate trails leading toward the 18 Warrior Arenas!
  const raw: Array<[string, string, number, number, number]> = [
    // North Highway (toward Pole Gejzerów, Nergal & Azazel)
    ["strus_n1", "Stado Północnej Bramy", cx + Math.sin(-1520 * 0.0009) * 180 + 24, cz - 1520, 3],
    ["strus_n2", "Stado Siarkowego Traktu", cx + Math.sin(-1920 * 0.0009) * 180 - 28, cz - 1920, 3],
    ["strus_n3", "Stado Wrzasku Gejzerów", cx + Math.sin(-2320 * 0.0009) * 180 + 32, cz - 2320, 3],
    ["strus_n4", "Stado Północnej Przełęczy", 5880, 2980, 2],
    // South Highway (toward Cmentarzysko Tytanów, Yama & Samael)
    ["strus_s1", "Stado Południowej Bramy", cx + Math.sin(1520 * 0.0009) * 180 - 26, cz + 1520, 3],
    ["strus_s2", "Stado Kościanego Szlaku", cx + Math.sin(1940 * 0.0009) * 180 + 28, cz + 1940, 3],
    ["strus_s3", "Stado Progu Tytanów", cx + Math.sin(2340 * 0.0009) * 180 - 30, cz + 2340, 3],
    ["strus_s4", "Stado Drogi Popiołów", 6180, 9180, 2],
    // East Highway (toward Jeziora Lawy, Amon, Asmodeusz & Abaddon)
    ["strus_e1", "Stado Wschodniej Bramy", cx + 1520, cz + Math.cos(1520 * 0.0009) * 180 + 24, 3],
    ["strus_e2", "Stado Żarzących Szczelin", cx + 1940, cz + Math.cos(1940 * 0.0009) * 180 - 26, 3],
    ["strus_e3", "Stado Przedpola Lawy", cx + 2340, cz + Math.cos(2340 * 0.0009) * 180 + 28, 3],
    ["strus_e4", "Stado Krwawego Krateru", 8920, 5820, 2],
    // West Highway (toward Popielna Równina, Malphas, Belial & Aeshma)
    ["strus_w1", "Stado Zachodniej Bramy", cx - 1520, cz + Math.cos(-1520 * 0.0009) * 180 - 24, 3],
    ["strus_w2", "Stado Czarnego Pyłu", cx - 1940, cz + Math.cos(-1940 * 0.0009) * 180 + 26, 3],
    ["strus_w3", "Stado Popielnego Traktu", cx - 2340, cz + Math.cos(-2340 * 0.0009) * 180 - 28, 3],
    ["strus_w4", "Stado Zachodnich Skamielin", 3620, 6220, 2],
  ];

  const out: HellStrusPack[] = [];
  for (let pi = 0; pi < raw.length; pi++) {
    const [id, name, px, pz, count] = raw[pi]!;
    const rx = Math.round(px);
    const rz = Math.round(pz);
    if (!sampleHellRealmTerrain(rx, rz).walkable) continue;
    const anchors: Array<{ x: number; z: number }> = [];
    for (let i = 0; i < count; i++) {
      const ang = (i / count) * Math.PI * 2 + pi * 0.52;
      const dist = 36 + (i % 2) * 18;
      let ax = Math.round(rx + Math.cos(ang) * dist);
      let az = Math.round(rz + Math.sin(ang) * dist);
      if (
        !sampleHellRealmTerrain(ax, az).walkable ||
        Math.hypot(ax - cx, az - cz) <= HELL_REALM_ARRIVAL.safeRadius + 100
      ) {
        ax = rx;
        az = rz;
      }
      anchors.push({ x: ax, z: az });
    }
    out.push({
      id,
      name,
      level: 5,
      actorId: "hell.czarci_strus",
      x: rx,
      z: rz,
      count,
      radius: 135,
      anchors,
    });
  }
  return out;
}

export const HELL_STRUS_PACKS: readonly HellStrusPack[] = buildStrusPacks();

export const HELL_REALM_SPEC = {
  id: HELL_REALM_ID,
  name: HELL_REALM_NAME,
  title: HELL_REALM_TITLE,
  offPlanet: true,
  dimension: "infernal",
  portalPassword: HELL_REALM_PORTAL_PASSWORD,
  pyraWorldSize: PYRA_CONTINENT_WORLD_SIZE,
  scaleVsPyra: HELL_REALM_SCALE_VS_PYRA,
  worldSize: HELL_REALM_WORLD_SIZE,
  gridSize: HELL_REALM_GRID_SIZE,
  arrival: HELL_REALM_ARRIVAL,
  portalNpc: HELL_PORTAL_NPC,
  subBiomes: HELL_SUB_BIOMES,
  lavaPools: HELL_LAVA_POOLS,
  geysers: HELL_GEYSERS,
  strusPacks: HELL_STRUS_PACKS,
  warriorSpawns: HELL_WARRIOR_SPAWN_ZONES,
} as const;
