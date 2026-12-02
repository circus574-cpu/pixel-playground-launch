# KI Legends — rasy i postacie

## Stan bieżący w aktualnej grze — 02.12.2026 (`OTA 1.14.40` LIVE)

- **Cztery grywalne rasy (Godot 4.6.3, `ports/godot-isometric-world`):** Planetarni (`verdant`), Mędrcy (`aether`), Androidy (`nexus`), Legendy (`pyra`) korzystają z pełnego zestawu 47 klipów (ruch, walka, umiejętności A/B/C, reakcje i Tryb KI od poziomu 20 z dwuwarstwową aurą KI). Rasy i nazwy pozostają zgodne z kanonem.
- **Postać 3D GameMastera (`gm.hero`, od `OTA 1.14.35` / poprawiona `1.14.37` / gating `1.14.40`):** wyłącznie dla zweryfikowanych serwerowo kont `admin`/`gm`. 8 wyrenderowanych 8-kierunkowych klipów (`idle`, `walk`, `takeoff`, `hover`, `glide`, `land`, `heavy_strike`, `ki_blast`), powiększona skala `~1,62×`, lot nad przeszkodami, turbo `3,5×`, efekty specjalne i 8 dedykowanych plików stereo SFX (`assets/gm/sfx/`). Przycisk „Lot” pojawia się dopiero po aktywowaniu formy GM.
- **Potwory i fauna:** 41 gatunków potworów (każdy z własnym AI, słabościami i dedykowanym archetypem audio w `assets/premium_sfx/monsters/`) oraz 10 gatunków fauny łownej.
- **8 kanonicznych bossów — weryfikacja Meshy (02.12.2026):** wszystkie 8 bossów (`ygdrasha`, `thorgar`, `arcykaplan-pustki`, `aurelith`, `arbiter-zero`, `hydra-rdzen`, `kharzul`, `pyrrhax`) używa od `OTA 1.14.39`/`1.14.40` własnych 8-kierunkowych arkuszy `ports/godot-isometric-world/assets/monsters/boss-premium/*.webp` wyrenderowanych z modeli 3D Meshy (`boss_visuals.gd`). **Uwaga techniczna:** źródłowe modele `.glb` z Meshy (`art/production/bosses/meshy-3d/current/*.glb`, zarchiwizowane na gałęzi `feat/android-boss-models-20261128`) mają `animations = 0` i `skins = 0` (statyczne bryły bez riga). W grze bossowie używają więc obecnie 1 statycznej klatki na kierunek wspartej ruchem proceduralnym w `actor_view.gd` (`_update_boss_motion`: oddychanie, podskok w marszu, pchnięcie w ataku, odrzut, opadnięcie przy śmierci) — **nie mają jeszcze wieloklatkowych animacji szkieletowych z Meshy**.

---

*Historyczny stan przeglądarki (05.11.2026, `main@f2625549`):* paczki bohaterów `2.1.0` z klipem `kiwalk` opisano niżej, reszta sekcji pochodzi z 29.10.2026. Liczby, wyposażenie i zasady wzrostu: [rozwój i walka](ROZWOJ-I-WALKA.md). Historyczne checkpointy grafik poniżej zachowują własne daty i wersje.

## Cztery tożsamości

| Rasa       | Świat / ID            | Wygląd i rola                                                                                               |
| ---------- | --------------------- | ----------------------------------------------------------------------------------------------------------- |
| Planetarni | Verdantia / `verdant` | Żywa energia świata; zieleń, ochra, bursztyn, skóra i tkaniny. Mobilny wojownik wręcz; Adaptacja do terenu. |
| Mędrcy     | Aetheria / `aether`   | Męska postać, biel, szmaragd, złoto, szaty i rytualne ozdoby. Dystans, bariery i wsparcie; Kręgi światła.   |
| Androidy   | Nexus-9 / `nexus`     | Srebro, grafit, elektryczny błękit, pancerz i rdzeń. Precyzyjny strzelec z osłonami; Ładunek Rdzenia.       |
| Legendy    | Pyra / `pyra`         | Czerń, karmazyn, stal, szarfy i ogień. Zwarcie i duża siła krótkiej kombinacji; Żar.                        |

Oryginał właściciela: PDF w `docs/design/`, strony 4/5/6/7 odpowiednio dla ras,
strona 8 dla skali/świata. Ilustracje są referencjami, nie gotowymi animacjami ani
potwierdzeniem komercyjnych praw. Szczegóły: [licencje](LICENCJE.md).

## Aktualni bohaterowie runtime — 29.10.2026 (paczki 2.1.0 od 05.11.2026)

| Rasa       | Aktor                    | Aktywna paczka / wersja                    |
| ---------- | ------------------------ | ------------------------------------------ |
| Planetarni | `hero-planetary-painted` | `hero-planetary-painted-walk-v3` / `2.1.0` |
| Mędrcy     | `hero-sage-painted`      | `hero-sage-painted-walk-v3` / `2.1.0`      |
| Androidy   | `hero-android`           | `hero-android-walk-v3` / `2.1.0`           |
| Legendy    | `hero-legend`            | `hero-legend-walk-v3` / `2.1.0`            |

Źródłem bieżących definicji jest `src/game/assets/imported.json`; `makeCatalog()`
nakłada późniejsze aktywne definicje na te same identyfikatory aktorów.
Każda z powyższych paczek (`2.9.1`, 12.11.2026) ma 1280 odwołań do klatek w 22 klipach i ośmiu kierunkach,
dziewięć zasobów atlasów, klatki HD 256 px. Klipy: idle, walk, attack, skill, hit, death, respawn; Tryb KI:
`kiwalk`, `kiidle`, `kiattack`, `kiskill`; etap 1 (walka): `attack2`, `finisher`, `skillb`, `dodge`, `guard`;
etap 2 (reakcje): `hitheavy`, `victory`; etap 3 (ruch): `run`, `channel`, `skillc`, `interact`.

`kiwalk` to chód po transformacji (filmy Gemini `*-walk-transformed.mp4`). Gra używa go
zamiast `walk` tylko, gdy bohater się porusza i ma aktywny bonus Trybu KI (`T`, 20 s);
bez klipu w paczce zostaje zwykły `walk`. W Trybie KI (`ActorAnimation.clipState`):
postawa to `kiidle` (6 klatek, 6 kl./s, pętla: cztery klatki z filmu etapu 4 grane w przód i w tył, z poświatą),
podstawowy cios to `kiattack` (6 klatek, 12 kl./s, z własnym efektem uderzenia z filmu), a każda umiejętność
bohatera to `kiskill` (8 klatek, 12 kl./s: ładowanie i wystrzał energii z filmu). Trafienie i śmierć zostają
w formie bazowej, bo filmów tych stanów po transformacji nie ma. Umiejętności Planetara (A9, B4, B9) zgłaszają
zdarzenie `burst` zamiast `attack`, więc `mountGame` uruchamia dla nich pozę `skill` także z tego zdarzenia.
Klatki wycina `scripts/anim/kiform_build.py` z filmów
`art-wip/gemini-anim-stages/<rasa>-etap4-walka-po-transformacji.mp4` (jedna stała transformacja
kamery na rasę, skala do wysokości chodu, stopy na tej samej linii; kierunki w prawo używają profilu,
w lewo jego lustra). Matowanie zachowuje efekty z filmu (poświata, płomienie, wiązki, kurz): postać z rembg
(isnet-anime, uzupełniona isnet-general-use za jasnym efektem), efekty z „color-to-alpha” względem tła filmu
(`scripts/anim/kimatte.py`); komórka 256 px wygasa przy brzegu, więc długie wiązki są ucinane łagodnie.
Specyfikacja klipów: `GPU_CONTRACT.optionalAnimations`. Atlasy `kifight` mają 6,8–7,8 MiB po rozkodowaniu.
Atlasy bazowe (`page`, `idle`, `fight-0/1`) przepakował `scripts/anim/repack_hero.py` na klatki przycięte do postaci
(bez zmiany pikseli, różnica 0/255), co zmniejszyło każdą rasę z ok. 57–62 do ok. 28–36 MiB; najwyższy świat
(Verdantia, z cache terenu) ma po zmianie 104,1 z 128 MiB. Atlas `kiwalk` jest zapakowany jako
klatki przycięte do postaci (Android 8,1 MiB, Mędrzec 6,9 MiB, Legenda 3,9 MiB,
Planetar 3,3 MiB po rozkodowaniu).
Legenda i Planetar mają ukosy zbudowane z profilu (w filmach obracają się zbyt szybko
na stabilne ukosy); Android i Mędrzec mają osobne klatki ukosów. Proces i skrypty:
`scripts/anim/kiwalk_build.py`, `scripts/anim/kiwalk_pack.py`, `scripts/anim/kiform_build.py`.

**Tryb KI — walka i reakcje (12.11.2026).** W Trybie KI postać zostaje w formie KI w każdej czynności; gra nie podstawia
zwykłego stroju, jeśli dla rasy jest klip formy KI. `scripts/anim/kicombat_build.py` wycina klipy do atlasów
`<paczka>-kifight-1` (z filmów etapu 4) i `-kifight-2` (z filmów reakcji formy KI `<rasa>-etap5a-reakcje-ki.mp4`):
`kiattack2` (6 klatek, 12 kl./s), `kifinisher` (8, 12), `kiskillb` (8, 12), `kidodge` (6, 14), `kiguard` (6, 10) oraz reakcje `kihit` (6, 14),
`kihitheavy` (8, 12), `kideath` (8, 10: odrzut, upadek, leżenie), `kirespawn` (8, 12: podpiera się, wstaje),
`kivictory` (8, 10). Reakcje formy KI są dla wszystkich czterech ras (Mędrzec od paczki `3.0.3`, z filmu `sage-etap5a-reakcje-ki.mp4`).
Planetar (paczka `3.2.0`): `kifinisher` (ciężki cios dłonią) i pełny `kiskillb` (skok i uderzenie w ziemię) pochodzą z filmu
`planetary-etap5c-cios-skok-ki.mp4` (atlas `-kifight-3`; w filmie etapu 4 trzeci cios był błyskiem na cały kadr, a skok
miał uciętą głowę), wycięte `KICOMBAT_ONLY=s4,s5c KICOMBAT_RIGHT=1` (tylko klatki w prawo, reakcje bez zmian).
Brak klipu dla stanu nie jest zastępowany niczym innym niż klipem formy bazowej. Łańcuch ciosów w Trybie KI: `kiattack2` → `kifinisher` → `kiattack` (silny cios z filmu) w 1,4 s.
Klip jednorazowy zostaje w formie, w której go uruchomiono, nawet gdy buff `T` skończy się w trakcie (śmierć i wstawanie
w Trybie KI zostają w formie KI). Każdy film ma własną transformację (skala z jego neutralnej klatki, stopy na linii chodu);
leżące ciało szersze niż komórka 256 px jest zmniejszane do szerokości komórki, na tej samej linii podłoża, a wygaszanie
przy brzegu komórki dotyczy tylko efektów, nie postaci. Klatki początkowe filmu Legendy (zbliżenie na tors) pominięto.

**Tryb KI — ruch (etap 5B, 12.11.2026, paczki `3.1.1`).** `MOVE_KI=1 scripts/anim/moveform_build.py` wycina z filmów
`<rasa>-etap5b-ruch-ki.mp4` (ten sam układ czasu u czterech ras: bieg 0,6–3,2 s, kanał 4,4–5,8, umiejętność C 6,9–8,1,
interakcja 8,8–9,8) klipy formy KI do atlasu `<paczka>-kimove-1`: `kirun` (8 klatek, 16 kl./s, pętla jednego pełnego
cyklu kroku: Mędrzec, Android i Planetar 21 klatek filmu, Legenda 17 z równego biegu 1,3–3,2 s; `MOVE_RUN_LAGS` i
`MOVE_RUN_WINDOW` zawężają wyszukiwanie, gdy automat trafi na pół cyklu albo na rozpędzanie), `kichannel` (8, 10, pętla),
`kiskillc` (8, 12), `kiinteract` (6, 10). Zapisywane są tylko klatki w prawo; lewe kierunki są w polu `mirrored`.
W Trybie KI: szybki ruch → `kirun` (wolniejszy → `kiwalk`), kanał → `kichannel`, umiejętność C → `kiskillc` (wcześniej
`kiskill`), podniesienie łupu → `kiinteract`.

Etap 3 (ruch, forma bazowa) wycina `scripts/anim/moveform_build.py` z filmów `<rasa>-etap3-ruch.mp4`
(Android `-v2` pionowy, Planetar w sekundach 20–30) do atlasu `<paczka>-fight-4`:
`run` (8 klatek, 16 kl./s, pętla: jeden okres kroku znaleziony z różnicy dolnej części ciała, Legenda 10,
Android 19, Mędrzec 41, Planetar 17 klatek filmu; każda klatka wyśrodkowana na tułowiu), `channel` (8 klatek,
10 kl./s, pętla tam i z powrotem po 5 próbkach zbierania KI, bez końcowego wybuchu), `skillc` (8 klatek, 12 kl./s,
szarża lub wystrzał) i `interact` (6 klatek, 10 kl./s, sięgnięcie po kryształ). Gra (`ActorAnimation`, `mountGame`):
bohater **biegnie** zamiast iść, gdy jego prędkość to co najmniej 1,5× prędkości rasy z poziomu 1
(`RUN_SPEED_RATIO`; sam wzrost z poziomem daje to od poziomu 12, wcześniej z węzłami, ekwipunkiem lub buffami;
w Trybie KI zostaje `kiwalk`); **kanał** (`channel` z kitu, dziś techniki Mędrca A4 i C1) trzyma pozę przez czas
kanałowania i znika, gdy bohater ruszy; **skill C** grają techniki drzewka C z atakiem (zdarzenia `attack`
i `burst`) oraz szarże do wroga oznaczone polem prezentacyjnym `charge` (Legenda A4, Planetar B4); drzewko C
Planetara (leczenie, tarcze) zostaje przy `skill`/`guard`; **interakcja** gra przy podniesieniu łupu. Tarcza
dodana jako skutek uboczny techniki (Planetar B7 przy B4) nie przerywa jej pozy. W Trybie KI skill C to `kiskill`.
Ostre krawędzie z filmu usuwa: wygaszanie przy bocznych krawędziach kadru (pionowy film Androida jest węższy
od komórki) i kolor→alfa dla białych smug dalej niż 4 px od kolorowej postaci.

`actorVisual()` skaluje prezentację tych bohaterów do **133×133 jednostek świata**,
aby sylwetki z materiałów wideo zachowały rozmiar porównywalny z wcześniejszymi
malowanymi aktorami 160×160. Kontrakt importu ma nadal 96×96 i kotwicę stóp
`(0.5, 0.95)`, fizyka pozostaje niezależna od tekstury. Nie stosować starszego
rozmiaru 160 globalnie do bieżących bohaterów ani do wszystkich NPC/potworów.
Przewodnik, handlarz, kowal, depozytariusz, karczmarz, zarządca, strażnik, myśliwy i alchemik (dwa ostatnie od 12.11.2026, filmy `npc-hunter-mysliwy-obrot.mp4` i `npc-alchemist-alchemik-obrot.mp4`) mają własne postaci (klatki 256 px, rysowane 150) z filmów obrotu w czterech wersjach kolorystycznych (12.11.2026, `scripts/anim/npc_role_build.py`), a Trener własną większą. Wspólny `human-v2` (prawdziwy cykl chodu) zostaje tylko dla NPC eskortowanych w Dziedzictwie i próbach (`ESCORT_NPC_ROLE`): postaci z filmów obrotu mają same pozy stojące i sunęłyby bez ruchu nóg; jego tekstura jest ładowana z każdym światem.

Historyczne dostawy z 22–23.10 (`hero-planetary-painted-1.0.0`,
`hero-sage-painted-1.0.0`, `hero-android-1.0.0`, `hero-legend-1.0.0`)
używały 128×128 i dwóch atlasów. Nie są bieżącymi paczkami HD; ich pliki i
proweniencja pozostają materiałem archiwalnym. Integracja #62 nie generowała
nowych grafik, nie wymieniała atlasów i nie uruchamiała GPU.

## Źródła tożsamości i animacji

| Rasa       | Wybrany kandydat             | Widoki / ziarno                                             |
| ---------- | ---------------------------- | ----------------------------------------------------------- |
| Planetarni | `planetary-s5741102-d62.png` | `planetary-painted-v1`, 5741103, wiersz 2 właściciela       |
| Mędrcy     | `sage-s5741102-d55.png`      | `sage-painted-v1`, 5741102, wiersz 1 wybrany przez agenta   |
| Androidy   | `android-s5741102-d62.png`   | `android-painted-v3`, 5741102                               |
| Legendy    | `legend-s5741102-d62.png`    | `legend-painted-v1`, 5741102, wiersz 1 wybrany przez agenta |

Kandydaci, contact sheets i `metadata.json` pozostają w `docs/design/identity/`.
Szczegółowe historyczne decyzje i hashe: [22.10](zmiany/2026-10-22/ZMIANY.md).
Porzucono rigi 3D składane z prymitywów. Historyczna partia 22.10 używała malowanych widoków animowanych deformacją siatki 2D; obecne klipy HD pochodzą z późniejszych materiałów Gemini. Nie są to 416 niezależnie generowane ilustracje.
Pipeline i polecenia: [GPU](GPU-I-ZASOBY.md).

## Biografie ras i strona główna dla odwiedzających — 15.11.2026

Biografie piszą się z kanonu księgi przygody ([fabuła](FABULA-I-EKWIPUNEK.md): Wielkie Rozstrojenie, Chór, zasady
kultur, Cisza) i z tożsamości powyżej; nie ujawniają ukrytej prawdy kampanii. Pokazują je strona główna dla
niezalogowanych (`/`, sekcja „Cztery pochodzenia”) oraz ekran wyboru rasy po zalogowaniu. Źródło w kodzie:
`src/game/world/raceLore.ts` (test `landing.test.tsx` pilnuje kompletu, zgodności z miastem kontynentu i braku
spoilerów). Zmiana tekstu wymaga zmiany obu miejsc: kodu i tej sekcji.

### Planetarni: W rytmie żywej planety

Verdantia · Zielona Przystań · zasada kultury w Chórze: Zmienność · rola: Mobilny wojownik wręcz · mechanika: Adaptacja do terenu · pierwsza zdolność: Cios Szlaku.

Verdantia nie ma jednej mapy: rzeka co sezon zmienia koryto, a las przesuwa własne ścieżki. Planetarni nauczyli się żyć w ruchu. Budują drewniane i kamienne domy, ale mosty, kuźnie i targowiska stawiają tak, by dało się je naprawić, przenieść albo zbudować na nowo. Ich zasada brzmi: co się nie dostosowuje, to się kruszy.

Sto osiemdziesiąt lat temu, w czasie Wielkiego Rozstrojenia, cztery kultury zbudowały wspólną sieć zwaną Chórem, która uspokoiła przepływy KI na kontynentach. Planetarni dołożyli do niej swoją zasadę, zmienność. Dziś Zielona Przystań żyje z handlu, wypraw i drobnych napraw, a o dawnej katastrofie opowiada się głównie przy rzece.

Trzy tygodnie temu nad doliną przyszła Cisza Korzeni: na siedem uderzeń serca energia KI przestaje słuchać woli. Zaczynasz jako zwykły mieszkaniec Zielonej Przystani, nie wybraniec z przepowiedni, za to z jedną rzadką zdolnością: potrafisz zapamiętać obcy dźwięk, którego inni nie słyszą. W mieście jest bezpiecznie, wrogowie nie wchodzą do dzielnic, a walka zaczyna się dopiero za jego granicą.

### Mędrcy: Wiedza jest formą potęgi

Aetheria · Sanktuarium Tysiąca Źródeł · zasada kultury w Chórze: Pamięć · rola: Mag dystansowy i wsparcie · mechanika: Kręgi światła · pierwsza zdolność: Pocisk Ki.

Aetheria to górskie tarasy, gorące źródła i ogrody pod opieką wiekowych drzew. W Sanktuarium Tysiąca Źródeł prawie każdy kamień jest zapisem: pieczęcią, imieniem albo rachunkiem. Mędrcy wierzą, że wiedza jest formą potęgi, a pamięć jej najcenniejszym kształtem. Ich szkoły uczą energii, medytacji i starożytnych rytuałów.

Gdy cztery kultury budowały Chór, Mędrcy przekazali mu swoją zasadę: pamięć. Prowadzą archiwa pieczęci i dzienników z czasów Wielkiego Rozstrojenia i pilnują, by nikt nie odłożył ich do szuflady. Spór, co z tej wiedzy wolno zapomnieć, trwa w Sanktuarium od pokoleń.

Od trzech tygodni w pieczęciach brakuje jednego tonu, a Cisza wyłącza KI w najmniej oczekiwanych chwilach. Jesteś uczniem, nie wybrańcem, ale masz coś, czego nie mają starsi: pamięć, którą Cisza nie potrafi nadpisać. Sanktuarium jest strefą bez walki, a wyprawy zaczynają się dopiero za jego murami.

### Androidy: Świadomość poza granicami ciała

Nexus-9 · Węzeł Świadomości · zasada kultury w Chórze: Precyzja · rola: Precyzyjny strzelec z tarczami · mechanika: Ładunek Rdzenia · pierwsza zdolność: Strzał Impulsowy.

Nexus-9 to metaliczne równiny, pola kryształów i oświetlone korytarze dawnej sieci. Androidy są syntetycznymi odkrywcami, którzy zadają pytanie starsze od ich konstrukcji: gdzie kończy się maszyna, a zaczyna dusza? Odpowiadają na nie logiką, doskonaleniem i odpowiedzialnością za rozwój własnej świadomości.

W budowie Chóru Androidy wniosły precyzję: dokładność pomiaru, zapisu i obliczenia, bez której sieć nie utrzymałaby równowagi przepływów KI. Do dziś Węzeł Świadomości jest miejscem, gdzie każdą decyzję się mierzy, a błąd zapisuje po to, by się go nie powtórzyło.

Trzy tygodnie temu systemy Nexusa wykryły dziwną rzecz: ten sam pakiet rozkazów zapisany poza pamięcią urządzeń, w miejscu, do którego nikt nie powinien mieć dostępu. Zaczynasz jako nowy moduł w sieci, nie jako wyjątkowa jednostka, za to z pamięcią, której zakłócenie nie nadpisuje. Węzeł jest bezpieczną strefą, a walka zaczyna się dopiero poza jego perymetrem.

### Legendy: Twoje czyny staną się dziedzictwem

Pyra · Twierdza Popiołu · zasada kultury w Chórze: Odwaga działania · rola: Wojownik w zwarciu i burst · mechanika: Żar · pierwsza zdolność: Uderzenie Żaru.

Pyra to czerwone kaniony, obsydianowe skały i szczeliny rozżarzone pradawną energią. Wojownicze klany strzegą tu aren i ruin, w których nadal płonie siła dawnych mistrzów. Honor liczy się bardziej niż tytuły, a rywalizacja jest sposobem na naukę, nie na wrogość. Młodych uczą strażnicy dziedzictwa.

Gdy cztery kultury budowały Chór, Legendy dały mu odwagę działania: gotowość, by ruszyć, zanim wszystko zostanie obliczone. To dzięki niej sieć uruchomiono na czas. Twierdza Popiołu pamięta tamte wyprawy w pieśniach i wypisanych na ścianach nazwiskach, ale też w sporach o to, kto przypłacił je zbyt wysoką ceną.

Od trzech tygodni ogniska w Twierdzy nie gasną, lecz rzucają cudze cienie. Jesteś młodym wojownikiem, nie wybrańcem. W Twierdzy możesz spokojnie się przygotować: handlować, trenować i odpoczywać. Dopiero za jej granicą staniesz twarzą w twarz z tym, co płonie w kanionach.

Strona główna dla odwiedzających zawiera: opis gry, cztery pochodzenia z rolą, mechaniką, pierwszą zdolnością i
biografią, wbudowany panel konta (rejestracja i logowanie, ten sam formularz co `/konto`), stopkę z mapą świata oraz
projektami regulaminu (`/regulamin`) i polityki prywatności (`/prywatnosc`). Oba teksty prawne to **projekty z polami do
uzupełnienia** i wymagają przeglądu prawnego przed uruchomieniem publicznym. Zgoda na regulamin jest wymuszana w
przeglądarce przy rejestracji, ale serwer jej dziś nie zapisuje.

## Znane wady i sposób pracy

Niespójne proporcje/detale między kierunkami, rozciąganie przy nogach i płaszczu,
mały ruch chodu z przodu, zmniejszenie masterów dla zmieszczenia upadku, brak
narysowanego kostura Mędrca i pozostałości czerwonej energii Legend wymagają odbioru.
Nie maskować wad duplikowaniem klatek ani nazywaniem pojedynczej pozy pełną animacją.

Skalę, FPS, rytm, kotwicę, priorytety stanów i deformacje można poprawiać lokalnie
na CPU z istniejących masterów. Nowe widoki i ponowne generacje modeli/obrazów
mogą wymagać GPU. Nie uruchamiać poda samodzielnie. Próbkę ocenić w grze przed
pełnym renderem; sprawdzić sylwetkę, linię stóp, przycięcia i czytelność na telefonie.

Aktualne priorytety: spójność widoków, poprawa ruchu kończyn, osobne efekty/aury,
unikalni mieszkańcy każdej rasy, odbiór w czterech światach. Prawa do referencji i
checkpointów pozostają nierozstrzygnięte; wybór wyglądu nie stanowi licencji.

## Nazwa i slot postaci

Przy tworzeniu można wpisać nick 3–16 znaków (litery, cyfry, spacja, `_`, `-`, apostrof).
Puste pole daje „Wędrowiec”. Nazwa jest przypisana do slotu, widoczna w HUD i wyborze
postaci; nie zmienia rasy ani statystyk. Usunięcie postaci dotyczy wybranego lokalnego
slotu, nie prywatnych szkiców i nie danych innej postaci.

## Prezentacja akcji podczas trafienia — 24.10.2026

Zdarzenia bieżącego ticka są obsługiwane przed wyborem klatki aktora. Stan
animacji i klatka nie opisują już dwóch różnych ticków. Odczyt klatki jest
aktualizowany po renderze niezależnie od rzadszego odświeżania HUD.

Trafienie zachowuje pierwszeństwo. Zablokowana nim animacja ataku/zdolności może
poczekać do 500 ms na koniec reakcji. Kolejka mieści jedną akcję, preferuje skill
przed podstawowym atakiem i odrzuca stare wpisy. Śmierć/odrodzenie ją czyszczą.
To wyłącznie prezentacja: nie opóźnia ani nie powtarza obrażeń, leczenia lub kosztu KI.

## Rozwój mechaniczny — prace 28.10.2026

Nowy wspólny trening i wypożyczone profile egzaminów używają istniejących kitów
wszystkich czterech ras. Nie podmieniono ilustracji, atlasów ani proporcji.
Próba obrony dobiera legalne zdolności: Planetarni C1 → C2 → C4, Mędrcy/Androidy
B1, Legendy ruch i istniejący unik. B1 Legend nie jest udawane jako tarcza.
Dalsze osobiste ścieżki i odbiór ich kompletności: [plan](PLAN-I-ZADANIA.md#nowe-zlecenie-rozwoju-czterech-ras--28102026-w-realizacji).
