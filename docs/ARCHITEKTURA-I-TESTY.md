# KI Legends — architektura i testy

## Stan bieżący architektury i testów — 02.12.2026 (`OTA 1.14.40` LIVE)

| Warstwa | Aktualna implementacja (wzorzec = działająca gra `1.14.40`) |
| --- | --- |
| Klient Android | **Godot 4.6.3** (`ports/godot-pyra/` — powłoka `boot.gd` `clientCode=101`, `package=pl.kilegends.godot.pyra` + `ports/godot-isometric-world/` — cały świat, walka, HUD, audio, wnętrza, labirynty). |
| Aktualizacje OTA | **38 paczek `.pck`** (`core-c101` + 8 paczek `world-*` + paczki regionów/muzyki/wnętrz). 4-wątkowy downloader HTTP `Range: bytes=...` z ujednoliconym dolnym paskiem `BottomDownloadDock` (`MB/s` na żywo + weryfikacja SHA-256). |
| Serwer i baza danych | **VPS Aruba (Coolify + PostgreSQL)** — `src/server/gameServer.ts`, `src/server/accounts/` (`/ws/auth/*`), `src/server/godot/` (`/ws/godot/*` autorytatywne PvE, ekonomia, zapisy, prywatny atlas `/admin`, `/ws/godot/live` obecność, czat 6-kanałowy, znajomi/drużyny/gildie, anty-spoof GM). |
| Portal WWW i `/admin` | React 19 + TanStack Start (`kilegends.pl`: `/`, `/mapa`, `/konto`, `/regulamin`, `/prywatnosc`, `/admin`, prywatny `/test`). Dostęp publiczny sterowany przez `ServiceAccess` (`maintenance` w `/admin`). |
| Pipeline Android APK | `.github/workflows/godot-android-apk.yml`: weryfikacja SHA-256 Godota 4.6.3, ścisły `--import` (0 `SCRIPT ERROR`/`^ERROR:`), tryb **`release` (`--export-release`)** przy skonfigurowanych sekretach `ANDROID_KEYSTORE_BASE64`/`ANDROID_KEYSTORE_USER`/`ANDROID_KEYSTORE_PASS` (wymagane na `main`), weryfikacja `apksigner --print-certs`, `aapt2 dump badging` (brak `application-debuggable` w `release`) i suma `SHA256SUMS.txt`. |

### Aktualne testy i bramki jakości

- **Godot 4.6.3 (`ports/godot-isometric-world/tests/`):** `audit_gamemaster.gd` (`98/98`), `audit_stage1.gd`–`audit_stage4.gd`, `boss_premium_art.gd`, `hud_visibility.gd` (`60/60`), `wilderness_adventures.gd` (`237/237`) oraz `--check-only` zrelokowanych skryptów w `ports/godot-pyra/service_preview/pyra/scripts/`.
- **Repozytorium / serwer / WWW:** `npm run typecheck`, `npm run lint`, `npm run test` (w tym `src/test/admin-readability.test.tsx` i `src/server/world/androidOverview.test.ts`), `npm run assets:check`, `npm run build`, `python3 scripts/docs/check_documentation.py`.

---

*Historyczne checkpointy (wersja przeglądarkowa Phaser + próby rasowe):*

## Wyniki prób rasowych — gałąź PR #90, 03.11.2026

Bieżąca implementacja prób używa development **v3**, klasycznego writera **10**
i Superior **6**. Czyta development 1/2/3, klasyczne 1/3/4/5/6/7/8/9/10 i Superior
1–6, zachowuje kopie dawnych bajtów i CAS oraz blokuje nieznane przyszłe dane.
Nie cofaj writerów do historycznych 9/5 opisanych w starszych checkpointach.

`TrialAttempt` korzysta z istniejącego `GameSession` bez save portu, we wspólnej
sali z egzaminami. Serwer przyjmuje związane z instancją intencje, sam oblicza wynik
i zapisuje wyłącznie zatwierdzony stopień/nagrodę. Ready oraz suspend/resume sterują
aktywnym czasem tej sali; klient nie podaje czasu ani werdyktu. Wyjście/reconnect
odtwarza oryginalną postać, bez przenoszenia profilu próby. Brak migracji SQL/DDL.
[Dowody i ograniczenia](zmiany/2026-11-03/ZMIANY.md#próby-rasowe--pierwsze-12-kontrolerów-i-36-stopni).

## Aktualny stan techniczny — 29.10.2026

Punkt odniesienia: `main@5cea48dae81171b5e3bea1eeff124a0d8857ad76`, opublikowany na Aruba przez [run 40871582683](https://github.com/circus574-cpu/pixel-playground-launch/actions/runs/40871582683). Phaser pozostaje lokalną symulacją PvE, React/TanStack obsługuje aplikację i HUD. Supabase zapewnia dotychczasowe konto/zapisy; nowy projekt właściciela nie jest jeszcze aktywnym backendem gry. Prywatny PostgreSQL VPS nie oznacza uruchomionego multiplayera.

`GameSession`, kity ras, `development/` i `combatTraining.ts` współpracują w jednym silniku. Klasyczny zapis **9** oraz Superior **5** zachowują oba systemy rozwoju i GM; szczegóły migracji są [poniżej](#integracja-rozwoju-i-treningu--29102026). Portret otwiera `CharacterStatsPanel`; okno Rozwój obsługuje `DevelopmentPanel`. Nie zmieniono klawiszy, joysticka ani pozycji HUD-u przy tej integracji.

Rozróżniać cztery kontrole: lokalne 985 testów, 12 wąskich scenariuszy przeglądarkowych, pełne CI oraz test publikacji. Lokalny zestaw jednostkowy, wąskie scenariusze i test publikacji są zaliczone; pełna regresja CI nie ma zielonego odbioru. [Aktualny plan i ograniczenia](PLAN-I-ZADANIA.md#bieżący-checkpoint--29102026-po-integracji), [dowody publikacji](zmiany/2026-10-29/ZMIANY.md#stan-po-scaleniu-i-publikacji--aktualizacja-dokumentacji). Datowane checkpointy CPU i starsze formaty w dalszych sekcjach pozostają historią, nie bieżącą konfiguracją.

## Odtworzenie po wyłączeniu poda CPU

[Końcowa kopia](../deliveries/cpu-shutdown-20261023/) zawiera 8 części archiwum,
indeks z SHA-256, manifest 19 199 plików, wersje środowiska i `restore.py`.
Pobrano i próbnie odtworzono całość poza podem; każdy plik przeszedł kontrolę sumy.
Zakres obejmuje wszystkie warianty wyników projektu, źródła, historię narzędzi,
poprzednie archiwa i logi. Python/Node, instalatory i przypięte zależności pozwalają
odtworzyć narzędzia; odtwarzalnych binariów, cache i konfiguracji logowania nie kopiowano.

Po pobraniu całego katalogu dostawy z GitHuba, na Pythonie 3.12 lub nowszym:

```sh
python deliveries/cpu-shutdown-20261023/restore.py --output /nowy/katalog/odtworzenia
```

Katalog docelowy musi być nowy. Narzędzie sprawdza części i całe archiwum przed
rozpakowaniem oraz wszystkie odtworzone pliki. Dane znajdą się w jego podfolderze
`ki-legends-worldgen/`; `restore-environment.json` opisuje wersje środowiska,
a `requirements-restored.txt` zawiera normalizowane wersje pakietów zamiast ścieżki
budowania `file://` zapisanej przez conda w surowym pip freeze.
To kopia danych i narzędzi, nie obraz systemu ani automatyczna instalacja runtime.
Dalsza integracja grafiki nie wymaga tego poda. Ta procedura nie dotyczy A100 Claude'a.

## Kopia prac CPU — 23.10.2026

Gałąź `feature/cpu-game-content-20261023` zawiera dane i kod roboczy kolejnego etapu.
[Archiwum wyników](../deliveries/cpu-game-content-20261023/cpu-game-content.tar.gz)
obejmuje konwersję dziesięciu lądów do JSON/chunków przeglądarki, nawigację,
wstępną symulację balansu, lochy, osobne spawny lochów i życie osad.
[Źródła zakończonego przebiegu](../deliveries/cpu-game-content-20261023/source.tar.gz)
zachowują wersje użyte do tych wyników; bieżące `scripts/worldgen/` zawierają także
późniejsze, niedokończone rozszerzenia balansu i botów. Nie utożsamiać tych wersji.
[Raporty i stan kopii](zmiany/2026-10-23/qa/cpu-game-content/) rozróżniają te etapy.

Konwersja sprawdziła 10 000 par tras; rzeczywisty moduł nawigacji TypeScript
sprawdził 144 trasy i 14 000 porównań kolizji. Dodano opcjonalny teren nawigacji
oraz opcjonalne `world`/`navigation` sesji; domyślne mapy pozostają bez zmian.
Moduły `src/game/world/generated/` zapewniają loader JSON z weryfikacją SHA-256
i cache 12 chunków, nawigację, stan skrzyń/kluczy/bram oraz harmonogramy mieszkańców.
Nie są jeszcze podłączone do sceny Phaser, podróży ani pełnej migracji zapisów.
Paczki gzip z indeksami mają łącznie 5 172 640 bajtów; loader używa obecnie JSON,
nie odczytu zakresów bajtów z tych paczek.

Pełna próba Playwright zakończyła się 85 PASS / 20 FAIL. Log zachowano w QA;
wśród błędów jest brak połączenia z lokalnym serwerem aplikacji na porcie 4176.
Ten checkpoint jest kopią prac, nie zaliczonym odbiorem końcowym ani publikacją.

Stan kodu: 23.10.2026, `d0bfc2c`. Polecenia uruchamiać z katalogu repozytorium.

## Moduły i odpowiedzialności

| Element                  | Źródło                                                                         |
| ------------------------ | ------------------------------------------------------------------------------ |
| Aplikacja, routing i SSR | React 19, TanStack Start, TypeScript, Vite; `src/routes`, `src/components`     |
| Silnik prezentacji       | Phaser 4.2.1; `src/game/mountGame.ts`                                          |
| Lokalna symulacja        | `src/game/session.ts`: ruch, zadania, handel, przedmioty, zapis, miasta        |
| Sloty postaci            | `src/game/characters.ts`, wybór/utworzenie/usunięcie postaci                   |
| Rasy i progresja         | `src/game/kit/`: base, progression, cztery kity, dane generowane               |
| Potwory                  | `src/game/monsters/`: katalog, AI, statusy, materiały i dane generowane        |
| Nawigacja i geometria    | `navigation.ts`, `movement.ts`, `geometry.ts`, footprinty w danych świata      |
| Światy i miasta          | `world/worlds.ts`, `world/regions/*.json`, `city/*`                            |
| Teren i drogi            | `renderWorld.ts`, `renderForest.ts`, `cacheForestTerrain.ts`, `renderRoads.ts` |
| Grafika i importer       | `assets/catalog.ts`, `schema.ts`, `contract.ts`, `imported.json`               |
| HUD                      | `GameHud.tsx`, `AdventurePanels.tsx`, `CityPanels.tsx`, CSS                    |
| Planeta                  | `components/planet-map/`, wspólny `MapaView` i dane obrysów/atlasu             |
| Prywatne szkice          | `/test`, walidowane funkcje serwerowe, odrębna sesja i magazyn                 |

Rozgrywka działa lokalnie; nie ma serwera autorytatywnego, rynku między graczami
ani współdzielonej symulacji. Rozszerzenie do MMORPG wymaga osobnej architektury,
stałego kroku symulacji i wysyłania zmian wyłącznie pobliskich obiektów.
Nie importować GameSession do lekkiej strony `/mapa`; komunikacja idzie przez propsy.

## Zapis, wnętrza i cykl sceny

Zapis klasyczny v9 (odczyt v1/v3/v4/v5/v6/v7/v8/v9), Superior v5 (odczyt v1–v5), kopie migracyjne i konflikt kart opisuje
[rozwój](ROZWOJ-I-WALKA.md). Scena nie jest źródłem własności przedmiotu:
reguły ekonomii i przejścia kontroluje sesja. Wnętrze używa lokalnej nawigacji;
kamera przestaje śledzić i centruje pomieszczenie, po wyjściu wraca do świata.
Zmiana wnętrza usuwa jego obiekty, a współdzielone tekstury są ponownie używane.
Sprzątanie sceny obejmuje eventy, resize, input, etykiety, komendy i postrender.
Nie kasować zapisu przy błędzie pobrania atlasu; loader ma jawny błąd i retry.

## Uruchomienie i kontrola

```sh
npm ci
npm run dev
npm run typecheck
npm test
npm run assets:check
npm run lint
npm run build
```

`typecheck` obejmuje aplikację, `tsconfig.e2e.json` i `tsconfig.tools.json`.
Nie zastępować go skróconym wywołaniem TypeScript. Ostrzeżenia lint raportować
oddzielnie od błędów; nie ogłaszać wykonania testów na podstawie samego kompilowania.

Lokalny playtest: `npm run playtest`. Testy przeglądarkowe:

```sh
npx playwright test
npx playwright test --project=software-webgl
```

`playwright.config.ts` rozdziela gameplay, Software WebGL oraz trasy aplikacji
Canvas/WebGL. Serwer aplikacyjny QA używa `scripts/application-qa.vite.ts`,
wyłącza HMR i osobno rozgrzewa zależności. To usuwa konkurencyjny reload, który
historycznie przerywał nawigację `/test` → `/`; nie osłabia ochrony szkiców.
Nie usuwać asercji, nie ignorować `ERR_ABORTED` i nie dodawać retry jako naprawy źródła.

## Wydajność i obserwacja

`?ki-debug=1`: renderer, FPS, czasy klatek, obiekty i tekstury.
`?ki-debug=bench`: porównanie warstw; ukrywanie musi następować tuż przed rysowaniem,
ponieważ aktualizacja gry może wcześniej przywrócić widoczność.

Po poprawce cullingu kontenerów aktorów i zamianie cienia na obraz odnotowano
23.10 w Aetherii na realme 14T około 59,5 FPS (p95 19 ms), wcześniej 11–17.
To dowód konkretnego pomiaru zapisany w dzienniku, nie gwarancja dla każdego świata,
telefonu i przyszłej liczby potworów. Aktualny pomiar wymaga nowego SHA i sceny.
Budżet katalogu ≤128 MiB nie jest rzeczywistym pomiarem VRAM sterownika.

Teren Verdantii jest cache'owany z danych i cieni pod stopami. Cache nie zawiera
budynków, postaci ani colliderów. Chunking, zwalnianie tekstur i culling obiektów
poza widokiem chronią pamięć. Krzywe drogi/place są prezentacją; kolizje z danych.
Nowe potwory wymagają limitu aktywnych w pobliżu, usypiania dalekich i budżetu efektów.

Na gałęzi CPU przeniesiono streaming dekoracji Claude'a (`a0d5b2e`), dostosowany
do obecnego renderera regionów. `sceneryStream.ts` indeksuje punkty oparcia w komórkach
1024; `renderWorld.ts` tworzy tylko pobliskie obrazy, usuwa odległe i sprząta przy
dispose. Cache obejmuje wszystkie granice widoku, także zmianę samej wysokości;
margines obejmuje kotwice nadpisane przez binding. Reguły kolizji pozostają w mapie.
Renderer lasu bez `world.terrain` zachowuje dotychczasową ścieżkę — nie używać jej
do masowego włączenia wygenerowanych lądów. Testy indeksu 30 000/300 000 obiektów
nie są pomiarem FPS ani liczby aktywnych sprite'ów na telefonie.
[Kontrole przeniesienia](zmiany/2026-10-23/qa/scenery-stream/): 313 testów jednostkowych,
pełny TypeScript, lint i build. Integracja nowych danych świata pozostaje otwarta.

Benchmark po uruchomieniu lokalnego serwera:

```sh
npm run bench:game
KI_BENCH_WEBGL=1 npm run bench:game
```

Nowe wyniki zapisują się do `docs/zmiany/<data UTC>/qa/benchmark/`;
`KI_QA_OUTPUT_DIR` pozwala wskazać katalog konkretnego przebiegu.
Nie nadpisywać historycznego pomiaru `pre-gpu` nową sesją.

## Konta, zapisy w chmurze i panel administracyjny (26.10.2026)

Decyzja właściciela 26.10.2026: konta graczy i panel administratora/game mastera.
Konto jest opcjonalne; bez logowania gra zapisuje postacie tylko w przeglądarce, jak wcześniej.

- Baza: [docs/db/2026-10-26-accounts.sql](db/2026-10-26-accounts.sql), zastosowana w bazie kont Supabase.
  Tabele `profiles`, `user_roles` (`admin`, `gm`), `characters` (kopia kluczy zapisu gry), `admin_audit`.
  Uprawnienia pilnuje RLS: gracz widzi i zmienia tylko swoje wiersze, game master czyta i edytuje
  postacie, tylko administrator nadaje role. Dziennik zapisują wyzwalacze, nie klient.
  Reguły sprawdzono w bazie (transakcja wycofana): cudzy zapis, samonadanie roli i odczyt anonimowy odrzucone.
- Synchronizacja: `src/game/account/cloudSaves.ts`. Pełna (pobranie i wysłanie) tylko bez uruchomionej
  gry: na ekranie startowym i po wyjściu z gry. Podczas gry tylko wysyłanie co 60 s i przy ukryciu karty,
  z kontrolą wersji wiersza. Gdy wersja z chmury wygrywa z lokalną zmianą, lokalny tekst trafia pod
  `ki-legends:recovery:cloud:<klucz>`. Zapisy testowe (`playtest`), preferencje interfejsu i kopie
  odzyskiwania nie są wysyłane.
- Strony: `/konto` (rejestracja z nickiem, logowanie, synchronizacja, wylogowanie) i `/admin`
  (gracze, postacie, role, dziennik zmian, podgląd zawartości gry tylko do odczytu).
- Edycja postaci przez game mastera (`src/game/account/gmEdit.ts`) stosuje reguły wczytywania gry:
  doświadczenie poniżej progu poziomu, poznane umiejętności zgodne z poziomem, przedmioty 0–99,
  założony sprzęt pozostaje w plecaku. Zmiana dociera do gracza przy następnym wejściu do gry;
  edycja w trakcie jego gry wygrywa, a jego postęp od ostatniej synchronizacji trafia do kopii odzyskiwania.
- Pierwszego administratora nadaje się raz poleceniem SQL po rejestracji właściciela.
- Postacie specjalne (`src/game/account/staff.ts`, `StaffTools.tsx`): zalogowany administrator lub
  game master może przy tworzeniu oznaczyć postać jako specjalną. Narzędzia (teleport do miast,
  słynnych i ukrytych miejsc, na współrzędne i do innych krain bez przystani, leczenie,
  nieśmiertelność, poziom, złoto, mikstury) działają tylko, gdy przy wejściu do gry konto nadal ma
  rolę w bazie; game master nie użyje postaci administratora. Gra jest lokalnym PvE, więc
  narzędzia zmieniają wyłącznie zapis tej postaci.
- Nie dotyczy przestrzeni szkiców `/test` (osobna sesja z hasłem) ani multiplayera (NET-01).

## Test gracza na lokalnym stosie — 15.11.2026

`scripts/qa/playthrough/` uruchamia prawdziwy `GameServer` (konta, postacie, runtime online) na lokalnym PostgreSQL 16
z przechwytywaniem e-maili Resend (`stack.mts`), dev-serwer strony z proxy `/ws` (`fullstack.vite.ts`), rejestrację przez
stronę główną (`join.cjs`) i bota Playwright grającego prawdziwymi klawiszami i myszą (`player.cjs`, dane spawnów z
`nav-spawns.mts`). Bot tylko czyta stan (`?ki-debug=1` udostępnia `window.__kiGame`). **Nigdy nie kieruj
`KI_ACCOUNTS_TEST_DATABASE_URL` na tę bazę:** testy kont robią `TRUNCATE accounts.users`. Wyniki i błędy:
[dziennik 15.11](zmiany/2026-11-15/ZMIANY.md#3-test-gracza-fizyczny-lokalnie-nie-na-produkcji).

## Otwarte pola, szwy mapy i obrót globusa — 15.11.2026

Narzędzia w `scripts/worldgen/v2/`: `open_fields.py` (przesuwa ciasne spawny na wolne pola i zapisuje `paths.json`
ze ścieżkami do spawnów; aktualizuje `spawns.json` i `manifest.json`) oraz `seam.py` (uszczelnia szew lewej i prawej
krawędzi atlasu 2D; `build_v2_atlas.py` woła go przy generowaniu). Szczegóły i wyniki:
[dziennik 15.11](zmiany/2026-11-15/ZMIANY.md#6-pięć-poprawek-zgłoszonych-przez-właściciela-teleport-gm-globus-świat-spawny-mapa-2d).

## Rozmowy w świecie i oprowadzanie — 15.11.2026

Moduły w `src/game/talk/` (czysta logika, bez Phasera i Reacta, w pełni testowalna):
`timing.ts` (czas czytania, podział na dymki), `compass.ts` (strony świata i czas marszu), `voices.ts` (głosy czterech
przewodniczek i fakty o usługach), `tour.ts` (`planTour`, `TourDirector`: maszyna stanów trasy), `speech.ts`
(`SpeechQueue`), `lines.ts` (powitania z katalogu i z roli), `store.ts` (stan mowy dla sceny i HUD), `bubblePlacement.ts` (ustawienie dymka tak, by nie zasłaniał bohatera),
`engine.ts` (`TalkEngine`: łączy je w jedno, zapamiętuje ukończenie trasy).

Zasady: `GameSession.dialogue` nie wstrzymuje już symulacji, poleceń ani ruchu (`stepSimulation`, `manual`, bramka w
`command`); `closeDialogueOutOfReach` kończy rozmowę po oddaleniu na `DIALOGUE_LEAVE_DISTANCE` (220), po zniknięciu
rozmówcy z listy albo po śmierci. Wstrzymują grę tylko `paused` (panele, także okno usług) i skrzynia depozytu. Serwer
online uruchamia ten sam `GameSession`, więc obowiązuje tak samo. Protokół poleceń się nie zmienił.

Scena (`mountGame.ts`): `TalkEngine.tick` co klatkę; przewodniczka prowadzona poza posterunkiem jest rysowana w miejscu
z trasy (`placement`, z chodem), kliknięcia i klawisz „interact” wobec niej przechodzą przez `interceptInteract`;
dymki to `Phaser.GameObjects.Text` nad imieniem (stały rozmiar na ekranie) przesuwane na bok lub nad bohatera, gdy
wisiałyby na nim (kamera trzyma bohatera w środku ekranu, a przewodniczka idzie tuż obok), znacznik drzwi to `Graphics`. HUD:
`NpcTalk.tsx` (pasek wyborów, napisy w `aria-live`) i `NpcDialogue servicesOnly` (okno usług); pigułka „Pomiń
oprowadzanie” ma napisy dla czytników ekranu.

Testy: `talk-tour.test.ts` (czas, kierunki, głosy, plan trasy dla 16 miast z prawdziwych danych, zachowanie
`TourDirector`), `talk-bubble.test.ts` (dymek nie zachodzi na bohatera przy żadnym położeniu mówiącego), `talk-engine.test.ts` (oprowadzanie w czterech stolicach, zapamiętanie, przerwanie, pauza,
przechwycenie kliknięcia, dymki), `npc-talk-ui.test.tsx` (HUD), zaktualizowane `session.test.ts` (rozmowa nie
zatrzymuje gry, odejście kończy rozmowę, usługi wymagają bliskości), `adventure-ui`, `npc-commerce-ui`,
`swarm-audit-ui`. Przeglądarka: `scripts/playtest.html` (lokalna gra offline) z botem idącym za przewodniczką klawiszami
WASD; zapisy w [dzienniku 15.11](zmiany/2026-11-15/ZMIANY.md#8-przewodniczka-i-rozmowy-w-świecie-bez-okienek).
Nie sprawdzono: trybu online na żywym serwerze, telefonu i dotyku.

### Napisy w świecie, wejścia i łup — 15.11.2026

Moduły: `src/game/typography/` (`worldText.ts`: style napisów Phasera i `loadWorldFonts`, `fonts.css`: `@font-face` dla
plików z `public/game/fonts/`), `src/game/world/entranceMarker.ts` (znacznik wejścia: kontener z obrazem światła, elipsami,
strzałkami i iskrami, animowany co klatkę z `renderSuperior.updateVisibility` albo zdarzenia `update` w mieście v1),
`src/components/game/LootHud.tsx` + `loot-hud.css` (panel zawartości łupu), `world-text.css` (napisy interfejsu bez tła).
`mountGame.ts` rysuje jeden woreczek na `Loot.drop` i rozbłysk przy zdarzeniu `loot`; style napisów bierze z
`worldTextStyle`, a po załadowaniu krojów przelicza już utworzone napisy (`refreshTexts`). `GameSession.openLoot` otwiera
cały łup i zapisuje `lootReceipt`, które jedzie w migawce widoku (tryb online używa `frame.view` bez dodatkowego
mirrorowania).

Testy: `world-text.test.ts` (żaden napis nie ma tła, kroje, progi zanikania, stały rozmiar), `loot-drop.test.ts` (otwarcie
całego łupu, brak miejsca, jednorazowa wypłata monet, daleki łup), `loot-hud.test.tsx` (panel, czas życia, przycisk w HUD),
`monsters.test.ts` (zabity potwór zostawia jeden łup), zaktualizowane `session`, `catalog-loot`. Przeglądarka: skrypty w
stylu `scripts/playtest.html` (zrzuty w [dzienniku 15.11](zmiany/2026-11-15/ZMIANY.md#9-napisy-w-świecie-bez-teł-wejścia-do-budynków-i-otwieranie-łupu)).
Nie sprawdzono: trybu online na żywym serwerze, telefonu.

## Odbiór i dowody

CI: bramka jakości `verify` (pełny `npm run typecheck`, `npm run test`, `npm run lint`,
`npm run assets:check`, `scripts/docs/check_documentation.py`, `npm run build`) działa
w `.github/workflows/pr-quality-gate.yml` dla każdego PR do `main` oraz w
`.github/workflows/aruba-production.yml` jako warunek (`needs: verify`) wdrożenia
na VPS Aruba — czerwona bramka blokuje publikację. Przeglądarkowe testy
uruchamia się ręcznie: `.github/workflows/ki-legends-playwright.yml` i `sage-planetary-webgl.yml`.
Zapisywać dokładny SHA, URL przebiegu, projekt, liczbę testów, artefakty i ograniczenia.
Scenariusze: cztery rasy, ruch/kierunki, walka poza miastem, wejścia/usługi,
depozyt i reload, sloty/migracje, uszkodzony atlas i retry, mapa/globus, zamknięte `/test`.
Przy zmianie bezpiecznych miast testy walki wykonują walkę poza granicą, a test miasta
potwierdza brak wroga; nie przywracać dzików do środka dla starej asercji.

Software WebGL to SwiftShader na CPU. Nie uruchamiać równolegle ciężkich benchmarków,
które zafałszują FPS i timeouty. Canvas nie ocenia jakości sprzętowego WebGL.
Test fizyczny musi podać urządzenie, orientację, scenę, długość, temperaturę/pamięć,
FPS oraz ocenę dotyku/fullscreen. Headless viewport nie jest fizycznym Androidem.

## Dokumentacja i narzędzia

Nowa treść trafia do jednego z 10 tematów, historia do dziennika dnia.
Kontrola limitu/odnośników i zachowanych relokacji:
`python3 scripts/docs/check_documentation.py`.
Księgę odtwarzają `docs/design/adventure-20261023/build_book.py` i `verify_book.py`;
instalacja narzędzi: tamtejszy `requirements.txt`. Nie podłączać `campaign-data.json`
do gry bez osobnego zadania implementacyjnego. PDF v1 i jego pochodzenie pozostają
migawką projektu z 23.10, nie automatycznie aktualnym balansem kodu.

Generator księgi v1 pobiera kanoniczne wejścia z zapisanego commita `5bb495c7bfce`,
więc wymaga tej historii Git w lokalnym klonie. Nowe wydanie księgi powinno otrzymać
własną wersję i jawnie wybraną bazę; nie nadpisywać v1 nowymi danymi ras.

## Generator świata na CPU — propozycje offline

Kod: `scripts/worldgen/`. Działa niezależnie od gry; pierwsza wersja rozwija
kontekst Verdantii, nie generuje jeszcze czterech odrębnych kontynentów.
Zachowuje migawkę zaakceptowanego miasta i dodaje trzy propozycje osad, po sześć
budynków usługowych z wejściami i rolami NPC. Usługi są danymi propozycji;
nie są nowymi działającymi interakcjami w grze. Generuje biomy, rzekę, drogi,
zasoby, dekoracje, schematyczną minimapę oraz chunki NPZ. Bez spawnów walki.

Eksport kontekstu, paczka i instalacja na już działającym Linux x86_64:

```sh
npx tsx scripts/worldgen/export-context.ts /tmp/worldgen-context.json
python3 scripts/worldgen/pack.py --context /tmp/worldgen-context.json --output /tmp/worldgen-source.tar.gz
# Po skopiowaniu bootstrap.py i paczki na serwer:
python3 bootstrap.py --root /workspace/ki-legends-worldgen --bundle worldgen-source.tar.gz
/workspace/ki-legends-worldgen/run-worldgen.sh --output /workspace/ki-legends-worldgen/outputs/my-batch --seed 5741200 --variants 8 --workers 4
```

Instalator tworzy własnego Pythona 3.12 i przypięte zależności NumPy/SciPy/Pillow,
sprawdza sumę micromamby z metadanych dystrybutora i sumy źródeł paczki.
Nie jest to pełny lock tranzytywnych zależności środowiska. Nie zmienia globalnego
Pythona ani cyklu życia poda. Wrapper ogranicza wątki bibliotek do jednego;
budżet generatora wynosi 8 vCPU, domyślny przebieg używa 4 workerów.
`--width`, `--height`, `--cell` określają rozmiar i siatkę; limit to 4 mln komórek.
`--resume` wymaga zgodności kodu, kontekstu, konfiguracji i sum wszystkich wyników.

Instalacja 23.10: pod CPU 8 vCPU / 32 GB RAM, wolumin 500 GB, katalog
`/workspace/ki-legends-worldgen`. Host pokazuje 256 wątków i rozmiar wspólnego
systemu plików; nie są to zasoby przydzielone temu podowi. Pierwsza instalacja
zajęła 107,49 s. Pomiary po instalacji:

| Przebieg                                                     | Wynik    | Czas ścienny      |
| ------------------------------------------------------------ | -------- | ----------------- |
| 8 wariantów 16 384 × 12 288, 4 workery                       | 8/8 PASS | 2,263 s           |
| 1 wariant 45 056 × 28 672, 1 worker                          | PASS     | 5,386 s           |
| Testy niezmienności, nawigacji, seedów, chunków i wznowienia | 7/7 PASS | 1,339 s na podzie |

Czasy dotyczą schematów i eksportu danych, nie gotowego artystycznie świata.
Walidator sprawdza 24 wejścia, rozdzielenie usług, drogi poza przeszkodami,
zasoby poza osadami i zachowanie źródła. Siatka 32 jednostek nie zastępuje
nawigacji Phaser, testów rozgrywki, migracji współrzędnych/zapisów ani odbioru grafiki.
Przed integracją potrzebne są te kontrole i dopracowanie ręczne.

Podgląd na podzie: `outputs/first-batch/index.html` (przez zalogowany Jupyter).
Kopia poza podem: [paczki źródeł i dziewięciu wyników](../deliveries/worldgen-20261023/).
[Raporty i zweryfikowane sumy](zmiany/2026-10-23/qa/worldgen/).
Źródłowy kontekst pierwszych wyników pochodzi z `184a9ec`; manifesty wskazują
sumy kontekstu i algorytmu. Nie nadpisywać wyników nowym eksportem bez nowego katalogu.
Odtwarzanie testów: `KI_WORLDGEN_CONTEXT=/tmp/worldgen-context.json python3 scripts/worldgen/test_generator.py`.

## Pełna planeta i osobna generacja spawnów

Nowszy zakres właściciela obejmuje całą Superior. `planet_generate.py` tworzy
cztery kontynenty i sześć wysp według kanonicznych obrysów i skali, bez uruchamiania
spawnów. Potem osobny `spawn_generate.py` czyta zweryfikowane, niezmieniane dane.
Eksport kontekstu v2 zawiera geometrię planety, źródłowe obrysy, 12 zatwierdzonych
nazw stref, cztery istniejące miasta i katalog 40 przeciwników wraz z zachowaniem.

```sh
npx tsx scripts/worldgen/export-context.ts /tmp/planet-context.json
python3 scripts/worldgen/pack.py --context /tmp/planet-context.json --output /tmp/planet-source.tar.gz
# Po skopiowaniu bootstrap.py i paczki na istniejący serwer:
python3 bootstrap.py --root /workspace/ki-legends-worldgen --bundle /tmp/planet-source.tar.gz
/workspace/ki-legends-worldgen/run-planet.sh --output /workspace/ki-legends-worldgen/outputs/new-superior --workers 8
# Osobna generacja, dopiero po zakończeniu powyższego polecenia:
/workspace/ki-legends-worldgen/run-spawns.sh --world /workspace/ki-legends-worldgen/outputs/new-superior --workers 8
```

Nowy katalog wyjściowy jest wymagany: narzędzia odmawiają nadpisania istniejących
wyników. `--seed` pozwala odtworzyć zawartość; identyczność bajtów wymaga tej samej
wersji źródeł i środowiska. Pierwszy kompletny zestaw używa kontekstu z `6ef331d`.
Pełny końcowy przebieg na podzie 8 vCPU / 32 GB: teren **11,190 s**, osobne spawny
**18,739 s**. Czasy nie obejmują napisania narzędzi, odbioru ani wdrożenia do gry.
Katalog: `/workspace/ki-legends-worldgen/outputs/superior-20261023-v3`.

Wynik: 22 osady usługowe (16 miast na kontynentach i 6 przystani wysp), 583 wejścia,
132 drzwi usług, 472 lokacje, 194 ukryte miejsca, 1699 odcinków dróg/ścieżek,
152 wnętrza ruin/jaskiń/labiryntów, 6511 zasobów i 271 531 dekoracji/obiektów.
32 936 obiektów ma footprint kolizji. Osiągalność celów jest sprawdzana po ich dodaniu;
trasy, wejścia i bezpieczne osady mają wykluczenia na blokującą roślinność.
Spawny: 6062 w terenie i 2220 we wnętrzach, wszystkie 40 rodzajów z katalogu.

**Język i zgodność z silnikiem:** generator jest w Pythonie; eksporter w TypeScript.
Gra używa Phaser/TypeScript. JSON, PNG i identyfikatory bestiariusza są czytelne
przez przeglądarkę, ale pakiet nie jest jeszcze bezpośrednim `WorldDefinition`.
NPZ to format obliczeń CPU, nie format ładowany przez obecny silnik. Wymagane są:
konwersja terenu do formatu przeglądarkowego, loader chunków, nowe identyfikatory
wysp/wnętrz i podróże, migracja współrzędnych oraz integracja usług, odkrywania,
nagród i aktywacji AI. Parametry limitów w JSON nie zastępują implementacji limitów.
Nie przedstawiać tego wyniku jako grywalnego wydania ani pełnej regresji gry.

Podgląd `viewer.html` zawiera dane i minimapy wewnątrz pliku; działa również przy
CSP `sandbox allow-scripts` Jupytera bez luzowania konfiguracji usługi. Wybór lądu,
zoom 1–6, odkrywanie ukrytych miejsc, nakładka spawnów i podgląd rozwiązania labiryntu.
`index.html` jest wersją sieciową; w Jupyter używać `viewer.html`.

Kontrole: `KI_WORLDGEN_CONTEXT=/tmp/planet-context.json python3 scripts/worldgen/test_planet.py`
i istniejące `test_generator.py`. Każdy zestaw ma 7 testów. Wszystkie regiony przechodzą
walidację geometrii i osiągalności, wszystkie wnętrza mają połączenie wejście–wyjście.
Spawn-pass weryfikuje sumy każdego pliku terenu, używa osobnych manifestów i nie
zmienia terenu. Przeglądarkę podglądu sprawdza:
`node scripts/worldgen/check-viewer.mjs http://127.0.0.1:8769/viewer.html`.
Test uwzględnia CSP Jupytera, widoczność podłoża, sekrety, zoom i spawny.

[Kopia źródeł i całego świata poza podem](../deliveries/superior-world-20261023/).
[Raporty, manifest 3906 plików i kontrola kopii](zmiany/2026-10-23/qa/superior-world/).
Nie zmieniono produkcji, map runtime ani zapisów. Podłączenie danych do silnika
jest następnym zakresem implementacyjnym; samo wygenerowanie nie zamyka WORLD-01,
GAME-03 ani PERF-01 dla gry.

## Domyślny świat Superior

Uruchomienie: `npm run playtest`, następnie `/scripts/playtest.html`.
Adapter `superiorRuntime.ts` podaje własny `GameSession`, nawigację i renderer;
jest jedyną ścieżką uruchomienia gry w `Index`. `renderSuperior.ts` pobiera
zweryfikowane chunki i trzyma wyłącznie pobliskie obrazy. `spawnStream.ts` steruje
slotami AI. `superiorSave.ts` zapisuje rozszerzone współrzędne i stany spawnów w tym samym slocie, który czyta `superiorCharacters.ts`.
HUD otrzymuje aktywny świat, więc minimapa i plan miasta nie używają starego prostokąta.

Eksport po odtworzeniu zabezpieczonych danych CPU:

```sh
python3 scripts/worldgen/bind_world_art.py --export-input /tmp/art-input.json
python3 scripts/worldgen/bind_world_art.py --input /tmp/art-input.json --world /path/browser --output /tmp/new-art --workers 8
python3 scripts/worldgen/prepare_runtime.py --world /path/browser --art /tmp/new-art --output /tmp/new-runtime
```

Narzędzia wymagają nowego katalogu wyjścia. Publiczny zestaw jest w
`public/game/worlds/superior-v1`; JSON dekoracji jest nieskompresowany na dysku,
aby przezroczysta dekompresja serwera nie psuła weryfikacji SHA pobieranych bajtów.
Serwer może kompresować transport HTTP. NPZ ani narzędzia Pythona nie trafiają do JS.
`index.json` identyfikuje geometrię; zmiana oprawy nie wymusza migracji współrzędnych.

Testy: `superior-save.test.ts`, `superior-spawns.test.ts`, `e2e/superior-world.spec.ts`.
Przeglądarka sprawdza dziesięć transferów i powrót, jeden slot postaci,
rasę, depozyt po przeładowaniu oraz walkę i zapis odrodzenia. Przeciwnicy poza miastem
mogą być aktywni, gdy gracz jest w mieście; warunek bezpieczeństwa dotyczy ich pozycji,
nie pustej tablicy wszystkich aktywnych przeciwników na całym lądzie.
[Dowody i wyniki](zmiany/2026-10-23/qa/superior-runtime/).

## Manga UI/HUD — grafika, implementacja i testy (23.10.2026)

Gałąź robocza: `feat/manga-hud-20261023`, baza `d0bfc2c`.
Polecenie właściciela: zająć się UI/HUD i konkretną grafiką według zaakceptowanej
koncepcji manga/anime; dostarczyć rzeczywiste zrzuty z testów. Zakres obejmuje
React HUD i oprawę wspólnych okien. Nie zmienia świata, aktorów, danych ras,
mechanik walki, schematu zapisu ani usług serwerowych. Nie jest publikacją gry.

### Wykonanie

- Matowa czerń, ciepłe złoto i kość słoniowa, czerwone HP i błękitne KI.
- Portret właściwej rasy z istniejącego `origins-v1`; kadrowanie w CSS, bez
  generowania nowych projektów postaci. Poziom, nazwa, HP, KI, XP, zasób rasowy
  i efekty pochodzą wyłącznie z aktualnego stanu gry.
- Stała dolna nawigacja: Ekwipunek, Zadania, Umiejętności, Ustawienia.
- Okrągłe przyciski walki z osobnymi stronami poznanych technik (po dwa pełne przyciski).
  Podstawowy atak i mikstura pozostają stale dostępne, także przy wielu technikach.
  Nawigacja stron ma przyciski 44 × 44 px i licznik; nie pokazuje fragmentów kolejnej ikony.
  Zachowane komendy, koszty, odnowienia, blokady i skróty klawiatury.
- Osobny panel Widok: oddalenie, przybliżenie, reset kamery, pełny ekran, czat.
- Zwarte okna usług miejskich, ekwipunku, dialogów i umiejętności z tą samą oprawą.
  Drzewko zachowuje istniejącą strukturę oraz dane 29 węzłów; nie udaje nowego
  systemu rozwoju. Ruch nadal odbywa się istniejącym kliknięciem/dotykiem mapy.
- Przyciski dotykowe minimum 44 px, bez zewnętrznych fontów i dodatkowych bibliotek.
  Oprawa końcowa w `manga-hud.css`, po dotychczasowych stylach; ikony przedmiotów
  zachowują oryginalny atlas i współrzędne 3 × 3.

### Grafika i pochodzenie

Nowy zasób: `public/game/assets/hud-manga-v1/icons.png`.
Wygenerowany narzędziem wbudowanym imagegen w tej sesji, na polecenie właściciela;
bez zewnętrznej płatnej usługi. Narzędzie nie podało identyfikatora modelu.
Nie deklarujemy odrębnego audytu prawnego grafiki. Portrety pochodzą z istniejących
zasobów projektu, a ich dotychczasowy status praw pozostaje w rejestrze licencji.

PNG RGBA 1448 × 1086, siatka 4 × 3, komórki dokładnie 362 × 362.
Alpha 0–255, SHA-256:
`094a183f236c82ab22c1d37af15d0a415874c6d081f811b5e73f8d0107418e0f`.
Ikony są dekoracją istniejących przycisków HTML; nie zastępują etykiet dostępności.

| Rząd | 1          | 2      | 3        | 4            |
| ---- | ---------- | ------ | -------- | ------------ |
| 1    | Atak       | Cięcie | Energia  | Tarcza       |
| 2    | Mikstura   | Plecak | Dziennik | Umiejętności |
| 3    | Ustawienia | Mapa   | Rozmowa  | Wyjście      |

#### Pełny prompt generowania

> Use case: stylized-concept. Asset type: production game HUD icon sprite atlas for KI Legends manga anime action RPG. Generate ONE transparent PNG atlas, exactly 4 columns by 3 rows, aspect ratio 4:3, square equal cells, each symbol centered in its own cell with generous 15% transparent padding, all symbols same visual scale. No frames around cells, no grid lines, NO text or numbers or lettering. Hand painted premium shonen anime game item illustration, bold black ink contour, warm ivory highlights, burnished antique gold details, expressive angular brush strokes, crisp silhouettes legible at 40 pixels. Contents in exact reading order: row1 col1 crossed ivory steel swords with red handles, col2 dynamic vermilion flame slash, col3 cyan blue KI energy burst, col4 golden defensive shield; row2 col1 round red healing potion glass flask with cork, col2 tan leather adventurer backpack, col3 ivory parchment quest scroll with red seal, col4 powerful red gold flame emblem; row3 col1 antique golden settings cog, col2 gold navigation compass, col3 ivory dialogue speech bubble with three dark dots, col4 open wooden exit door with outward ivory arrow. Each isolated element must fit entirely inside its cell and not touch neighbor. Transparent background true alpha, absolutely no opaque white or checkerboard background, no external shadow spilling between cells. The result will be used directly with CSS sprite coordinates so regular grid alignment is essential.

### Weryfikacja

Zweryfikowano: 302/302 testy Vitest, pełny TypeScript (app/e2e/tools), build aplikacji,
walidację zasobów przez `node --import tsx scripts/check-game-assets.ts` oraz lint
(0 błędów, 9 wcześniejszych ostrzeżeń w innych plikach). Przebieg 10/10 HUD + manga
zaliczony: siedem układów 360–1280 px, cztery rasy, okna, dotyk, kuźnia i przewijanie
technik. Dodatkowo zaliczono trzy testy miejskie (handel, depozyt/reload, trening)
oraz siedem scenariuszy komunikatów, ustawień, zapisu i śmierci. Nie jest to pełny
przebieg całego repozytorium. Dodatkowa kontrola Software WebGL i komunikatu celu: 5/5 PASS w
`test-results-last` (w tym kontrola celu na sześciu rozdzielczościach oraz zwalniania
zasobów wnętrza w Software WebGL).

W trakcie pracy wykryto przestarzały scenariusz targetowania w bezpiecznym mieście:
QA teraz ustawia zwykły zapis testowy poza jego granicami. Jeden wcześniejszy reload
nie powiódł się podczas równoległej przebudowy katalogu testowego; powtórzenie
wszystkich pięciu testów ustawień/reload bez przebudowy równoległej zaliczone.
Przeglądarkowe zrzuty pokazują rzeczywisty build lokalny, nie ilustrację koncepcyjną.
Emulacja dotyku i rozdzielczości nie zastępuje testu na fizycznym telefonie.

### Poprawka po uwadze o uciętych przyciskach

- Poziomo przewijany pasek pokazywał część kolejnej ikony. Zastąpiono go stronami
  po dwa pełne przyciski, z poprzednią/następną stroną i licznikiem.
- Podpis budynku wychodzący poza widok kamery jest w całości ukrywany, zamiast
  renderować ucięty tekst na brzegu. Zmiana dotyczy wyłącznie prezentacji etykiet;
  nie przesuwa budynków, drzwi ani kolizji.
- Nagłówek i zamknięcie okna pozostają widoczne przy przewijaniu, dodano miejsce
  na końcu listy i margines przewijania przy kartach. Usunięto odziedziczony
  nadmierny odstęp w nagłówkach kart umiejętności.
- Końcowy test geometrii bada rzeczywiste prostokąty przycinania wszystkich
  przodków przycisków na każdej stronie technik; rozdzielczości 320×568, 360×640
  i 852×393. Wymaga pełnych przycisków i pola dotyku minimum 44×44 px.

Wynik poprawki: 13/13 Playwright PASS (7 układów HUD, 2 widoki kuźni, 3 scenariusze
stron technik i 1 scenariusz Software WebGL). Pełny TypeScript i lint zmienionych
plików PASS. Etykiety budynków uwzględniają rzeczywiste prostokąty HUD, w tym menu i przyciski walki;
nie pokazują tekstu częściowo schowanego pod przyciskami. Pomiar układu DOM jest
buforowany na 100 ms, niezależnie od liczby podpisów i klatek renderowania.

Po uwzględnieniu rzeczywistych prostokątów HUD ponowiono cztery dotknięte scenariusze
(komputer i trzy strony technik): 4/4 PASS; pełny TypeScript PASS.

## Oddzielny panel Coder w /admin (27.10.2026)

Integracja źródła `coder@fb2abfa52679ecaa1575b58440e548cf91da0b81` zachowuje dotychczasowy
`/admin` (Gracze, Dziennik zmian, Zawartość gry, domyślnie Gracze). Nowa zakładka
`Coder · Edytor świata` ładuje osobny `CoderAdminPanel` przez React.lazy. Współdzieli
istniejący useAccount, sesję oraz role admin/gm; nie wymaga drugiego logowania.
Style nowego panelu są zamknięte w `@scope (.ki-coder-panel)`; account.css i stary StaffTools
pozostały nietknięte. Nie zmieniono klienta Supabase, schematu DB ani RLS.

Edytor świata, rozszerzony edytor postaci lokalnych/chmurowych i narzędzia eksportu/importu
pochodzą z gałęzi coder. Edytor pracuje na szkicu w przeglądarce (klucz
`ki-legends:admin-world-overrides-v1`), który gra lokalna nakłada przy przygotowaniu świata.
Od 02.11.2026 szkic publikuje się przyciskiem „Publikuj na serwer” (patrz niżej
„Edycja świata na serwerze”); dopiero publikacja zmienia świat graczy online. Nie przeniesiono zastępującego stare UI StaffTools.
Testy pominięto na wyraźne polecenie właściciela; nie deklarować sprawdzenia przeglądarkowego.

### Edycja świata na serwerze (02.11.2026)

- Baza: `deploy/multiplayer/init/006-world-overrides.sql` — schemat `world_admin`, tabela
  `revisions` (numer, pełny pakiet zmian JSON, autor, czas, opis). `install.sh` robi kopię bazy i
  stosuje migrację raz. Każda publikacja to nowa rewizja; starsze zostają do wglądu i przywrócenia.
- Serwer gry (`src/server/world/overrides.ts`): przy starcie wczytuje najnowszą rewizję i nakłada
  ją na katalogi w pamięci (`applyAdminWorldOverridesToRuntime`); po publikacji robi to od razu.
  Potwory współdzielą definicję, więc atak, obrona, prędkość i łup zmieniają się natychmiast;
  maksymalne HP i spawny obowiązują od następnego pojawienia się potwora / wejścia na ląd.
  Spawny niemożliwe do postawienia (miasto, przeszkoda) są pomijane, nie blokują lądu.
- API: `GET /ws/world/overrides` (publiczne — gra online pobiera opublikowany świat),
  `POST /ws/world/overrides` (`data`, `expectedRevision`, `note`; 409 przy nieaktualnej wersji),
  `GET /ws/world/revisions`, `POST /ws/world/rollback` — tylko konta admin/GM z VPS. Każda
  publikacja trafia do `accounts.audit` jako `WORLD_PUBLISH`.
- Walidacja wspólna dla panelu i serwera (`worldOverridesSchema.ts`): tylko znane sekcje, liczby
  skończone i nieujemne dla statystyk, limity długości i rozmiaru (1 MB), spawny tylko znanych
  potworów na znanych lądach.
- Panel: pasek „Na serwerze: rewizja N” nad edytorem — „Publikuj na serwer”, „Odrzuć szkic”,
  „Historia publikacji” z przywracaniem. Pusty szkic startuje od wersji z serwera.
- Testy: `world-overrides.test.ts` (walidacja + PostgreSQL: publikacja, restart, konflikt,
  przywrócenie), `scripts/qa-world-live.ts` (prawdziwy GameServer przez HTTP: odmowa bez
  uprawnień, publikacja, zmiana katalogu na żywo, 409, przywrócenie).

### Mapa świata w edytorze Coder

`AdminWorldMap` jest osobną, leniwie ładowaną zakładką. Korzysta z atlasu v2,
`worldOverlay.v2.json` i tego samego `worldToAtlas` co mapa gry. Pokazuje wszystkie
10 lądów, 1690 dróg/ścieżek z overlay, bazowe spawny z publicznych spawns.json oraz
lokalne nadpisania Coder. Warstwy drogi/spawny/zadania/lokacje mają niezależne checkboxy.
Spawny są jednym SVG path, a nie tysiącami elementów DOM; pobieranie danych ma trzy
równoległe workery, anulowanie przy zamknięciu i ponowienie po błędzie.

Questy są czytane z istniejącego katalogu: znacznik zleceniodawcy to centrum przypisanego
miasta v2 (jawnie opisane), cele lokalizacyjne wykorzystują mapowanie v2Places i runtime
locations. Po wyborze zadania podświetlane są spawny jego gatunków celów walki.
Celom bez przypisania nie dopisuje się arbitralnych współrzędnych starego świata.
Nie jest to śledzenie aktualnych żywych potworów ani postępu questów konta.
Widok jest tylko odczytem: przełączniki nie usuwają spawnów ani dróg i nie zmieniają gry.

## Przygotowanie i renderowanie mapy w grze — 28.10.2026

`components/planet-map/preload.ts` przygotowuje mapę podczas rzeczywistego ekranu
ładowania gry (komunikat „Przygotowywanie mapy świata i globusa…”). Wczytuje moduły
mapy i globusa, atlas 1920/3840, tło, wspólne dane dróg/lokacji i szczegółowy obraz
aktualnego lądu. `preloadGlobeTextures` przygotowuje obrazy w cache loadera Three,
a także tablice pozycji dróg/miast. Nie tworzy dodatkowego kontekstu WebGL i nie
kompiluje shaderów przed otwarciem globusa. Mapy pozostałych lądów są doczytywane
na żądanie; cache szczegółowych obrazów utrzymuje najwyżej dwa wpisy.

Koszt pobrania i dekodowania przeniesiono na start zgodnie z decyzją właściciela.
Awaria opcjonalnej mapy nie blokuje PvE: błędy są izolowane, przygotowanie ma limit
12 sekund, a nieudane pobrania można ponowić przy otwieraniu mapy. To limit czasu
oczekiwania, nie sztuczne opóźnienie ani procent całej inicjalizacji.

`WorldOverlay` rysuje widoczne fragmenty szczegółowego terenu na jednym Canvas 2D
w `foreignObject`, zamiast osobnych zagnieżdżonych SVG/image dla każdego fragmentu.
Korzysta z oryginalnych obrazów, tych samych transformacji afinicznych i wycinania
według widoku; nie zmienia geometrii świata. Rozdzielczość bufora zależy od widoku,
z DPR ograniczonym do 1,5. Nie tworzy ogromnej bitmapy całej planety. Drogi, miejsca,
napisy i trafianie w regiony nadal pozostają w SVG. Spóźnione wyniki poprzedniego
przesunięcia/zoomu nie nadpisują aktualnego widoku.

Panel planety wysyła prezentacyjny `suspendRendering` w istniejącym poleceniu pauzy.
Adapter Phaser usypia pętlę renderowania pod pełnoekranową mapą i budzi ją po
zamknięciu. Pozostałe panele zachowują dotychczasowe renderowanie. Nie zmieniono
zasad walki, sterowania, zapisu ani danych kontynentów. Geometrie/materialy dróg
globusa są zwalniane przy demontażu; tablice współrzędnych można wykorzystać ponownie.

Wyniki i ograniczenia w [dzienniku 28.10](zmiany/2026-10-28/ZMIANY.md).

Cleanup uśpionego adaptera musi po `game.destroy(true)` wywołać `loop.wake()`, jeśli
pętla nie działa. Phaser odkłada faktyczne zniszczenie na początek następnej klatki;
samo żądanie destroy przy uśpieniu pozostawia Canvas i scenę w pamięci. Wznowienie
po żądaniu destroy wykonuje zniszczenie, zanim rozpocznie kolejną symulację. Regresję
kontroluje `e2e/superior-world.spec.ts`: dokładnie jeden Canvas przy każdym z 10 lądów.

## Niezależny audyt Coder i regresji — 28.10.2026

Stan kodu `main@30f7b8d5`. W `src/components/admin/AdminWorldMap.tsx` białe znaczniki z `projection.places` są renderowane, ale obsługa `onPointerUp` składa `candidates` tylko z `shownMarkers`, `combatPoints` i `spawns`. **ŚREDNI, ODRZUCONE (ścieżka kodu):** nie da się uzyskać szczegółów samodzielnego miasta/lokacji przez kliknięcie po wyłączeniu innych warstw. Wymagana obsługa miejsc w selekcji i test E2E; wniosek statyczny, bez własnego odtworzenia w przeglądarce. _(Aktualizacja 31.10.2026: w `AdminWorldMap.tsx` dodano `projection.places` do `candidates` przy aktywnej warstwie `layers.places` oraz test w `src/test/staff.test.tsx`; zob. [dziennik 31.10](zmiany/2026-10-31/ZMIANY.md))._

Odczyt GitHub Actions dla `a4ee855e`, PR #52: [WebGL run 40653403301](https://github.com/circus574-cpu/pixel-playground-launch/actions/runs/40653403301) — **FAILURE, 7 testów niezaliczonych**, w tym `combat-skills.spec.ts` (Mędrcy, Androidzi), `combat-v3.spec.ts` (Mędrcy, Androidzi) oraz trzy przypadki cyklu życia. Wspólny punkt zatrzymania: `e2e/fixtures.ts:223`, `liveEnemy`, `Expected: true / Received: false`, timeout 60 s. Nie rozstrzyga to, czy błąd pochodzi ze spawnów, AI, inicjalizacji świata czy fixture. [Pełny QA 40653403311](https://github.com/circus574-cpu/pixel-playground-launch/actions/runs/40653403311) był w toku w momencie odczytu.

Oddzielny [Playwright 40595421144](https://github.com/circus574-cpu/pixel-playground-launch/actions/runs/40595421144) na PR #49: 182 PASS / 1 FAIL w scenariuszu Planetarnego (2 zamiast 3 zabójstw), nie jest dowodem naprawy po PR #52. Mapa produkcyjna ma jedynie ograniczone [2 PASS na viewportcie 390×844](zmiany/2026-10-28/ZMIANY.md), nie zastępujące testu rzeczywistego telefonu ani pełnego PvE.

**Warunek zaliczenia:** wyniki kompletu TS/Vitest/assets/lint/build/Playwright Canvas i WebGL na wskazanym SHA, ślady dla porażek, walidacja uprawnień, zapisów i mapy Coder, bez pomijania asercji. Zewnętrzny dowód produkcyjnego SHA osobno.

## Coder: parametry postaci i teleport GM z atlasu — 28.10.2026

Edytor postaci Coder (Gracze w chmurze i Postacie lokalne) zapisuje opcjonalne
`player.statOverrides`. Kontrakt/zakresy: `src/game/characterStats.ts`; wspólna
walidacja obejmuje formularz przez `applyEdit` i odczyt przez `PlayerSchema`.
Dotychczasowe zapisy bez pola nadal działają. Nie zmieniono wersji zapisu, tabel,
RLS, logowania, kontroli revision ani audytu. Zapis w chmurze używa tej samej
ścieżki update co pozostałe pola; zmiany postaci są odczytywane przy kolejnym wejściu.

`Kit.stats` nakłada wyłącznie jawne wartości tej postaci na końcowy wynik obliczeń.
Nie zmienia to danych generowanych, ras ani bazowego balansu. Statystyka z override
jest stała (także względem wzrostu poziomu, ekwipunku i modyfikatorów w kicie);
pozostałe pola działają normalnie. Efekty sesji, np. zewnętrzny mnożnik spowolnienia,
pozostają aktywne. Puste pole usuwa override; przycisk przywraca wszystkie parametry
rasy/poziomu/wyposażenia. HP/KI bieżące nadal są osobnymi polami i są ograniczane
maksimum przy odczycie. To narzędzia lokalnego PvE, nie autorytatywny system MMO.

Mapy 2D otrzymują `onTeleport` wyłącznie dla zweryfikowanej specjalnej postaci
admin/GM na zewnątrz i przy życiu. `PlanetMap` uzbraja przycisk „Teleportuj”,
a dopiero tap/klik wybiera punkt; pan, pinch i pointercancel nie teleportują.
`atlasToWorld` odwraca te same transformacje komórek, które obsługuje `worldToAtlas`.
Nie zmienia geometrii. Przerwanie/zamknięcie mapy anuluje oczekujący wybór.

`SuperiorRuntime.staffTeleport` ponownie sprawdza rolę sesji, stan postaci,
sygnał anulowania i nawigację miejsca. **Od 15.11.2026 dla GM nie ma miejsc niebezpiecznych:**
`Navigation.staffSpot` odmawia tylko wody (morze, jeziora, rzeki; bit lądu w terenie) i punktu poza mapą,
a punkt na drzewie, budynku lub skale przenosi na najbliższe miejsce do stania (do 4000 j.), bo postać
niemożliwa do postawienia nie wczytałaby się. Ta sama zasada działa w sesji (`staffCommand`), w
runtime przeglądarki, na serwerze (`travel` z punktem) i przy wczytaniu postaci po edycji w panelu
(najbliższe miejsce zamiast powrotu do arrival). Dla innego lądu najpierw
weryfikuje jego dane, a dopiero potem zapisuje podróż ze wskazanymi
współrzędnymi. `SuperiorSaveStore.travel` zachowuje dotychczasowy CAS i blokadę
nadpisania przez outgoing scene. Bezpieczne zwykłe podróże nadal domyślnie używają
arrival. Rolę sesji ustala istniejące `verifiedStaffRole` przy wejściu; nie dodano
nowego źródła uprawnień ani obejścia autoryzacji. Wersja v1 zachowuje wcześniejsze
narzędzia GM, nowy wybór z atlasu dotyczy domyślnej mapy v2.

Wyniki, ograniczenia autoryzacji testowej i instrukcje QA:
[dziennik](zmiany/2026-10-28/ZMIANY.md#coder--indywidualne-parametry-i-teleport-gm).

## Staging hostingu Aruba — 29.10.2026

Gałąź `migration/aruba-staging-2026-10-28` opiera się na produkcyjnym kodzie
`main@0b5ae9486914962626d8b7bbe5ce09fccbeb35ab`, bez niescalonego PR #55.
Dockerfile buduje `NITRO_PRESET=node-server`: `app` to Node 22, `web` to Caddy
podający statyczne pliki i proxy SSR. `docker-compose.staging.yml` zachowuje obecny
backend kont/zapisów, nie zawiera klucza service_role i blokuje `/test` (503).
Przed migracją domeny należy osobno sprawdzić logowanie, allowlist redirect URL
na backendzie, zapis kont i lokalne dane przeglądarki dla nowej domeny.
Brak dostępu do backendu nie uprawnia do osłabienia RLS ani odtworzenia pustej bazy.

Dwa obrazy overlay mają zweryfikowane oryginalne SHA-256 i są w repozytorium;
Dockerfile odmawia budowy przy ich braku/uszkodzeniu. Workflow `aruba-staging.yml`
buduje prawdziwe obrazy i wykonuje HTTP smoke w izolowanym stosie GitHub Actions,
a nie wdrożenie na VPS. Skrypt smoke ma ograniczenia czasu połączenia/odpowiedzi
oraz zgłasza błąd przy braku skryptu aplikacji w HTML. Wyniki konkretnego SHA:
[dziennik 29.10](zmiany/2026-10-29/ZMIANY.md).

## Prywatna baza pod przyszły multiplayer — 29.10.2026

Na Aruba działa oddzielny stos `ki-multiplayer-db`, PostgreSQL 17, baza
`ki_multiplayer`, trwały wolumen `ki-multiplayer-db_database`, wewnętrzna sieć
`ki-multiplayer-db_private`. Nie publikuje portu 5432. Pliki operacyjne są w
`$HOME/ki-multiplayer-db` użytkownika codex; źródło `deploy/multiplayer/`.
Sekret administratora generowany jest wyłącznie na VPS. Katalog secrets jest
0700, plik bind-secret czytelny w kontenerze; nie przechowywać go w Git ani logach.
Limit pamięci kontenera 512 MiB, 40 połączeń; nie wykonano benchmarku obciążenia MMO.

Schemat `game`: wersja schematu, zewnętrzne powiązania kont (projekt Auth + UUID),
postacie czterech ras, wersjonowane snapshoty czterech kontynentów, instancje
przedmiotów, klucze operacji i outbox zdarzeń. Definicje przedmiotów/statystyk
pozostają w grze, nie są kopiowane z wygenerowanego kanonu do nowej bazy.
Role `ki_game_server` i `ki_game_readonly` są grupami NOLOGIN z ograniczonymi
uprawnieniami. Późniejszy serwer wymaga osobnego użytkownika/sekretu i walidacji
JWT własnego Supabase przed przypisaniem auth_subject. Nie używać właściciela
ki_owner w kodzie serwera ani udostępniać połączenia przeglądarce.

To fundament trwałości dla przyszłego serwera autorytatywnego, a nie działający
multiplayer. Nie podłączono klienta, nie przeniesiono obecnych zapisów i nie
zmieniono backendów działających stron. Nie zainstalowano VPN: prywatna sieć
Dockera nie jest VPN; zdalny dostęp administracyjny nadal wymaga SSH lub osobnej
konfiguracji VPN. Obecny model testuje rewizję CAS i unikalny identyfikator operacji;
serwer musi wykorzystywać je w transakcjach swoich reguł gry.

Instalator wykonuje testy w transakcji zakończonej ROLLBACK, tworzy lokalny pg_dump,
odtwarza go w osobnej bazie kontrolnej i usuwa wyłącznie tę bazę kontrolną.
Nie usuwać wolumenu komendą compose down -v. Kopie są na tym samym VPS: nie jest
to potwierdzenie kopii zewnętrznej ani harmonogramu backupów. Wyniki konkretnego
commita i wcześniejsze niepowodzenia: [dziennik](zmiany/2026-10-29/ZMIANY.md#prywatna-baza-postgresql-pod-multiplayer).

## Adapter rozwoju i próby na wypożyczonym profilu — 28.10.2026

`development/training.ts` zawiera reguły treningu, `state.ts` schemat i spójność
księgi nagród, `modifiers.ts` efekty kitów, `exams.ts` cele i odizolowany profil.
`GameSession` jest nadal jedynym silnikiem walki i właścicielem zmiany postaci.
Próba używa osobnej instancji bez `SaveStore`; właściwa scena śpi, zachowując kita,
czas i zasoby. `DevelopmentExam` montuje prawdziwy Phaser, zachowuje istniejący HUD
oraz przywraca właściwą scenę. Pierwszeństwo ma zapis zatwierdzonego wyniku; błąd
zapisu pozostawia możliwość ponowienia lub wyjścia bez nagrody.

`DevelopmentPanel` otwiera się wewnątrz dotychczasowego okna Umiejętności.
Przyciski dojścia najpierw zamykają pauzujące okno, potem wydają istniejące
polecenie interakcji — odwrotna kolejność odrzucałaby nawigację jako akcję w pauzie.
Próby nie mają własnego dostępu do localStorage i nie importują nagród globalnego
`questsV2`. Odbiór 24 nowych rozdziałów, 24 projektów i 48 prób rasowych jest osobny.

Scenariusz `e2e/development.spec.ts` zaczyna nową postacią przez zwykłe UI,
idzie do trenera, przechodzi rzeczywistą trasę wypożyczonego profilu, porównuje
bajty zapisu właściciela i przeładowuje stronę. Nie wstrzykuje flag postępu.
Zdefiniowany dla czterech ras, Canvas i Software WebGL. Wyniki nie wynikają z samej
obecności scenariusza; wykonania i zrzuty znajdują się w dzienniku 28.10.

### Potwierdzony brak miejsca dla potwora w podglądzie v1

Na czystym `3ffd46c7` odtworzono timeout Mędrca w `liveEnemy` bez błędów konsoli.
Zapisano rzeczywiście rezydentne identyfikatory tekstur i telemetryczny odczyt.
Dla **katalogu dobranego do zapisanego URL v1**, po dodaniu oczekiwanego potwora
i rezerwy 20 MiB, estymator wymaga 137,9630126953125 MiB. Stary limit 128 MiB
odmawiał `canAcquire`, zatem przeciwnik nie powstawał. Wstępne oszacowanie
150,47 MiB używało katalogu v2 i nie jest właściwą liczbą dla tego podglądu.

`assets/streamBudget.ts` ustala wspólny limit 192 MiB, identyczny z dotychczasowym
limitem aktualnego świata v2. Nie powiększa limitu v2 i nie zmienia spawnów,
geometrii ani parametrów przeciwnika. Regresyjny test przelicza rzeczywisty zestaw
z przechwyconego śladu na bieżących manifestach; nie podmieniono asercji Playwright
ani nie zmodyfikowano pomocnika `liveEnemy`. To limit szacowanej pamięci tekstur,
a nie pomiar całego RAM ani gwarancja FPS na telefonie.

`examRuntime.ts` jest osobnym adapterem prezentacji. Czysty `ExamAttempt` i sesja
nie importują katalogu graficznego. Sala ładuje tylko atlasy aktualnego bohatera,
UI i właściwe efekty — testy dla każdej rasy sprawdzają pułap poniżej 64 MiB
zadeklarowanych tekstur i brak kopii miejskich budynków/przyrody. Oryginalna scena
pozostaje w pamięci; szczytowe zużycie na fizycznym telefonie wymaga osobnego pomiaru.

### Runtime dziedzictwa — kontrakty kolejnego checkpointu PR #55

- `development/heritage/types.ts`, `goals.ts`, `catalog.ts`: jawny graf 24 rozdziałów
  i 24 projektów; test sprawdza cykle, przepisy, źródła części i budżet tabel.
- `state.ts` oraz nadrzędny `development/state.ts`: ścisły stan, migracja v1 → v2,
  historia celów/zgód, ograniczone 64 surowe zdarzenia i trwałe biznesowe pokwitowania.
- `reducer.ts`: czysty wynik czynności. UI nie może przesłać „zaliczono eskortę”,
  „zobaczono potwora” albo „trafiono”; te źródła potrzebują dowodu runtime.
- `runtime.ts`: fizyczne warunki, routing do stolicy, cały kandydat Player i CAS.
  `equipment.ts` rozdziela ATK osobistej broni od starego miecza/upgrade.
- `projects.ts`, `Navigation.setLocalObstacles`: lokalna nakładka kolizji, bez mutacji
  współdzielonych danych wygenerowanej planety. `render.ts`: culling i zwalnianie
  markerów/technicznych konstrukcji; minimapy dostają tylko aktualne ukończone projekty.
- `development/targets.ts`, `heritage/restraint.ts`: cele w pamięci, realny port kita
  i pociski, okna zatrzymania i poddanie; po śmierci/zmianie wnętrza są czyszczone.
- `HeritagePanel` i `HeritageWeaponCard`: wewnątrz dotychczasowych okien; brak zmiany
  joysticka, przypisań, pozycji HUD, kamery, hostingu i prywatnego `/test`.

Regresja Pyry: `SuperiorSaveStore` sprawdza wymiary `cityRoom(interior, affinity)`,
a nie stałe wymiary. Od 05.11.2026 pokoje wszystkich specjalnych budynków, także kuźni Pyry, mają
1920 × 1280 (wcześniej 960 × 760 i 540 × 1100); poprawny zapis (np. x=1000, y=1100)
musi się wczytywać. Testy obejmują też błędne współrzędne i zachowanie oryginału.
`e2e/development-heritage.spec.ts` nie ustawia flag postępu: zaczyna nową postacią,
kończy stary prolog przez UI, idzie do kolejnych obiektów, wybiera odpowiedzi,
wykonuje procedurę, odbiera broń, zakłada ją i odświeża. Wyniki na poszczególnych
migawkach oraz niezależnie czerwone CI zapisano w dzienniku, bez uśredniania do PASS.

### Lokalne pomiary instalacji i zasięg zwykłego ataku (PR #55, 28.10)

`heritage/scanner.ts` jest odczytowym kontrolerem w pamięci sesji. Skaner wymaga
Androida i faktycznie podłączonego `mn-scanner`, istniejącego rozpoczętego projektu,
tej samej przestrzeni i LOS. Lista obejmuje wyłącznie znane instalacje do 650 j.,
odczyt wymaga interakcji do 130 j. Oddalenie, przeszkoda, śmierć, odłączenie modułu,
zmiana postępu i ponowne uruchomienie unieważniają wynik. Nie zapisuje odkryć,
nie przyznaje praktyki i nie zwiększa HP/KI. Panel znajduje się wewnątrz istniejącego
Dziedzictwa, bez zmiany HUD lub sterowania. Test integracyjny najpierw legalnie
kończy H-N01, odbiera skaner i podłącza go istniejącym poleceniem warsztatu.

`Kit.basicRange` oddziela zasięg zwykłego strzału od `stats.range` stosowanego przez
pozostałe umiejętności. Ten sam odczyt używają strzał Androida, gotowość celu w HUD,
rozpoczęcie istniejącego autoataku i podgląd statystyk. Optyka nadal nie wydłuża A1/B1/C1;
pozostałe rasy mają niezmieniony zasięg. Nie dodano nowego rodzaju autoataku.

`heritage/escort.ts`: stabilne krótkie odcinki przez istniejące `Navigation.path/step`,
sprawdzenie osiągalności, cache tras per sesja, prędkość spokojnej dostawy 100 j./s
(bohater bazowo szybszy), krok najwyżej 100 ms jak istniejący ruch. Aktor ma
oddzielną prezentację w `HeritageMarkers`, istniejące idle/walk NPC, culling i
sprzątanie. Nie jest wrogim `Foe`, nie uczestniczy w nagradzanych zabójstwach.
Punkt kontrolny pochodzi z należącego do runtime kontrolera, wymaga kolejnego numeru,
właściciela, aktualnej pozycji i LOS. Udany CAS dopiero podnosi licznik; nieudany
zostawia NPC przy punkcie do ponowienia. Zapis używa istniejącego pola celu
`sequence` i nie dodaje nowej wersji koperty ani osobnego storage. Nieprawidłowy
licznik aktywnej eskorty jest odrzucany bez nadpisywania bajtów.

`e2e/heritage-delivery.spec.ts` zaczyna nowym Planetarnym, wykonuje prolog, H-V01,
P-V1, H-V02, odświeża po pierwszym punkcie dostawy i sprawdza broń drugiego stopnia.
Odczytuje zapis do asercji, ale nie wpisuje flag, statystyk ani pozycji. Scenariusz
jest podłączony do obu istniejących rendererów; wynik musi być zapisany po wykonaniu.

Regresja dostawy zatrzymuje helper po **jednym** odcinku: wielofazowe dojście do
budynku mogło automatycznie podążać za kolejnymi zmieniającymi się waypointami i
skończyć przy następnym zadaniu, fałszywie porównując jego licznik z licznikiem
eskorty. Test potwierdza numer etapu i punktu przed reloadem. Dowody i wcześniejsza
porażka są w dzienniku 28.10; asercji nie osłabiono.
`development-mobile.spec.ts` sprawdza dotykowe zakładki i rzeczywisty ruch po
zamknięciu panelu dla czterech ras. W pionie Superior pokazuje istniejący ekran
obrotu; test odtwarza obrót, nie obchodzi blokady. Osiem przypadków Canvas przeszło
na grze `924ff66f`. To nie dowód pracy na fizycznym telefonie.

### Odbiorcy obrażeń poza graczem — partia zamykająca 28.10

`monsters/receivers.ts` definiuje `MonsterReceiver`. Istniejący `MonsterSystem`
obsługuje do ośmiu jawnie zarejestrowanych, żywych odbiorców; odrzuca duplikaty
identyfikatorów i ciał, alias gracza oraz nieprawidłowe HP/pozycje. Cel wybierany
jest jawnie, bez zmiany sterowania. Rozpoczęty windup/pocisk zachowuje odbiorcę;
wyrejestrowanie unieważnia kontakt i odsyła skupionych wrogów. Strefy i AoE
rozliczają odbiorców raz, zachowując jeden mnożnik ataku. Cleanup usuwa rejestracje.

`development/heritage/protectedActor.ts` to fundament przyjaznego ciała z własnym
HP, DEF i istniejącym `PlayerFx`, rzeczywistym DOT i ruchem pull przez nawigację.
Nie pożycza tarcz gracza, nie przyznaje XP i nie resetuje jego zasobów.
**Runtime zadań jeszcze go nie tworzy: bojowe eskorty i cele ochrony NIE są gotowe.**
Polskie etykiety statusów przeniesiono bez zmiany znaczenia do `monsters/fx.ts`.
Zachowano dotychczasowe taktowanie FX na granicy miasta: sprawdzenie bezpieczeństwa
nie może zatrzymywać zegara pulsu gracza. Odtworzony błąd zegara i jego regresja
są w [dzienniku](zmiany/2026-10-28/ZMIANY.md#zamknięcie-partii--odbiorcy-obrażeń-i-dowody-qa).
Nie zmieniono HUD, inputu, atlasów, geometrii, kanonicznych statystyk ani formatów zapisu.

## Integracja rozwoju i treningu — 29.10.2026

Połączenie PR55/61 na polecenie właściciela zachowuje `player.development`,
`player.combatTraining` i `player.statOverrides` jednocześnie. Wspólny writer
klasyczny9 oraz Superior5 czytają wszystkie wcześniejsze formaty obu gałęzi,
wykonują kopie źródła i odrzucają zapis usuwający istniejący rozwój lub trening.
Klasyczny9 waliduje aktualny schemat rozwoju, jeśli występuje; nie wymaga go od
postaci, która jeszcze nie rozpoczęła rozwoju. Tym samym drugi zapis zwykłej nowej
postaci nie jest mylnie blokowany na podstawie samego numeru wersji koperty.
Nowy test `branch-integration.test.ts` obejmuje tę integrację i oba powtórne zapisy.

Dokładne rozbieżności gałęzi i zakres integracji: [dziennik29.10](zmiany/2026-10-29/ZMIANY.md#integracja-oczekujących-gałęzi-na-polecenie-właściciela).
Nie jest to ukończenie zaległych późnych rozdziałów ani wykonanie migracji backendu.

## Architektura i wdrożenie globalnego serwera multiplayer oraz Centrum Monitoringu — 31.10.2026

Przygotowano pełną specyfikację wdrożeniową autorytatywnego serwera multiplayer,
zoptymalizowany schemat bazy danych PostgreSQL 17 (`Schema v2`) oraz rozbudowane
**Centrum Monitoringu Serwera, Zasobów i Graczy na Świecie** w panelu `/admin`
bez żadnej ingerencji w działające systemy obecnej gry lokalnej/chmurowej.

### 1. Zasada bezinwazyjności wobec bieżącej gry (Dual-Mode Architecture)

- Obecna pętla gry (`src/game/session.ts`, `src/game/world/generated/superiorRuntime.ts`,
  zapisy klasyczne v9 i Superior v5 oraz synchronizacja `accountsDb`) pozostaje w 100%
  nienaruszona.
- Warstwa multiplayer jest projektowana jako opcjonalny adapter transportowy uruchamiany
  wyłącznie po jawnym włączeniu flagi serwera; przy jej braku klient działa identycznie
  jak dotychczas, bez dodatkowych połączeń sieciowych i bez obciążania klatek renderowania.

### 2. Optymalizacja bazy danych pod brak spadków FPS i niski ping (`deploy/multiplayer/`)

Pliki wdrożeniowe bazy znajdują się w `deploy/multiplayer/`:

- [compose.yml](../deploy/multiplayer/compose.yml) — kontener `postgres:17-alpine` w izolowanej
  sieci prywatnej (`internal: true`, brak otwartych portów publicznych), z parametrami niskiej
  latencji:
  - `jit=off` — wyłącza kompilację JIT w PostgreSQL, eliminując skoki opóźnień 50–150 ms na
    krótkich zapytaniach OLTP pętli serwera,
  - `shared_buffers=256MB`, `effective_cache_size=768MB`, `work_mem=8MB`, `maintenance_work_mem=64MB`,
  - `wal_compression=lz4`, `random_page_cost=1.1`, `effective_io_concurrency=200`, `track_io_timing=on`.
- [001-foundation.sql](../deploy/multiplayer/init/001-foundation.sql) — tabele trwałe ACID (`WAL`):
  `game.accounts`, `game.characters`, `game.character_snapshots` (z optymistyczną blokadą CAS
  `revision = revision + 1`), `game.inventory_instances`, `game.operations` (idempotentny klucz
  operacji) oraz `game.outbox`.
- [002-global-multiplayer-optimization.sql](../deploy/multiplayer/init/002-global-multiplayer-optimization.sql) —
  rozszerzenie `Schema v2` dla globalnej rozgrywki czasu rzeczywistego:
  - **Tabele ścieżki gorącej (`UNLOGGED` + `fillfactor = 70`):**
    - `game.active_sessions` — przechowuje bieżące pozycje `(x, y)`, wektory prędkości `(vx, vy)`,
      wyliczaną komórkę siatki przestrzennej `cell_x = floor(x / 512)`, `cell_y = floor(y / 512)`,
      HP/KI, stan walki (`safe`, `combat`, `exploring`, `interior`), ping (`ping_ms`) oraz `fps`
      dla wszystkich 10 lądów Superior (`verdant`, `aether`, `nexus`, `pyra`, `island-1`..`island-6`).
      Dzięki `UNLOGGED` PostgreSQL pomija zapis WAL na dysk przy aktualizacjach pozycji 10–20 Hz,
      a `fillfactor = 70` zapewnia aktualizacje `HOT` (_Heap-Only Tuple_) w obrębie tej samej strony
      pamięci RAM.
    - `game.server_nodes` — bieżąca telemetria węzłów serwera (`cpu_percent`, `mem_used_mb`,
      `tick_p50_ms`, `tick_p95_ms`, `tick_p99_ms`, `avg_ping_ms`, `p95_ping_ms`, `packets_in_sec`,
      `packets_out_sec`, `db_pool_active`, `db_pool_idle`).
  - **Indeks pokrywający AOI (`Index-Only Scan`):**
    - `active_sessions_aoi_idx ON game.active_sessions (world_id, cell_x, cell_y) INCLUDE (...)` —
      zapytania o graczy w sąsiedztwie (`game.query_aoi`) są obsługiwane wyłącznie z pamięci
      indeksu bez sięgania do tabeli.
  - **Procedury składowane pojedynczego przebiegu (`Single-Roundtrip RPC`):**
    - `game.batch_sync_positions(p_node_id, p_region, p_rows jsonb)` — aktualizuje do 500 pozycji
      graczy w jednym wywołaniu SQL (eliminacja problemu N+1 zapytań w pętli ticku 20 Hz),
    - `game.query_aoi(p_world_id, p_cell_x, p_cell_y, p_radius)` — zwraca graczy w promieniu
      $(2R+1)\times(2R+1)$ komórek 512×512,
    - `game.record_node_heartbeat(...)` oraz `game.append_server_log(...)`.
  - **Historia metryk i logi z indeksami `BRIN`:**
    - `game.server_metrics_history` oraz `game.server_logs` korzystają z indeksów `USING brin(recorded_at)`,
      co minimalizuje narzut zapisu przy ciągłym strumieniu logów i metryk.

### 3. Procedura wdrożenia serwera i bazy danych multiplayer krok po kroku

1. **Weryfikacja i instalacja bazy na prywatnym VPS:**
   - Skrypt [install.sh](../deploy/multiplayer/install.sh) tworzy katalogi z uprawnieniami `0700`,
     generuje klucz `secrets/owner_password` (jeśli nie istnieje), uruchamia `compose.yml`,
     aplikuje migracje `001-foundation.sql` oraz `002-global-multiplayer-optimization.sql`,
     wykonuje test transakcyjny [verify.sql](../deploy/multiplayer/verify.sql) (sprawdzający CAS,
     odrzucenie duplikatów, `batch_sync_positions`, `query_aoi`, `record_node_heartbeat` i brak
     nadmiernych uprawnień `ki_game_server`), a następnie wykonuje kopię `pg_dump` i próbne
     odtworzenie `pg_restore` na bazie tymczasowej.
   - Zdalne uruchomienie przez GitHub Actions opisuje workflow
     `multiplayer-database.yml`.
2. **Architektura pętli autorytatywnego węzła gry (Game Node 20 Hz):**
   - **Pętla symulacji (20 Hz / budżet 50 ms):** węzeł przyjmuje wejścia ruchu/akcji graczy przez
     WebSocket, waliduje kolizje na tym samym siatkowym modelu nawigacji (`browserNavigation`),
     rozlicza walkę w pamięci RAM i rozsyła delty stanu wyłącznie do subskrybentów sąsiednich
     komórek AOI 512×512.
   - **Ścieżka gorąca (co 500 ms / 2 Hz):** węzeł wywołuje asynchronicznie (poza wątkiem klatki)
     `SELECT game.batch_sync_positions(...)` oraz `SELECT game.record_node_heartbeat(...)`.
   - **Ścieżka zimna ACID (co 15–30 s oraz przy zmianie krainy/handlu/wylogowaniu):** węzeł zapisuje
     trwałą migawkę `UPDATE game.character_snapshots SET revision = revision + 1, ... WHERE character_id = $1 AND revision = $2`.
   - Dzięki całkowitemu rozdzieleniu renderowania klienta (60 FPS z interpolacją pozycji) od
     asymchronicznego zapisu wsadowego do tabel `UNLOGGED`, baza danych nigdy nie blokuje klatki
     animacji ani pętli ticku serwera.

### 4. Zakładka „Serwer” w Panelu Administratora: tylko wartości zmierzone (16.11.2026)

Wcześniejsze „Centrum Monitoringu” (`AdminMonitoringCenter`, `adminTelemetry.ts`) mieszało dane zmierzone z wymyślonymi: obciążenie CPU,
pamięć, ping, pakiety i liczba obiektów były liczone wzorami z liczby graczy, status „serwer ONLINE” był zapisanym ustawieniem w
`localStorage`, na mapie świata pojawiali się symulowani gracze, a odczyt bazy szedł przez funkcję serwerową ze starą autoryzacją, więc
przy jej błędzie panel pokazywał „BRAK POŁĄCZENIA” i zera. Zastąpiła je zakładka oparta wyłącznie na pomiarach:

- **Źródło:** `GET /ws/admin/runtime` ([runtimeStatus.ts](../src/server/runtimeStatus.ts), obsługa w [gameServer.ts](../src/server/gameServer.ts)), tylko dla
  administratora i GM (to samo logowanie co reszta panelu, odczyt bez zapisu, `Cache-Control: no-store`). Odpowiada proces, który faktycznie ma
  połączenie z bazą, sesje graczy i backend gry Android.
- **Serwer gry:** nazwa, węzeł, port, czas pracy, gracze przeglądarkowi i Android (z podziałem na krainy), tick (mediana i p95), pakiety/s, gotowość usług.
- **Proces:** obciążenie (load 1 min / rdzenie), pamięć RSS i limit kontenera (cgroup), sterta, wersja Node.
- **Baza:** połączenie oceniane zapytaniem `SELECT version()…`, opóźnienie, wersja, rozmiar, połączenia/maksimum; **liczniki tabel osobno**: brak uprawnień do jednej tabeli
  nie oznacza już „brak połączenia”, tylko „nie udało się odczytać: powód” przy tej pozycji. Wartość nieodczytana to „brak danych” z powodem, nigdy zero.
- **Gra Android:** aktywne wydanie, minimalna wersja klienta, tryb serwisowy, liczba wydań i zapisów, ostatni zapis.
- **Mapa świata** ([AdminWorldMap.tsx](../src/components/admin/AdminWorldMap.tsx)): warstwa „Gracze” pokazuje wyłącznie graczy połączonych z serwerem (lista z tego samego odczytu).
- **Usunięte:** symulacja graczy (boty), edytor fikcyjnych węzłów i przyciski Start/Stop/Restart/Drenaż zmieniające tylko zapisane ustawienie, wymyślone telemetrie,
  `serverControl.functions.ts`, `databaseStatus.ts`. Autostart serwera w procesie aplikacji (`managedServer.ts`, `GAME_SERVER_AUTOSTART`) pozostaje.
- **Testy:** `src/test/runtime-status.test.ts` (reguły odczytu, autoryzacja, prawdziwy PostgreSQL gdy ustawiono `KI_ACCOUNTS_TEST_DATABASE_URL`),
  `src/test/admin-server-status.test.tsx` (widok).

### 5. Bezterminalowe sterowanie serwerem gier z Panelu Administratora (01.11.2026)

Wdrożono kompleksowy mechanizm uruchamiania, zatrzymywania, restartowania i parametryzowania serwera WebSocket bezpośrednio z poziomu interfejsu graficznego panelu administratora (`/admin`), eliminując konieczność logowania się przez terminal SSH:

- **Silnik orkiestracji procesów Node.js ([managedServer.ts](../src/server/managedServer.ts)):**
  - Obiekt `managedGameServer` zarządza cyklem życia fizycznego procesu serwera gier [gameServer.ts](../src/server/gameServer.ts).
  - Płynne zatrzymywanie procesów z obsługą sygnałów `SIGTERM` oraz wymuszonego `SIGKILL` (timeout 5 s) zapobiega powstawaniu procesów-zombie i blokowaniu portu TCP.
  - Buforowanie ostatnich 200 linii logów stdout/stderr z emisją zdarzeń w czasie rzeczywistym.
  - Obsługa trybu autonomicznego (RAM) w przypadku braku połączenia z bazą oraz wsparcie dla dedykowanej bazy PostgreSQL połączonej przez WireGuard VPN / `DATABASE_URL`.
- **Stan 16.11.2026:** funkcje serwerowe sterujące (`serverControl.functions.ts`) i przyciski Start/Stop/Restart w panelu zostały usunięte, bo w produkcji zmieniały tylko zapisane
  ustawienie albo próbowały uruchomić drugi proces na zajętym porcie; panel pokazuje wyłącznie zmierzony stan (pkt 4). Pozostał autostart serwera w procesie aplikacji.
- **Oczyszczenie kodu z metadanych i komentarzy:**
  - Usunięcie wszystkich odwołań, telemetrii edytora, tokenów środowiskowych i komentarzy powiązanych z zewnętrznym edytorem Lovable w całej aplikacji.

## Trwała postać serwera — pierwsza partia, 01.11.2026

Gałąź `feature/server-owned-characters` od `main@2e1f5438`. To fundament,
**nie ukończony autorytatywny runtime i nie przełączenie klienta na online**.
`src/server/characters/repository.ts` zapisuje nowe postacie i checkpointy w
prywatnym PostgreSQL. Tożsamość pochodzi z `accountVerifier` (`/auth/v1/user`),
nie z accountId dostarczonego przez klienta. API `/ws/characters` przyjmuje przy
POST wyłącznie race/name; GET listuje własne postacie lub czyta jedną po UUID.
Nie ma publicznego endpointu zapisu złota, XP, przedmiotów lub checkpointu.

`003-online-character-state.sql` to jawna aktualizacja istniejącej bazy, NIE
kolejny init ignorowany na istniejącym wolumenie. Zachowuje stare tabele i dane.
Nowe `online_character_state`/`online_character_operations` mają FK, indeksy PK,
rewizję, limit JSON i przywileje wyłącznie dla grup serwerowych/read-only. Brak
publicznego portu bazy lub nadawania uprawnień kontom przeglądarkowym.
`repository.commit` jest wewnętrznym interfejsem zaufanej symulacji. Atomowo
zapisuje stan i wynik operacji. Blokada wiersza + expectedRevision chronią konflikt;
ID operacji + digest chronią przed ponownym wykonaniem, a inna treść pod starym
ID jest odrzucana. Kontrola właściciela poprzedza nawet odczyt wcześniejszego ACK.
Tworzenie konta nie wymaga UPDATE przywileju nad game.accounts.

Envelope `server-character-1` zawiera walidowany Player i JSON runtime. Runtime
musi później przechować stan przeciwników/respawnu, cooldowny i kontekst świata;
sam Player nie wystarcza. Obecne tworzenie używa `newPlayer`, bez importu lokalnych
postaci. Przed włączeniem klienta konieczne jest utworzenie w prawidłowym punkcie
Superior przez adapter symulacji. Nie włączać tej partii jako pełnego multiplayera.

GameServer sprawdza prawdziwe SELECT1 przed stwierdzeniem połączenia DB i nie
wypisuje URL bazy ani surowych błędów połączenia. API trwałych postaci oddaje503,
jeśli brakuje bazy, schematu lub konfiguracji kont; brak fallbacku RAM w tym API.
Health zawiera characterPersistenceReady, opisujący inicjalizację tego modułu;
każdy odczyt/zapis nadal musi obsłużyć utratę bazy. Istniejący protokół WS i jego
klient pozostają starym trybem pozycyjnym, nadal wymagającym zabezpieczenia.

### Kontynuacja — wymagane przed przełączeniem graczy

1. Zweryfikować wspólnie z Argonem aktualny main i jego zmiany zarządzania procesem.
2. Adapter GameSession dla świata Superior: identyczna geometria/nawigacja, miasta,
   spawn ledger i serwerowy zegar. Nie uruchamiać graczy na uproszczonej starej mapie.
3. Wpiąć zweryfikowany token i własność postaci do WS. Usunąć zaufanie do accountId,
   level, HP/KI i współrzędnych z klienta; zweryfikować także istniejące funkcje admina.
4. Serwer wykonuje walidowane polecenia ruchu/walki/interakcji/treningu/handlu;
   klient nie wysyła gotowych nagród. Dołączyć lease aktywnej postaci między węzłami,
   reconnect, snapshoty pełnego runtime, serializację komend i ACK po commicie.
5. Nowy selektor postaci czyta API serwera; sesja gry renderuje zatwierdzony stan.
   Nie używać localStorage jako źródła postępu. Przy braku sieci zatrzymać rozgrywkę
   i pokazać reconnect; nie zamieniać awarii na dalszą lokalną grę.
6. Dopiero po pełnym przepływie: migracja003 na VPS, prywatny runtime DB login,
   trwały wolumen/kopie i konfiguracja Auth, kontrolowane włączenie trybu online.
   Nie usuwać starych testowych danych — zgoda właściciela na nowe postacie nie
   wymusza kasowania istniejących bajtów.
7. Testy restartu procesu/bazy, dwóch klientów, przerwanego commitu, utraty sieci,
   manipulacji XP/przedmiotami i powtórzeń nagród; realne cztery rasy i mobile.

Polecenie testu repozytorium: `KI_ONLINE_TEST_DATABASE_URL=<izolowana-baza> npx tsx
scripts/qa-online-characters.ts`. Wymaga istniejących schema001 +003, NIE produkcji.
Skrypt używa roli ki_game_server, nie przywilejów postgres przy operacjach repo.
Faktyczny test:16/16 na PostgreSQL17 (Docker/tmpfs);3 testy weryfikatora kont i9
istniejących testów multiplayer/processów. Pełny stan i status: dziennik01.11.

### Wspólna geometria i adapter serwera Superior — druga partia 01.11

`simulationWorld.ts` wydziela istniejącą konstrukcję world/cities/heritageHome
z superiorRuntime. Browser korzysta z tej samej funkcji; nie tworzono drugiej,
uproszczonej mapy. `src/server/characters/superiorSimulation.ts` wczytuje pliki
z public/game/worlds/superior-v2 przez ten sam loadBrowserFeature (manifesty,
SHA i browserNavigation). Świat v2 wybiera jawnie, bez Node fallbacku WORLD_V2.
Fetcher nie przyjmuje zewnętrznych adresów ani ścieżek spoza katalogu świata.

GameSession działa na serwerze bez Phaser/DOM/localStorage. Prywatny port RAM
jest buforem symulacji, nie trwałym repozytorium i nie zastępuje commit PostgreSQL.
SuperiorSaveStore zachowuje format5, identyfikator właściciela broni i spawny;
streamSpawns pracuje bez ładowania tekstur. Serwerowy zegar jest w checkpointcie,
a tabela snapshotów dopuszcza współrzędne Superior do131072 zamiast starego65536.
Podstawowe intencje mają ścisły OnlineCommandSchema: brak dowolnych pól statystyk,
komend staff i nieskończonych współrzędnych. Walidacja schematu nie zastępuje
kontroli zasięgu/kosztów w GameSession.

Ta partia **nie jest jeszcze kompletną trwałą sesją online**. Adapter nie został
podłączony do socketów/klienta ani produkcyjnego tworzenia postaci. Brakuje:

- trwałego checkpointu cooldownów i efektów oraz bezpiecznej polityki przerwanych
  kanałów; obecny capture nie gwarantuje odtworzenia pełnego stanu walki;
- lease pojedynczej aktywnej postaci, kolejki poleceń, atomowych ACK po commicie,
  zatrzymania na błędzie DB i bezpiecznego reconnectu;
- pełnego zestawu intencji rozwoju/heritage, zadań V2 oraz podróży między lądami;
- uwierzytelnionego protokołu online i zastąpienia lokalnej symulacji klienta
  renderingiem/predykcją zatwierdzanego stanu; blokady fallbacku offline;
- migracji i konfiguracji VPS oraz testów dwóch przeglądarek i awarii procesu.
  Nie aktywować adaptera jako produkcyjnego serwera walki przed tymi kontrolami.

Regresja:31testów w6plikach PASS, w tym4rasy na realnych danych Superior v2,
rzeczywisty ruch przez GameSession i odtworzenie checkpointu, odrzucenie manipulacji
oraz dotychczasowe zapisy/spawny/postacie. TS3konfiguracje, celowany lint i build
PASS. Nie wykonano jeszcze E2E nowego przepływu online — nie ma podłączonego UI.

### Kandydat serwerowej rozgrywki PvE — trzecia partia 01.11, PR #69

Status 01.11: PR #69 jest **scalony do `main` i działa na produkcji Aruba**
(`/ws/online` wymaga tokenu konta; stary `/ws` zamyka połączenie kodem 1008).
Sekcja powstała jako opis gałęzi `feature/server-owned-characters`; poprzednie dwie
sekcje pozostają historią ich dostaw.

- Produkcyjny `Index` wymaga konta i pobiera listę/tworzy postacie przez
  `/ws/characters`; połączenie `/ws/online` otwiera wybraną postać. Brak bazy,
  uwierzytelnienia, odpowiedzi lub utrata socketu pokazuje błąd z ponowieniem.
  Nie uruchamia lokalnego GameSession ani synchronizacji lokalnego zapisu do chmury.
  Starsze zapisy pozostają nietknięte. `LegacyIndex` służy wyłącznie oddzielnemu
  dokumentowi `scripts/playtest.html`, który nie jest trasą publikowanej gry.
- `OnlineSession` ma kolejkę z limitem32, lease UUID na15s odnawiany w commicie,
  kontrolę rewizji oraz trwałe potwierdzenia operationId/digest. ACK i frame
  powstają po transakcji PostgreSQL; błąd zapisu zamyka symulację bez publikowania
  niezatwierdzonego stanu. Powtórzenie polecenia także po reconnect sprawdza receipt
  przed jego wykonaniem. Ticki nie tworzą osobnych wierszy receipts.
- Klient wysyła kierunek/polecenie, nigdy HP, KI, XP, złoto, gotowy ekwipunek,
  pozycję jako potwierdzony stan ani upływ czasu. Ruch manualny ma limit odświeżania
  20Hz i wygaszenie wejścia po200ms czasu symulacji. Zegar pochodzi z procesu
  serwera; skok pojedynczego kroku jest ograniczony do250ms. Koszty, kolizje,
  AI, walka, łupy, XP, zadania i usługi nadal przechodzą przez istniejący GameSession.
- Phaser jest adapterem prezentacji/wejścia: prywatny RAM seed z checkpointu
  przygotowuje tę samą mapę i assety. Nie odczytuje lokalnej postaci i nie wykonuje
  drugiej symulacji. Lokalne override'y świata nie są autorytetem online.
  Zwykły HUD/joystick/klawisze pozostają; dwa wcześniejsze relay clients są wyłączone
  w tym runtime. Blur anuluje intencje ruchu; watchdog6s blokuje grę bez nowych ramek.
- `createQuestTracker` izoluje zadania V2 na postać; serwer zapisuje je razem
  z postacią i przyznaje nagrody. Browser ma tylko mirror i wysyła intencję startu.
  Rozwój/dziedzictwa oraz podróże mają ścisłe schematy. Egzamin jest serwerową
  sesją pożyczoną: ruch/ciosy/ładowanie węzła i wynik oblicza serwer; browser
  nie przesyła zaliczenia ani liczby sukcesów. Zerwanie/proces restart przerywa
  niezapisany egzamin bez przyznania nagrody.
- Snapshot obejmuje cooldowny, buffy, tarcze, zasoby rasowe, efekty kontroli i DOT,
  cooldown mikstury/ataku/uniku, zegar oraz ledger spawnów. Wykonywalne callbacki
  i kanały nie są serializowane. Restart przerywa kanał/zaplanowany callback,
  zachowując zapłacony koszt i cooldown. Nie deklarujemy odtworzenia klatka w klatkę
  aktywnego pocisku/kanału po awarii procesu.
- Auth jest sprawdzany przez skonfigurowane `/auth/v1/user`; odnowienie tokenu
  i ponowna weryfikacja działają podczas sesji. Staff pochodzi z chronionych
  `user_roles`, nie z metadanych użytkownika. RPC Start/Stop/status wymaga admina
  również na serwerze. Właściciel postaci nie otrzymuje dostępu do edycji surowego JSON.
- Obecność pobliskich graczy (maks.16 w promieniu1800 na tym samym lądzie) pochodzi
  z serwerowych pozycji. Adminowy radar/licznik otrzymuje rzeczywiste sesje online.
  **Walki/ledger potworów są obecnie osobną instancją PvE każdej postaci.** Nie jest
  to wspólna symulacja potworów/PvP/party ani pełne MMORPG. Wprowadzenie wspólnych
  potworów wymaga osobnego właściciela świata, odbiorców obrażeń i podziału nagród;
  nie wolno po prostu połączyć tablic enemies ani naliczać AI raz na każdego gracza.
- Bezpieczne wycofanie postaci to `retired_at`, bez kasowania checkpointów.
  Aktywna postać nie może być wycofana; lease/retire są serializowane. Limit12
  aktywnych postaci na konto jest egzekwowany transakcyjnie. Pakiety mają limit16KiB,
  kolejka32 i120 wiadomości/s; zbyt wolny odbiorca ma limit4MB zaległych danych.
  WebSocket negocjuje kompresję pakietów powyżej1KiB (poziom3, bez zachowywania
  kontekstu, współbieżność2); nie zastępuje to pomiaru pasma i load testu.

#### Uruchomienie i cutover — wymaga oddzielnego zatwierdzenia

1. Odczytać świeży main/SHA, otwarty PR #69 i wynik CI. Zweryfikować bieżące kontenery
   read-only workflow `Coolify SSH access check` (brak sekretów w logu).
2. Mieć kopię DB i operatora odpowiedzialnego za przywrócenie. Jawnie zastosować
   schema003 i004, **nie polegać na init dla istniejącego wolumenu**.
   `deploy/multiplayer/prepare-online.sh` tworzy dump/checksum, zachowuje istniejące
   sekrety, tworzy LOGIN `ki_runtime` z członkostwem `ki_game_server` i prywatny
   `game-server.env`. Nie uruchamia aplikacji, nie publikuje portu i nie usuwa danych.
   Istniejący login bez zachowanego sekretu powoduje odmowę, nie automatyczny reset.
3. Aplikacja potrzebuje prywatnego połączenia z siecią DB i DATABASE_URL roli runtime,
   nigdy ki_owner/service_role. Przykładowy opt-in overlay to
   `docker-compose.online.yml`: `GAME_SERVER_AUTOSTART=1`, `GAME_ONLINE_REQUIRED=1`,
   public root `/app/.output/public`. Coolify używa własnego Compose — overlay nie
   zmienia go automatycznie. Zachować wszystkie ustawienia `/test`, klucze, domeny
   i konfiguracje innych aplikacji. Web nie dostaje dostępu do sieci DB.
4. Supabase Auth nadal używa bieżącego konta/projektu; nie jest to zgoda na osobny
   cutover Supabase/Storage. Backend bazowy Auth i nowe rekordy postaci w PostgreSQL
   są różnymi systemami. Stary edytor kopii cloud w GM nie edytuje tych nowych
   rekordów; komendy GM w aktywnej grze przechodzą przez serwer. Adapter administracji
   do nowych rekordów zrealizowano 01.11.2026 (`ServerCharacterManager` w `/admin`, `adminCharacterService.ts`), co zapewnia bezpośrednią edycję bazy PostgreSQL i akcje live na serwerze gry.
5. Demon uruchamia się raz przy pierwszym żądaniu aplikacji; Start/Stop jest
   serializowany. Admin Stop zostaje zatrzymany do jawnego Start/restartu procesu.
   Nieudany bootstrap pozostawia panel dostępny. Tryb wymagający online odmawia
   startu bez trwałego repozytorium; legacy relay jest zablokowany.
6. Po zatwierdzonym wdrożeniu sprawdzić `characterPersistenceReady`, faktyczne Auth,
   login runtime, dwie przeglądarki, cztery rasy, zmianę pozycji i odczyt po restarcie
   procesu aplikacji. Nie utożsamiać push/obrazu/green health frontendu z odbiorem gry.

Kontrole i screenshoty tej partii: [dziennik01.11](zmiany/2026-11-01/ZMIANY.md).
Workflow `Server-owned gameplay QA` uruchamia PostgreSQL17, pełny TS/unit/build,
kontrole repo/leases, produkcyjny GameServer i scenariusze Phaser; uploaduje logi,
trace i zrzuty na14dni. Autorytet kont jest w QA jawnie zastąpiony izolowanym
fixture; nie jest to test produkcyjnego logowania/SMTP ani fizycznego telefonu.
Nie wykonywano load testu250 graczy; maxPlayers to limit konfiguracji, nie pomiar.

### Ilustrowany katalog administratora — 01.11.2026

`AdminWorldEditor` pokazuje przy potworze klatkę idle z tego samego rejestru
assetów co gra (`monsterVisual`), kontynent, XP, złoto, odrodzenie i niezależne
szanse poszczególnych łupów. Podglądy atlasów wczytują się przez IntersectionObserver
dopiero przy widocznym wierszu, bez uruchamiania Phaser ani pętli animacji.
Przy przedmiocie/materiałach pokazuje przypisaną ikonę, wszystkie bonusy, pasywny
buff i progi zestawu oraz źródła: potwory z procentem, tabelę bossa z miejscem
i liczbą sztuk, receptury ze składnikami, nagrody ukończonych zadań i sklep bazowy.
`contentCatalog.ts` łączy wyłącznie dokładne ID runtime; podobna nazwa nie jest
dowodem dropu. Brak źródła jest opisany jawnie. Nagrody bossów pozostają opisane
jako osobny rejestr, a planowane przyszłe nagrody zadań nie są prezentowane jako
wdrożone. Edycja lokalnych override’ów nie publikuje definicji na serwerze gry.

QA: `npx vite build --config scripts/admin-catalog.vite.ts`, następnie
`ln -s ../public/game .admin-catalog-dist/game` i
`npx vite preview --config scripts/admin-catalog.vite.ts --host 127.0.0.1 --port 5189`.
W drugim terminalu: `node scripts/qa-admin-catalog.mjs`. Osobny dokument
`scripts/admin-catalog.html` jest wyłącznie harness-em QA, nie trasą produkcji
ani zmianą autoryzacji `/admin`. Build nie kopiuje całego public; symlink służy
jedynie lokalnemu odczytowi istniejących obrazów. Wyniki i zrzuty:
[QA katalogu](zmiany/2026-11-01/qa/admin-catalog/results.json).

## Lokalny asystent AI na CPU — 07.11.2026

Cel: darmowy asystent programisty na osobnej maszynie bez GPU (16 rdzeni, 32 GB RAM), niezależny od płatnych API. Skrypt `scripts/ops/local-ai-dev-install.sh` (Debian/Ubuntu, wymaga roota) instaluje llama.cpp zbudowany pod ten procesor, pobiera model GGUF i rejestruje usługę `llama-server`. Użytkownik `aidev` dostaje Qwen Code skierowany na lokalny serwer. `DRY_RUN=1` tylko wypisuje kroki; `smoke` mierzy prędkość działającej usługi.

- **Model domyślny:** `unsloth/Qwen3-Coder-30B-A3B-Instruct-GGUF`, plik `Q4_K_M` (ok. 18 GB). To model MoE: liczone jest ok. 3 mld parametrów na token, więc na CPU jest używalny. Zapasowo mniejszy model gęsty (zmienne `MODEL_REPO`, `MODEL_FILE`). Przed pobraniem sprawdzić, czy nie ma nowszego następcy.
- **Serwer:** tylko `127.0.0.1:8080` (dostęp z zewnątrz wyłącznie tunelem SSH), kontekst 32 768 tokenów, jedno zapytanie naraz, limit pamięci 28 GB, niski priorytet. Liczba wątków domyślnie równa liczbie rdzeni; na VPS z wątkami logicznymi sprawdzić mniejszą wartość (`THREADS`) pomiarem `smoke`.
- **Czego nie zweryfikowano:** skrypt przeszedł kontrolę składni i tryb `DRY_RUN`, a funkcja `smoke` test na atrapie serwera. Nie uruchomiono go na docelowej maszynie, nie zbudowano llama.cpp ani nie pobrano modelu (ok. 18 GB), więc prędkości w tej sekcji nie mają pomiaru. Spodziewać się rzędu kilkunastu tokenów na sekundę przy generowaniu i minut na wczytanie długiego kontekstu (szacunek).
- **Granice jakości:** dobry do małych zadań (testy, dokumentacja, zmiany w jednym pliku, proste refaktory), słaby przy zmianach przekrojowych, potoku grafik i trudnym debugowaniu. Nie zastępuje przeglądu człowieka.
- **Zasady pracy agenta:** osobny użytkownik Linuxa bez sudo, własny klon repozytorium, osobny token GitHub tylko do tego repo (gałęzie i PR), bez dostępu do sekretów produkcji. Obowiązuje `AGENTS.md`: bez scalania PR, publikacji, zmian konfiguracji produkcji i sterowania podem GPU bez zgody właściciela. Zmiany przechodzą bramkę jakości CI.
- **Nie uruchamiać na maszynie produkcyjnej gry:** model zajmuje ok. 18 GB RAM i wszystkie rdzenie podczas generowania.


## Próba migracji Godot 4 / Android — miasto Pyry, 15.11.2026

Osobna instrukcja projektu Android, zamówiona przez właściciela:
[ports/godot-pyra/README.md](../ports/godot-pyra/README.md). Jest dołączona także do
ZIP-a projektu i obejmuje instalację APK, eksport, architekturę oraz dalszą pracę.

Zlecenie właściciela: rozpocząć próbę przeniesienia KI Legends do Godot 4 na Androida,
na początek jeden kontynent, właściwie samo miasto; wybrano **Twierdzę Popiołu (Pyra)**.
Osobna gałąź `feat/godot-pyra-android-20261115` od `main@0b69c28e4b45a59f32251f5ac6d54e1365660d98`.
Projekt znajduje się w `ports/godot-pyra/project.godot`, używa **Godot 4.6.3**, GDScript,
`CharacterBody2D` i renderera **Compatibility** (OpenGL ES 3 na Androidzie).
Nie jest osadzoną stroną, eksportem HTML ani drugim silnikiem walki w obecnej aplikacji.
Kod gry WWW, infrastruktura, zapisy kont, `/test`, geometria Superiora i kanon są niezmienione.

**Zakres wdrożony w prototypie:** ruch WASD/strzałkami i joystickiem 360°, osiem kierunków
animacji istniejącej Legendy, lustrzane klipy, niezależna od renderowania fizyka 60 Hz,
kolizje stóp i budynków, warstwowanie po Y, osiem źródłowych NPC (dwoje na zewnątrz,
sześcioro we wnętrzach), rozmowy oraz sześć wejść i powrotów. Wnętrza mają oryginalne
obrazy i kontrakty `cityRoom` (1920×1280, meble/ściany, entry/exit/NPC/chest/dummy).
Sklep, kuźnia, sala, arena, depozyt i gospoda są lokacjami dostępnymi do oglądania i rozmów.
Handel, przedmioty w skrzyni, crafting, walka, umiejętności, questy i rozwój **nie są
jeszcze silnikami Godot** — nie przyznaje się fikcyjnych nagród ani postępu.

**Dane i grafika:** `scripts/godot/export-pyra-source.ts` czyta aktualny katalog zasobów,
kontrakty animacji i `acceptedSource` stolicy z `public/game/worlds/superior-v2/pyra/world.json`.
Nie uruchamia sesji gracza ani generacji świata. `scripts/godot/prepare_pyra.py` odtwarza
puste marginesy przyciętych atlasów, zachowuje origin i mirrored, pakuje klatki do arkuszy
najwyżej 2048×2048 oraz wypieka kafle podłoża/dróg z istniejących niezależnych tekstur.
To eksport materiałów i geometrii, bez generowania zastępczych ilustracji.
53 obiekty miasta współdzielą tekstury; całość ma 44 pliki tekstur i 16 kafli podłoża
najwyżej 512×512 px przy skali wypieku 0,75. Szacunkowy koszt pikseli tekstur aktywnego
widoku miasta: **75,05 MiB RGBA**, bez viewportu, UI, silnika i przejściowych alokacji.
Nie jest to pomiar RAM telefonu ani dowód FPS na Androidzie.

`data/source.generated.json` zachowuje definicje wejściowe, `city.generated.json` dane
lokalne portu, a `provenance.json` SHA-256 45 plików źródłowych i wyeksportowanych tekstur.
Pochodzenie i status praw pozostają zgodne z rejestrem repozytorium; eksport nie stanowi
nowego dowodu licencji. Ustawienia renderowania wnętrz (powiększenie bohatera i NPC)
powtarzają `mountGame`, a szybkość 170 j./s pochodzi z bazowej Legendy właściciela.

**Współrzędne:** źródło stolicy ma bezpieczne granice `(1350,950,2050,1750)` w lokalnym
układzie zaakceptowanej mapy. Port używa wycinka z marginesem, o początku `(1094,566)`;
pozycja lokalna = źródłowa − początek wycinka. `sourceWorld.superiorOffset` pozwala
odtworzyć globalne współrzędne kontynentu. Wypiek i punkty oparcia nie zmieniają kolizji.
Na granicy próby działają dodatkowe ograniczniki obszaru miasta; nie wygenerowano
zewnętrznego terenu ani potworów. Pełny kontynent będzie wymagał streamingu i regionalnego
sortowania sceny — obecne ograniczenie do miasta jest zamierzone.

**Wejście i zapis:** każdy wskaźnik ma osobny identyfikator; działanie/zakończenie prawego
palca nie zwalnia lewego. `canceled`, utrata fokusu, menu i rozmowa czyszczą przechwycenia.
HUD dostosowuje rozmieszczenie do safe area Androida i ekranów poziomych. `E`/prawy
przycisk uruchamia interakcję, Esc/Android Wstecz zamyka dialog lub opuszcza budynek,
F11 przełącza pełny ekran desktopu. Menu pozwala zapisać wyłącznie lokalny punkt próby.
Format `ki-godot-pyra-save-1`, atomowy plik `user://city-checkpoint-v1.json`, osobny katalog
`ki-legends-godot-pyra-prototype` i Android package `pl.kilegends.godot.pyra`.
Nie odczytuje się ani nie migruje zapisów WWW v5; nowszy/nieznany checkpoint pozostaje
nienadpisany. W menu dostępne są pełne licencje i copyright silnika przez API Godot.
Wiele postaci na urządzeniu: każdy zapis aktywnej postaci (`characterId`) trafia też do slotu
`user://characters/<id>.json` (`scripts/characters.gd`); przed wejściem do gry ekran
`character_select.gd` pyta, którą grać (od dwóch postaci), a MENU → ZMIEŃ POSTAĆ przełącza w grze.
Chmura trzyma do trzech zapisów na konto gracza (sloty serwera; administrator bez limitu, migracja `008-godot-android-slots.sql`): każda postać ma `cloudSlot`, rewizje
są liczone osobno dla slotu (`user://cloud.json`), logowanie na nowym urządzeniu odtwarza postacie z chmury.
Testy: `tests/characters_test.gd`, `tests/cloud_slots_test.gd`.

### Uruchomienie i odtworzenie eksportu

Otworzyć `ports/godot-pyra/project.godot` w Godot **4.6.3**, uruchomić F6/F5 albo:

```sh
godot --path ports/godot-pyra -- --fresh
npx tsx scripts/godot/export-pyra-source.ts
python3 scripts/godot/prepare_pyra.py
godot --headless --editor --path ports/godot-pyra --import
godot --headless --path ports/godot-pyra --script res://tests/smoke.gd -- --fresh --qa-output /tmp/pyra-qa
```

Eksport Android wymaga JDK 17/21, oficjalnych export templates Godot 4.6.3,
Android SDK (`platform-tools`, `platforms;android-36`, `build-tools;36.0.0`) i przyjętych
licencji SDK. Bez Gradle, NDK ani GPU serwerowego. Python wymaga Pillow, a konwerter
SVG używa obecnego `sharp` tylko wtedy, gdy źródłowy zasób jest SVG.

```sh
python3 scripts/godot/build_android.py --sdk /sciezka/Android/Sdk --java /sciezka/JDK --output /tmp/ki-legends-pyra-debug.apk
```

Skrypt eksportuje i weryfikuje podpis APK v2/v3; klucz debug pozostaje poza Git
(`~/.local/share/ki-legends-godot/debug.keystore`, opcjonalnie `--debug-keystore`).
Nie jest to wydanie Google Play. APK ma ARM64, min SDK 24 / target 36,
układ poziomy `USER_LANDSCAPE` i nie żąda internetu ani dostępu do pamięci zewnętrznej.
Przy przenoszeniu projektu na inny komputer należy osobno skonfigurować SDK i podpis;
plików kluczy nie dodawać do repozytorium. ZIP źródeł, jeżeli jest przygotowany,
nie zawiera `.godot`, buildów ani kluczy.

**Weryfikacja:** 6 testów Vitest porównuje dane, kolizje, pokoje, ramki animacji i SHA
z rzeczywistymi źródłami. `tests/smoke.gd` wykonuje 52 kontrole w natywnym Godot:
ruch, multitouch/cancel, dialog, przejście postacią do sali i rozmowa wewnątrz,
wszystkie wejścia/powroty, 30/120 FPS, round-trip checkpointu, ochrona nowszego formatu,
menu i viewporty 854×480 / 1280×720 / 1600×720. Headless nie renderuje, dlatego
osobno uruchamiany jest X11 + llvmpipe Compatibility z obrazami z viewportu silnika.
Workflow `godot-pyra.yml` odtwarza obie próby i publikuje materiały QA; nie wdraża gry.
Fizyczny Android, sterownik telefonu, faktyczna instalacja i zużycie baterii/RAM
pozostają **niezweryfikowane**. [Raport, APK i dowody](zmiany/2026-11-15/ZMIANY.md).

**Ekran startowy i ikona, wersja 0.2.0-pyra:** sceną startową jest teraz
`scenes/title.tscn`, ze znakiem KI, tytułem KI LEGENDS i napisem
„Powered by GODOT ENGINE”. Przycisk uruchamia istniejące miasto przez ładowanie
zasobu w tle; podwójna aktywacja, cancel i utrata fokusu nie uruchamiają dodatkowej
sceny. Dotyk jest zwalniany przed przekazaniem sterowania. Android ma własne
ikony standardową, adaptacyjną i monochromatyczną, z istniejącego faviconu KI.
Nazwa launchera: KI LEGENDS, kod wersji 2, pakiet i klucz debug bez zmian.
Cinzel pochodzi z obecnego repo, z dołączonym OFL i dostępem w menu licencji.
Testy rozszerzono do 64/64 headless oraz 64/64 natywnie. Pierwszy APK zachowano;
nowa dostawa jest w `deliveries/godot-pyra-android-20261115-title`.
[Instrukcja Android](../ports/godot-pyra/README.md).

### Godot 0.3.0-pyra — cały kontynent (15.11.2026)

Kontynuacja próby na gałęzi `ccr-ebbd6459-n7c5eg`: ten sam projekt `ports/godot-pyra`, ale świat jest teraz całą Pyrą
(geometria Superior v2, współrzędne świata), a nie jednym miastem. Teren to jeden shader (wagi biomów i maska lądu z
siatki 32 j., lawa, brzeg, drogi z maski 16 j., dziedzińce trzech miast), obiekty (~34,6 tys. po regułach
`pyraContinent.ts`) strumieniują się po chunkach 2048 j., kolizja to opublikowana maska marszu (`walk.bin`), a bohater
porusza się kinematycznie bez ciał fizycznych. Miasta i wnętrza używają układu stolicy z pierwszej próby. Dodano mapę
(globus 3D, atlas 2D, mapa kontynentu), bohatera z paczki 3.3.0 powiększonego o 15 % oraz Legendę (statystyki z aneksu,
drzewko 29 węzłów z rangami, Żar, 10 zdolności, forma KI; port `legend.ts`/`base.ts`) z manekinem treningowym.
Brak potworów i spawnów. `tests/smoke.gd`: 158 kontroli, headless i natywnie. Dane odtwarzają skrypty
`scripts/godot/prepare_continent_*.py`, `prepare_legend.py`, `tune_imports.py`, `write_provenance.py` (kolejność i
polecenia w [README Android](../ports/godot-pyra/README.md#5-odtwarzanie-danych-i-grafiki)). Fizyczny telefon, FPS i pamięć
urządzenia pozostają niezweryfikowane (pomiar desktopowy: 90–260 wywołań rysowania, ~133 MiB tekstur).

**0.4.0-pyra (15.11):** wstęp z ilustracją właściciela, ilustrowane drzewko zdolności i usługi miast: `economy.gd` (monety, plecak,
wyposażenie, sklep 4×, depozyt, gospoda, kuźnia) na danych `data/economy.json` z `scripts/godot/export-economy.ts`, ekran
`items_screen.gd`. 181 kontroli w `tests/smoke.gd`. Szczegóły i ograniczenia: [dziennik 15.11, pkt 14](zmiany/2026-11-15/ZMIANY.md).

**0.5.0-world (15.11):** `continent.gd` i `terrain.gdshader` są ogólne — jedna kraina to katalogi `data/lands/<id>/` i
`assets/lands/<id>/` z `scripts/godot/export-lands.ts` + `prepare_lands.py` (10 krain: cztery kontynenty i sześć wysp, ok.
197 tys. obiektów). Rasy: `race_kit.gd` (wspólne zasady aneksu) i `legend_kit.gd`, `planetary_kit.gd`, `sage_kit.gd`,
`android_kit.gd`; `race_screen.gd` wybiera rasę, `PyraGame.start_new_character` zaczyna w mieście rasy. Mapa ma przycisk
PODRÓŻ (`MapScreen.travel` → `PyraGame.travel_to`). Wnętrza i mieszkańcy czterech światów w `data/rooms.json` i
`data/actors.json`. Tekstury malowane są importowane jako stratny WebP (`tune_imports.py`), APK 100 789 166 B. 304 kontrole w
`tests/smoke.gd` (10 krain, wszystkie wnętrza kontynentów, cztery rasy, podróż z mapy). Szczegóły i ograniczenia:
[dziennik 15.11, pkt 15](zmiany/2026-11-15/ZMIANY.md).

**0.6.0-world (16.11):** podłoże krain jest wypalane do tekstur 512 j. (`continent.gd`, SubViewport), scenerię budują porcje
czasowe z tekstur ładowanych na wątkach, symulacja bohatera idzie w `_process`, wnętrza są prefetchowane; HUD i przyciski
dotykowe rysują się przez `cached_layer.gd` (odświeżanie po zmianie stanu). Mapy: `map_style.gd`, malowane mapy krain
(`prepare_land_maps.py`), globus z atmosferą i maską zaznaczenia. Wstęp: pozioma kompozycja (`prepare_intro.py`). 313 kontroli
w `tests/smoke.gd`. Szczegóły i ograniczenia: [dziennik 16.11](zmiany/2026-11-16/ZMIANY.md).

**16.11 (po 0.6.0, kod bez nowego APK):** `monster.gd` / `monster_manager.gd` — 41 potworów i ich zasady (statystyki, umiejętności,
cechy, słabości na klasy obrażeń z `race_kit.gd` `TAGS`), spawny z opublikowanych rejestrów; `quest_engine.gd` — 106 zadań i
dialogi (`export-quests.ts`); `audio.gd` — muzyka i efekty (`prepare_audio.py`); `economy.gd` — limity V2, zestawy, ulepszenia,
pięć stacji; `boss_script.gd` i `data/bosses.json` (8 bossów), `dungeon.gd` (22 jaskinie), `world_events.gd` (14 wydarzeń), `ambient_fx.gd` i dzień/noc w `city_game.gd`. 429 kontroli w `tests/smoke.gd`. Pełny opis w [README Android](../ports/godot-pyra/README.md) i
[dzienniku 16.11](zmiany/2026-11-16/ZMIANY.md).

**16.11 (0.9.0-online):** gra Android jest online — `src/server/godot/*` (manifest i paczki treści, zapisy w chmurze z rewizjami, obecność i czat, API admina), migracja
`deploy/multiplayer/init/007-godot-android.sql`, zakładka „Gra Android” w `/admin`, klient `scripts/{net,online,content,gate_screen,remote_players,chat_panel}.gd`,
paczki `scripts/godot/build_packs.py`. Serwer nie jest autorytatywny dla walki (to lokalna symulacja PvE). Testy: `src/test/godot-android.test.ts` (PostgreSQL),
`scripts/godot/e2e_online.py`, `scripts/godot/qa_admin_ui.py`. Szczegóły: [README Android, sekcja 2a](../ports/godot-pyra/README.md#2a-gra-online-konta-chmura-treść-z-serwera-panel-administratora).

## TEST SERWER i izometryczny podgląd Godota — 17.11.2026

`/admin` → **Gra Android** → **TEST SERWER — tylko administrator** używa dotychczasowego
pola `godot_android.settings.maintenance`; nie powstaje drugi adres ani baza danych.
Przełącznik i jego komunikat zapisuje wyłącznie administrator, z audytem serwerowym.
Przy włączeniu anonimowi, gracze i GM nie otrzymują dostępu do gry. `/konto` i `/admin`
pozostają dostępne. Sama deklaracja roli po stronie klienta niczego nie odblokowuje.

- `ServiceAccess` sprawdza role z bazy. Cache ustawień ma 500 ms; istniejące połączenia
  przeglądarkowe i obecność Androida ponawiają kontrolę co sekundę. Odrzucenie zamyka
  sesję z dotychczasowym zapisem, bez usuwania postaci. To blokada dostępu online,
  nie zdalne usuwanie wcześniej pobranej gry z odłączonego urządzenia.
- `/ws/godot/status` udostępnia komunikat i decyzje `canEnter`/`canPreview` dla
  aktualnego tokenu. Manifest, bezpośrednie GET/HEAD/Range paczek, operacje zapisów,
  API postaci i WebSocket są sprawdzane również na serwerze.
- `ServiceGate` zamienia stronę gry na konserwację i kontroluje stan co 5 s.
  Nowy Android kontroluje dostęp podczas gry co 3 s; po blokadzie wraca do bramki.
- `service_screen.gd` pokazuje administratorowi przycisk **PROTOTYP IZOMETRYCZNY · PYRA**.
  Oddzielny `World2D` nie używa zapisu, ekonomii, postaci ani questów głównej gry.
  Ponowna kontrola co 3 s zamyka podgląd po odebraniu uprawnień.

`python3 scripts/godot/prepare_service_preview.py` przenosi źródła samodzielnej próby
pod `res://service_preview/pyra/`, usuwa klasę globalną aktora i kod QA zapisujący pliki.
Generowany katalog jest ignorowany w Git; zasoby nie są utrzymywane w dwóch wersjach.
Eksport i builder paczek przygotowują go automatycznie. CI przygotowuje go przed importem.

APK **1.14 / versionCode 101** zawiera nową bramkę. Bootstrap pomija referencję do
starego rdzenia `c100`; pliki postaci pozostają w tej samej przestrzeni aplikacji.
Stary APK nie pobiera nowego kodu podczas konserwacji, dlatego ta zmiana wymaga
aktualizacji APK i wdrożenia serwera z nowymi decyzjami dostępu. Nie wystarczy publikacja
samotnej paczki `c100`. `build_android.py` porównuje certyfikat klucza z opublikowanym
APK przed eksportem i blokuje niezgodny podpis. Klucz nigdy nie trafia do Git.

Weryfikacja podglądu: `tests/service_preview.gd`,
`scripts/godot/qa_service_apk.py --apk <APK>`, `scripts/godot/qa_service_browser.mjs`.
Wyniki i granice pomiaru są w [dzienniku](zmiany/2026-11-17/ZMIANY.md).
