# 2026-12-06 — odzyskanie poprawki Android

## 1. Przywrócenie wdrożeń i poprawek Android

- Z `24705f5` zachowano zmiany serwera, testów i skryptów Godota; odtworzono pliki wdrożeniowe, zasoby i konfigurację produkcyjną na podstawie `ca70ae9`.
- Kandydat łączy poprawki zachowania w świecie i walki, efektów Ki oraz serwerowych talentów i pingu. Nie przenosi podglądowych atrap statusu z AI Studio.
- Wdrożenie serwera i publikacja treści Android OTA to odrębne kroki. Sam push do `main` nie aktualizuje klienta Android.

## 2. Diagnoza i naprawa mechanizmu OTA Android (`1.14.47` → `1.14.48`)

- **Potwierdzona przyczyna nr 1 (czarna lista po 3 uruchomieniach):** `boot.gd` (`MAX_TRIES = 3`) zwiększał `attempts` w `user://core.json` przy każdym uruchomieniu nowego rdzenia `core-c101-*.pck`, a `KiNet.core_ok()` było wywoływane wyłącznie w starym `city_game.gd` — nigdy w nowoczesnym torze Android (`title_screen.gd` → `gate_screen.gd` → `service_screen.gd` → `world.tscn`). Po 3 uruchomieniach `boot.gd` dodawał zdrowy rdzeń `1.14.47` (`core-c101-a2f5ae0d7a61.pck`) do `bad[]` i cofał telefon do starego kodu z APK (`1.14.40`).
- **Potwierdzona przyczyna nr 2 (ukryta wersja 3-członowa):** `title_screen.gd::shown_version()` akceptowało wyłącznie wersje 2-członowe (`parts.size() == 2`), więc odrzucało `1.14.47` i zawsze pokazywało wersję bazową z APK (`1.14.40`).
- **Naprawa w `OTA 1.14.48` (bez reinstalacji APK):**
  - `title_screen.gd` weryfikuje kompilację `res://service_preview/pyra/scripts/world.gd` i wywołuje `KiNet.core_ok()`, a `service_screen.gd::spawn_world()` potwierdza `KiNet.core_ok()` po wejściu do świata. Nowy plik rdzenia (`core-c101-60ecbaafd5a3.pck`) nie znajduje się na liście `bad[]`, więc nawet zablokowane telefony samoczynnie pobierają i zatwierdzają `1.14.48`.
  - `build_preview_update.py` pakuje `res://service_preview/pyra/core_release.json` do `core-c101`, a `title_screen.gd`, `gate_screen.gd` i `game_menu.gd` wyświetlają rzeczywistą zamontowaną wersję 3-członową (`1.14.48`) już przy pierwszym uruchomieniu.
- **Weryfikacja:** brak fizycznego telefonu podpiętego po ADB w środowisku VM; przetestowano bezpośrednio na zasobach dystrybuowanego `ki-legends-1.14.apk` w Godot 4.6.3 (najpierw reprodukcja blokady na 4. starcie dla live `1.14.47`, następnie 5 kolejnych uruchomień `1.14.48` startując z zablokowanym `1.14.47` w `core.json` — wszystkie 5 uruchomień poprawnie montują rdzeń i utrzymują `good == core-c101-60ecbaafd5a3.pck`, `attempts == 0`).

## 3. Integracja balansu progresji Poz. 1–50 i poprawek z Google AI Studio

- Zastosowano 23-plikową łatkę `ki-legends-progression-balance-and-fixes.patch` (z celowym pominięciem `world.gd`, `race_screen.gd` i `service_screen.gd`, aby zachować nowsze poprawki z `main`):
  - Nowy moduł `src/game/progressionBalance.ts`, `src/game/earlyQuests.generated.json` oraz zakładka `/admin` „Balans i Progres (1–50)” (`AdminProgressionBalance.tsx`) z zapisem live w `/ws/godot/admin/progression` (`progression-balance.json` w katalogu treści).
  - Krzywa XP +100% od Poz. 3 (`economy.ts`, `experience.ts`, `rpg_hud.gd`) oraz wyrównane nagrody 6 zadań prologu (Poz. 1–5) dla wszystkich 4 ras (`250` PD, `280` złota), zsynchronizowane również w `ports/godot-isometric-world/data/quests.json` z zachowaniem izometrycznych etapów Pyry.
  - Zachowano blokadę ręcznego przydziału punktów w szybkość (`spd`) po stronie klienta (`rpg_hud.gd`) i serwera (`economy.ts`), motyw Anime/Manga oraz pobieranie APK.
  - Poprawiono ścieżki czcionki `KiDisplay` w `account.css` (brak 404) oraz hydrację atrybutu `data-ki-world-v2` w `__root.tsx`, `mapa.tsx` i `worldVersion.ts`.

## 4. Audyt całego świata, przebudowa aktywnej walki (Etapy 1–4) i naprawa zadań (`OTA 1.14.49`)

- **Filar #1 — Automatyczni gracze testowi (`scripts/audit/world_and_progression_audit.py`):**
  - Przeprowadzono **2 187 automatycznych prób wypraw** przez wszystkie 4 kontynenty (Pyra, Verdantia, Aetheria, Nexus-9), 6 wysp archipelagu oraz 8 labiryntów (stolica → brama → expowisko/boss/skarb/surowiec/kamień szlaku/wydarzenie → powrót → sklep → depozyt).
  - Wykryto i naprawiono nieosiągalny spawn potwora `aether-pb-pack-33-m3` na krawędzi wody w Aetherii (przeniesiony na suchy ląd `(-912, 38)` w `regions/aether/buildings.json` i zsynchronizowany do `(1136, 2086)` w `src/server/godot/worldData.generated.json`). Po poprawce wynik: **2 187 / 2 187 prób zaliczonych (0 błędów)**.
- **Filar #2 — Kontrola wykonalności wszystkich 110 grywalnych zadań (`quest_engine_iso.gd`, `world_events_iso.gd`, `premium_minimap.gd`, `rpg_hud.gd`):**
  - Naprawiono **7 zablokowanych zadań dostawy przedmiotów** (`O-A02`, `O-A05`, `S-A06`, `S-A11`, `O-N02`, `O-N05`, `S-N03`), które miały `targetId` ustawiony na identyfikator przedmiotu zamiast NPC.
  - Naprawiono **40 błędnych / brakujących współrzędnych `discover`/`visit`** (12 lądujących w wodzie/poza lądem i 28 bez koordynatów), mapując je deterministycznie na realne, osiągalne i przechodnie punkty kontynentu.
  - Naprawiono odczyt nagród w `quest_engine_iso.gd` (`reward.coins`/`reward.xp`/`factionReputation`) oraz w `world_events_iso.gd` (`reward.coins` + blokada pomijania żywych strażników w zdarzeniach typu `interact`).
  - Dodano **złoty kompas aktywnego zadania** (gwiazda/strzałka na minimapie + kierunek i dystans w metrach w trackerze HUD).
- **Filar #3 — Tempo rozwoju Poz. 1–20 i audyt anty-exploit (`economy.ts`, `src/test/world-playtest-audit.test.ts`):**
  - Wykryto rozjazd XP na Poz. 15–20 po podwojeniu krzywej od Poz. 3 (`1 019` walk na serwerze, `96` walk na sam Poz. 19). Dodano płynną premię serwerową dla potworów Poz. 6+ (`+6 * (lvl - 5)` przy zachowaniu 100% niezmienionego prologu Poz. 1–5), wyrównując drogę Poz. 1→20 do **740–754 walk** dla wszystkich 4 ras (różnica `< 2%`, 0 ścian grindu).
  - Przeskanowano wszystkie 455 przedmiotów i 265 receptur craftingu (0 luk arbitrażu kup/sprzedaj i craft/sprzedaj) oraz przetestowano odrzucanie prób nadużyć (alokacja `spd`, nieprawidłowe payloady, duplikaty wydarzeń, omijanie wymaganego poziomu).
- **Aktywna walka Etapy 1–4 bez naruszania PvE (`combat_engine_iso.gd`, `world.gd`, `boss_ai_iso.gd`, `combat_vfx.gd`, `labyrinth_room.gd`):**
  - Wprowadzono stały krok symulacji 60 Hz (`SIM_DT = 1/60`, `delta <= 0.10`) w świecie i labiryntach — walka jest w 100% niezależna od spadków FPS (zweryfikowano 60 FPS vs 15 FPS w Godocie) i obrażenia nigdy nie zależą od odtwarzania animacji.
  - Wdrożono ręczny kierunek ataku, geometryczne stożkowe cięcia wręcz (multi-target cleave + mikro-doskok), kierunkowe pociski dystansowe (przebijający Finiszer), bufor ataku (`0.18s`), 4-ciosowe kombo z odzyskiem KI, **★ IDEALNY UNIK** (`+15% KI`, `+25%` wzmocnienia), grupowe AI z limitem 2 równoczesnych atakujących, alarm stada, wizualne telegrafy ataków wręcz oraz budżet mobilny VFX (`MAX_ACTIVE_VFX = 56`).
- **Weryfikacja przed publikacją `OTA 1.14.49` (`core-c101-cb7f43259336.pck`):**
  - Godot 4.6.3: `audit_stage3.gd` (60/60), `audit_stage4.gd` (96/96), `wilderness_adventures.gd` (237/237), `audit_active_combat_and_world.gd` (48/48) — łącznie **441/441 testów bez błędów**.
  - Vitest, `npm run typecheck`, ESLint, `npm run build` oraz `check_documentation.py` — wszystkie zaliczone.

## 5. Pełne 48 kanonicznych Prób Rasowych (144 stopnie) w Godot/Android (`OTA 1.14.50`)

- **Kanoniczny katalog (`scripts/godot/export_racial_trials_catalog.ts` → `ports/godot-isometric-world/data/racial_trials.json`):** wyeksportowano bezpośrednio z `src/game/development/` wszystkie **48 prób** (`TV01–TV12`, `TA01–TA12`, `TN01–TN12`, `TP01–TP12`), **16 dziedzin** (4 na rasę), **144 stopnie** (I/II/III), **12 wariantów mistrzowskich umiejętności** (`A1/B1/C1`), **6 modułów konstrukcyjnych Androidów**, **4 Tytuły Mistrzowskie** oraz pełne plansze/zagadki dla 21 prób taktycznych.
- **Autorytatywny serwer (`src/server/godot/economy.ts` + `src/test/racial-trials-godot.test.ts`):** dodano pole `state.racialTrials` (z pełną normalizacją starszych zapisów bez migracji niszczącej) oraz akcje `complete_racial_trial`, `select_racial_variant`, `toggle_racial_module` (walidacja rasy, kolejności stopni I→II→III, limitu błędów, jednorazowej wypłaty Praktyki `100/150/200` bez duplikacji, odblokowania wariantów przy Randze Dziedziny II, modułów Androidów w budżecie `<= 3` / `<= 10` energii oraz Tytułu Mistrzowskiego przy 12/12 na Stopniu III).
- **Grywalna sala i integracja w Godot (`racial_trials_engine.gd`, `racial_trials_room.gd`, `interior_room.gd`, `world.gd`, `rpg_hud.gd`):**
  - W każdej stolicy w **Arenie** oraz **Sali Rady/Sanktuarium** dodano 3-zakładkowy panel (**🏛 PRÓBY RASOWE**, **⚔ TRENING & DOJO**, **📜 WARIANTY & KRONIKA**) prezentujący 4 dziedziny z rangami, wszystkie 12 prób rasy z przyciskami stopni I/II/III, warianty, moduły Androidów i kronikę.
  - Zaimplementowano pełną, interaktywną salę prób `racial_trials_room.gd` obsługującą zarówno **27 prób arenowych 60 Hz w czasie rzeczywistym** (sterowanie dotykiem i klawiaturą, fale, przełamania, okna kontrataku/powstrzymania, pasma Ładunku/Żaru, trasy z przeszkodami, osłony za filarami, eskorty, obrona odwrotu, skupienie), jak i **21 prób planszowych/taktycznych** (optyczna plansza 8×8 zwierciadeł `TA05` z ray-tracingiem, podział wody `TV08`, zestaw wyprawowy `TV07`, układ modułów `TN08` oraz weryfikacja dokumentów/logów/pieczęci/obwodów).
  - Aktywne warianty mistrzowskie działają realnie w walce otwartego świata (`world.gd`), a postęp i Tytuł Mistrzowski wyświetlają się na Karcie Postaci (`[I]`).
  - Weryfikacja Godot 4.6.3 (`audit_racial_trials.gd`): **215/215 testów zaliczonych**, w tym dymne uruchomienie wszystkich **144/144 kombinacji próba×stopień** oraz realne przejście i odrzucenie błędów we wszystkich 5 trybach gry.

## 6. Piekielny Wymiar w Czasoprzestrzeni (`hell-realm`, `OTA 1.14.51`)

- **Integracja pakietu ze Studio (14 plików):**
  - Kanoniczna definicja wymiaru `src/game/world/hellRealm.ts` + `ports/godot-isometric-world/data/hell_realm.json`: pozaplanetarny wymiar **`12288×12288 m` (3× Pyra)** z dostępem przez przycisk **`🌀 PORTAL`** u Przewodniczki Stolicy na hasło **`hell`** (walidowane serwerowo w `src/server/godot/economy.ts` oraz na kliencie), 12 sub-biomów, 6 jezior lawy, 2 rzeki magmy, 42 gorące gejzery, 18 przygotowanych aren wojowników (`102` zweryfikowane przechodnie kotwice) i Portal Powrotny na planetę Superior.
  - Efekty i klimat pustkowia: `hell_realm_fx.gd`, `ambient_fx.gd` (`hell_geyser`, `hell_portal`, `hell_arena_brazier`), `world_atmosphere.gd` (wieczny mrok, popiół, iskry) i `world_audio.gd` (obniżony mroczny podkład i kroki po popiele).
- **Wykryte i naprawione błędy podczas audytu wizualnego Godot 4.6.3 (zrzuty 1280×720):**
  - **Lawa zamiast niebieskiej wody w 3D (`world.gd`, `terrain.gdshader`):** źródłowa łatka zapisywała maskę lawy w kanale `surf.g` (kanał wody), przez co jeziora magmy renderowały się jak niebieski ocean. Rozdzielono kanały: płynna lawa trafia do `surf.r` (aktywując shader magmy z bazaltową skorupą i żarzącymi żyłami), a zewnętrzna krawędź wymiaru (`out_rim`) do `surf.g` w nowym trybie `is_hell = 1.0`, który maluje głęboką gwiaździstą pustkę czasoprzestrzeni i ukrywa niebieski `ocean_skirt`.
  - **Kontrast wulkanicznego terenu (`world.gd`):** skorygowano oświetlenie wierzchołków i `map_tint_strength`, dzięki czemu popielne równiny i bazaltowe grzbiety mają czytelny relief zamiast niemal jednolitej czerni.
  - **Okno hasła portalu (`dialogue_strip.gd`):** przebudowano `portal_panel` na `Panel` z `MarginContainer`, eliminując rozciąganie okienka do dolnej krawędzi ekranu.
- **Minimapa, Mapa 3D (`[M]`) i Atlas (`[G]`) jako odrębny wymiar w czasoprzestrzeni:**
  - `premium_minimap.gd` + `minimap_circle.gdshader`: kosmiczna pustka z gwiazdami i fioletowo-karmazynową aurą szczeliny, etykieta **`🌀 CZASOPRZESTRZEŃ`**, kliknięcie minimapy otwiera bezpośrednio trójwymiarową mapę wymiaru (`[M]`).
  - `map_3d.gd` + `map_3d.gdshader`: zakładka **`🌀 WYMIAR`**, kosmiczne gwiaździste tło i otchłań zamiast oceanu, żarzące jeziora i rzeki lawy, 18 znaczników Aren Wojowników, pulsujący **`🌀 PORTAL POWROTNY`** oraz dedykowana legenda wymiaru.
  - `atlas_overlay.gd`: na mapie planety Superior wymiar nie jest dodawany jako kontynent — wyświetla się jako **oderwana kosmiczna karta szczeliny (`🌀 PIEKIELNY WYMIAR`)** z wirującym portalem, medalionem bohatera i podpisem **`TY • CZASOPRZESTRZEŃ`**.
- **Weryfikacja (`OTA 1.14.51`):**
  - Godot 4.6.3: `audit_hell_realm.gd` (**15/15**), `audit_racial_trials.gd` (**215/215**), `audit_active_combat_and_world.gd` (**48/48**), `audit_stage3.gd` (**60/60**), `audit_stage4.gd` (**96/96**), `wilderness_adventures.gd` (**237/237**) — łącznie **671/671 testów bez błędów**.
  - Vitest (**35/35**), pełny `npm run typecheck`, ESLint, `npm run assets:check`, `npm run build` oraz `check_documentation.py` — wszystkie zaliczone.

## 7. 10 Humanoidalnych Wojowników Piekieł, NPC Kharven, Czarci Struś (Poz. 5) i przebudowa Piekielnego Wymiaru (`OTA 1.14.52`)

- **10 Humanoidalnych Wojowników Piekieł — Sługi Boga Mroku i Piekła (`src/game/world/hellWarriors.ts`, `src/server/godot/hellWarriorsServer.ts`, `ports/godot-isometric-world/scripts/hell_warriors_ai.gd`, `data/hell_warriors/01_malphas.json`..`10_samael.json`):**
  - Zaprojektowano i zbalansowano 10 unikalnych wojowników od **01 Malphasa** (dobrze wytrenowany Poz. 10+) aż po **10 Samaela** na Tronie Popiołów (Poz. 40+, wyzwanie drużynowe 1–5 graczy ze skalowaniem `HP +72%/gracz`, `ATK +10%/gracz`, `DEF +5%/gracz`, `Przełamanie +45%/gracz`). Każdy posiada własny styl walki (postawy kontry, parowania, riposty, tarcze fazowe, osobiste zasoby i 3–4 aktywne techniki z telegrafami), a wszystkie 10 modeli 3D Meshy + animacje wyrenderowano w 8 kierunkach (`scripts/godot/render_hell_warrior_sprites.gd` + `build_hell_warrior_sheets.py`) do lekkich arkuszy WebP (`assets/hell_warriors/01_malphas`..`10_samael`, 11 klipów na wojownika).
- **Bezpieczne Sanktuarium (5% powierzchni), klimat Portalu, Drogowskazy i odległe spawny (`hellRealm.ts`, `world.gd`, `terrain.gdshader`, `hell_realm_fx.gd`, `premium_minimap.gd`):**
  - Wokół Portalu Powrotnego ustanowiono **Bezpieczne Sanktuarium (`r = 1280 m`, równe 5,01% powierzchni grywalnego wymiaru)** bez walki, z 8 płonącymi koksownikami, posągami strażników, obeliskami, ołtarzem, skamielinami smoków, 4 wulkanicznymi drogowskazami (`N/S/E/W`) oraz 4 Bramami Granicznymi z fioletowo-złotym kręgiem runicznym (widocznym także na minimapie i mapie 3D `[M]`).
  - Wszystkie 18 aren wojowników odsunięto daleko od Portalu (`>= 2581 m`), a oprawę pustkowia wzbogacono do **14 jezior/niecek lawy**, **96 wybuchających gejzerów**, kontrastowych jasnych **szlaków z popiołu i skamielin** (cardinal highways + pierścień Sanktuarium + pierścień aren) oraz **~1 760 chunkowanych obiektów scenerii** (skamieliny smoków, żarzące szczeliny, iglice obsydianowe, zwęglone drzewa, głazy siarkowe, ruiny i kolosea wokół każdej areny). Usunięto duplikat etykiety nad arenami oraz zabezpieczono iterację `hero_debuffs` przy zgonie od DoT w `boss_ai_iso.gd`.
- **NPC Kharven przy Portalu i Czarci Struś (Poz. 5) na szlakach (`render_hell_extras.gd`, `build_hell_extras_sheets.py`, `dialogue_strip.gd`, `world.gd`):**
  - Zintegrowano animowany model 3D **NPC Kharvena** (`npc.kharven`, klipy `Oddech` i `Casual_Walk`) stojącego przy Portalu Powrotnym i witającego nowo przybyłych z **rozbudowanym, wielowątkowym dialogiem** (6 głównych tematów + podmenu historii złamanego rogu oraz taktyczne dossier wszystkich 10 Wojowników Piekieł według kierunków drogowskazów i szybki powrót na Superior).
  - Zintegrowano animowany model 3D **Czarciego Strusia** (`hell.czarci_strus`, klipy `Bieg` i `Atak_Dziobem`) jako przeciwnika **Poziomu 5** rozlokowanego w **16 stadach (44 osobniki)** wzdłuż wszystkich 4 dróg i szlaków prowadzących od Bram Sanktuarium ku arenom wojowników.
- **Weryfikacja (`OTA 1.14.52`):**
  - Godot 4.6.3: wszystkie 7 zestawów testów (`audit_hell_realm.gd`, `audit_hell_warriors.gd`, `audit_racial_trials.gd`, `audit_active_combat_and_world.gd`, `audit_stage3.gd`, `audit_stage4.gd`, `wilderness_adventures.gd`) zaliczone bez błędów.
  - Vitest (`hell-realm`, `hell-warriors-balance`, `godot-android-economy`, `racial-trials-godot`, `world-playtest-audit`), pełny `npm run typecheck`, ESLint, `npm run assets:check`, `npm run build` oraz `check_documentation.py` — wszystkie zaliczone.

## 8. Panel Administracyjny: pełna edycja Drzewek Umiejętności (4 rasy, 116 węzłów), Punktów Statystyk i Systemu Treningu Miejskiego na żywo

- **Rozszerzony kanoniczny model balansu (`src/game/progressionBalance.ts`):**
  - Dodano w pełni edytowalne i walidowane (Zod) sekcje: `statPointGains` (wartość 1 wolnego punktu statystyk `[I]`: `+HP/+KI/+ATK/+DEF/+SPD/+KRYT%`), `skillRankScaling` (globalna reguła skalowania punktów umiejętności: `firstPointPowerPct` 50%, `perExtraPointPct` +10%/pkt, `defaultMaxRank` 10), `skillTrees` (wszystkie 4 drzewka rasowe × 29 węzłów = **116 w pełni edytowalnych węzłów** obejmujących nazwę, typ, min. poziom, maks. rangę, wymagania/wykluczenia, koszt KI, cooldown, mnożnik obrażeń, skalowanie +DMG%/pkt, czas trwania, promień, leczenie%, osłonę%, wszystkie pasywy procentowe/płaskie, redukcje kosztu/CD, skalowanie pasywów +%/pkt i opis) oraz `training` (kompletny system Treningu Miejskiego: włącznik `enabled`, `cooldownSec` — co ile sekund trening, `grantsXp`, darmowe sesje, koszt bazowy i krok w złocie, limity na poziom, bonus za perfekcyjną serię, przyrosty 6 dyscyplin, 4 rangi mistrzostwa i 3 błogosławieństwa Sanktuarium).
  - Dodano wstecznie kompatybilny normalizator `normalizeProgressionBalanceConfig()` (hydratacja starszych plików `progression-balance.json`) oraz symulatory `computeSkillNodePointBreakdown()` (Pkt 1 → Maks.) i `computeTrainingSessionPreview()` (Sesja 1 → 20).
- **Wdrożenie na żywo na serwerze autorytatywnym (`src/server/godot/economy.ts`, `store.ts`, `http.ts`):**
  - `computeAndroidStats`, `computeTalentPassiveBonuses`, `unlock_talent` (w tym wielopunktowe rozwijanie talentów przez `skillRanks`), `maxTrainingPerStat`, `trainingSessionCost`, `computeTrainingBonuses`, `city_train`/`arena_train` i `city_blessing` czytają bezpośrednio z `activeProgressionBalance` — każda zmiana zapisana w panelu `/admin` działa natychmiast bez restartu serwera.
  - Podniesiono limit payloadu `PUT /admin/progression` do `512 KB` i udostępniono publiczny endpoint `GET /ws/godot/progression` (rewizja, czas aktualizacji i aktywna konfiguracja).
- **Nowy 3-zakładkowy interfejs w `/admin` → Balans i Progres (`AdminProgressionBalance.tsx`, `AdminSkillTreeEditor.tsx`, `AdminTrainingEditor.tsx`):**
  - Zakładka **Progresja 1–50 i Statystyki**: wzbogacona o edytor wartości 1 wolnego punktu statystyk `[I]`.
  - Zakładka **Drzewka Umiejętności (4 Rasy · 116)**: wybór rasy, edytor globalnej reguły skalowania, przełącznik **Drzewko / Tabela**, pełny edytor każdego węzła oraz tabela na żywo **„Co się dzieje po dodaniu każdego punktu (Pkt 1 → Maks.)”**.
  - Zakładka **System Treningowy (Arena i Sala)**: edytor wszystkich czasów, kosztów, limitów, 6 dyscyplin, 4 rang mistrzostwa, błogosławieństw oraz **Symulator Sesji 1 → 20** (koszt, suma złota, minimalny poziom, łączny czas cooldownu, suma statystyk i ranga).
- **Weryfikacja:**
  - Rozszerzono `src/test/progression-balance.test.ts` (normalizacja legacy, 116 węzłów, symulatory, wielopunktowe ulepszanie talentów, live trening i błogosławieństwa, `PUT /admin/progression` i `GET /progression`), a także zaliczono pełny `npm run typecheck`, ESLint, Prettier, `npm run assets:check`, `check_documentation.py` oraz `npm run build`.
