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
  safeRadius: 260,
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

  // Central Portal Arrival Sanctuary is always flat, solid dark obsidian
  const inSanctuary = dist <= 360;

  // Cardinal obsidian ash trails radiating from the Portal Sanctuary (always walkable crossings)
  const onAxisNS = Math.abs(dx - Math.sin(dz * 0.0009) * 180) < 58 && Math.abs(dz) < 5350;
  const onAxisEW = Math.abs(dz - Math.cos(dx * 0.0009) * 180) < 58 && Math.abs(dx) < 5350;
  const isRoad = !inSanctuary && (onAxisNS || onAxisEW);

  // Check volcanic lava lakes (except on safe bridges/roads or sanctuary)
  let inLavaPool = false;
  if (!inSanctuary && !isRoad) {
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
  if (!inSanctuary && !isRoad && dist > 1450 && dist < 5250) {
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
  // Inner Ring — First Wasteland Contact (Lv. 12–18)
  {
    id: "hell_spawn_01",
    name: "Krąg Popielnej Straży",
    sectorId: "popielna_rownina",
    x: 4920,
    z: 5020,
    radius: 210,
    minLevel: 12,
    maxLevel: 16,
    maxWarriors: 5,
    archetypes: ["ash_vanguard", "cinder_scout"],
  },
  {
    id: "hell_spawn_02",
    name: "Polana Gorących Wyziewów",
    sectorId: "pole_gejzerow",
    x: 6320,
    z: 4520,
    radius: 220,
    minLevel: 13,
    maxLevel: 17,
    maxWarriors: 5,
    archetypes: ["ash_vanguard", "steam_striker"],
  },
  {
    id: "hell_spawn_03",
    name: "Próg Rozpadliny Magmy",
    sectorId: "rozpadlina_magmy",
    x: 7520,
    z: 5180,
    radius: 210,
    minLevel: 14,
    maxLevel: 18,
    maxWarriors: 5,
    archetypes: ["magma_duelist", "cinder_lancer"],
  },
  {
    id: "hell_spawn_04",
    name: "Płaskowyż Czarnego Pyłu",
    sectorId: "dolina_czarnego_pylu",
    x: 4960,
    z: 7380,
    radius: 220,
    minLevel: 14,
    maxLevel: 18,
    maxWarriors: 5,
    archetypes: ["ash_vanguard", "dust_reaver"],
  },
  {
    id: "hell_spawn_05",
    name: "Brama Kości Tytanów",
    sectorId: "cmentarzysko_tytanow",
    x: 6420,
    z: 7620,
    radius: 230,
    minLevel: 15,
    maxLevel: 20,
    maxWarriors: 6,
    archetypes: ["obsidian_berserker", "ash_vanguard"],
  },
  {
    id: "hell_spawn_06",
    name: "Bastion Żarzących Popiołów",
    sectorId: "ognisty_row_otchlani",
    x: 7480,
    z: 7120,
    radius: 220,
    minLevel: 16,
    maxLevel: 20,
    maxWarriors: 5,
    archetypes: ["magma_duelist", "obsidian_berserker"],
  },

  // Mid Wasteland — Deep Dark Battlegrounds (Lv. 20–32)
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
    minLevel: 22,
    maxLevel: 28,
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
    minLevel: 26,
    maxLevel: 32,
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
    minLevel: 25,
    maxLevel: 32,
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
    minLevel: 28,
    maxLevel: 35,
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
    minLevel: 28,
    maxLevel: 36,
    maxWarriors: 6,
    archetypes: ["magma_duelist", "abyss_champion"],
  },

  // Outer Abyssal Reaches — Endgame Warrior Grounds (Lv. 35–50)
  {
    id: "hell_spawn_15",
    name: "Północna Cytadela Mroku",
    sectorId: "polnocny_kres_mroku",
    x: 6180,
    z: 1320,
    radius: 300,
    minLevel: 35,
    maxLevel: 44,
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
    minLevel: 38,
    maxLevel: 46,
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
    minLevel: 38,
    maxLevel: 46,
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
    minLevel: 42,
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
  // Deterministic ring + basin clusters across the 12288x12288 dark wasteland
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
    // Near Portal Arrival outer rim (visible atmospheric landmarks right after arrival)
    [5740, 5860, 1.05],
    [6540, 5820, 1.1],
    [5840, 6560, 1.08],
    [6520, 6480, 1.12],
    // Popielna Równina & NW
    [4380, 4620, 1.15],
    [3520, 3980, 1.2],
    [2680, 4420, 1.1],
    [3360, 2620, 1.25],
    // Rozpadlina Magmy & NE
    [7920, 4380, 1.3],
    [8860, 4420, 1.28],
    [8980, 2720, 1.32],
    [10020, 4120, 1.22],
    // Obsydianowe Pustkowie & West
    [3480, 6080, 1.14],
    [1980, 5320, 1.22],
    [2180, 7260, 1.18],
    [3920, 6820, 1.1],
    // Krwawy Krater & East
    [8420, 5880, 1.26],
    [9640, 5420, 1.34],
    [10480, 6220, 1.3],
    [9480, 7420, 1.24],
    // Dolina Czarnego Pyłu & SW
    [4520, 7960, 1.16],
    [3580, 9680, 1.22],
    [2540, 8420, 1.18],
    [4680, 9560, 1.15],
    // Cmentarzysko Tytanów & South
    [5680, 8640, 1.2],
    [6820, 8680, 1.24],
    [5840, 10240, 1.28],
    [6740, 10320, 1.26],
    // Ognisty Rów Otchłani & SE + Far North
    [8060, 7820, 1.25],
    [9120, 9780, 1.32],
    [5680, 1620, 1.2],
    [6620, 1580, 1.22],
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
  subBiomes: HELL_SUB_BIOMES,
  lavaPools: HELL_LAVA_POOLS,
  geysers: HELL_GEYSERS,
  warriorSpawns: HELL_WARRIOR_SPAWN_ZONES,
} as const;
