# KI Legends — dokumentacja projektu

**Aktualny stan gry — 02.12.2026 (`OTA 1.14.40` LIVE na `kilegends.pl`, klient Android Godot 4.6.3 `clientCode=101`):**
wzorcem dokumentacji jest aktualna działająca gra na produkcji (`OTA 1.14.40`, zsynchronizowana z `main` na gałęzi integracyjnej). Obejmuje kompletny świat izometryczny 2D/2.5D Planety Superior (**4 kontynenty `4096×4096 m` + 6 wysp archipelagu**, 32 landmarki, 197 spawnów/kontynent, oczyszczona siatka przechodniości bez niewidzialnych ścian, Globus 3D i Atlas 2D + Waystones), **4 grywalne rasy** (47 klipów + Aura KI od poz. 20, pełne 4 kity i drzewka 4×29, widoczne wyłącznie wyuczone skille na pasku), **41 potworów z AI i słabościami żywiołów**, **8 wielofazowych bossów** (nowe 8-kierunkowe modele 3D z Meshy `boss-premium/*.webp` z ruchem proceduralnym; brak jeszcze animacji szkieletowych z Meshy), **8 przebudowanych labiryntów AAA 2.5D**, **8 przygód na rubieżach**, **14 wydarzeń świata**, **102+ zadań**, **455 przedmiotów / 265 receptur / kucie `+1..+9`**, 6 pełnoekranowych wnętrz usługowych, **48 zmasterowanych plików stereo audio premium** (potwory + lochy), postać 3D **GameMastera** (lot + turbo `3.5×` + 8 stereo SFX), autorytatywny backend VPS PostgreSQL (`/ws/auth/*`, `/ws/godot/*`, `/ws/godot/live`: obecność na żywo, czat 6-kanałowy, znajomi/drużyny/gildie), 4-wątkowy dolny pasek pobierania OTA (`38` paczek), czytelny mobilny HUD (`16–27 px`) oraz chroniony prywatny atlas Androida w `/admin`.
[Dziennik porządków przedpremierowych 02.12](zmiany/2026-12-02/ZMIANY.md), [dziennik 28.11 (1.14.38–1.14.40)](zmiany/2026-11-28/ZMIANY.md), [plan przedpremierowy](PLAN-I-ZADANIA.md).

**18.11 — Świat Izometryczny 2D (Faza A + C): 4 Pełne Kontynenty `1024×1024 m`, 24 Expowiska, Żywa Woda/Lawa, 99 Bytów i Globus 3D (`ports/godot-isometric-world`):**
wieloregionowy świat izometryczny 2D w Godot 4.6.3 obejmujący 4 pełne kontynenty `1024×1024 m`
(Pyra, Verdantia, Aetheria, Nexus-9 — ufortyfikowana bezpieczna stolica `r = 180 m` + dziki kontynent),
generator dróg `Catmull-Rom Spline`, **24 polany bojowe (`Expowiska Lv. 1–18`)**, animowane rzeki,
jeziora, zatoki oceaniczne, wodospady i płynną lawę, **338 ręcznie malowanych obiektów `.webp` +
12 murów/baszt/bram z Blender Cycles GPU / Geometry Nodes**, **99 animowanych bytów** (4 bohaterów,
40 NPC, 41 gatunków potworów, 10 gatunków fauny) z efektami `PyraAmbient`, rzeczywisty **Globus 3D
Planety Superior (`[G]`)**, malowany **Atlas 2D (`[Tab]`)** oraz obrotową **Mapę 3D Kontynentu (`[M]`)**.
[Raport i dowody QA](zmiany/2026-11-18/ZMIANY.md), [dokumentacja projektu](../ports/godot-isometric-world/README.md).

**17.11 — Godot, izometria i TEST SERWER:** samodzielna próba Pyry 1024×1024 m
oraz podgląd uruchamiany w ekranie serwisowym Androida. Przełącznik w `/admin`
zamyka dostęp zwykłym graczom także na stronie; wyjątek wymaga roli administratora
sprawdzonej na serwerze. APK 1.14 ma ten sam podpis co 1.0/1.10.
[Raport, testy i ograniczenia](zmiany/2026-11-17/ZMIANY.md),
[APK do odbioru](../deliveries/godot-ki-legends-1.14/ki-legends-1.14.apk).
Gałąź do audytu; bez scalenia i publikacji na kilegends.pl.

**Audyt Androida 1.8 — 16.11:** wszystkie cztery rasy osiągnęły poziom 3;
sprawdzono 132 wejścia usługowe i 244 wystąpienia NPC. **Odbiór niepełny:**
4 brakujących rozmówców blokuje 11 zadań, 8 nazw jest rozbieżnych, u Mędrca
wystąpiły błędy opóźnionego efektu. [Raport PDF (21 stron)](zmiany/2026-11-16/qa/android-level3-audit/raport.pdf),
[pełny opis i wyniki](zmiany/2026-11-16/ZMIANY.md#24-audyt-androida-18--cztery-rasy-do-poziomu-3-budynki-dialogi-i-animacje).

**Android — GM i menu 1.8, 16.11:** na gałęzi `feat/android-gm-tools-1.8-20261116`
opublikowano **aktywną wersję 1.8**: komendy GM (nieśmiertelność, cooldowny, poziom, pieniądze,
teleport) i nowe menu; zastępują podgląd 1.7 odrzucony przez właściciela.
[Wyniki i zrzuty](zmiany/2026-11-16/ZMIANY.md#23-android-18--właściwe-komendy-gm-i-menu-gry).

**Android — HUD 1.7, 16.11:** opublikowane większe ikony, dotyk minimapy i natywny
podgląd GM z osobnej gałęzi `feat/android-hud-1.7-20261116`. To historyczne wydanie
**1.7**, zastąpione aktywną wersją 1.8. [Bieżący checkpoint Androida](../ports/godot-pyra/README.md),
[wyniki i zrzuty](zmiany/2026-11-16/ZMIANY.md#22-android-17--hud-dotyk-minimapy-i-natywny-panel-gm).
Poniższe starsze checkpointy opisują wcześniejsze etapy.

**Godot 4 / Android, 16.11 — kod po wersji 0.7.0-bestiary zawiera całą grę:** 41 potworów ze wszystkimi cechami, questy z dialogami (102
grywalne), dźwięk, zasady ekwipunku, **8 bossów** (fazy, mechaniki, strażnik leża), **22 jaskinie** (labirynt, klucz, krata, skrzynie),
**14 wydarzeń świata**, dzień i noc, spacery mieszkańców i efekty otoczenia (to, co jest z przeglądarki, a co dorobione, rozdziela
[sekcja 1b README Android](../ports/godot-pyra/README.md)). Poprzednio: cała planeta Superior (4 kontynenty i 6 wysp, ok. 197 tys. obiektów),
globus 3D i atlas 2D z podróżami, cztery grywalne rasy ze statystykami aneksu, miasta z usługami i wnętrzami, pełny HUD, płynniejsza gra,
wstęp z ilustracją właściciela. Gałąź `ccr-ebbd6459-n7c5eg`, kontynuacja PR #170. **Gra online (0.9.0-online, 16.11):** konta, zapisy w chmurze, obecność i czat, szczupłe APK 63,6 MiB (`deliveries/godot-pyra-android-20261117-online`) i
świat do pobrania z serwera (26 paczek, `deliveries/godot-content-2026.11.17.1`), panel administratora „Gra Android”; **niewdrożone na produkcję** (potrzebna zgoda
właściciela). APK z całą grą w środku: `deliveries/godot-pyra-android-20261116-complete`. Fizyczny telefon niezweryfikowany; bez scalenia i zmian produkcji. [Osobna dokumentacja Android](../ports/godot-pyra/README.md),
[dziennik 16.11](zmiany/2026-11-16/ZMIANY.md).
Wcześniejsza próba (jedno miasto, 0.1–0.2): PR #170, `feat/godot-pyra-android-20261115`.

**Świat — przegląd, PR #154:** gotowa mapa administratora Superior v2, 10 lądów,
spawny, NPC, questy, wnętrza i rozwój ras. Właściciel 12.11 zatwierdził scalenie
i wdrożenie; [raport oraz dowody](zmiany/2026-11-12/ZMIANY.md#11-świat--przegląd-superior-v2-w-panelu-administratora).

**Skalowanie drzewka — 12.11:** w PR #151 (scalony do `main`) wdrożono decyzję:
pierwsza premia o połowę mniejsza, kolejne punkty +10% tej nowej bazy.
[Reguła, zakres i pomiar](zmiany/2026-11-12/ZMIANY.md#2-nowe-skalowanie-premii-drzewka--decyzja-i-pomiar).

**Rozwój czterech ras — PR #145, 12.11:** komplet 48 prób / 144 stopni,
48 zastosowań dziedzin w świecie, 12 fragmentów Księgi Zrozumienia, 32 późne
warianty i 48 wypraw. Kod i postęp są podłączone do gry; niezależny odbiór,
fizyczny telefon i balans całej kampanii pozostają otwarte.
[Wyniki i dowody](zmiany/2026-11-12/ZMIANY.md).

Aktualizacja: **18.11.2026**. Punkt odniesienia kodu i głównej gałęzi: `main`. Hosting: VPS Aruba (Coolify); wdrożenie startuje po pushu do `main` i wymaga zielonej bramki (typecheck, testy, lint, zasoby, dokumentacja, build).

**Wydajność:** audyt 11.11.2026 zmierzył, że wąskim gardłem nie jest symulacja (tick z 32 potworami
0,79 ms), lecz **pamięć tekstur 198–240 MiB przy budżecie 192 MiB**, pętla widoczności iterująca
3840 obiektów co klatkę (1,39 ms) i `snapshot()` za 1,10 ms liczony 10×/s. Budżet tekstur nie obejmuje
upieczonych canvasów podłoża. Na telefonie pamięć jest **identyczna** jak na desktopie, choć FPS rośnie
z 9,9 do 29,0 przy mniejszym kadrze. Pomiar: `scripts/perf/audyt-cpu.ts`, `scripts/perf/audyt-swiata.ts`
i `scripts/measure-game.ts` (mobile poprawiony na 844×390, bo portrait blokuje `RotateNotice`).

**Walka:** pomiar na żywym `GameSession` (22 272 walk) wykazał, że wynik starć był rozstrzygnięty zanim
gracz cokolwiek zrobił — mediana `winRate` 1,000 w każdym profilu. Od 07.11.2026 każdy z 40 potworów
nakłada co najmniej jeden efekt statusowy, statystyki bestiariusza idą w górę rampą od poziomu potwora
(1–4 ×1,5/×1,3/×1,15 → 12–18 ×2,2/×2,3/×1,25), a pokonanie gracza kosztuje 10 % postępu do następnego
poziomu. Po zmianach goły autoatak przegrywa większość starć (mediana 0,000), a sprzęt z umiejętnościami
wygrywa 77 % — pojawił się gradient zależny od gracza. `xp` potworów bez zmian; tempo rozwoju spadło
o 41 % i czeka na decyzję właściciela.

**Wyspy Superiora:** sześć własnych zestawów grafik (36 tekstur i 36 dekoracji w 12 arkuszach)
jest zainstalowanych w rejestrze zasobów i podłączonych do runtime; od 06.11.2026 działają
domyślnie. [Źródła i kontrole](zmiany/2026-11-05/ZMIANY.md#grafiki-i-tekstury-sześciu-wysp-superior).

**Stan na 06.11.2026 (szczegóły i dowody w [dzienniku 06.11](zmiany/2026-11-06/ZMIANY.md)):**

- Oprawa kontynentów Verdantia, Pyra, Aetheria i **Nexus-9** jest **scalona i domyślnie włączona**; wyłączenie: `?ki-<świat>-continent=0` ([04.11](zmiany/2026-11-04/ZMIANY.md#nexus--komplet-materiałów-kontynentu)). Domyślnie działają też własne materiały sześciu wysp (`?ki-islands-art=0` wyłącza) i generator dekoracji świata (`?ki-dress=0`) — decyzja właściciela z 06.11.2026: bez flagowania, wszystkie światy działają domyślnie.
- Wielkości potworów z pomiaru ciała (PR #117), mapa 2D/globus (PR #119) i chód po transformacji `kiwalk` dla czterech ras, paczki bohaterów `2.1.0` (PR #120) są na `main`.
- Malowane wnętrza budynków specjalnych (4 światy × 6 budynków, pokoje 1920×1280) są scalone (PR #121) i opublikowane.
- Serwerowy zapis i rozgrywka PvE (PR #69), panel postaci w `/admin` i miejski depozyt są scalone i opublikowane (01.11). Backend produkcyjny nadal działa na dotychczasowym Supabase; cutover na własny PostgreSQL czeka na odbiór właściciela.

Bieżący stan, pozostałe zadania i źródła wyników: [plan](PLAN-I-ZADANIA.md#bieżący-checkpoint--05112026). Architektura serwerowego PvE i warunki cutoveru: [Architektura](ARCHITEKTURA-I-TESTY.md#kandydat-serwerowej-rozgrywki-pve--trzecia-partia-0111-pr-69).

Materiały graficzne kontynentów (zakres, źródła, zrzuty): [Nexus](zmiany/2026-11-04/ZMIANY.md#nexus--komplet-materiałów-kontynentu), [Nexus w grze](zmiany/2026-11-05/ZMIANY.md), [Aetheria](zmiany/2026-11-04/ZMIANY.md#aetheria--nowa-oprawa-kontynentu), [Pyra](zmiany/2026-11-04/ZMIANY.md#pyra--nowa-oprawa-kontynentu), [Verdantia](zmiany/2026-11-04/ZMIANY.md#verdantia--oprawa-kontynentu-na-osobnej-gałęzi).

Ten katalog ma **dokładnie 10 aktualnych dokumentów Markdown**, razem z tym indeksem.

| Dokument                                        | Co w nim znaleźć                                                           |
| ----------------------------------------------- | -------------------------------------------------------------------------- |
| [Zasady](ZASADY.md)                             | Kanon, uprawnienia, produkcja, ochrona zapisów i prywatnego `/test`.       |
| [Rasy i postacie](RASY-I-POSTACIE.md)           | Cztery tożsamości, wygląd, animacje, skala i znane wady.                   |
| [Rozwój i walka](ROZWOJ-I-WALKA.md)             | Statystyki, drzewka, awanse, ekonomia, zapis i bestiariusz.                |
| [Świat i miasta](SWIAT-I-MIASTA.md)             | Kontynenty, globus, geometria, cztery miasta, budynki, NPC i usługi.       |
| [GPU i zasoby](GPU-I-ZASOBY.md)                 | Produkcja grafik, kontrakt paczek, import, kolejka i odtwarzanie narzędzi. |
| [Architektura i testy](ARCHITEKTURA-I-TESTY.md) | Kod, moduły, polecenia, QA, wydajność i diagnoza usterek.                  |
| [Fabuła i ekwipunek](FABULA-I-EKWIPUNEK.md)     | Pełny projekt przygody: 98 zadań, 366 przedmiotów, 265 receptur; ekonomia drop/sklep/craft. |
| [Licencje](LICENCJE.md)                         | Grafiki, modele, zależności, notices, dowody i nierozstrzygnięte prawa.    |
| [Plan i zadania](PLAN-I-ZADANIA.md)             | Aktualny stan, otwarte prace i warunki odbioru.                            |

## Historia — jeden dziennik na dzień

- [2026-12-02](zmiany/2026-12-02/ZMIANY.md) — porządki przedpremierowe: synchronizacja gałęzi (`main` + `OTA 1.14.40`), pipeline release APK, pełne dostosowanie 10 dokumentów do aktualnej gry, weryfikacja 8 bossów Meshy
- [2026-11-28](zmiany/2026-11-28/ZMIANY.md) — audio premium (48 MP3), labirynty AAA, czytelny HUD (`1.14.38`), 8 przygód na rubieżach, 8 grafik bossów Meshy i prywatny atlas admina (`1.14.39`), widoczność wyuczonych skilli i Lotu GM (`1.14.40`)
- [2026-11-27](zmiany/2026-11-27/ZMIANY.md) — postać 3D GameMastera (`1.14.35`), 4-wątkowy dolny pasek pobierania (`1.14.36`), usunięcie niewidzialnych ścian, nowe pozy lotu 3D i 8 SFX GM (`1.14.37`)
- [2026-11-26](zmiany/2026-11-26/ZMIANY.md) — kompletny audyt kodu, animacji, systemów i brakujących filarów MMORPG + 5-etapowy plan zmian
- [2026-11-25](zmiany/2026-11-25/ZMIANY.md) — modularne OTA `12.7 MB` (`1.14.28`–`1.14.32`), optymalizacja 12→60 FPS, Aura KI, łup Diablo, Paperdoll RPG i pełnoekranowe wnętrza
- [2026-11-18](zmiany/2026-11-18/ZMIANY.md)
- [2026-11-17](zmiany/2026-11-17/ZMIANY.md)

- [2026-11-15](zmiany/2026-11-15/ZMIANY.md)

- [2026-11-12](zmiany/2026-11-12/ZMIANY.md)
- [2026-11-11](zmiany/2026-11-11/ZMIANY.md)
- [2026-11-10](zmiany/2026-11-10/ZMIANY.md)
- [2026-11-07](zmiany/2026-11-07/ZMIANY.md)
- [2026-11-06](zmiany/2026-11-06/ZMIANY.md)
- [2026-11-05](zmiany/2026-11-05/ZMIANY.md)
- [2026-11-04](zmiany/2026-11-04/ZMIANY.md)
- [2026-11-03](zmiany/2026-11-03/ZMIANY.md)
- [2026-11-02](zmiany/2026-11-02/ZMIANY.md)
- [2026-11-01](zmiany/2026-11-01/ZMIANY.md)
- [2026-10-31](zmiany/2026-10-31/ZMIANY.md)
- [2026-10-29](zmiany/2026-10-29/ZMIANY.md)
- [2026-10-28](zmiany/2026-10-28/ZMIANY.md)
- [2026-10-27](zmiany/2026-10-27/ZMIANY.md)
- [2026-10-26](zmiany/2026-10-26/ZMIANY.md)
- [2026-10-24](zmiany/2026-10-24/ZMIANY.md)
- [2026-10-23](zmiany/2026-10-23/ZMIANY.md)
- [2026-10-22](zmiany/2026-10-22/ZMIANY.md)
- [2026-10-21](zmiany/2026-10-21/ZMIANY.md)
- [2026-10-20](zmiany/2026-10-20/ZMIANY.md)
- [2026-10-19](zmiany/2026-10-19/ZMIANY.md)

Każdego dnia dopisujemy zmiany do `docs/zmiany/RRRR-MM-DD/ZMIANY.md`:
co zmieniono, commit/PR, faktyczny wynik kontroli i co pozostało otwarte.
Zrzuty, raporty JSON i logi tego dnia leżą w jego podfolderze `qa/`.
Nie tworzymy kolejnych plików `STATUS`, `HANDOFF`, `QA-...` ani osobnych opisów każdej dostawy.
Zasady aktualne poprawiamy w odpowiednim z dziesięciu dokumentów.
Pełna wcześniejsza treść i autorstwo pozostają w historii Git na bazie `927146f4e5d8`;
[mapa segregacji](zmiany/2026-10-23/segregacja.json) wskazuje nowe miejsce każdego usuniętego opisu.

## Materiały źródłowe — nie kolejne instrukcje

`design/` zawiera niezmienione oryginały PDF, dane JSON, obrazy tożsamości i narzędzia księgi.
`licenses/` zawiera komplet indywidualnych rejestrów JSON/CSV oraz legal texts.
Nie kopiujemy ich w całości do wielu plików opisowych i nie usuwamy dowodów pochodzenia.

- [Księga przygody PDF — 89 stron](../KI-LEGENDS-KSIEGA-PRZYGODY-v1.0.pdf).
- [Oryginalny PDF właściciela](design/Ki_Legends_Dokument_Projektowy_Rasy_i_Etapy_Produkcji.pdf).
  SHA-256: `be58d9df4fb49d19b11a66d47a1a3fc3fbbf5acc9c11ddc5cf76213f6be15734`.
  Kopia binarna w `design/original-pdf-parts/`; odtworzenie:
  `python3 docs/design/original-pdf-parts/restore.py`.
- [Oryginalny aneks statystyk i drzewek](design/source-annexes/Ki_Legends_Aneks_Rasy_i_Drzewka_Umiejetnosci.pdf): odzyskany z gałęzi PR20 podczas audytu29.10, 103455bajtów, SHA-256 `0358053e7e467bffd41055f50f765d0f33cbf15c6b0176266c866d493dda5cff`, zgodny z metadanymi kanonicznego JSON. Nie mylić z oryginalnym PDF12-stronicowym. Nie przywrócono starego bestiariusza20 — obowiązuje HTML40 potworów.
- [Dane aneksu](design/data/character-progression-1-20.json),
  [bestiariusz właściciela](design/BESTIARY-OWNER-2026-10-22.html),
  [pomocnicza transkrypcja oryginału](design/source-transcript.txt).

Wyraźne decyzje właściciela mają pierwszeństwo. Koncepcja, kod, zaliczony test,
scalenie i publikacja to różne stany. Nie wpisujemy PASS bez wyniku na podanym SHA.

- [Zlecenie właściciela — rozwój i dziedzictwa czterech ras, 28.10.2026](design/racial-development-owner-2026-10-28.txt).
  Niezmienione źródło wymagań, SHA-256 `03ea87f725815adab2d74cba84da87a52adfc5cd650600c6a3202f68742359ed`.
  Obecność źródła nie stanowi potwierdzenia pełnego wdrożenia; realizację rozróżnia
  [aktualny plan](PLAN-I-ZADANIA.md#nowe-zlecenie-rozwoju-czterech-ras--28102026-w-realizacji).

## Katalog przedmiotów KI Legends V2 (projekt 29.10.2026, wdrożenie do `src/game/items` 31.10.2026, ekonomia 12.11.2026)

- [Katalog 366 przedmiotów, 140 receptur bazowych i pasywnych buffów artefaktów](katalog-przedmiotow-v2/README.md) — źródłowe pliki JSON, CSV, PDF, 15 plansz JPG i zasady balansu. Dane katalogowe, receptury i kalkulator pasywnych zestawów (`computePassiveEquipmentBonuses`) wdrożono do `src/game/items/*` (zob. [dziennik 31.10](zmiany/2026-10-31/ZMIANY.md)).
- [Ekonomia przedmiotów — drop, sklep i crafting (12.11.2026)](FABULA-I-EKWIPUNEK.md#ekonomia-przedmiotów--drop-sklep-i-crafting-wdrożone-12112026) — wdrożony system: drop tylko słabe (2%), sklep tylko słabe (4×, min poziom×60), lepszy sprzęt wyłącznie z craftu (**265 receptur** = 140 bazowych + 125 wygenerowanych, pokrycie 226/226). Formuły, liczby z pomiaru, regeneracja i weryfikacja.
