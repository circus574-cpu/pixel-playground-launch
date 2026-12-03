# Dziennik zmian — 2026-12-03

## 1. Przebudowa strony `kilegends.pl` (Anime/Manga + PL/EN + Android-first / Prototyp beta) oraz monitoring God-View i katalogi w `/admin` → `Świat Superior`

Gałąź robocza: `feat/anime-landing-en-and-admin-godview-20261203` (do odbioru przez właściciela; bez scalenia i bez zmian produkcji).

### Zakres zmian

1. **Strona główna i nawigacja (`src/components/landing/Landing.tsx`, `landing.css`, `landingCopy.ts`, `src/lib/siteLang.ts`, `AccountForm.tsx`, `konto.tsx`, `index.tsx`, `__root.tsx`, `CharacterSelection.tsx`):**
   - Kompletna przebudowa oprawy wizualnej w stylu anime/mangi: własna typografia (`Cinzel` + `Alegreya` z `public/game/fonts/`), pełnoekranowy hero oparty na `loading-wide.webp` i kolekcjonerskim plakacie `key-art.webp`, 4 graficzne panele świata (`loading-world.webp`, `menu-night.webp`, `planet.webp`, `roster-path.webp`), pełnoformatowe ilustracje 4 pochodzeń (`origins-v1/*-960.webp`) oraz galeria 4 bossów z portretami 3D Meshy (`public/game/bosses/premium/*.webp`).
   - Jasne pozycjonowanie **Android (Godot 4) jako głównej gry** oraz oznaczenie gry przeglądarkowej jako **„Prototyp beta”** na stronie głównej, `/konto`, ekranie wyboru postaci (`CharacterSelection.tsx`) oraz w meta-tagach SEO + `og:image`.
   - Pełna wersja dwujęzyczna **`PL / EN`** z przełącznikiem w pasku nawigacji (tłumaczenie całej strony głównej, ras, biografii, bossów, porównania platform, formularza konta i `/konto`).
   - Polskie ekrany `404` i błędu w `src/routes/__root.tsx`.

2. **Panel `/admin` → `Świat Superior` (`AdminSuperiorOverview.tsx`, `AdminSuperiorCatalogs.tsx`, `AdminGodotLiveViewport.tsx`, `android-superior.css`):**
   - Nowe zakładki wewnątrz `Świat Superior`: **`🗺️ Mapa i Monitoring Live`**, **`👑 Bossowie (8)`**, **`👹 Potwory (40)`** oraz **`🎒 Przedmioty (366)`** z rzeczywistymi grafikami (portrety 3D Meshy bossów + przełącznik animacji, sprajty potworów, ikony przedmiotów, filtry, statystyki, fazy walki, tabele łupów i źródła drop/craft/boss).
   - Nowy endpoint serwerowy **`GET /ws/godot/admin/live-world`** (`src/server/godot/live.ts` → `GodotLive.worldSnapshot()`, `src/server/godot/http.ts`, `src/server/gameServer.ts`) udostępniający w czasie rzeczywistym współrzędne `(x, z)`, pozy, transformację KI, lot GM, HP/KI oraz bufor dziennika zdarzeń Live (wejścia, wyjścia, zmiany krain, czat, komunikaty GM) dla uprawnionego personelu (`admin`/`gm`).
   - **Monitoring świata „jak Bóg” (`👁️ Zobacz Live`):** kliknięcie dowolnego punktu na mapie (lub tryb `👁️ Tryb Boga (klik = Live)`), markera, gracza online lub bossa otwiera obok mapy boczne okno **`👁️ ZOBACZ LIVE · GOD VIEW`** z płynnie interpolowanym podglądem 60 FPS na wycinek terenu Godota, ruchomymi graczami online, portretami bossów i strefami, śledzeniem gracza, dziennikiem zdarzeń oraz wysyłką komunikatów GM (broadcast).

### Wyniki kontroli

- `npm run typecheck` (wszystkie 3 tsconfigi): PASS
- `npx eslint` na wszystkich zmienionych plikach: PASS (0 błędów, 0 ostrzeżeń)
- `npx vitest run src/test/landing.test.tsx src/test/admin-superior-live.test.tsx src/server/world/androidOverview.test.ts`: PASS
- `npm run build`: PASS
- `python3 scripts/docs/check_documentation.py`: PASS
- Wizualne QA w przeglądarce Chromium (Playwright): 7 zrzutów zweryfikowanych (hero PL/EN, 4 rasy, bossowie 3D Meshy, katalog Bossów, katalog Przedmiotów, mapa + boczne okno `Zobacz Live`).

### Otwarte przed publikacją

- Uzupełnienie zaślepek `[...]` w `/regulamin` i `/prywatnosc` po podaniu danych kontaktowych przez właściciela.
- Przełączenie `KI_INDEXING=allow` na produkcji w momencie oficjalnego otwarcia dla wyszukiwarek.

---

## 2. Pełna wersja angielska (`PL / EN`) w grze Android (Godot 4) — host startowy + świat izometryczny

Gałąź robocza: `feat/android-godot-en-full-i18n-20261203` (utworzona z `main` po scaleniu PR #193 `84890493`; gotowa do przeglądu/PR i wdrożenia OTA po akceptacji właściciela).

### Zakres zmian

1. **Silnik lokalizacji `KiLang` (`ports/godot-isometric-world/scripts/ki_lang.gd`, zsynchronizowany z `ports/godot-pyra/scripts/ki_lang.gd`):**
   - Trwały zapis wyboru języka w `user://lang.json` oraz nadpisanie z linii poleceń (`--lang=en` / `--lang=pl`) na potrzeby testów automatycznych i QA.
   - Wbudowany słownik bazowy (`CORE_EXACT` / `CORE_PHRASES`) zapewniający pełne tłumaczenie ekranu tytułowego, bramy logowania, wyboru postaci i wyboru pochodzenia zanim jeszcze zamontują się paczki OTA, połączony z pełnym słownikiem świata `data/i18n_en.json`.
   - Dwukierunkowe przełączanie w locie (`PL ↔ EN`) z przywracaniem oryginalnych etykiet przez metadane `_ki_pl_*` / `_ki_en_*` oraz reużywalna pigułka przełącznika `PL | EN` (`KiLang.make_toggle_pill()`).
   - Dodanie `scripts/ki_lang.gd` do `HOST_SCRIPTS` w `scripts/godot/build_preview_update.py`, dzięki czemu pełna lokalizacja trafi do graczy Androida bezpośrednio przez paczkę OTA `core-c101` bez konieczności przeinstalowywania APK.

2. **Deterministyczny generator słownika (`scripts/godot/build_i18n_en.py` → `ports/godot-isometric-world/data/i18n_en.json`, 94 KB, `exact=815`, `phrases=654`):**
   - Kompletne tłumaczenia: 8 bossów (imiona, tytuły, areny), 41 potworów, 4×29=116 węzłów talentów + 12 gałęzi + typy węzłów i opisy startowe, 83 budynki/osady/labirynty ze wszystkich 4 kontynentów, 72 role NPC, 14 wydarzeń świata, 6 Wysp Archipelagu (nazwy + opisy lore), 4 kontynenty (stolice + lore), sloty ekwipunku, rangi mistrzostwa, wnętrza (Sklep, Kuźnia, Bank, Arena, Karczma), Dziennik Zadań, czat/drużyna/gildia oraz Panel GM.

3. **Integracja w ekranach hosta i świata gry:**
   - Przełącznik `PL | EN` dodany na ekranie tytułowym (`title_screen.gd`), bramie logowania (`gate_screen.gd`, z poprawką dopasowania szerokości karty przy 3 przyciskach), wyborze postaci (`character_select.gd`) i wyborze pochodzenia (`race_screen.gd`), pełne tłumaczenie `service_screen.gd`.
   - Dedykowana sekcja **`JĘZYK GRY / LANGUAGE` (`[ 🇵🇱 POLSKI ] [ 🇬🇧 ENGLISH ]`)** w Menu Gry (`game_menu.gd` → zakładka `GRA / GAME`) z natychmiastowym odświeżeniem całego świata (`world.apply_language()`).
   - Pełne tłumaczenie napisów rysowanych bezpośrednio na płótnie (`draw_string`) w `rpg_hud.gd` (portret, zasoby, pasek bossa, ramka celu, tracker zadań, edytor HUD, Karta Postaci i Ekwipunku, Konstelacja Umiejętności) oraz `atlas_overlay.gd` (Atlas 2D, Globus 3D, wyspy, lore i legenda).

### Wyniki kontroli

- Godot 4.6.3 (`--headless --check-only`) na wszystkich 11 zmienionych skryptach (`ports/godot-pyra` + `ports/godot-isometric-world`): PASS (0 błędów składni).
- Wizualne QA w prawdziwym Godot 4.6.3 (`xvfb-run`, OpenGL3, `1600×720`, `--lang=en`): 9 zrzutów zweryfikowanych wizualnie (Title, Login Gate, Race Select, World HUD, Game Menu, Character Sheet, Skill Constellation, World Atlas 2D, Quest Journal) + potwierdzony test dwukierunkowego przełączania `PL ↔ EN` (`⚔ GRA` ↔ `⚔ GAME`).
- `python3 scripts/docs/check_documentation.py`: PASS.

---

## 3. Krytyczna naprawa czarnego ekranu w Androidzie (`service_screen.gd`) oraz przebudowa kamery `Zobacz Live` na prawdziwy widok izometryczny świata Godot

Gałąź robocza: `feat/android-godot-en-full-i18n-20261203` (gotowa do scalenia i publikacji OTA `1.14.43` po akceptacji właściciela).

### Zakres zmian

1. **Krytyczna naprawa montowania 8 paczek `world-*` w release APK (`ports/godot-pyra/scripts/service_screen.gd`):**
   - **Przyczyna czarnego świata na telefonie:** workflow `.github/workflows/godot-android-apk.yml` pakuje do release APK 132-bajtowy legacy plik `res://service_preview/pyra/data/height.r32`. Warunek szybkiej ścieżki w `_ensure_world_packs()` sprawdzał `or FileAccess.file_exists("res://service_preview/pyra/data/height.r32")`, przez co każdy release APK po pobraniu `core-c101` pomijał pobieranie i montowanie wszystkich 8 modularnych paczek `world-*` (`world-actors-a/b/c`, `world-objects`, `world-monsters`, `world-regions`, `world-audio`, `world-interiors`) — skutkowało to 4 pustymi czarnymi ramkami na ekranie wyboru rasy oraz czarną pustką zamiast terenu i minimapy w grze.
   - **Naprawa:** `_ensure_world_packs()` rozróżnia modularny świat wielokontynentalny (`is_modular_world := FileAccess.file_exists("res://service_preview/pyra/scripts/rpg_hud.gd")`) od starego testu CI (`ports/godot-isometric-pyra`). Szybka ścieżka akceptuje wyłącznie obecność prawdziwych zasobów modularnych (`regions/pyra/height.r32`, `regions/nexus/height.r32`, `hero3d/pyra-hero3d-idle.webp`, `hero3d/nexus-hero3d-idle.webp`), a w razie braku manifestu pokazuje ekran ponowienia zamiast wpuszczać gracza w czarny świat.
   - **Bez przeinstalowywania APK:** `service_screen.gd` jest dostarczany przez paczkę `core-c101` (`HOST_SCRIPTS`), więc naprawa zadziała automatycznie przez OTA `1.14.43` na istniejącym APK `1.14`.

2. **Prawdziwa izometryczna kamera świata `Zobacz Live` w `/admin` → `Świat Superior` (`scripts/godot/build_admin_godview_assets.py`, `public/game/admin/godview/*.webp`, `src/components/admin/AdminGodotLiveViewport.tsx`):**
   - Wyeksportowano 56 zoptymalizowanych sprajtów WebP (984 KB łącznie) bezpośrednio z zasobów Godota (`ports/godot-isometric-world/assets/`): bezszwowe podłoża 4 kontynentów, drogi, 5 typów malowanych budynków na kontynent (Cytadela, Kuźnia, Sklep, Arena, Dom), drzewa, skały, latarnie, NPC, potwory (pojedyncze klatki z `monsters.json`) oraz 4 rasy bohaterów 3D (idle + forma KI).
   - Zastąpiono poprzedni podgląd radarowy (siatka + kropki + celownik) prawdziwą izometryczną kamerą 2:1 (Y-sortowanie głębi, kafelkowany teren Godota, kamienne drogi, kręgi aren bossów, malowane budynki stolicy, pełne sprajty bossów, patrolujące stada potworów, NPC, płynnie interpolowane 60 FPS sprajty 3D graczy z aurą KI / lotem GM oraz paskami HP/KI, cząsteczki pogodowe kontynentu i winieta kamery — bez celownika ani kropek).

### Wyniki kontroli

- Godot 4.6.3 (`--headless --check-only`) na `ports/godot-pyra/scripts/service_screen.gd` + regresyjna weryfikacja warunku `is_modular_world`: PASS.
- `npm run typecheck` (wszystkie 3 tsconfigi): PASS.
- `npx eslint src/components/admin/AdminGodotLiveViewport.tsx`: PASS (0 błędów, 0 ostrzeżeń).
- `npx vitest run src/test/admin-superior-live.test.tsx src/test/landing.test.tsx src/server/world/androidOverview.test.ts`: PASS (9/9 testów).
- `npm run build`: PASS.
- Wizualne QA kamery izometrycznej `Zobacz Live` (Playwright Firefox): zrzuty areny bossa (`Pyrrhax` + gracze `KamilGM`/`Sora` + potwory) i stolicy (`Twierdza Popiołu` + budynki + NPC + bohater `Vihj`) zweryfikowane.
- `python3 scripts/docs/check_documentation.py`: PASS.


