import type { RaceId } from "@/game/world/races";
import type { SiteLang } from "@/lib/siteLang";

export type EnglishRaceCopy = {
  name: string;
  worldName: string;
  settlement: string;
  title: string;
  description: string;
  role: string;
  mechanic: string;
  principle: string;
  starterName: string;
  starterText: string;
  biography: readonly [string, string, string];
};

export const EN_RACES: Record<RaceId, EnglishRaceCopy> = {
  planetary: {
    name: "Planerians",
    worldName: "Verdantia",
    settlement: "Green Haven",
    title: "In tune with the living planet",
    description: "Explorers and guardians of balance. Every trail leads into a living story.",
    role: "Agile melee fighter",
    mechanic: "Terrain adaptation",
    principle: "Changeability",
    starterName: "Trail Strike",
    starterText:
      "Fast melee strikes with zero Ki cost; every third hit in the combo deals +30% bonus damage.",
    biography: [
      "Verdantia refuses to stay on a single map: rivers shift beds every season and ancient forests redraw their own trails. Planerians learned to thrive in motion. They build timber-and-stone settlements, bridges, forges, and markets designed to be repaired, relocated, or rebuilt whenever the land breathes.",
      "One hundred and eighty years ago, during the Great Disharmony, four civilizations wove a shared network called the Chorus to calm the planet's Ki currents. Planerians contributed their guiding principle: changeability. Today Green Haven thrives on trade and expeditions while old stories live by the river.",
      "Three weeks ago the Silence of Roots fell over the valley: for seven heartbeats, Ki stops obeying human will. You begin as an ordinary citizen of Green Haven—not a prophesied hero, yet able to remember a strange note no one else can hear. Inside the city walls you are safe; battle begins beyond the gates.",
    ],
  },
  sage: {
    name: "Sages",
    worldName: "Aetheria",
    settlement: "Sanctuary of a Thousand Springs",
    title: "Knowledge is a form of power",
    description:
      "Keepers of ancient Ki wellsprings. The quiet of the sanctuaries holds the memory of eras.",
    role: "Ranged mage & support",
    mechanic: "Circles of Light",
    principle: "Memory",
    starterName: "Ki Bolt",
    starterText:
      "Ranged Ki bolt with zero Ki cost and 420-unit reach; trades attack tempo for safe distance.",
    biography: [
      "Aetheria rises in mountain terraces, warm mineral springs, and gardens sheltered by millennial trees. In the Sanctuary of a Thousand Springs almost every stone is an archive: a seal, a name, or a ledger. Sages hold that knowledge is power and memory is its purest form.",
      "When the four cultures built the Chorus, the Sages bound memory into it. They preserve seals and chronicles from the Great Disharmony, guarding every lesson against oblivion—even as generations debate what knowledge should never be forgotten.",
      "For three weeks a single tone has been missing from the seals, and the Silence cuts off Ki at the worst moments. You start as an apprentice with one rare gift: a memory the Silence cannot overwrite. The Sanctuary is a combat-free haven; expeditions start beyond its terraces.",
    ],
  },
  android: {
    name: "Androids",
    worldName: "Nexus-9",
    settlement: "Node of Consciousness",
    title: "Awareness beyond the frame",
    description: "Synthetic explorers asking where the machine ends and a living soul begins.",
    role: "Precision gunner with shields",
    mechanic: "Core Charge",
    principle: "Precision",
    starterName: "Pulse Shot",
    starterText:
      "Zero-Ki ranged pulse with 360-unit reach; each shot builds +4 Core Charge, triggering a 2s overheat at 100—rewarding disciplined fire rhythm.",
    biography: [
      "Nexus-9 spans metallic plains, crystal fields, and illuminated corridors of an ancient grid. Androids are synthetic pioneers who confront a question older than their chassis: where does machine end and soul begin? They answer through logic, self-refinement, and stewardship of consciousness.",
      "Into the Chorus, Androids contributed precision—exact measurement, logging, and calibration without which planetary Ki currents would destabilize. To this day the Node of Consciousness measures every decision and records every error so it is never repeated.",
      "Three weeks ago Nexus sensors detected an impossible anomaly: identical command packets written outside hardware memory. You boot as a fresh module—not a chosen unit, yet carrying memory untouched by the interference. The Node is a safe perimeter; combat waits outside its gates.",
    ],
  },
  legend: {
    name: "Legends",
    worldName: "Pyra",
    settlement: "Citadel of Ash",
    title: "Your deeds become legacy",
    description:
      "Warrior clans guarding blazing arenas and obsidian ruins charged with ancient mastery.",
    role: "Close-quarters burst warrior",
    mechanic: "Ember",
    principle: "Courage to Act",
    starterName: "Ember Strike",
    starterText:
      "Zero-Ki melee strike; each hit stokes +4 Ember, ramping damage up to +10% while staying aggressive in combat.",
    biography: [
      "Pyra is carved from crimson canyons, obsidian ridges, and fissures glowing with primal energy. Warrior clans guard arenas and ruins where the will of ancient masters still burns. Honor outweighs titles, and rivalry is a furnace for growth rather than hatred.",
      "When the four peoples forged the Chorus, Legends gave it the courage to act—the resolve to move before every risk could be calculated. Thanks to that fire, the network went live in time. The Citadel of Ash honors those expeditions in songs and carved names.",
      "For three weeks the braziers of the Citadel have refused to die, casting unfamiliar shadows. You enter as a young fighter, not a fated champion. Inside the Citadel you can trade, craft, and train in safety—beyond its walls wait the burning canyons.",
    ],
  },
};

export const BOSS_SHOWCASE = [
  {
    id: "pyrrhax",
    name: "Pyrrhax",
    continentPl: "Pyra · Wulkaniczny Kanion",
    continentEn: "Pyra · Volcanic Canyon",
    level: 20,
    accent: "#ff6b35",
    image: "/game/bosses/premium/pyrrhax.webp",
  },
  {
    id: "kharzul",
    name: "Kharzul",
    continentPl: "Pyra · Arena Popiołu",
    continentEn: "Pyra · Ash Arena",
    level: 15,
    accent: "#f97316",
    image: "/game/bosses/premium/kharzul.webp",
  },
  {
    id: "ygdrasha",
    name: "Ygdrasha",
    continentPl: "Verdantia · Gaj Pradawnych Korzeni",
    continentEn: "Verdantia · Ancient Root Grove",
    level: 15,
    accent: "#34d399",
    image: "/game/bosses/premium/ygdrasha.webp",
  },
  {
    id: "thorgar",
    name: "Thorgar",
    continentPl: "Verdantia · Legowisko Alfa Kłów",
    continentEn: "Verdantia · Alpha Fang Den",
    level: 20,
    accent: "#4ade80",
    image: "/game/bosses/premium/thorgar.webp",
  },
  {
    id: "aurelith",
    name: "Aurelith",
    continentPl: "Aetheria · Astralne Tarasy",
    continentEn: "Aetheria · Astral Terraces",
    level: 20,
    accent: "#2dd4bf",
    image: "/game/bosses/premium/aurelith.webp",
  },
  {
    id: "arcykaplan-pustki",
    name: "Arcykapłan Pustki",
    continentPl: "Aetheria · Sanktuarium Pustki",
    continentEn: "Aetheria · Void Sanctuary",
    level: 15,
    accent: "#a855f7",
    image: "/game/bosses/premium/arcykaplan-pustki.webp",
  },
  {
    id: "arbiter-zero",
    name: "Arbiter Zero",
    continentPl: "Nexus-9 · Rdzeń Sieci",
    continentEn: "Nexus-9 · Network Core",
    level: 15,
    accent: "#38bdf8",
    image: "/game/bosses/premium/arbiter-zero.webp",
  },
  {
    id: "hydra-rdzen",
    name: "Hydra-Rdzeń",
    continentPl: "Nexus-9 · Komora Reaktora",
    continentEn: "Nexus-9 · Reactor Chamber",
    level: 20,
    accent: "#22d3ee",
    image: "/game/bosses/premium/hydra-rdzen.webp",
  },
] as const;

export const LANDING_COPY: Record<
  SiteLang,
  {
    navWorld: string;
    navRaces: string;
    navBosses: string;
    navMap: string;
    navAccount: string;
    navCta: string;
    heroTag: string;
    heroTitle: string;
    heroSubtitle: string;
    heroLead: string;
    androidBadge: string;
    androidTitle: string;
    androidDesc: string;
    androidBtn: string;
    browserBadge: string;
    browserTitle: string;
    browserDesc: string;
    browserBtn: string;
    liveOnline: (count: number, version: string) => string;
    liveFallback: string;
    exploreRaces: string;
    exploreMap: string;
    worldKicker: string;
    worldHeading: string;
    worldSub: string;
    features: readonly {
      tag: string;
      title: string;
      text: string;
      image: string;
      accent: string;
      linkTo?: "/mapa";
      linkLabel?: string;
    }[];
    racesKicker: string;
    racesHeading: string;
    racesSub: string;
    roleLabel: string;
    mechanicLabel: string;
    principleLabel: string;
    starterLabel: string;
    readBio: string;
    hideBio: string;
    bossesKicker: string;
    bossesHeading: string;
    bossesSub: string;
    bossLevel: (lv: number) => string;
    platformKicker: string;
    platformHeading: string;
    platformSub: string;
    androidCardTag: string;
    androidCardTitle: string;
    androidBullets: readonly string[];
    webCardTag: string;
    webCardTitle: string;
    webBullets: readonly string[];
    joinKicker: string;
    joinHeading: string;
    joinSub: string;
    footerTerms: string;
    footerPrivacy: string;
    footerMap: string;
    footerAccount: string;
    footerNote: string;
  }
> = {
  pl: {
    navWorld: "Świat",
    navRaces: "4 Rasy",
    navBosses: "Bossowie",
    navMap: "Mapa 3D",
    navAccount: "Konto",
    navCta: "Dołącz teraz",
    heroTag: "ANIME ACTION RPG · PLANETA SUPERIOR",
    heroTitle: "KI LEGENDS",
    heroSubtitle: "Cztery pochodzenia. Cztery kontynenty. Przebudź własne KI.",
    heroLead:
      "Główna gra powstaje natywnie na Androida (Godot 4) z pełnym światem online, 8 animowanymi bossami, 22 labiryntami i oryginalnym udźwiękowieniem. W przeglądarce możesz sprawdzić nasz Prototyp beta na tym samym koncie.",
    androidBadge: "GŁÓWNA PLATFORMA · ANDROID",
    androidTitle: "Pełna gra na Androida",
    androidDesc:
      "Płynny silnik Godot 4, izometryczny świat 3D/2.5D, wspólny serwer online, gildie, drużyny, czat i automatyczne aktualizacje OTA.",
    androidBtn: "Załóż konto na Androida",
    browserBadge: "PROTOTYP BETA · PRZEGLĄDARKA",
    browserTitle: "Zagraj w przeglądarce (Prototyp beta)",
    browserDesc:
      "Lekka wersja testowa w przeglądarce — poznaj miasta, rasy i podstawy walki bez instalacji. Pełne doświadczenie czeka na Androidzie.",
    browserBtn: "Uruchom Prototyp beta",
    liveOnline: (count, version) => `Serwer online · Wersja ${version} · Graczy na żywo: ${count}`,
    liveFallback: "Serwer Superior aktywny · Wspólny zapis w chmurze",
    exploreRaces: "Poznaj cztery pochodzenia",
    exploreMap: "Otwórz globus 3D planety",
    worldKicker: "ŚWIAT SUPERIOR",
    worldHeading: "Żywa planeta pełna energii KI",
    worldSub:
      "Każdy kontynent ma własną architekturę, bezpieczną stolicę, dzikie expowiska, podziemia i zagadkę Ciszy, która wyłącza energię KI.",
    features: [
      {
        tag: "4 KONTYNENTY · 6 WYSP",
        title: "Bezpieczne miasta i dzikie szlaki",
        text: "Handluj, trenuj, kuj ekwipunek i rozmawiaj z mentorami w bezpiecznych stolicach. Walka, polowania i bossowie zaczynają się za murami.",
        image: "/game/assets/origins-v1/loading-world.webp",
        accent: "#34d399",
      },
      {
        tag: "JEDNO KONTO · SERWER LIVE",
        title: "Postać zapisana na serwerze",
        text: "Twoje postacie, ekwipunek i postęp żyją na serwerze gry. To samo konto działa w głównej aplikacji Android oraz w przeglądarkowym Prototypie beta.",
        image: "/game/assets/brand/menu-night.webp",
        accent: "#38bdf8",
      },
      {
        tag: "GLOBUS 3D I ATLAS",
        title: "Interaktywna mapa planety Superior",
        text: "Obracaj trójwymiarowy globus, poznaj Verdantię, Aetherię, Nexus-9, Pyrę oraz sześć wysp wyprawowych zanim wybierzesz pochodzenie.",
        image: "/game/admin/android-superior/planet.webp",
        accent: "#fbbf24",
        linkTo: "/mapa",
        linkLabel: "Zobacz globus 3D →",
      },
      {
        tag: "4 DRZEWKA · 366 PRZEDMIOTÓW",
        title: "Aury KI, transformacje i crafting",
        text: "Rozwijaj 29 węzłów umiejętności, odblokuj transformację KI, zbieraj legendarne łupy z bossów i wytwarzaj sprzęt w 265 recepturach.",
        image: "/game/assets/brand/roster-path.webp",
        accent: "#ff6b35",
      },
    ],
    racesKicker: "WYBIERZ SWOJE POCHODZENIE",
    racesHeading: "Cztery pochodzenia",
    racesSub:
      "Rasę wybierasz przy tworzeniu postaci. Nie zmienia się później, ale na jednym koncie możesz mieć kilka postaci i poznać każdy kontynent.",
    roleLabel: "Rola",
    mechanicLabel: "Mechanika",
    principleLabel: "Zasada kultury",
    starterLabel: "Pierwsza zdolność",
    readBio: "Przeczytaj biografię",
    hideBio: "Zwiń biografię",
    bossesKicker: "WYZWANIA ENDGAME · ANDROID",
    bossesHeading: "Władcy czterech kontynentów",
    bossesSub:
      "Osiem wielofazowych bossów z pełnymi animacjami 3D, unikalnymi mechanikami aren i gwarantowanym łupem legendarnym.",
    bossLevel: (lv) => `Poziom ${lv}`,
    platformKicker: "ANDROID VS PRZEGLĄDARKA",
    platformHeading: "Główna gra na Androidzie · Prototyp beta w przeglądarce",
    platformSub:
      "Ki Legends rozwijamy przede wszystkim jako pełnoprawne mobilne RPG akcji na Androida. Wersja przeglądarkowa służy jako szybki Prototyp beta.",
    androidCardTag: "REKOMENDOWANA · GŁÓWNA GRA",
    androidCardTitle: "Ki Legends · Android (Godot 4)",
    androidBullets: [
      "Pełne 4 kontynenty 1024×1024 m + 6 wysp archipelagu + 22 labirynty",
      "8 bossów z pełnymi animacjami 3D, efektami wyładowań KI i aurami",
      "Oryginalne ścieżki audio, odgłosy 4 ras i efekty SFX walki",
      "Multiplayer na żywo: gracze na mapie, czat, drużyny, gildie i automatyczne OTA",
    ],
    webCardTag: "PROTOTYP BETA · WERSJA TESTOWA",
    webCardTitle: "Ki Legends · Przeglądarka (Prototyp beta)",
    webBullets: [
      "Natychmiastowy podgląd świata, ras i podstawowej rozgrywki bez instalacji",
      "Wspólne konto i rejestracja na serwerze kilegends.pl",
      "Oznaczona jako Prototyp beta — nowe funkcje trafiają najpierw na Androida",
      "Interaktywny globus 3D Superior dostępny zawsze pod adresem /mapa",
    ],
    joinKicker: "START PRZYGODY",
    joinHeading: "Dołącz do świata Superior",
    joinSub:
      "Załóż jedno konto gracza, aktywuj je linkiem z e-maila i graj w głównej aplikacji Android lub sprawdź przeglądarkowy Prototyp beta. Masz już konto? Zaloguj się poniżej.",
    footerTerms: "Regulamin",
    footerPrivacy: "Polityka prywatności",
    footerMap: "Mapa świata",
    footerAccount: "Konto",
    footerNote: "Gra MMORPG ANIME PvE. Wszelkie prawa zastrzeżone 2026 Maffer.",
  },
  en: {
    navWorld: "World",
    navRaces: "4 Origins",
    navBosses: "Bosses",
    navMap: "3D Globe",
    navAccount: "Account",
    navCta: "Join Now",
    heroTag: "ANIME ACTION RPG · PLANET SUPERIOR",
    heroTitle: "KI LEGENDS",
    heroSubtitle: "Four Origins. Four Continents. Awaken Your Ki.",
    heroLead:
      "Built primarily as a native Android Action RPG (Godot 4) featuring a live online world, 8 animated world bosses, 22 labyrinths, and original voice & SFX audio. Try our Browser Beta Prototype anytime using the same server account.",
    androidBadge: "PRIMARY PLATFORM · ANDROID",
    androidTitle: "Full Game on Android",
    androidDesc:
      "Native Godot 4 isometric 2.5D/3D world, live multiplayer presence, guilds, parties, chat, and seamless OTA content updates.",
    androidBtn: "Create Android Account",
    browserBadge: "BETA PROTOTYPE · BROWSER",
    browserTitle: "Play in Browser (Beta Prototype)",
    browserDesc:
      "Instant web beta preview—explore origins, capitals, and core combat without installing. The complete experience lives on Android.",
    browserBtn: "Launch Beta Prototype",
    liveOnline: (count, version) => `Server Online · Build ${version} · Players Live: ${count}`,
    liveFallback: "Superior Server Live · Cloud Account Sync",
    exploreRaces: "Explore Four Origins",
    exploreMap: "Open 3D Planet Globe",
    worldKicker: "PLANET SUPERIOR",
    worldHeading: "A Living World Surging With Ki",
    worldSub:
      "Each continent offers its own architecture, safe capital city, wild hunting grounds, dungeons, and the mystery of the Silence that cuts off Ki energy.",
    features: [
      {
        tag: "4 CONTINENTS · 6 ISLANDS",
        title: "Safe Capitals & Wild Frontiers",
        text: "Trade, forge gear, and train with mentors inside fortified capitals. Combat, hunts, and world bosses await beyond the gates.",
        image: "/game/assets/origins-v1/loading-world.webp",
        accent: "#34d399",
      },
      {
        tag: "ONE ACCOUNT · LIVE SERVER",
        title: "Server-Saved Progression",
        text: "Your characters, gear, and journey live on our game server. One account signs into both the flagship Android app and the Browser Beta Prototype.",
        image: "/game/assets/brand/menu-night.webp",
        accent: "#38bdf8",
      },
      {
        tag: "3D GLOBE & ATLAS",
        title: "Interactive Superior Planet Map",
        text: "Spin the 3D WebGL globe to inspect Verdantia, Aetheria, Nexus-9, Pyra, and six expedition islands before choosing your path.",
        image: "/game/admin/android-superior/planet.webp",
        accent: "#fbbf24",
        linkTo: "/mapa",
        linkLabel: "Open 3D Globe →",
      },
      {
        tag: "4 SKILL TREES · 366 ITEMS",
        title: "Ki Auras, Transformations & Crafting",
        text: "Master 29 skill nodes, unleash Ki transformations, hunt legendary boss drops, and craft gear across 265 recipes.",
        image: "/game/assets/brand/roster-path.webp",
        accent: "#ff6b35",
      },
    ],
    racesKicker: "CHOOSE YOUR ORIGIN",
    racesHeading: "Four Origins",
    racesSub:
      "You pick your origin when creating a hero. It stays permanent per hero, while one account can hold multiple heroes across every continent.",
    roleLabel: "Role",
    mechanicLabel: "Signature Mechanic",
    principleLabel: "Cultural Principle",
    starterLabel: "Starter Ability",
    readBio: "Read biography",
    hideBio: "Hide biography",
    bossesKicker: "ENDGAME CHALLENGES · ANDROID",
    bossesHeading: "Rulers of the Four Continents",
    bossesSub:
      "Eight multi-phase world bosses with full 3D animations, arena telegraphs, elemental Ki effects, and legendary loot tables.",
    bossLevel: (lv) => `Level ${lv}`,
    platformKicker: "ANDROID VS BROWSER",
    platformHeading: "Flagship Game on Android · Beta Prototype in Browser",
    platformSub:
      "Ki Legends is designed first and foremost as a full mobile Action RPG on Android. The web edition is a public Beta Prototype.",
    androidCardTag: "RECOMMENDED · MAIN GAME",
    androidCardTitle: "Ki Legends · Android (Godot 4)",
    androidBullets: [
      "Full 4 continents (1024×1024 m each) + 6 archipelago islands + 22 labyrinths",
      "8 world bosses with 6-clip 3D animations, lightning Ki bursts, and auras",
      "Original soundtrack, 4 race voice packs, and zero-latency combat SFX",
      "Live online world: real-time players, chat, parties, guilds & automatic OTA updates",
    ],
    webCardTag: "BETA PROTOTYPE · WEB PREVIEW",
    webCardTitle: "Ki Legends · Browser (Beta Prototype)",
    webBullets: [
      "Zero-install browser preview of the world, origins, and core combat",
      "Shared kilegends.pl online account & registration",
      "Clearly marked as a Beta Prototype — flagship features launch first on Android",
      "Interactive 3D Planet Superior globe available anytime at /mapa",
    ],
    joinKicker: "BEGIN YOUR JOURNEY",
    joinHeading: "Join Planet Superior",
    joinSub:
      "Create one player account, activate it via email, and dive into the main Android game or try the Browser Beta Prototype. Already have an account? Sign in below.",
    footerTerms: "Terms of Service",
    footerPrivacy: "Privacy Policy",
    footerMap: "World Map",
    footerAccount: "Account",
    footerNote: "MMORPG ANIME PvE Game. All rights reserved 2026 Maffer.",
  },
};
