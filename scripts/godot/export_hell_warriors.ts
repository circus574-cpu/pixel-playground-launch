import fs from "node:fs";
import path from "node:path";
import {
  HELL_PARTY_SCALING,
  HELL_WARRIORS,
  evaluateHellWarriorBalance,
  scaleHellWarriorForParty,
  type HellWarriorSpec,
} from "../../src/game/world/hellWarriors";

interface AnimationClipSpec {
  readonly clip: string;
  readonly loop: boolean;
  readonly fps: number;
  readonly recommendedFrames: number;
  readonly hitFrameNormalized?: number;
  readonly note: string;
}

function slugFor(w: HellWarriorSpec): string {
  const num = String(w.tier).padStart(2, "0");
  const base = w.id.replace(/^hell-warrior-\d+-/, "");
  return `${num}_${base}`;
}

function buildAnimationContract(w: HellWarriorSpec): AnimationClipSpec[] {
  const clips: AnimationClipSpec[] = [
    {
      clip: "idle",
      loop: true,
      fps: 8,
      recommendedFrames: 8,
      note: "Neutralna postawa bojowa / oddech w bezruchu",
    },
    {
      clip: "walk",
      loop: true,
      fps: 10,
      recommendedFrames: 8,
      note: "Patrol po arenie (przed wejściem w aggro)",
    },
    {
      clip: "run",
      loop: true,
      fps: 12,
      recommendedFrames: 8,
      note: "Pościg bojowy / zbliżanie się do celu",
    },
  ];

  for (let i = 1; i <= w.combo.hits; i++) {
    clips.push({
      clip: `combo_${i}`,
      loop: false,
      fps: 14,
      recommendedFrames: i === w.combo.hits ? 10 : 8,
      hitFrameNormalized: i === w.combo.hits ? 0.58 : 0.45,
      note:
        i === w.combo.hits
          ? `Finiszer kombo (${w.combo.multipliers[i - 1]}× ATK${w.combo.finisherDebuff ? `, nakłada ${w.combo.finisherDebuff}` : ""})`
          : `Cios kombo #${i} (${w.combo.multipliers[i - 1]}× ATK)`,
    });
  }

  clips.push({
    clip: "active_defense",
    loop: false,
    fps: 12,
    recommendedFrames: 8,
    hitFrameNormalized: 0.35,
    note: `Aktywna obrona: ${w.activeDefense.name}`,
  });

  w.skills.forEach((sk, idx) => {
    clips.push({
      clip: `skill_${idx + 1}`,
      loop: false,
      fps: 14,
      recommendedFrames: 12,
      hitFrameNormalized: 0.62,
      note: `Umiejętność #${idx + 1}: ${sk.name} (tel. ${sk.telegraphSec}s, ${sk.damageMult}× ATK)`,
    });
  });

  clips.push(
    {
      clip: "phase_shift",
      loop: false,
      fps: 12,
      recommendedFrames: 12,
      note: "Przejście fazowe (wybuch aury / zmiana postawy)",
    },
    {
      clip: "stagger",
      loop: false,
      fps: 10,
      recommendedFrames: 6,
      note: "Przełamanie gardy / ogłuszenie po przerwaniu mechaniki",
    },
    {
      clip: "hurt",
      loop: false,
      fps: 12,
      recommendedFrames: 4,
      note: "Krótka reakcja na trafienie",
    },
    {
      clip: "death",
      loop: false,
      fps: 10,
      recommendedFrames: 12,
      note: "Upadek wojownika i rozpad w popiół",
    },
  );

  return clips;
}

function vfxPresetForSkill(w: HellWarriorSpec, idx: number): string {
  const byArchetype: Record<string, readonly string[]> = {
    skirmisher: ["hell_dash_ember", "hell_dagger_fan", "hell_ash_cross"],
    juggernaut: ["hell_charge_slam", "hell_obsidian_cleave", "hell_quake_ring"],
    hunter: ["hell_bone_volley", "hell_snare_cage", "hell_plague_rain"],
    duelist: ["hell_crimson_thrust", "hell_iaido_wave", "hell_schism_cross"],
    pyromancer: ["hell_flame_wall", "hell_soul_orbs", "hell_party_soak"],
    berserker: ["hell_chain_whirl", "hell_hook_pull", "hell_exec_leap"],
    judge_paladin: ["hell_karmic_tether", "hell_gavel_shock", "hell_verdict_nova"],
    shadow_assassin: ["hell_shadow_blink", "hell_feather_rain", "hell_clone_split"],
    siege_titan: [
      "hell_abyss_cleave",
      "hell_safe_ring",
      "hell_locust_cloud",
      "hell_annihilation_pillar",
    ],
    eclipse_archmaster: [
      "hell_eclipse_arc",
      "hell_six_wings",
      "hell_eclipse_beam",
      "hell_dark_cataclysm",
    ],
  };
  const list = byArchetype[w.archetype] ?? ["hell_generic_strike"];
  return list[idx] ?? list[list.length - 1] ?? "hell_generic_strike";
}

function buildIndividualWarriorDoc(w: HellWarriorSpec) {
  const slug = slugFor(w);
  const partyScalingTable = [1, 2, 3, 4, 5].map((n) => ({
    ...scaleHellWarriorForParty(w, n),
    balanceSnapshot: evaluateHellWarriorBalance(w, n, w.minTrainedLevel),
  }));

  const spawnScale = Number((1.05 + (w.tier - 1) * 0.045).toFixed(3));
  const hitboxRadius = Math.round(28 + (w.tier - 1) * 2.2);

  return {
    schemaVersion: "1.0.0",
    slug,
    tier: w.tier,
    id: w.id,
    name: w.name,
    title: w.title,
    religiousOrigin: w.religiousOrigin,
    realm: "hell-realm",
    weapon: w.weapon,
    archetype: w.archetype,
    fightingStyle: w.fightingStyle,
    minTrainedLevel: w.minTrainedLevel,
    recommendedLevelRange: w.recommendedLevelRange,
    recommendedPartyMin: w.recommendedPartyMin,
    recommendedPartyMax: w.recommendedPartyMax,
    partyMechanic: w.partyMechanic,
    arenaIds: w.arenaIds,
    spawnScale,
    hitboxRadius,
    stats: w.stats,
    partyScalingTable,
    resource: w.resource,
    combo: w.combo,
    activeDefense: w.activeDefense,
    weaknesses: w.weaknesses,
    resistances: w.resistances,
    phases: w.phases,
    skills: w.skills.map((sk, idx) => ({
      ...sk,
      animationClip: `skill_${idx + 1}`,
      vfxPreset: vfxPresetForSkill(w, idx),
      sfxKey: `hell/${slug}/skill_${idx + 1}`,
    })),
    signatureLoot: w.signatureLoot,
    trophyId: `trophy-${w.id}`,
    lore: w.lore,
    assets: {
      modelReady: false,
      assetDir: `res://assets/hell_warriors/${slug}/`,
      referencePortrait: w.referenceArt,
      directions: 4,
      spriteSheetPattern: "{clip}_dir{0..3}.webp",
      model3dPattern: `${slug}.glb`,
      animations: buildAnimationContract(w),
    },
  };
}

function main() {
  const root = process.cwd();
  const godotDataDir = path.join(root, "ports/godot-isometric-world/data");
  const perWarriorDir = path.join(godotDataDir, "hell_warriors");
  fs.mkdirSync(perWarriorDir, { recursive: true });

  // 1. Canonical combined Godot file
  fs.writeFileSync(
    path.join(godotDataDir, "hell_warriors.json"),
    `${JSON.stringify(
      {
        version: "1.0.0",
        realm: "hell-realm",
        partyScaling: HELL_PARTY_SCALING,
        warriors: HELL_WARRIORS,
      },
      null,
      2,
    )}\n`,
    "utf8",
  );

  // 2. Individual per-warrior plug-and-play files + index.json
  const indexEntries = HELL_WARRIORS.map((w) => {
    const doc = buildIndividualWarriorDoc(w);
    const filename = `${doc.slug}.json`;
    fs.writeFileSync(
      path.join(perWarriorDir, filename),
      `${JSON.stringify(doc, null, 2)}\n`,
      "utf8",
    );
    return {
      tier: w.tier,
      id: w.id,
      slug: doc.slug,
      name: w.name,
      title: w.title,
      minTrainedLevel: w.minTrainedLevel,
      recommendedParty: [w.recommendedPartyMin, w.recommendedPartyMax],
      arenaIds: w.arenaIds,
      file: `res://data/hell_warriors/${filename}`,
      assetDir: doc.assets.assetDir,
      referencePortrait: w.referenceArt,
      modelReady: false,
    };
  });

  fs.writeFileSync(
    path.join(perWarriorDir, "index.json"),
    `${JSON.stringify(
      {
        schemaVersion: "1.0.0",
        realm: "hell-realm",
        partyScaling: HELL_PARTY_SCALING,
        count: indexEntries.length,
        dropInInstructions:
          "Umieść gotowe arkusze sprite'ów ({clip}_dir0..3.webp) lub model (.glb) w katalogu wskazanym w `assetDir` i ustaw `modelReady: true` (lub wywołaj ponownie generator).",
        warriors: indexEntries,
      },
      null,
      2,
    )}\n`,
    "utf8",
  );

  console.log(`EXPORTED_HELL_WARRIORS: 10 individual files + index.json + hell_warriors.json`);
}

main();
