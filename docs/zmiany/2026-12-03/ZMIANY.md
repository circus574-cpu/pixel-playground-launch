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
- Ewentualne dodanie pełnego słownika `PL / EN` wewnątrz klienta Android (Godot 4) w kolejnym etapie.
