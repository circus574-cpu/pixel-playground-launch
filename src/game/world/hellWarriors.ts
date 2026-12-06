/**
 * Canonical Roster & Combat Balance Engine for the 10 Humanoid Hell Warriors
 * ("Słudzy Boga Mroku i Piekła") inhabiting the Hell Realm (`hell-realm`).
 *
 * Progression spans from Tier 1 (well-trained Lv 10 minimum) to Tier 10
 * (well-trained Lv 40 raid-party minimum), calibrated directly against
 * KI Legends' real player stat curves (`progression.json`, `rpg_hud.gd`) and
 * active combat mitigation (`boss_ai_iso.gd`: `max(4, round(raw - def * 0.48))`).
 */

export type HellWarriorElement =
  "fire" | "water" | "electric" | "ki" | "physical" | "area" | "stun";

export type HellWarriorDebuff =
  "burn" | "bleed" | "slow" | "root" | "stun" | "poison" | "armorDown" | "healBlock";

export type HellWarriorArchetype =
  | "skirmisher"
  | "juggernaut"
  | "hunter"
  | "duelist"
  | "pyromancer"
  | "berserker"
  | "judge_paladin"
  | "shadow_assassin"
  | "siege_titan"
  | "eclipse_archmaster";

export type HellWarriorPartyMechanic =
  | "duel_counter"
  | "frontal_cleave_swap"
  | "snare_rescue"
  | "riposte_discipline"
  | "party_soak"
  | "blood_kite_cycle"
  | "sin_tether_interrupt"
  | "clone_purge_healblock"
  | "safe_ring_armor_swap"
  | "eclipse_beam_split_stances";

export interface HellWarriorSkill {
  readonly id: string;
  readonly name: string;
  readonly cooldownSec: number;
  readonly telegraphSec: number;
  readonly damageMult: number;
  readonly range: number;
  readonly aoeRadius?: number;
  readonly coneDeg?: number;
  readonly resourceCost: number;
  readonly debuff?: {
    readonly kind: HellWarriorDebuff;
    readonly durationSec: number;
    readonly dpsRatio?: number;
  };
  readonly partyRoleHint: string;
  readonly counterplay: string;
  readonly description: string;
}

export interface HellWarriorPhase {
  readonly phase: number;
  readonly hpThresholdPercent: number;
  readonly name: string;
  readonly atkMult: number;
  readonly speedMult: number;
  readonly damageTakenMult: number;
  readonly unlockedSkills: readonly string[];
  readonly summary: string;
}

export interface HellWarriorComboProfile {
  readonly hits: number;
  readonly multipliers: readonly number[];
  readonly arcDeg: number;
  readonly lungeUnits: number;
  readonly finisherDebuff?: HellWarriorDebuff;
}

export interface HellWarriorActiveDefense {
  readonly name: string;
  readonly trigger: string;
  readonly durationSec: number;
  readonly cooldownSec: number;
  readonly effect: string;
  readonly counterplay: string;
}

export interface HellWarriorResource {
  readonly name: string;
  readonly max: number;
  readonly startValue: number;
  readonly gainOnHit: number;
  readonly gainOnDamaged: number;
  readonly maxEffect: string;
}

export interface HellWarriorSpec {
  readonly tier: number;
  readonly id: string;
  readonly name: string;
  readonly title: string;
  readonly religiousOrigin: string;
  readonly referenceArt: string;
  readonly weapon: string;
  readonly archetype: HellWarriorArchetype;
  readonly fightingStyle: string;
  readonly minTrainedLevel: number;
  readonly recommendedLevelRange: readonly [number, number];
  readonly recommendedPartyMin: number;
  readonly recommendedPartyMax: number;
  readonly partyMechanic: HellWarriorPartyMechanic;
  readonly arenaIds: readonly string[];
  readonly stats: {
    readonly hp: number;
    readonly atk: number;
    readonly def: number;
    readonly speed: number;
    readonly critChancePercent: number;
    readonly attackIntervalMs: number;
    readonly combatRange: number;
    readonly aggroRange: number;
    readonly staggerThreshold: number;
    readonly xp: number;
    readonly gold: number;
  };
  readonly resource: HellWarriorResource;
  readonly combo: HellWarriorComboProfile;
  readonly activeDefense: HellWarriorActiveDefense;
  readonly weaknesses: Readonly<Partial<Record<HellWarriorElement, number>>>;
  readonly resistances: Readonly<Partial<Record<HellWarriorElement, number>>>;
  readonly phases: readonly HellWarriorPhase[];
  readonly skills: readonly HellWarriorSkill[];
  readonly signatureLoot: readonly string[];
  readonly lore: string;
}

export const HELL_PARTY_SCALING = {
  minPartySize: 1,
  maxPartySize: 5,
  hpPerExtraPlayer: 0.72,
  atkPerExtraPlayer: 0.1,
  defPerExtraPlayer: 0.05,
  staggerPerExtraPlayer: 0.45,
  xpBonusPerExtraPlayer: 0.12,
  goldBonusPerExtraPlayer: 0.1,
} as const;

export const HELL_WARRIORS: readonly HellWarriorSpec[] = [
  {
    tier: 1,
    id: "hell-warrior-01-malphas",
    name: "Malphas",
    title: "Akolita Popiołów",
    religiousOrigin: "Goetia / Ars Goetia (Kruk-Budowniczy Wież Mroku)",
    referenceArt: "art/production/hell-warriors/01-malphas.jpg",
    weapon: "Podwójne ząbkowane sztylety żaru",
    archetype: "skirmisher",
    fightingStyle:
      "Mobilny harcownik na poziomie wyszkolonego Planetarnego — 3-ciosowe kombo z doskokiem, aktywny unik z kontrą i podpalające rzuty.",
    minTrainedLevel: 10,
    recommendedLevelRange: [10, 15],
    recommendedPartyMin: 1,
    recommendedPartyMax: 2,
    partyMechanic: "duel_counter",
    arenaIds: ["hell_spawn_01", "hell_spawn_02"],
    stats: {
      hp: 10500,
      atk: 158,
      def: 58,
      speed: 1.18,
      critChancePercent: 14,
      attackIntervalMs: 740,
      combatRange: 98,
      aggroRange: 440,
      staggerThreshold: 950,
      xp: 580,
      gold: 420,
    },
    resource: {
      name: "Żar Popiołu",
      max: 100,
      startValue: 20,
      gainOnHit: 14,
      gainOnDamaged: 6,
      maxEffect:
        "Przy 100 pkt uruchamia Krok Popiołu: 2 kolejne ataki są krytyczne i nakładają Podpalenie.",
    },
    combo: {
      hits: 3,
      multipliers: [0.95, 1.05, 1.32],
      arcDeg: 68,
      lungeUnits: 14,
      finisherDebuff: "burn",
    },
    activeDefense: {
      name: "Odskok Popielny",
      trigger: "Po otrzymaniu 3 szybkich ciosów wręcz",
      durationSec: 0.45,
      cooldownSec: 7.5,
      effect: "Odskakuje 140 j. w bok (krótka nietykalność) i rzuca żarzący sztylet.",
      counterplay:
        "Nie spamuj ślepo 4. ciosu — zachowaj zryw/doskok lub rzuć atak dystansowy w miejscu lądowania.",
    },
    weaknesses: { water: 1.3, stun: 1.25 },
    resistances: { fire: 0.8 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Taniec Iskier",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["malphas-ember-dash", "malphas-cinder-fan"],
        summary: "Testuje refleks uniku szybkimi seriami i wachlarzem sztyletów.",
      },
      {
        phase: 2,
        hpThresholdPercent: 45,
        name: "Popielna Zasadzka",
        atkMult: 1.15,
        speedMult: 1.12,
        damageTakenMult: 1.05,
        unlockedSkills: ["malphas-ember-dash", "malphas-cinder-fan", "malphas-ash-cross"],
        summary:
          "Skraca odnowienie Odskoku o 25% i używa Krzyżowego Cięcia Popiołu (+5% otrzymywanych obrażeń po chybionym doskoku).",
      },
    ],
    skills: [
      {
        id: "malphas-ember-dash",
        name: "Doskok Iskry",
        cooldownSec: 6.5,
        telegraphSec: 0.95,
        damageMult: 1.55,
        range: 240,
        coneDeg: 45,
        resourceCost: 25,
        debuff: { kind: "burn", durationSec: 4.0, dpsRatio: 0.18 },
        partyRoleHint: "Zmusza cel do uniku prostopadłego, a partnera do kontry w plecy.",
        counterplay: "Idealny Unik [V] w bok daje +15% KI i 1.2s otwarte plecy Malphasa.",
        description: "Błyskawiczny ślizg w linii prostej pozostawiający smugę żaru.",
      },
      {
        id: "malphas-cinder-fan",
        name: "Wachlarz Żarzących Sztyletów",
        cooldownSec: 8.5,
        telegraphSec: 1.05,
        damageMult: 1.3,
        range: 310,
        coneDeg: 72,
        resourceCost: 30,
        debuff: { kind: "slow", durationSec: 3.0 },
        partyRoleHint:
          "Nie stój w jednej linii z sojusznikiem — 3 sztylety rozchodzą się stożkiem.",
        counterplay: "Obejście na bliski dystans lub wyjście między trajektorie ostrzy.",
        description: "Wyrzuca 3 płonące sztylety spowalniające trafione cele.",
      },
      {
        id: "malphas-ash-cross",
        name: "Krzyżowe Cięcie Popiołu",
        cooldownSec: 11.0,
        telegraphSec: 1.2,
        damageMult: 1.85,
        range: 135,
        aoeRadius: 115,
        resourceCost: 45,
        debuff: { kind: "bleed", durationSec: 4.5, dpsRatio: 0.2 },
        partyRoleHint:
          "W 2. fazie wykańcza osłabiony cel — drugi gracz może go ogłuszyć podczas zamachu.",
        counterplay: "Przerwanie ogłuszeniem albo unik poza pierścień 115 j.",
        description: "Podwójne wirowe cięcie obydwoma sztyletami z wybuchem popiołu.",
      },
    ],
    signatureLoot: ["Sztylet Akolity Popiołów", "Znak Kruka Malphasa", "Esencja Żaru I"],
    lore: "Pierwszy z dziesięciu sług Boga Mroku, dawny zwiadowca strącony do Piekielnego Wymiaru. Testuje każdego wędrowca, który ośmieli się opuścić sanktuarium Portalu.",
  },
  {
    tier: 2,
    id: "hell-warrior-02-amon",
    name: "Amon",
    title: "Pogromca Gehenny",
    religiousOrigin: "Stary Testament (Dolina Gehenny) / Demonologia Goetia",
    referenceArt: "art/production/hell-warriors/02-amon.jpg",
    weapon: "Obsydianowy topór dwuręczny i tarcza naramienna",
    archetype: "juggernaut",
    fightingStyle:
      "Ciężki kolos-bruiser z niszczycielskim frontowym cięciem, blokiem naramiennym oraz taranującą szarżą łamiącą formację.",
    minTrainedLevel: 13,
    recommendedLevelRange: [13, 18],
    recommendedPartyMin: 1,
    recommendedPartyMax: 2,
    partyMechanic: "frontal_cleave_swap",
    arenaIds: ["hell_spawn_03", "hell_spawn_04"],
    stats: {
      hp: 16200,
      atk: 198,
      def: 88,
      speed: 0.92,
      critChancePercent: 12,
      attackIntervalMs: 960,
      combatRange: 118,
      aggroRange: 420,
      staggerThreshold: 1380,
      xp: 820,
      gold: 620,
    },
    resource: {
      name: "Kowadło Gniewu",
      max: 100,
      startValue: 15,
      gainOnHit: 16,
      gainOnDamaged: 12,
      maxEffect: "Przy 100 pkt wyzwala Wstrząs Gehenny: fala ognia wokół niego i +20% DEF na 5 s.",
    },
    combo: {
      hits: 3,
      multipliers: [1.05, 1.18, 1.48],
      arcDeg: 95,
      lungeUnits: 10,
      finisherDebuff: "armorDown",
    },
    activeDefense: {
      name: "Puklerz Czaszki",
      trigger: "Przy ciągłym ostrzale z frontu (35% HP lub co 12 s)",
      durationSec: 2.2,
      cooldownSec: 12.0,
      effect:
        "Redukuje obrażenia z frontu o 60%, ale plecy pozostają całkowicie odsłonięte (+25% obrażeń).",
      counterplay:
        "Tank utrzymuje przód Amona, podczas gdy drugi gracz (lub gracz po uniku za plecy) bije w odsłonięty grzbiet.",
    },
    weaknesses: { ki: 1.3, electric: 1.25 },
    resistances: { physical: 0.82, fire: 0.85 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Żelazny Marsz",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["amon-gehenna-charge", "amon-obsidian-cleave"],
        summary: "Miażdży front ciężkim toporem i wymusza rotację wokół pleców.",
      },
      {
        phase: 2,
        hpThresholdPercent: 50,
        name: "Piec Gehenny",
        atkMult: 1.18,
        speedMult: 1.08,
        damageTakenMult: 1.0,
        unlockedSkills: ["amon-gehenna-charge", "amon-obsidian-cleave", "amon-quake-slam"],
        summary:
          "Kraty na pancerzu rozżarzają się do czerwoności — odblokowuje Podwójny Wstrząs Ziemi.",
      },
    ],
    skills: [
      {
        id: "amon-gehenna-charge",
        name: "Taran Gehenny",
        cooldownSec: 8.5,
        telegraphSec: 1.25,
        damageMult: 1.75,
        range: 340,
        aoeRadius: 85,
        resourceCost: 30,
        debuff: { kind: "stun", durationSec: 1.2 },
        partyRoleHint: "Jeśli Amon spudłuje szarżą w krawędź areny, traci 25% DEF na 2.5 s.",
        counterplay: "Odskok prostopadły w ostatnich 0.3 s telegrafu + natychmiastowy burst.",
        description: "Rozpędza się z tarczą naramienną, ogłuszając wszystkich na torze.",
      },
      {
        id: "amon-obsidian-cleave",
        name: "Rozłupanie Obsydianu",
        cooldownSec: 7.0,
        telegraphSec: 1.1,
        damageMult: 1.65,
        range: 145,
        coneDeg: 115,
        resourceCost: 25,
        debuff: { kind: "armorDown", durationSec: 5.0 },
        partyRoleHint: "Nie stój przed Amonem razem z tankiem — stożek 115° rozbija pancerz.",
        counterplay: "Ustawienie po przeciwnej stronie bossa lub krótki unik za jego plecy.",
        description: "Szerokie poziome cięcie toporem kruszące pancerz o 25%.",
      },
      {
        id: "amon-quake-slam",
        name: "Wstrząs Pieca Gehenny",
        cooldownSec: 13.0,
        telegraphSec: 1.5,
        damageMult: 2.0,
        range: 195,
        aoeRadius: 195,
        resourceCost: 50,
        debuff: { kind: "burn", durationSec: 5.0, dpsRatio: 0.22 },
        partyRoleHint: "Wymusza krótkie odejście wręcz i daje idealne okno dla Mędrca/Androida.",
        counterplay: "Wyjście poza czerwony krąg 195 j. lub Idealny Unik w momencie uderzenia.",
        description: "Wbija topór w ziemię, wywołując pierścień płomieni i falę uderzeniową.",
      },
    ],
    signatureLoot: ["Topór Rozłupania Amona", "Naramiennik Gehenny", "Rdzeń Kuźni Mroku I"],
    lore: "Strażnik rozpadlin magmy i mistrz oblężeń armii Boga Mroku. W jego piersi bije piec Gehenny zasilany popiołem poległych tytanów.",
  },
  {
    tier: 3,
    id: "hell-warrior-03-nergal",
    name: "Nergal",
    title: "Łowca Szeolu",
    religiousOrigin: "Mitologia mezopotamska (Nergal, bóg podziemi i zarazy) / Szeol",
    referenceArt: "art/production/hell-warriors/03-nergal.jpg",
    weapon: "Łuk z kości tytana i płonące strzały zarazy",
    archetype: "hunter",
    fightingStyle:
      "Dystansowy łowca-pułapkarz — utrzymuje dystans, zakłada kolczaste wnyki, strzela salwami i przyciąga odizolowanych graczy.",
    minTrainedLevel: 17,
    recommendedLevelRange: [17, 22],
    recommendedPartyMin: 2,
    recommendedPartyMax: 2,
    partyMechanic: "snare_rescue",
    arenaIds: ["hell_spawn_05", "hell_spawn_06"],
    stats: {
      hp: 26500,
      atk: 242,
      def: 102,
      speed: 1.24,
      critChancePercent: 22,
      attackIntervalMs: 820,
      combatRange: 340,
      aggroRange: 520,
      staggerThreshold: 1750,
      xp: 1150,
      gold: 880,
    },
    resource: {
      name: "Jad Szeolu",
      max: 100,
      startValue: 25,
      gainOnHit: 18,
      gainOnDamaged: 5,
      maxEffect:
        "Przy 100 pkt wystrzeliwuje Salwę Plagi: 5 zatrutych strzał tworzących kałuże zarazy.",
    },
    combo: {
      hits: 3,
      multipliers: [0.95, 1.08, 1.38],
      arcDeg: 36,
      lungeUnits: -18,
      finisherDebuff: "poison",
    },
    activeDefense: {
      name: "Wsteczne Saldo z Pułapką",
      trigger: "Gdy gracz wejdzie w dystans < 95 j.",
      durationSec: 0.5,
      cooldownSec: 8.5,
      effect: "Odskakuje 180 j. w tył i rzuca pod nogi gracza kostną sidłę (Unieruchomienie 2 s).",
      counterplay:
        "Partner w drużynie niszczy sidłę jednym atakiem obszarowym lub natychmiast przerywa pościg flankowaniem.",
    },
    weaknesses: { area: 1.3, fire: 1.25 },
    resistances: { water: 0.85 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Polowanie w Popiele",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["nergal-bone-volley", "nergal-sheol-snare"],
        summary: "Kituje po obwodzie areny i odcina drogi ucieczki pułapkami.",
      },
      {
        phase: 2,
        hpThresholdPercent: 48,
        name: "Plaga Podziemi",
        atkMult: 1.16,
        speedMult: 1.14,
        damageTakenMult: 1.05,
        unlockedSkills: ["nergal-bone-volley", "nergal-sheol-snare", "nergal-plague-rain"],
        summary:
          "Zasypuje arenę deszczem płonących strzał i zyskuje +15% szybkości ruchu przy oddalaniu się.",
      },
    ],
    skills: [
      {
        id: "nergal-bone-volley",
        name: "Salwa Kości Tytana",
        cooldownSec: 6.0,
        telegraphSec: 0.95,
        damageMult: 1.5,
        range: 420,
        coneDeg: 58,
        resourceCost: 25,
        debuff: { kind: "bleed", durationSec: 4.5, dpsRatio: 0.2 },
        partyRoleHint: "Okrążaj Nergala z dwóch stron, aby nie trafił całej drużyny jedną salwą.",
        counterplay: "Boczny sprint lub zbliżenie się za linię strzału podczas naciągu łuku.",
        description: "Wypuszcza 5 przebijających strzał kościanych w szerokim łuku.",
      },
      {
        id: "nergal-sheol-snare",
        name: "Sidła Szeolu",
        cooldownSec: 10.5,
        telegraphSec: 1.1,
        damageMult: 1.25,
        range: 360,
        aoeRadius: 95,
        resourceCost: 30,
        debuff: { kind: "root", durationSec: 2.5 },
        partyRoleHint:
          "Złapany gracz nie może unikać — sojusznik powinien przechwycić kolejny strzał lub ogłuszyć Nergala.",
        counterplay: "Wyjście z telegrafowanego okręgu sidła przed zatrzaśnięciem.",
        description: "Wystrzeliwuje kostną klatkę unieruchamiającą cel na 2.5 s.",
      },
      {
        id: "nergal-plague-rain",
        name: "Deszcz Zarazy Szeolu",
        cooldownSec: 13.5,
        telegraphSec: 1.45,
        damageMult: 1.9,
        range: 440,
        aoeRadius: 175,
        resourceCost: 50,
        debuff: { kind: "poison", durationSec: 6.0, dpsRatio: 0.22 },
        partyRoleHint:
          "Tworzy strefę trucizny na 6 s — drużyna musi przesunąć walkę w czysty sektor areny.",
        counterplay:
          "Natychmiastowe opuszczenie strefy lądowania strzał i atak w trakcie animacji.",
        description: "Zasypuje obszar płonącymi strzałami zarazy zostawiając toksyczne pole.",
      },
    ],
    signatureLoot: ["Łuk Kości Szeolu", "Kołczan Plagi Nergala", "Pieczęć Łowcy Mroku"],
    lore: "Bezlitośny myśliwy Szeolu, który poluje na dusze zagubione między gejzerami i Cmentarzyskiem Tytanów. Nikt nie uciekł przed jego ognistą cięciwą.",
  },
  {
    tier: 4,
    id: "hell-warrior-04-belial",
    name: "Belial",
    title: "Szermierz Rozłamu",
    religiousOrigin: "Apokryfy / Zwoje znad Morza Martwego (Książę Rozłamu i Buntu)",
    referenceArt: "art/production/hell-warriors/04-belial.jpg",
    weapon: "Długi runiczny miecz katowski (odachi)",
    archetype: "duelist",
    fightingStyle:
      "Mistrz szermierki z autentyczną postawą parowania/riposty — karze bezmyślne klikanie ataku i nagradza czytanie animacji.",
    minTrainedLevel: 20,
    recommendedLevelRange: [20, 26],
    recommendedPartyMin: 2,
    recommendedPartyMax: 3,
    partyMechanic: "riposte_discipline",
    arenaIds: ["hell_spawn_07", "hell_spawn_08"],
    stats: {
      hp: 36800,
      atk: 292,
      def: 132,
      speed: 1.28,
      critChancePercent: 26,
      attackIntervalMs: 700,
      combatRange: 128,
      aggroRange: 460,
      staggerThreshold: 2300,
      xp: 1620,
      gold: 1250,
    },
    resource: {
      name: "Rytm Ostrza",
      max: 100,
      startValue: 30,
      gainOnHit: 15,
      gainOnDamaged: 8,
      maxEffect:
        "Przy 100 pkt aktywuje Cięcie Rozłamu — błyskawiczną trójdzielną falę miecza ignorującą 40% pancerza.",
    },
    combo: {
      hits: 4,
      multipliers: [0.95, 1.05, 1.2, 1.48],
      arcDeg: 78,
      lungeUnits: 18,
      finisherDebuff: "bleed",
    },
    activeDefense: {
      name: "Postawa Karmazynowej Riposty",
      trigger: "Co 11 s, gdy Belial przyjmie serię ciosów",
      durationSec: 1.6,
      cooldownSec: 11.0,
      effect:
        "Podnosi odachi w poprzek piersi (czerwona poświata). Jeśli którykolwiek gracz uderzy go wręcz w tym oknie, Belial kontratakuje za 195% ATK!",
      counterplay:
        "WSTRZYMAJ ataki wręcz na 1.6 s lub przełam postawę umiejętnością typu Ogłuszenie/KI — po wygaśnięciu Belial jest odsłonięty (+30% obrażeń przez 2 s).",
    },
    weaknesses: { stun: 1.35, ki: 1.25 },
    resistances: { physical: 0.85 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Szlachetny Pojedynek",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["belial-crimson-thrust", "belial-iaido-wave"],
        summary: "4-ciosowe kombo szermiercze i regularna Postawa Riposty.",
      },
      {
        phase: 2,
        hpThresholdPercent: 50,
        name: "Rozłam Krwi",
        atkMult: 1.2,
        speedMult: 1.15,
        damageTakenMult: 1.0,
        unlockedSkills: ["belial-crimson-thrust", "belial-iaido-wave", "belial-schism-cross"],
        summary:
          "Wszystkie pchnięcia zostawiają głębokie krwawienie, a Cięcie Rozłamu przecina całą arenę w kształt krzyża.",
      },
    ],
    skills: [
      {
        id: "belial-crimson-thrust",
        name: "Pchnięcie Rozłamu",
        cooldownSec: 6.5,
        telegraphSec: 0.9,
        damageMult: 1.7,
        range: 250,
        coneDeg: 28,
        resourceCost: 25,
        debuff: { kind: "bleed", durationSec: 5.5, dpsRatio: 0.24 },
        partyRoleHint: "Przebija wszystkich w wąskiej linii — unikaj ustawiania drużyny gęsiego.",
        counterplay: "Krótki krok w bok lub Idealny Unik w stronę pleców Beliala.",
        description: "Błyskawiczny wypad odachi przebijający cele na dystansie 250 j.",
      },
      {
        id: "belial-iaido-wave",
        name: "Fala Dobycia Ostrza",
        cooldownSec: 9.0,
        telegraphSec: 1.15,
        damageMult: 1.85,
        range: 340,
        coneDeg: 55,
        resourceCost: 35,
        debuff: { kind: "armorDown", durationSec: 5.0 },
        partyRoleHint:
          "Zmusza magów/strzelców na dystansie do czujności — fala leci przez całą połowę areny.",
        counterplay: "Skok przez falę z nietykalnością [V] lub wyjście ze stożka.",
        description: "Uwalnia karmazynowy sierp energii miecza tnący pancerz.",
      },
      {
        id: "belial-schism-cross",
        name: "Krzyżowy Wyrok Beliala",
        cooldownSec: 14.0,
        telegraphSec: 1.45,
        damageMult: 2.15,
        range: 280,
        aoeRadius: 190,
        resourceCost: 55,
        debuff: { kind: "bleed", durationSec: 6.0, dpsRatio: 0.28 },
        partyRoleHint:
          "Zostawia 4 bezpieczne ćwiartki między ramionami krzyża — cała drużyna wchodzi w przekątne.",
        counterplay: "Ustawienie się w bezpiecznym sektorze między liniami telegrafu.",
        description: "Błyskawicznie kreśli płonący krzyż z energii ostrza detonujący po 1.45 s.",
      },
    ],
    signatureLoot: ["Odachi Rozłamu Beliala", "Płaszcz Szermierza Mroku", "Krwawy Pieczętnik II"],
    lore: "Arystokrata piekielnych legionów i nauczyciel szermierki upadłych rycerzy. Gardzi chaosem — zabija z chłodną, chirurgiczną elegancją.",
  },
  {
    tier: 5,
    id: "hell-warrior-05-asmodeus",
    name: "Asmodeusz",
    title: "Inkwizytor Płomienia",
    religiousOrigin: "Księga Tobiasza / Demonologia klasyczna (Król Demonów Gniewu i Ognia)",
    referenceArt: "art/production/hell-warriors/05-asmodeus.jpg",
    weapon: "Kostur Klatki Dusz i płonąca kadzielnica inkwizytora",
    archetype: "pyromancer",
    fightingStyle:
      "Bojowy mag-inkwizytor kontrolujący arenę ścianami ognia, sferami żaru oraz pierwszą pełną mechaniką podziału obrażeń (Party Soak).",
    minTrainedLevel: 24,
    recommendedLevelRange: [24, 30],
    recommendedPartyMin: 2,
    recommendedPartyMax: 3,
    partyMechanic: "party_soak",
    arenaIds: ["hell_spawn_09", "hell_spawn_10"],
    stats: {
      hp: 48500,
      atk: 352,
      def: 148,
      speed: 1.04,
      critChancePercent: 24,
      attackIntervalMs: 880,
      combatRange: 310,
      aggroRange: 500,
      staggerThreshold: 2850,
      xp: 2180,
      gold: 1700,
    },
    resource: {
      name: "Płomień Klatki",
      max: 100,
      startValue: 35,
      gainOnHit: 16,
      gainOnDamaged: 10,
      maxEffect:
        "Przy 100 pkt zapala wszystkie 3 kadzielnice dusz, zwiększając zasięg zaklęć o 25% na 8 s.",
    },
    combo: {
      hits: 3,
      multipliers: [1.0, 1.12, 1.4],
      arcDeg: 60,
      lungeUnits: 0,
      finisherDebuff: "burn",
    },
    activeDefense: {
      name: "Bariera Kadzielnicy",
      trigger: "Co 14 s lub przy przekroczeniu progu 50% HP",
      durationSec: 4.0,
      cooldownSec: 14.0,
      effect:
        "Otacza się pierścieniem ognia odbijającym 18% obrażeń wręcz i dającym tarczę równą 10% max HP.",
      counterplay:
        "Szybko zbij tarczę obrażeniami Wody/KI (Mędrzec/Planetarny), aby przerwać wybuch końcowy Bariery.",
    },
    weaknesses: { water: 1.4, ki: 1.2 },
    resistances: { fire: 0.65 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Sąd Kadzielnicy",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["asmodeus-flame-wall", "asmodeus-soul-orbs"],
        summary: "Dzieli arenę ścianami żaru i wysyła naprowadzane kule dusz.",
      },
      {
        phase: 2,
        hpThresholdPercent: 55,
        name: "Stos Inkwizytora",
        atkMult: 1.18,
        speedMult: 1.08,
        damageTakenMult: 1.0,
        unlockedSkills: ["asmodeus-flame-wall", "asmodeus-soul-orbs", "asmodeus-shared-brand"],
        summary:
          "Nakłada Piętno Stosu — drużyna musi wejść wspólnie w złoto-ognisty krąg, by podzielić obrażenia.",
      },
    ],
    skills: [
      {
        id: "asmodeus-flame-wall",
        name: "Kurtyna Piekielnego Żaru",
        cooldownSec: 9.5,
        telegraphSec: 1.25,
        damageMult: 1.65,
        range: 380,
        aoeRadius: 150,
        resourceCost: 30,
        debuff: { kind: "burn", durationSec: 5.0, dpsRatio: 0.25 },
        partyRoleHint:
          "Zostawia wąską lukę przejścia — drużyna musi przejść razem, by nie rozdzielić leczenia.",
        counterplay: "Przejście przez lukę lub zryw [V] nad płomieniem.",
        description: "Przywołuje sunącą ścianę ognia palącą każdego na swojej drodze.",
      },
      {
        id: "asmodeus-soul-orbs",
        name: "Sfery Uwięzionych Dusz",
        cooldownSec: 8.0,
        telegraphSec: 1.0,
        damageMult: 1.5,
        range: 400,
        aoeRadius: 75,
        resourceCost: 25,
        debuff: { kind: "slow", durationSec: 3.5 },
        partyRoleHint:
          "3 wolne sfery gonią różnych graczy — rozbiegnijcie się, by nie nakładać eksplozji.",
        counterplay: "Zniszczenie sfer atakiem obszarowym lub unik w chwili wybuchu.",
        description: "Wypuszcza z klatki kostura 3 płonące sfery wybuchające przy kontakcie.",
      },
      {
        id: "asmodeus-shared-brand",
        name: "Piętno Wspólnego Stosu (Party Soak)",
        cooldownSec: 16.0,
        telegraphSec: 2.2,
        damageMult: 2.75,
        range: 420,
        aoeRadius: 135,
        resourceCost: 55,
        debuff: { kind: "burn", durationSec: 5.0, dpsRatio: 0.22 },
        partyRoleHint:
          "MECHANIKA DRUŻYNOWA: Obrażenia 275% ATK dzielą się po równo między wszystkich graczy stojących w kręgu (3 graczy = tylko 92% ATK każdy; 1 gracz = śmiertelny cios!).",
        counterplay:
          "Zbierzcie się w oznaczonym kręgu i włączcie tarczę/błogosławieństwo przed detonacją.",
        description:
          "Zaznacza jednego bohatera pieczęcią stosu, której żar trzeba wspólnie rozproszyć.",
      },
    ],
    signatureLoot: ["Kostur Klatki Dusz Asmodeusza", "Kadzielnica Inkwizycji", "Korona Żaru II"],
    lore: "Wielki Inkwizytor Piekielnego Wymiaru, który spala w swojej klatce słabość i zwątpienie. Jego płomienie hartują jedynie zgrane drużyny.",
  },
  {
    tier: 6,
    id: "hell-warrior-06-aeshma",
    name: "Aeshma",
    title: "Berserker Furii",
    religiousOrigin: "Zoroastryzm (Aeshma-Daeva — Demon Krwawej Furii i Przemocy)",
    referenceArt: "art/production/hell-warriors/06-aeshma.jpg",
    weapon: "Dwa łańcuchowe tasaki magmy i krwi",
    archetype: "berserker",
    fightingStyle:
      "Nieokiełznany berserker przyspieszający wraz z utratą HP — wirujące łańcuchy, skok egzekucyjny i krwawy szał wymagający rotacji aggro.",
    minTrainedLevel: 27,
    recommendedLevelRange: [27, 33],
    recommendedPartyMin: 3,
    recommendedPartyMax: 3,
    partyMechanic: "blood_kite_cycle",
    arenaIds: ["hell_spawn_11", "hell_spawn_12"],
    stats: {
      hp: 66000,
      atk: 396,
      def: 164,
      speed: 1.32,
      critChancePercent: 30,
      attackIntervalMs: 650,
      combatRange: 122,
      aggroRange: 500,
      staggerThreshold: 3600,
      xp: 2840,
      gold: 2200,
    },
    resource: {
      name: "Furia Krwi",
      max: 100,
      startValue: 20,
      gainOnHit: 14,
      gainOnDamaged: 14,
      maxEffect:
        "Przy 100 pkt wpada w Krwawy Szał na 6 s (+28% szybkości ataku, +20% ATK, ale -20% DEF — okno na ciężki burst drużyny!).",
    },
    combo: {
      hits: 4,
      multipliers: [1.0, 1.12, 1.28, 1.55],
      arcDeg: 102,
      lungeUnits: 20,
      finisherDebuff: "bleed",
    },
    activeDefense: {
      name: "Skóra Zranionej Furii",
      trigger: "Pasywnie: za każde brakujące 10% HP zyskuje +3.5% szybkości ataku",
      durationSec: 999,
      cooldownSec: 0,
      effect:
        "W fazie finałowej nie da się go spowolnić zwykłym slowem — działają wyłącznie pełne ogłuszenia i twarde odpychanie.",
      counterplay:
        "Zachowaj Tryb KI i ogłuszenia na ostatnie 30% HP, aby spalić go zanim jego szał zdominuje arenę.",
    },
    weaknesses: { stun: 1.35, water: 1.2 },
    resistances: { fire: 0.8, physical: 0.88 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Głód Łańcuchów",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["aeshma-chain-whirl", "aeshma-hook-pull"],
        summary: "Agresywnie skraca dystans hakami i nakłada kumulujące się krwawienie.",
      },
      {
        phase: 2,
        hpThresholdPercent: 60,
        name: "Krwawy Amok",
        atkMult: 1.15,
        speedMult: 1.14,
        damageTakenMult: 1.08,
        unlockedSkills: ["aeshma-chain-whirl", "aeshma-hook-pull", "aeshma-execution-leap"],
        summary: "Zaczyna skakać na cel z najwyższym krwawieniem, wymuszając zmianę celu aggro.",
      },
      {
        phase: 3,
        hpThresholdPercent: 25,
        name: "Niepowstrzymana Daeva",
        atkMult: 1.28,
        speedMult: 1.22,
        damageTakenMult: 1.18,
        unlockedSkills: ["aeshma-chain-whirl", "aeshma-hook-pull", "aeshma-execution-leap"],
        summary:
          "Szaleńczy wyścig DPS: Aeshma bije brutalnie szybko, ale jego pęknięta garda przyjmuje +18% obrażeń.",
      },
    ],
    skills: [
      {
        id: "aeshma-chain-whirl",
        name: "Wir Tasaków Łańcuchowych",
        cooldownSec: 8.0,
        telegraphSec: 1.1,
        damageMult: 1.75,
        range: 175,
        aoeRadius: 175,
        resourceCost: 30,
        debuff: { kind: "bleed", durationSec: 5.5, dpsRatio: 0.28 },
        partyRoleHint:
          "Kręci się przez 2.5 s goniąc najbliższego gracza — ten gracz prowadzi go z dala od reszty drużyny.",
        counterplay: "Kiting po okręgu + ostrzał z dystansu podczas trwania wiru.",
        description: "Rozpędza oba tasaki na łańcuchach w krwawym huraganie 175 j.",
      },
      {
        id: "aeshma-hook-pull",
        name: "Rzut Łańcuchem Furii",
        cooldownSec: 10.0,
        telegraphSec: 1.0,
        damageMult: 1.45,
        range: 360,
        coneDeg: 24,
        resourceCost: 25,
        debuff: { kind: "slow", durationSec: 3.0 },
        partyRoleHint:
          "Celuje w najdalszego gracza (Mędrca/Androida) — tank może przeciąć linię łańcucha.",
        counterplay: "Boczny unik przed rzutem albo przerwanie zamachu.",
        description: "Wyrzuca zakrzywiony tasak na łańcuchu i przyciąga ofiarę pod topory.",
      },
      {
        id: "aeshma-execution-leap",
        name: "Skok Egzekucji",
        cooldownSec: 13.0,
        telegraphSec: 1.4,
        damageMult: 2.25,
        range: 320,
        aoeRadius: 145,
        resourceCost: 50,
        debuff: { kind: "armorDown", durationSec: 5.0 },
        partyRoleHint:
          "Zadaje +35% obrażeń celom mającym aktywne Krwawienie — zamieńcie tanka przed skokiem.",
        counterplay: "Idealny Unik w momencie lądowania daje +25% obrażeń kontrataku.",
        description: "Wysoki skok z powietrza miażdżący ziemię dwoma tasakami.",
      },
    ],
    signatureLoot: ["Łańcuchowy Tasak Aeshmy", "Uprząż Furii Daeva", "Krwawy Rdzeń III"],
    lore: "Żywy żywioł szału z Krwawego Krateru. Im głębsze rany odnosi, tym głośniej śmieje się w bitewnej ekstazie.",
  },
  {
    tier: 7,
    id: "hell-warrior-07-yama",
    name: "Yama",
    title: "Sędzia Naraki",
    religiousOrigin: "Hinduizm / Buddyzm (Yama — Władca Piekieł Naraka i Pętli Karmicznej)",
    referenceArt: "art/production/hell-warriors/07-yama.jpg",
    weapon: "Czarny młot wyroku i płonąca pętla karmiczna",
    archetype: "judge_paladin",
    fightingStyle:
      "Królewski sędzia-paladyn narzucający dyscyplinę drużynową: Pętla Grzechu łącząca 2 graczy oraz Tarcza Sądu wymagająca skoordynowanego przerwania.",
    minTrainedLevel: 30,
    recommendedLevelRange: [30, 36],
    recommendedPartyMin: 3,
    recommendedPartyMax: 4,
    partyMechanic: "sin_tether_interrupt",
    arenaIds: ["hell_spawn_13"],
    stats: {
      hp: 86000,
      atk: 446,
      def: 215,
      speed: 0.98,
      critChancePercent: 22,
      attackIntervalMs: 900,
      combatRange: 138,
      aggroRange: 500,
      staggerThreshold: 4500,
      xp: 3650,
      gold: 2900,
    },
    resource: {
      name: "Waga Karmy",
      max: 100,
      startValue: 30,
      gainOnHit: 15,
      gainOnDamaged: 11,
      maxEffect:
        "Przy 100 pkt ogłasza Wyrok Naraki: 3 s inkantacji (możliwe do przerwania!) — jeśli nieprzerwane, uderza całą arenę.",
    },
    combo: {
      hits: 3,
      multipliers: [1.08, 1.22, 1.52],
      arcDeg: 90,
      lungeUnits: 12,
      finisherDebuff: "stun",
    },
    activeDefense: {
      name: "Tarcza Karmy",
      trigger: "Przy 70% oraz 35% HP",
      durationSec: 5.5,
      cooldownSec: 22.0,
      effect:
        "Redukuje obrażenia o 70% i ładuje Wyrok Naraki. Znika natychmiast po otrzymaniu 2 efektów Ogłuszenia lub 1800 obrażeń KI.",
      counterplay:
        "MECHANIKA PRZERWANIA: Drużyna koordynuje umiejętności ogłuszające / KI, aby rozbić Tarczę — Yama zostaje ogłuszony na 3 s (+35% obrażeń).",
    },
    weaknesses: { ki: 1.35, electric: 1.25 },
    resistances: { physical: 0.78, fire: 0.85 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Sąd Wstępny",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["yama-karmic-noose", "yama-gavel-shock"],
        summary: "Wiąże pary graczy Pętlą Karmy i kruszy posadzkę młotem wyroku.",
      },
      {
        phase: 2,
        hpThresholdPercent: 65,
        name: "Pieczęć Trzeciego Oka",
        atkMult: 1.15,
        speedMult: 1.06,
        damageTakenMult: 1.0,
        unlockedSkills: ["yama-karmic-noose", "yama-gavel-shock", "yama-naraka-verdict"],
        summary:
          "Otwiera trzecie oko na czole — wprowadza Tarcze Karmy oraz strefy sądu dzielące arenę.",
      },
      {
        phase: 3,
        hpThresholdPercent: 30,
        name: "Ostateczna Waga",
        atkMult: 1.25,
        speedMult: 1.12,
        damageTakenMult: 1.05,
        unlockedSkills: ["yama-karmic-noose", "yama-gavel-shock", "yama-naraka-verdict"],
        summary: "Wiąże dwie pary jednocześnie — wymaga idealnej dyscypliny pozycyjnej drużyny.",
      },
    ],
    skills: [
      {
        id: "yama-karmic-noose",
        name: "Pętla Karmiczna (Sin Tether)",
        cooldownSec: 12.0,
        telegraphSec: 1.3,
        damageMult: 1.45,
        range: 420,
        aoeRadius: 120,
        resourceCost: 30,
        debuff: { kind: "slow", durationSec: 4.5 },
        partyRoleHint:
          "MECHANIKA DRUŻYNOWA: Łączy 2 graczy ognistym łańcuchem na 6 s — muszą rozejść się na > 240 j. aby zerwać pętlę, inaczej obaj dostaną wybuch 210% ATK!",
        counterplay: "Natychmiastowy bieg połączonych graczy w przeciwnych kierunkach.",
        description: "Zarzuca karmiczną pętlę spajającą dusze dwóch wojowników.",
      },
      {
        id: "yama-gavel-shock",
        name: "Uderzenie Młota Wyroku",
        cooldownSec: 7.5,
        telegraphSec: 1.2,
        damageMult: 1.9,
        range: 220,
        coneDeg: 85,
        resourceCost: 25,
        debuff: { kind: "armorDown", durationSec: 6.0 },
        partyRoleHint:
          "Wysyła liniową falę pęknięć przed siebie — tank obraca Yamę tyłem do drużyny.",
        counterplay: "Wyjście ze stożka i kontratak podczas podnoszenia ciężkiego młota.",
        description: "Miażdżące uderzenie młotem tworzące falę złotych pęknięć w ziemi.",
      },
      {
        id: "yama-naraka-verdict",
        name: "Wyrok Naraki",
        cooldownSec: 18.0,
        telegraphSec: 2.6,
        damageMult: 2.6,
        range: 460,
        aoeRadius: 320,
        resourceCost: 60,
        debuff: { kind: "stun", durationSec: 1.5 },
        partyRoleHint:
          "Wymaga przerwania Tarczy Karmy albo schowania się w złotym pierścieniu oczyszczenia.",
        counterplay: "Skoordynowany burst KI/Ogłuszenie w trakcie 2.6 s inkantacji.",
        description:
          "Trzecie oko Yamy zapala niebo, wymierzając karę każdemu nieosłoniętemu celowi.",
      },
    ],
    signatureLoot: ["Młot Wyroku Yamy", "Pętla Naraki (Relikt)", "Pieczęć Sędziego III"],
    lore: "Strażnik Ołtarza Poległych Wojowników i sędzia dusz przybywających do Piekielnego Wymiaru. Nie zna gniewu — zna tylko wyrok.",
  },
  {
    tier: 8,
    id: "hell-warrior-08-azazel",
    name: "Azazel",
    title: "Upadły Serafin Cienia",
    religiousOrigin: "Księga Henocha / Tradycja Abrahamiczna (Upadły Anioł Cienia i Wygnania)",
    referenceArt: "art/production/hell-warriors/08-azazel.jpg",
    weapon: "Półksiężycowe ostrza cienia i skrzydła czarnego popiołu",
    archetype: "shadow_assassin",
    fightingStyle:
      "Ekstremalnie szybki skrytobójca-serafin tworzący 2 lustrzane cienie, nakładający blokadę leczenia (`healBlock`) i tnący z powietrza.",
    minTrainedLevel: 34,
    recommendedLevelRange: [34, 40],
    recommendedPartyMin: 3,
    recommendedPartyMax: 4,
    partyMechanic: "clone_purge_healblock",
    arenaIds: ["hell_spawn_14", "hell_spawn_15"],
    stats: {
      hp: 108000,
      atk: 505,
      def: 232,
      speed: 1.38,
      critChancePercent: 35,
      attackIntervalMs: 620,
      combatRange: 132,
      aggroRange: 540,
      staggerThreshold: 5200,
      xp: 4650,
      gold: 3750,
    },
    resource: {
      name: "Pustka Skrzydeł",
      max: 100,
      startValue: 40,
      gainOnHit: 16,
      gainOnDamaged: 8,
      maxEffect:
        "Przy 100 pkt wzbija się w cień i rozdziela na prawdziwego Azazela oraz 2 lustrzane klony.",
    },
    combo: {
      hits: 4,
      multipliers: [1.0, 1.1, 1.25, 1.6],
      arcDeg: 88,
      lungeUnits: 24,
      finisherDebuff: "healBlock",
    },
    activeDefense: {
      name: "Przeskok Piór Cienia",
      trigger: "Co 9 s po otrzymaniu trafienia krytycznego",
      durationSec: 0.6,
      cooldownSec: 9.0,
      effect: "Rozsypuje się w czarne pióra i pojawia za plecami losowego gracza dystansowego.",
      counterplay:
        "Prawdziwy Azazel jako jedyny ma pękniętą złoto-czarną aureolę nad głową — drużyna natychmiast skupia ogień na prawdziwym celu.",
    },
    weaknesses: { area: 1.35, ki: 1.3 },
    resistances: { water: 0.85, electric: 0.85 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Upadek Piór",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["azazel-shadow-blink", "azazel-feather-storm"],
        summary: "Błyskawiczne przeskoki za plecy i nakładanie Blokady Leczenia.",
      },
      {
        phase: 2,
        hpThresholdPercent: 60,
        name: "Lustro Wygnania",
        atkMult: 1.16,
        speedMult: 1.12,
        damageTakenMult: 1.0,
        unlockedSkills: ["azazel-shadow-blink", "azazel-feather-storm", "azazel-twin-mirage"],
        summary:
          "Przywołuje 2 Cienie Azazela (każdy 12% HP bossa), które trzeba zlikwidować zanim połączą atak.",
      },
      {
        phase: 3,
        hpThresholdPercent: 25,
        name: "Noc Pękniętej Aureoli",
        atkMult: 1.26,
        speedMult: 1.18,
        damageTakenMult: 1.1,
        unlockedSkills: ["azazel-shadow-blink", "azazel-feather-storm", "azazel-twin-mirage"],
        summary: "Arena spowija się fioletowym mrokiem, a deszcz piór spada co 9 s.",
      },
    ],
    skills: [
      {
        id: "azazel-shadow-blink",
        name: "Cięcie z Pustki",
        cooldownSec: 7.0,
        telegraphSec: 0.9,
        damageMult: 1.85,
        range: 340,
        coneDeg: 65,
        resourceCost: 25,
        debuff: { kind: "healBlock", durationSec: 5.0 },
        partyRoleHint:
          "Blokuje mikstury i leczenie celu na 5 s — sojusznik musi przejąć aggro lub rzucić tarczę absorpcyjną!",
        counterplay: "Unik w chwili fioletowego rozbłysku za plecami (0.9 s telegrafu).",
        description: "Teleportacja za ofiarę zakończona podwójnym cięciem blokującym leczenie.",
      },
      {
        id: "azazel-feather-storm",
        name: "Deszcz Czarnych Piór",
        cooldownSec: 9.5,
        telegraphSec: 1.25,
        damageMult: 1.75,
        range: 420,
        aoeRadius: 195,
        resourceCost: 35,
        debuff: { kind: "bleed", durationSec: 5.0, dpsRatio: 0.28 },
        partyRoleHint:
          "Pióra wbijają się w ziemię i po 2 s wybuchają — nie wracaj w miejsce poprzedniego uniku.",
        counterplay: "Płynny ruch po obwodzie i atak dystansowy w locie.",
        description: "Wzbija się nad arenę i zasypuje pole ostrymi jak brzytwa piórami cienia.",
      },
      {
        id: "azazel-twin-mirage",
        name: "Rozszczepienie Serafina (Klony)",
        cooldownSec: 19.0,
        telegraphSec: 1.5,
        damageMult: 2.1,
        range: 400,
        aoeRadius: 160,
        resourceCost: 55,
        debuff: { kind: "healBlock", durationSec: 4.5 },
        partyRoleHint:
          "MECHANIKA DRUŻYNOWA: 2 klony ładują jednoczesny atak przez 7 s — DPS obszarowy niszczy klony, podczas gdy tank trzyma prawdziwego Azazela.",
        counterplay:
          "Natychmiastowe użycie umiejętności obszarowych (obszar ×1.35 przeciwko Azazelowi).",
        description: "Tworzy dwa cieniste sobowtóry atakujące synchronicznie z trzech stron.",
      },
    ],
    signatureLoot: ["Ostrza Cienia Azazela", "Pęknięta Aureola Wygnania", "Pióro Serafina IV"],
    lore: "Dawny strażnik niebios strącony za zdradę tajemnic kowalstwa i wojny. W Północnej Cytadeli Mroku porusza się szybciej niż ludzkie oko.",
  },
  {
    tier: 9,
    id: "hell-warrior-09-abaddon",
    name: "Abaddon",
    title: "Niszczyciel Otchłani",
    religiousOrigin: "Apokalipsa św. Jana 9:11 (Anioł Otchłani — Abaddon / Apollyon)",
    referenceArt: "art/production/hell-warriors/09-abaddon.jpg",
    weapon: "Monumentalna halabarda-klucz Otchłani",
    archetype: "siege_titan",
    fightingStyle:
      "Kolosalny rycerz apokalipsy z niszczycielskimi falami pierścieniowymi (safe-ring), kruszeniem pancerza (tank-swap) i rojem szarańczy otchłani.",
    minTrainedLevel: 37,
    recommendedLevelRange: [37, 45],
    recommendedPartyMin: 4,
    recommendedPartyMax: 5,
    partyMechanic: "safe_ring_armor_swap",
    arenaIds: ["hell_spawn_16", "hell_spawn_17"],
    stats: {
      hp: 142000,
      atk: 555,
      def: 278,
      speed: 1.06,
      critChancePercent: 28,
      attackIntervalMs: 920,
      combatRange: 162,
      aggroRange: 540,
      staggerThreshold: 6600,
      xp: 5900,
      gold: 4800,
    },
    resource: {
      name: "Pieczęć Otchłani",
      max: 100,
      startValue: 35,
      gainOnHit: 16,
      gainOnDamaged: 12,
      maxEffect:
        "Przy 100 pkt przekręca Klucz Otchłani w ziemi — otwiera 3 gejzery zagłady i przyzywa Rój Otchłani.",
    },
    combo: {
      hits: 3,
      multipliers: [1.1, 1.28, 1.62],
      arcDeg: 112,
      lungeUnits: 16,
      finisherDebuff: "armorDown",
    },
    activeDefense: {
      name: "Bastion Katedralny",
      trigger: "Co 16 s oraz przy przejściach fazowych (65%, 30%)",
      durationSec: 4.5,
      cooldownSec: 16.0,
      effect:
        "Pancerz zamyka szczeliny ognia (-45% obrażeń fizycznych), ale przeciążone złącza przyjmują +40% obrażeń Elektrycznych i KI!",
      counterplay:
        "Androidy (Elektryczność) i Mędrcy (KI) przejmują ciężar DPS podczas Bastionu, przełamując zbroję przed końcem trwania.",
    },
    weaknesses: { electric: 1.4, ki: 1.3 },
    resistances: { physical: 0.72, fire: 0.75 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Klucz Przepaści",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["abaddon-abyss-cleave", "abaddon-ring-of-ruin"],
        summary:
          "Wymusza zmianę tanka przy Armor Down oraz wchodzenie w bezpieczny pierścień fali.",
      },
      {
        phase: 2,
        hpThresholdPercent: 65,
        name: "Otwarcie Studni",
        atkMult: 1.16,
        speedMult: 1.08,
        damageTakenMult: 1.0,
        unlockedSkills: ["abaddon-abyss-cleave", "abaddon-ring-of-ruin", "abaddon-locust-swarm"],
        summary: "Uwalnia z halabardy Rój Szarańczy Otchłani ścigający drużynę.",
      },
      {
        phase: 3,
        hpThresholdPercent: 30,
        name: "Piąta Trąba Zagłady",
        atkMult: 1.28,
        speedMult: 1.14,
        damageTakenMult: 1.08,
        unlockedSkills: [
          "abaddon-abyss-cleave",
          "abaddon-ring-of-ruin",
          "abaddon-locust-swarm",
          "abaddon-annihilation-pillar",
        ],
        summary: "Zaczyna zrzucać Kolumny Anihilacji — finałowy sprawdzian koordynacji 4–5 graczy.",
      },
    ],
    skills: [
      {
        id: "abaddon-abyss-cleave",
        name: "Cięcie Klucza Otchłani",
        cooldownSec: 7.0,
        telegraphSec: 1.15,
        damageMult: 1.95,
        range: 185,
        coneDeg: 110,
        resourceCost: 25,
        debuff: { kind: "armorDown", durationSec: 7.0 },
        partyRoleHint:
          "MECHANIKA DRUŻYNOWA: 2 trafienia z rzędu w tego samego tanka podwajają obrażenia — drugi wojownik przejmuje aggro!",
        counterplay: "Rotacja tanków lub idealny unik w krytycznej klatce.",
        description: "Potężne zamachnięcie halabardą o zasięgu 185 j. miażdżące pancerz.",
      },
      {
        id: "abaddon-ring-of-ruin",
        name: "Fala Pierścieniowa Zagłady (Safe-Ring)",
        cooldownSec: 12.5,
        telegraphSec: 1.65,
        damageMult: 2.3,
        range: 420,
        aoeRadius: 340,
        resourceCost: 40,
        debuff: { kind: "burn", durationSec: 5.5, dpsRatio: 0.3 },
        partyRoleHint:
          "Wewnętrzny krąg < 110 j. przy samym Abaddonie jest BEZPIECZNY — cała drużyna wbiega do środka na pełny DPS!",
        counterplay: "Wbiegnięcie pod samego bossa przed detonacją zewnętrznego pierścienia.",
        description: "Wypuszcza niszczycielską pierścieniową falę magmy między 110 a 340 j.",
      },
      {
        id: "abaddon-locust-swarm",
        name: "Rój Otchłani",
        cooldownSec: 16.0,
        telegraphSec: 1.4,
        damageMult: 1.65,
        range: 440,
        aoeRadius: 170,
        resourceCost: 45,
        debuff: { kind: "poison", durationSec: 6.0, dpsRatio: 0.3 },
        partyRoleHint: "Zostawia wędrującą chmurę roju przez 8 s — nie blokujcie drogi odwrotu.",
        counterplay: "Obejście chmury i czyszczenie obszarowe.",
        description: "Otwiera studnię piekieł, wypuszczając chmarę płonących cieni.",
      },
      {
        id: "abaddon-annihilation-pillar",
        name: "Kolumna Anihilacji",
        cooldownSec: 15.0,
        telegraphSec: 1.85,
        damageMult: 2.55,
        range: 480,
        aoeRadius: 140,
        resourceCost: 55,
        debuff: { kind: "stun", durationSec: 1.6 },
        partyRoleHint:
          "Zaznacza 3 graczy naraz — rozbiegnijcie się, aby kolumny się nie nakładały!",
        counterplay: "Rozproszenie drużyny i unik tuż przed uderzeniem słupa ognia.",
        description: "Przywołuje 3 słupy czarnego ognia z nieba rozrywające posadzkę.",
      },
    ],
    signatureLoot: ["Halabarda Klucz Otchłani", "Hełm Katedralny Abaddona", "Rdzeń Apokalipsy IV"],
    lore: "Stróż Wschodnich Wrót Żaru i Zachodniego Kresu Obsydianu. Gdy jego halabarda uderza w ziemię, pękają granice samego Piekielnego Wymiaru.",
  },
  {
    tier: 10,
    id: "hell-warrior-10-samael",
    name: "Samael",
    title: "Miecz Boga Mroku",
    religiousOrigin:
      "Talmud / Mistycyzm Abrahamiczny (Samael — Najwyższy Anioł Sądu, Trucizny i Ciemności)",
    referenceArt: "art/production/hell-warriors/10-samael.jpg",
    weapon: "Wielki dwuręczny Miecz Zaćmienia i sześć ostrzy skrzydeł mroku",
    archetype: "eclipse_archmaster",
    fightingStyle:
      "Najwyższy Czempion Boga Mroku — walczy jak arcymistrz-gracz Poz. 40+ w wiecznym Trybie KI: zmienia 3 postawy (Ostrze / Ogień KI / Zaćmienie), wykonuje Idealny Kontratak i wymaga pełnej zgranej drużyny 4–5 graczy!",
    minTrainedLevel: 40,
    recommendedLevelRange: [40, 50],
    recommendedPartyMin: 4,
    recommendedPartyMax: 5,
    partyMechanic: "eclipse_beam_split_stances",
    arenaIds: ["hell_spawn_18"],
    stats: {
      hp: 188000,
      atk: 618,
      def: 325,
      speed: 1.26,
      critChancePercent: 38,
      attackIntervalMs: 720,
      combatRange: 158,
      aggroRange: 620,
      staggerThreshold: 8800,
      xp: 8500,
      gold: 7200,
    },
    resource: {
      name: "Moc Zaćmienia (KI Mroku)",
      max: 100,
      startValue: 50,
      gainOnHit: 18,
      gainOnDamaged: 12,
      maxEffect:
        "Przy 100 pkt wyzwala Zaćmienie Boga Mroku — wchodzi w swój własny Tryb KI na 10 s (+25% ATK, +15% DEF, 6 ostrzy skrzydeł strzela salwami przy każdym zamachu!).",
    },
    combo: {
      hits: 4,
      multipliers: [1.05, 1.18, 1.35, 1.72],
      arcDeg: 104,
      lungeUnits: 22,
      finisherDebuff: "armorDown",
    },
    activeDefense: {
      name: "Idealny Kontratak Zaćmienia (3 Postawy)",
      trigger:
        "Co 12 s zmienia postawę (Szkarłatne Ostrze → Fioletowa Pustka → Czarne Zaćmienie) z 1.2 s oknem parowania",
      durationSec: 1.2,
      cooldownSec: 12.0,
      effect:
        "Odbija pojedyncze niekontrolowane ciosy falą uderzeniową, ale jednoczesny atak 2 różnych żywiołów drużyny przełamuje jego postawę i przerywa ładowanie Mocy Zaćmienia!",
      counterplay:
        "SYNERGIA 4 RAS: Łączcie żywioły drużyny (Ogień Legendy + Woda/KI Mędrca + Elektryczność Androida + Kontrola Planetarnego), by łamać jego postawy.",
    },
    weaknesses: { ki: 1.3, stun: 1.25, water: 1.15, electric: 1.15 },
    resistances: { fire: 0.72, physical: 0.78 },
    phases: [
      {
        phase: 1,
        hpThresholdPercent: 100,
        name: "Postawa Pierwszego Miecza",
        atkMult: 1.0,
        speedMult: 1.0,
        damageTakenMult: 1.0,
        unlockedSkills: ["samael-eclipse-arc", "samael-six-wing-barrage"],
        summary: "Szybkie 4-ciosowe kombo Wielkim Mieczem, sześcioskrzydłe salwy i rotacja postaw.",
      },
      {
        phase: 2,
        hpThresholdPercent: 65,
        name: "Sąd Boga Mroku",
        atkMult: 1.18,
        speedMult: 1.1,
        damageTakenMult: 1.0,
        unlockedSkills: ["samael-eclipse-arc", "samael-six-wing-barrage", "samael-eclipse-beam"],
        summary:
          "Uruchamia Promień Zaćmienia (Party Line-Soak) oraz strefy pękniętego popiołu na Tronie Popiołów.",
      },
      {
        phase: 3,
        hpThresholdPercent: 30,
        name: "Absolutne Zaćmienie",
        atkMult: 1.32,
        speedMult: 1.18,
        damageTakenMult: 1.08,
        unlockedSkills: [
          "samael-eclipse-arc",
          "samael-six-wing-barrage",
          "samael-eclipse-beam",
          "samael-dark-god-cataclysm",
        ],
        summary:
          "Czarna aureola eksploduje — Samael wchodzi w permanentny Tryb KI Mroku i co 20 s przywołuje Kataklizm z 2 bezpiecznymi runami dla drużyny.",
      },
    ],
    skills: [
      {
        id: "samael-eclipse-arc",
        name: "Półksiężyc Zaćmienia",
        cooldownSec: 6.5,
        telegraphSec: 1.05,
        damageMult: 2.0,
        range: 240,
        coneDeg: 105,
        resourceCost: 25,
        debuff: { kind: "bleed", durationSec: 6.0, dpsRatio: 0.32 },
        partyRoleHint:
          "Przecina 105° przed Samaelem i wysyła falę wtórną 0.6 s później — nie wracaj zbyt wcześnie!",
        counterplay: "Podwójny rytm uniku albo pozycjonowanie na flankach.",
        description: "Dwufazowe cięcie Wielkim Mieczem rozrywające przestrzeń przed bossem.",
      },
      {
        id: "samael-six-wing-barrage",
        name: "Salwa Sześciu Skrzydeł Mroku",
        cooldownSec: 10.0,
        telegraphSec: 1.2,
        damageMult: 1.75,
        range: 460,
        aoeRadius: 95,
        resourceCost: 35,
        debuff: { kind: "healBlock", durationSec: 4.5 },
        partyRoleHint:
          "6 ostrzy celuje we wszystkich członków drużyny — każdy wykonuje indywidualny unik w bok.",
        counterplay: "Idealny Unik [V] generuje +15% KI dla całej grupy w oknie kontry.",
        description:
          "Sześć czarnych skrzydeł wystrzeliwuje jednocześnie pociski pustki w całą drużynę.",
      },
      {
        id: "samael-eclipse-beam",
        name: "Promień Zaćmienia (Party Line-Soak)",
        cooldownSec: 15.5,
        telegraphSec: 2.1,
        damageMult: 3.1,
        range: 520,
        aoeRadius: 110,
        resourceCost: 50,
        debuff: { kind: "armorDown", durationSec: 6.0 },
        partyRoleHint:
          "MECHANIKA RAJDOWA: Potężna wiązka 310% ATK dzieli się między wszystkich graczy ustawionych w jednej linii za celem (4 graczy = 78% ATK każdy!).",
        counterplay: "Drużyna staje w szeregu za wyznaczonym celem z aktywnymi tarczami.",
        description:
          "Samael wbija Miecz Zaćmienia przed siebie i wypuszcza niszczycielską wiązkę pustki.",
      },
      {
        id: "samael-dark-god-cataclysm",
        name: "Kataklizm Boga Mroku",
        cooldownSec: 21.0,
        telegraphSec: 2.8,
        damageMult: 3.4,
        range: 600,
        aoeRadius: 560,
        resourceCost: 75,
        debuff: { kind: "burn", durationSec: 6.0, dpsRatio: 0.35 },
        partyRoleHint:
          "MECHANIKA RAJDOWA: Cały Tron Popiołów płonie — na obrzeżach pojawiają się 2 fioletowe Kręgi Ocalenia (każdy mieści maks. 3 graczy).",
        counterplay:
          "Podział drużyny 2+2 lub 3+2 na oba Kręgi Ocalenia i natychmiastowy burst po opadnięciu fali.",
        description: "Ostateczne wezwanie gniewu Boga Mroku pochłaniające niemal całą arenę.",
      },
    ],
    signatureLoot: [
      "Wielki Miecz Zaćmienia Samaela",
      "Korona Czarnego Zaćmienia",
      "Serce Boga Mroku (Trofeum Rajdowe)",
    ],
    lore: "Najwyższy Generał i Miecz Boga Mroku zasiadający na Tronie Popiołów u kresu Piekielnego Wymiaru. Tylko najlepiej wyszkolona drużyna 40. poziomu potrafi przetrwać jego trzy postawy.",
  },
] as const;

export interface ScaledHellWarriorStats {
  readonly partySize: number;
  readonly hp: number;
  readonly atk: number;
  readonly def: number;
  readonly staggerThreshold: number;
  readonly xpPerPlayer: number;
  readonly goldPerPlayer: number;
}

export function scaleHellWarriorForParty(
  warrior: HellWarriorSpec,
  rawPartySize: number,
): ScaledHellWarriorStats {
  const partySize = Math.max(
    HELL_PARTY_SCALING.minPartySize,
    Math.min(HELL_PARTY_SCALING.maxPartySize, Math.round(rawPartySize)),
  );
  const extra = partySize - 1;
  return {
    partySize,
    hp: Math.round(warrior.stats.hp * (1 + HELL_PARTY_SCALING.hpPerExtraPlayer * extra)),
    atk: Math.round(warrior.stats.atk * (1 + HELL_PARTY_SCALING.atkPerExtraPlayer * extra)),
    def: Math.round(warrior.stats.def * (1 + HELL_PARTY_SCALING.defPerExtraPlayer * extra)),
    staggerThreshold: Math.round(
      warrior.stats.staggerThreshold * (1 + HELL_PARTY_SCALING.staggerPerExtraPlayer * extra),
    ),
    xpPerPlayer: Math.round(
      warrior.stats.xp * (1 + HELL_PARTY_SCALING.xpBonusPerExtraPlayer * extra),
    ),
    goldPerPlayer: Math.round(
      warrior.stats.gold * (1 + HELL_PARTY_SCALING.goldBonusPerExtraPlayer * extra),
    ),
  };
}

export type RaceKey = "planetary" | "sage" | "android" | "legend";

const RACE_BASELINE: Record<
  RaceKey,
  {
    baseHp: number;
    hpPerLv: number;
    baseAtk: number;
    atkPerLv: number;
    baseDef: number;
    defPerLv: number;
    baseCrit: number;
    critPerLv: number;
    intervalSec: number;
  }
> = {
  planetary: {
    baseHp: 125,
    hpPerLv: 36,
    baseAtk: 12,
    atkPerLv: 4.0,
    baseDef: 5,
    defPerLv: 2.4,
    baseCrit: 5,
    critPerLv: 0.25,
    intervalSec: 0.65,
  },
  sage: {
    baseHp: 100,
    hpPerLv: 28,
    baseAtk: 14,
    atkPerLv: 4.6,
    baseDef: 3,
    defPerLv: 1.6,
    baseCrit: 5,
    critPerLv: 0.2,
    intervalSec: 0.8,
  },
  android: {
    baseHp: 115,
    hpPerLv: 34,
    baseAtk: 12,
    atkPerLv: 3.8,
    baseDef: 7,
    defPerLv: 3.0,
    baseCrit: 8,
    critPerLv: 0.4,
    intervalSec: 0.7,
  },
  legend: {
    baseHp: 140,
    hpPerLv: 42,
    baseAtk: 14,
    atkPerLv: 4.6,
    baseDef: 4,
    defPerLv: 2.0,
    baseCrit: 6,
    critPerLv: 0.3,
    intervalSec: 0.75,
  },
};

export interface WellTrainedHeroProfile {
  readonly race: RaceKey;
  readonly level: number;
  readonly hp: number;
  readonly atk: number;
  readonly def: number;
  readonly critPercent: number;
  readonly sustainedDps: number;
}

/**
 * Models a well-trained player character at `level` (level-up stat points +
 * ~60% city training ranks + level-appropriate crafted/shop gear + talent passives).
 */
export function simulateWellTrainedHero(level: number, race: RaceKey): WellTrainedHeroProfile {
  const r = RACE_BASELINE[race];
  const lvOff = Math.max(0, level - 1);
  const statPts = lvOff * 3;
  const trainCap = 3 + lvOff * 2;
  const trainRank = Math.round(trainCap * 0.6);

  // Typical balanced stat-point allocation: 35% HP, 35% ATK, 20% DEF, 10% Crit
  const hpPts = Math.round(statPts * 0.35);
  const atkPts = Math.round(statPts * 0.35);
  const defPts = Math.round(statPts * 0.2);
  const critPts = statPts - hpPts - atkPts - defPts;

  // Level-appropriate gear contribution (weapon, armor, helm, boots, rings, relic)
  const gearHp = Math.round(120 + level * 42);
  const gearAtk = Math.round(16 + level * 5.2);
  const gearDef = Math.round(10 + level * 2.8);
  const gearCrit = Math.min(20, 3 + level * 0.35);

  const talentMult = 1 + Math.min(0.16, level * 0.006);

  const hp = Math.round(
    (r.baseHp + r.hpPerLv * lvOff + hpPts * 25 + trainRank * 12 + gearHp) * talentMult,
  );
  const atk = Math.round(
    (r.baseAtk + r.atkPerLv * lvOff + atkPts * 5 + trainRank * 2 + gearAtk) * talentMult,
  );
  const def = Math.round(
    (r.baseDef + r.defPerLv * lvOff + defPts * 4 + trainRank * 1.5 + gearDef) * talentMult,
  );
  const critPercent = Math.min(
    75,
    Number(
      (r.baseCrit + r.critPerLv * lvOff + critPts * 2 + trainRank * 0.6 + gearCrit).toFixed(1),
    ),
  );

  // Active 4-hit combo average (1.16x) + active skills & KI uptime (1.22x) + crit average
  const critFactor = 1 + (critPercent / 100) * 0.65;
  const sustainedDps = Number(((atk * 1.16 * 1.22 * critFactor) / r.intervalSec).toFixed(1));

  return { race, level, hp, atk, def, critPercent, sustainedDps };
}

export interface HellWarriorBalanceReport {
  readonly warriorId: string;
  readonly tier: number;
  readonly minTrainedLevel: number;
  readonly partySize: number;
  readonly scaledHp: number;
  readonly scaledAtk: number;
  readonly scaledDef: number;
  readonly avgHeroHp: number;
  readonly avgHeroDef: number;
  readonly basicHitDamage: number;
  readonly basicHitPercentOfHeroHp: number;
  readonly heavySkillDamage: number;
  readonly heavySkillPercentOfHeroHp: number;
  readonly estimatedPartyTtkSec: number;
}

/**
 * Evaluates encounter pacing using KI Legends' real mitigation formula
 * (`max(4, round(raw - def * 0.48))`).
 */
export function evaluateHellWarriorBalance(
  warrior: HellWarriorSpec,
  partySize: number = warrior.recommendedPartyMin,
  heroLevel: number = warrior.minTrainedLevel,
): HellWarriorBalanceReport {
  const scaled = scaleHellWarriorForParty(warrior, partySize);
  const races: readonly RaceKey[] = ["planetary", "sage", "android", "legend"];
  const heroes = races.map((race) => simulateWellTrainedHero(heroLevel, race));

  const avgHeroHp = Math.round(heroes.reduce((acc, h) => acc + h.hp, 0) / heroes.length);
  const avgHeroDef = Math.round(heroes.reduce((acc, h) => acc + h.def, 0) / heroes.length);
  const avgHeroDps = heroes.reduce((acc, h) => acc + h.sustainedDps, 0) / heroes.length;

  // Real mitigation from boss_ai_iso.gd:954
  const basicHitDamage = Math.max(4, Math.round(scaled.atk - avgHeroDef * 0.48));

  // Pick highest non-shared single/AoE skill multiplier for lethality check
  const maxSkillMult = Math.max(
    ...warrior.skills.map((s) =>
      s.id.includes("shared") || s.id.includes("beam")
        ? s.damageMult / Math.max(1, partySize)
        : s.damageMult,
    ),
  );
  const heavySkillDamage = Math.max(4, Math.round(scaled.atk * maxSkillMult - avgHeroDef * 0.48));

  // Account for warrior DEF mitigation + dodge/mechanic downtime (0.76 uptime factor)
  const effectivePerHeroDps = Math.max(25, (avgHeroDps - scaled.def * 0.42) * 0.76);
  const estimatedPartyTtkSec = Number((scaled.hp / (effectivePerHeroDps * partySize)).toFixed(1));

  return {
    warriorId: warrior.id,
    tier: warrior.tier,
    minTrainedLevel: warrior.minTrainedLevel,
    partySize,
    scaledHp: scaled.hp,
    scaledAtk: scaled.atk,
    scaledDef: scaled.def,
    avgHeroHp,
    avgHeroDef,
    basicHitDamage,
    basicHitPercentOfHeroHp: Number(((basicHitDamage / avgHeroHp) * 100).toFixed(1)),
    heavySkillDamage,
    heavySkillPercentOfHeroHp: Number(((heavySkillDamage / avgHeroHp) * 100).toFixed(1)),
    estimatedPartyTtkSec,
  };
}

export function getHellWarriorById(id: string): HellWarriorSpec | undefined {
  return HELL_WARRIORS.find((w) => w.id === id);
}

export function getHellWarriorForArena(arenaId: string): HellWarriorSpec | undefined {
  return HELL_WARRIORS.find((w) => w.arenaIds.includes(arenaId));
}
