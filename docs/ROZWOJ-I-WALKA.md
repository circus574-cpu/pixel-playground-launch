# KI Legends — rozwój i walka

## Stan bieżący w aktualnej grze — 06.12.2026 (`OTA 1.14.49` live + `OTA 1.14.50` Próby Rasowe)

- **Pełne 48 kanonicznych Prób Rasowych (144 stopnie) w Godot/Android i na serwerze (`racial_trials.json`, `racial_trials_engine.gd`, `racial_trials_room.gd`, `interior_room.gd`, `world.gd`, `rpg_hud.gd`, `economy.ts`):**
  - Z kanonicznych modułów `src/game/development/` wygenerowano `ports/godot-isometric-world/data/racial_trials.json` (`scripts/godot/export_racial_trials_catalog.ts`): dokładnie **48 prób** (`TV01–TV12` Planetarni, `TA01–TA12` Mędrcy, `TN01–TN12` Androidy, `TP01–TP12` Legendy), **16 dziedzin** (4 na rasę), **144 stopnie** (I / II / III), jednorazowe punkty Praktyki (`100 / 150 / 200` = `5 400` za komplet 12 prób, 0 XP), **12 wariantów mistrzowskich umiejętności** (`A1/B1/C1` odblokowywanych przy Randze Dziedziny II), **6 modułów konstrukcyjnych Androidów** (limit 3 modułów / 10 energii), **Kronika** oraz **4 Tytuły Mistrzowskie** (`Strażnik Żywych Szlaków`, `Powiernik Żywej Pamięci`, `Architekt Własnej Woli`, `Płomień Własnej Przysięgi`).
  - Pełna, realnie grywalna sala `racial_trials_room.gd` dostępna z każdej **Areny** i **Sali Rady/Sanktuarium** w stolicach wszystkich 4 kontynentów: **27 prób arenowych w czasie rzeczywistym 60 Hz** (fale przeciwników, przełamania B1, strzały w kolejności/ruchome/oznaczone A1, kontratak, powstrzymany cios, flankowanie i odwrót, kamienny rytm, budżet KI, sekwencje/pasma/okna Ładunku i Żaru, trasy wiatru/obciążenia/obozu/posłańca, okna osłony za filarami, fale barier, eskorta i obrona odwrotu, węzły skupienia) oraz **21 interaktywnych prób taktycznych/planszowych** (optyczna plansza 8×8 zwierciadeł z ray-tracingiem `TA05`, podział wody dla osad `TV08`, zestaw wyprawowy `TV07`, układ modułów Androidów `TN08`, weryfikacja logów, źródeł, pieczęci, obwodów i diagnostyki).
  - Autorytatywna walidacja i zapis po stronie serwera (`complete_racial_trial`, `select_racial_variant`, `toggle_racial_module` w `src/server/godot/economy.ts`) z zachowaniem pełnej kompatybilności wstecznej istniejących zapisów postaci.
- **Aktywna walka Etap 1–4 i symulacja niezależna od FPS (`combat_engine_iso.gd` + `world.gd` + `labyrinth_room.gd` + `boss_ai_iso.gd` + `rpg_hud.gd`):**
  - **Krok stały 60 Hz (`SIM_DT = 1/60`, `delta <= 0.10`, maks. 6 podkroków):** ruch, dash, pociski, cooldowny i walka działają identycznie przy 15 FPS i 60 FPS; obrażenia są rozstrzygane wyłącznie przez geometrię hitboxów i timery rozgrywki, nigdy przez animacje.
  - **Etap 1 (Fundament):** ręczny kierunek ataku (`aim_world_dir`), rzeczywisty geometryczny stożek/łuk cięcia wręcz (cleave na wiele celów z przodu dla Legend i Planetarnych, bez trafiania wrogów za plecami), kierunkowe lecące pociski z detekcją segment-vs-koło (Mędrcy i Androidy, przebijający Finiszer na 4. ciosie), bufor ataku (`0.18s`) oraz kierunkowy dash (`[V]`) z nagrodą **★ IDEALNY UNIK** (`+15% KI` i `+25%` wzmocnienia kolejnego ciosu).
  - **Etap 2 (Dynamika):** 4-ciosowe kombo (`1.00× → 1.08× → 1.18× → 1.38×` + mikro-doskok na 3./4. ciosie), odzysk energii KI za realne trafienia (`+3.0 → +6.5 KI`), odrzucanie kierunkowe, mikro-ogłuszenie na finiszerze i żywe wskaźniki kombo/uniku w HUD.
  - **Etap 3 (Przeciwnicy):** grupowe AI z dyrektorem żetonów ataku (maks. 2 zwykłych przeciwników atakujących naraz, reszta okrąża), alarm stada (`92u`), wizualne telegrafy zamachu wręcz (`0.36s–0.46s` + pierścień na ziemi, przerywalne ogłuszeniem) oraz 8 kanonicznych wielofazowych bossów.
  - **Etap 4 (Oprawa i mobilność):** limit aktywnych efektów VFX (`MAX_ACTIVE_VFX = 56`) dla płynności na słabszych telefonach oraz 40 zmasterowanych ścieżek audio walki.
- **Balans progresji Poz. 1–50 (`progressionBalance.ts`, `economy.ts` + `/admin` zakładka „Balans i Progres”):** krzywa XP ma próg +100% od poziomu 3 (`180`, `300`, `1080`, `1480`…), prolog Poz. 1–5 jest wyrównany dla 4 ras (`250` PD, `280` złota), a serwerowa nagroda za potwory Poz. 6+ (`18 + lvl*7 + max(0, lvl-5)*6`) usuwa ścianę grindu na Poz. 15–20 (ok. `740–754` walk dla wszystkich 4 ras, różnica `< 2%`). Alokacja wolnych punktów w szybkość (`spd`) pozostaje zablokowana.
- **Zadania i eksploracja (`quest_engine_iso.gd` + `world_events_iso.gd` + `premium_minimap.gd`):** zweryfikowano wszystkie 110 grywalnych zadań (naprawiono 7 zadań dostawy przedmiotów w Aetherii i Nexus-9, przeniesiono wszystkie cele `discover`/`visit` na realne, osiągalne punkty lądu, naprawiono odczyt `reward.coins`, dodano złoty kompas celu zadania na minimapie i w trackerze HUD oraz blokadę pomijania strażników w wydarzeniach świata).
- **Baza vs balans produkcyjny bestiariusza:** `art/production/enemies/bestiary-owner.json` przechowuje bazę z 22.10.2026, a `art/production/enemies/roster.json` zawiera celowo wzmocnione produkcyjne HP/ATK/DEF, przekazywane do generowanych plików (`nodes.generated.ts`, `base.generated.ts`) — nie edytować ich ręcznie.
- **Progresja, rzemiosło i autorytatywne PvE:** pokonywanie potworów, bossów, strażników labiryntów i otwieranie skrzyń rozliczane jest przez serwer VPS (`/ws/godot/*`, jednorazowy odbiór łupu z ziemi, ochrona przed duplikacją). Działa miejski trening bez XP, ulepszanie ekwipunku `+1..+9` w Kuźni, 265 receptur craftingu, 455 przedmiotów (0 luk arbitrażowych), Dojo, 48 kanonicznych Prób Rasowych i 14 wydarzeń świata.

---

**Historyczny zakres PR #145, 12.11 (wersja przeglądarkowa):** 48 prób / 144 stopni oraz 48 fizycznych
zastosowań dziedzin, 12 fragmentów Księgi, 32 późne warianty i 48 wypraw
są zintegrowane z istniejącą grą. Rozwój v4, klasyczny zapis v11, Superior v7.
[Wyniki i ograniczenia odbioru](zmiany/2026-11-12/ZMIANY.md).
Niżej zachowano wcześniejsze checkpointy; ich liczby opisują ówczesny stan.

**Domykanie rozwoju — 48/48 kontrolerów prób, 144 stopnie (11.11):** dodano
pozostałe sześć prób Legend: obciążenie, przełamania, fale, ratunek i odwrót.
Odblokowania i walidacja zapisu korzystają ze wspólnego rejestru. Tytuły czterech
ras są wyliczane z finału, sześciu projektów i kompletu prób III, bez premii
statystyk. Budżet z aktywnych katalogów: 17 800 praktyki na rasę.
To komplet katalogu prób, nie odbiór całej kampanii. [Wyniki i dalszy zakres](zmiany/2026-11-11/ZMIANY.md#6-komplet-prób-i-warunki-tytułów).

## Historyczny checkpoint 42 prób, 11.11.2026

Robocza kontynuacja `feature/development-remaining-trials-20261111` od `32ed1b9f`:
Kalibracja TN01–TN03, Termika TN04–TN06, Tożsamość TN10–TN12,
Kontrola Żaru TP04–TP06. Katalog ma 42/48 prób i 126/144 stopni; Planetarni,
Mędrcy i Androidy po 12/12, Legendy 6/12. To checkpoint, nie odbiór pełnej kampanii.
Pozostają Ciało TP01–TP03, Przysięga TP10–TP12 oraz interakcje dziedzin,
późne wyprawy, tytuły, graf/budżet i pełna regresja.

Kalibracja używa rzeczywistych, niehomingowych pocisków, oznaczenia A1,
widoczności i limitu chybień. Termika używa legalnych profili bazowego/C7/C8
(maksimum 100/150/70), bez ręcznego dodawania Ładunku. Kontrola Żaru korzysta
z rzeczywistych trafień i zużycia C4. Budżet KI liczy każdy realny wydatek;
regeneracja go nie odnawia. Stałe sali, nie kanonu: limit 240 s,
sygnał 1,5 s, okno 3 s, maksymalna przerwa aktywności przy utrzymaniu 8 s.

Tożsamość porównuje jawne materiały ćwiczebne z niezależnym rejestrem;
nie udaje kryptograficznego dowodu. Terminal ratunkowy ma rzeczywiste stany
izolacji, kopii, zasilania i łączności oraz chronioną pamięć. Nie zmienia
pamięci postaci ani jej zapisów. Bez zmiany kanonu i istniejących statystyk.

Kalibracja II odblokowuje `mn-mark` i `mn-optics`, TN03 II `mn-precision`,
Termika II `mn-discharge` i `mn-routing`, Kontrola Żaru II `mp-burst`.
To odblokowania istniejących efektów, bez automatycznego wyposażania modułów.
Formaty zapisu pozostają 10/6 i development v3. Dane w kopercie własnej postaci,
nagrody jednorazowe i CAS pozostają wspólne. Nie scalać do main ani publikować.

## Połączenie Skupienia i Pamięci — 11.11.2026

Osobna gałąź `feature/development-focus-memory-20261111` łączy PR #90
(`77dfb0e7`) z PR #122 (`87118369`), zachowując oba rodzaje prób.
Katalog: **30/48 prób, 90/144 stopni**. Planetarni i Mędrcy po 12/12,
Androidy i Legendy po 3/12. To komplet katalogu prób dwóch ras, nie odbiór ich
pełnej kampanii. Pozostaje **18 prób / 54 stopnie**, cztery warianty, trzy moduły,
interakcje dziedzin w świecie, późne starcia, tytuły, graf i balans.

Mędrcy mają w katalogu 5400 praktyki z prób; przy niezmienionych pozostałych
źródłach arytmetyczny budżet wynosi 17 800. Nie potwierdza to jeszcze osiągalności
wszystkich źródeł w kampanii. Pamięć nie dodaje premii bojowej; Skupienie II
nadal wymaga minimum II wszystkich trzech prób i odblokowuje `ma-focus`.

Formaty development v3 / klasyczny v10 / Superior v6 pozostają bez zmian.
Zachowano odrębne identyfikatory i stare nagrody, transakcje, ochronę przed
nadpisaniem w drugiej karcie i migracje. Dodano testy odczytu po przejściu obu
dziedzin w obu kolejnościach oraz ochrony przed ponowną nagrodą.

Nie scalono do main ani nie publikowano. Baza jest kontynuacją #90, nie bieżącym
main; przed przyszłym wydaniem potrzebna jest osobna integracja nowszego main.
[Zmiany i wyniki kontroli](zmiany/2026-11-11/ZMIANY.md).

## Skupienie Mędrców — kontynuacja rozwoju, 05.11

Gałąź `feature/racial-focus-trials-20261105` opiera się na zapisanym PR #90
(`a9e44175946fc11f85f823879da535de2deb3e83`). Nie zmienia jego gałęzi,
nie scala nowego main i nie podmienia cudzej grafiki. To następna partia rozwoju,
nie ukończenie pełnej kampanii czterech ras.

Zaimplementowano TA07/TA08/TA09 w trzech stopniach według §7.5 zlecenia właściciela:

- TA07: 2/3/4 pełne, nieprzerwane kanały rzeczywistego C1. Stanowiska wymagają
  dojścia i sygnału co najmniej 1500 ms. Normalny cooldown 15 s i zasady
  przerywania C1 pozostają. Profil sali daje 20 s na rozpoczęcie po sygnale.
  Kit udostępnia efemeryczne potwierdzenie ukończenia/przerwania, niezależne od
  renderera i nieobecne w zapisach. Końcowy tick nie może wydać drugiego,
  pozytywnego potwierdzenia po przerwaniu przez onTick.
- TA08: 3/4/5 rzeczywiście zasilanych celów w limicie 70/65/60% testowego KI.
  Jawny profil sali oferuje precyzyjny przepływ za 10% maksimum i szeroki za 25%.
  Każdy pobiera KI z wypożyczonego profilu. Kontroler liczy łączny wydatek;
  regeneracja nie odnawia budżetu. Różne mieszane rozwiązania są dopuszczalne,
  jeśli mieszczą się w limicie. Odległość, LOS, odczyt stanowiska i numer rundy
  sprawdza istniejący kontroler. Nie są to nowe koszty kanonicznych technik.
- TA09: 2/3/4 węzły przez pełne 45/60/75 aktywnych sekund. Profil sali wymaga
  kolejnych odwiedzin w promieniu 45 j. i utrzymania pozycji przez 500 ms.
  Każdy węzeł wygasa po `liczba_węzłów × 8000 + 2000` ms od odnowienia;
  początkowe okno pozwala dotrzeć do całej sieci. Wejście w widoczną czerwoną
  strefę przerywa próbę. Jednorazowe odwiedziny i AFK nie zaliczają utrzymania.

Skupienie II, minimum wszystkich trzech stopni, odblokowuje istniejący `ma-focus`:
odzysk KI ×1,20 i kanał ×1,50. Bez zmian bazowych statystyk, drzewek i XP.
Wyniki, jednorazowe 100/150/200 praktyki i odtwarzanie używają obecnego ledgeru,
intencji i formatów 10/6, development v3. Właściciel nie dostaje wypożyczonego C1,
nie traci swoich zasobów ani cooldownów. Klient i serwer muszą znać ten sam katalog.

Katalog tej gałęzi: **27/48 prób, 81/144 stopni**; Mędrcy **9/12 prób**, 4050
praktyki z prób. Pozostaje **21 prób / 63 stopnie**, cztery warianty i trzy moduły,
interakcje dziedzin poza salą, późne starcia, tytuły, graf osiągalności i pełny
odbiór kampanii. Budżet katalogowy Mędrców nadal jest o 1350 mniejszy niż 17 800;
nie oznacza to pomiaru osiągalności. Kolejna dziedzina: Pamięć (TA10–TA12).
[Dowody, wyniki i ograniczenia](zmiany/2026-11-05/ZMIANY.md#skupienie-mędrców--ta07ta08ta09).

## Bariery Mędrców — kontynuacja PR #90, 04.11

TA04/TA05/TA06 odpowiadają §7.5 zlecenia właściciela z 28.10.
TA04 wymaga ochrony obiektu przed 3/4/5 falami, z minimum 50% HP. Wypożyczony
profil poznaje wyłącznie B1 oprócz podstawowego R; nie uczy go właściciela postaci.
Gracz staje w punkcie przechwycenia pomiędzy źródłem a rdzeniem i uruchamia B1
po zapowiedzi. Ochrona jest równa rzeczywistemu ubytkowi pojemności B1 przez
`kit.absorb`; sam unik/nietykalność ani tarcza użyta poza punktem nie chronią
rdzenia. `ProtectedActor` obsługuje HP, zdarzenia trafień i śmierć, wyłącznie
środowiskowo — bez rejestrowania obiektu jako celu AI potworów w mieście.
Profil ćwiczebny: 100 HP rdzenia, fala 30 obrażeń, promień przechwycenia 40 j.,
zapowiedź 1800 ms, przygotowanie pierwszej fali 1500 ms i kolejnych 11 s.
To jawne parametry sali; zwykła pojemność, koszt KI, czas i cooldown B1 pozostają
kanoniczne. Jedna nieosłonięta fala pozostawia 70 HP; dwie obniżają do 40 i przerywają próbę.

TA05 ma planszę z 2/3/4 obracanymi zwierciadłami i jawnym podglądem promienia.
Wspólny klientowi i serwerowi ray tracer odbija promień od / i \, sprawdza wszystkie
zwierciadła, odbiornik, chroniony punkt, wyjście poza planszę i pętle. Warunkiem
jest rzeczywista poprawna trasa, nie porównanie z ukrytym kodem odpowiedzi.
Ustawienia idą istniejącym polem `answerId`, bez nowego RPC ani zmiany formatu zapisu.

TA06 wymaga osłony w 3/4/5 oknach, w 1800/1500/1300 ms od zapowiedzi.
Dwa punkty znajdują się za istniejącą ścianą względem naprzemiennych źródeł.
W chwili rozstrzygnięcia gracz musi być w promieniu 50 j., mieć przerwaną linię
widoczności do źródła oraz wykonać ruch co najmniej 30 j. po sygnale. Przygotowanie
między oknami wynosi 1200 ms. Samo wcześniejsze zajęcie miejsca i AFK nie wystarcza.
To profil terenowego ćwiczenia, bez nowego modelu obrażeń lub fal AI.
Pauza zatrzymuje oba kontrolery, anulowanie usuwa przejściowy stan próby.

Bariery II (minimum trzech wyników) odblokowują istniejący `ma-barrier`,
bez zmiany kompromisu: czas ×1,50, pojemność ×0,80. Ledger wydaje praktykę
100/150/200 tylko raz za stopień; zapis zachowuje formaty 10/6 i development v3.
Katalog obejmuje **24/48 prób i 72/144 stopni**. Mędrcy mają 6/12 prób i 2700
praktyki z prób; wcześniejsza teoretyczna suma wynosi 15 100, wciąż o 2700 mniej
niż 17 800. Osiągalność/balans pełnej kampanii nie są jeszcze potwierdzone.
[Dowody i ograniczenia](zmiany/2026-11-04/ZMIANY.md#bariery-mędrców--ta04-ta05-ta06).

## Opieka Planetarnych — kontynuacja PR #90, 04.11

TV07/TV08/TV09 implementują §6.5 specyfikacji właściciela. Zapas wymaga wybrania
całego zestawu 3/4/5 różnych, prawidłowych składników z jawnej karty opisów.
Brak, dodatek, duplikat lub obcy identyfikator nie zalicza zestawu. To wypożyczone
materiały próby, bez nowych przedmiotów ani zużywania własnego ekwipunku.
Źródło wymaga jawnego podziału 4/6/8 jednostek między obie osady, zachowania całej
sumy i spełnienia obu zapotrzebowań. Kontroler odrzuca ułamki, ujemne wartości,
nieprawidłowy format i tworzenie dodatkowej wody; każdy wariant ma rozwiązanie.

Obóz to aktywne ćwiczenie z osłonami istniejącej sali i jej nawigacją/LOS.
Gracz zabezpiecza 2/3/4 punkty przez pełne 45/60/75 aktywnych sekund.
Profil ćwiczebny zmienia punkt co 10 s (ostatnie okno może być krótsze);
w każdym oknie trzeba dojść w promień 60 j. i stanąć za rzeczywistą przeszkodą
względem czerwonego źródła zagrożenia. Osiągnięcie osłony zalicza bieżące okno;
nie trzeba stać w nim przez całe 10 s. Samo odwiedzenie wszystkich punktów przed
upływem czasu nie kończy próby. Brak osłony w oknie oznacza porażkę, pauza
zatrzymuje zegar. To ćwiczenie terenowe, bez fal potworów i nowego modelu obrażeń.
10 s i promień 60 j. są profilem sali, nie nowymi statystykami ras lub potworów.

Opieka II (minimum trzech wyników) odblokowuje istniejący `mv-root`, bez zmiany
mnożników. Istniejące serwerowe intenty przesyłają wybór zestawu/podziału wody,
a wynik oblicza kontroler. Ledger wydaje 100/150/200 praktyki tylko raz.
Nie zmieniono formatów zapisu 10/6 i development v3, HUD, sterowania ani kontynentów.
Katalog obejmuje **21/48 prób i 63/144 stopni**. Planetarni mają **12/12 prób**
i 5400 praktyki z prób; wcześniejszy teoretyczny budżet sumuje się do 17 800.
To nie potwierdza jeszcze pełnej osiągalności i balansu kampanii ani tytułu
Strażnika Żywych Szlaków. Interakcje dziedzin poza salą i tytuły pozostają otwarte.
[Kontrole i granice odbioru](zmiany/2026-11-04/ZMIANY.md#opieka--tv07-tv08-tv09).

## Szlaki Planetarnych — kontynuacja PR #90

W tej partii dodano TV01/TV02/TV03, każdy w trzech stopniach. Źródło liczb:
`docs/design/racial-development-owner-2026-10-28.txt`, sekcja 6.5. Trasa wymaga
4/6/8 kolejnych checkpointów w 180/210/240 aktywnych sekund, najwyżej dwóch
wejść w jawnie oznaczone zagrożenie. Przebywanie w nim przez kilka klatek liczy
się jako jedno wejście, a odwiedzenie dalszego checkpointu nie omija kolejności.
Tropy wymagają 3/4/5 poprawnych odpowiedzi z 2/3/3 opcji, najwyżej jednej pomyłki;
wszystkie wskazówki znajdują się w jawnej karcie stanowiska.

Posłaniec korzysta z `EscortActivity` i nawigacji obecnej sali. Wymagane 2/3/4
checkpointy i co najmniej 50% HP, obecność gracza przy zatwierdzaniu punktu,
czekanie po odejściu gracza o ponad 220 j. Ciało `ProtectedActor` ma tu wyłącznie
środowiskowe obrażenia, bez rejestracji jako cel AI. Domyślny tryb istniejących
eskort bojowych i ochrona zwykłych NPC w miastach pozostają bez zmian.
Lokalny profil sali to 100 HP, zapowiedź zagrożenia 1800 ms, promień 65 j.,
20 obrażeń przy pozostaniu w nim po zapowiedzi, kolejna zapowiedź po 5 s.
Są to parametry ćwiczenia, nie nowe statystyki ras lub potworów. Użyto istniejącego
sprite'a i animacji NPC. Próba nie dodaje przeciwników ani nowych globalnych spawnów.

Szlaki II odblokowują istniejący `mv-trail`; jego mnożniki i koszty nie są zmieniane.
Wyniki i jednorazowe 100/150/200 praktyki idą przez istniejące intenty i ledger.
Nie zmieniano formatów zapisu 10/6 ani development v3. Katalog obejmuje teraz
18/48 prób i 54/144 stopni; Planetarni mają 9/12 prób i 4050 praktyki z prób.
Wcześniejszy teoretyczny budżet Planetarnych to teraz 16 450, nadal o 1350 mniej
niż 17 800. Pełnej osiągalności ani balansu kampanii nadal nie potwierdzono.
Pozostaje implementacja interakcji dziedzin w kontynencie poza salą prób.
[Kontrole tej partii](zmiany/2026-11-03/ZMIANY.md#szlaki--tv01-tv02-tv03).

## Kontynuacja PR #90 — Żywa Ziemia, 03.11.2026

Na gałęzi rozwoju (bez scalenia/publikacji) dodano TV04 Otwarty przepływ,
TV05 Kamienny rytm i TV06 Granica skażenia, według specyfikacji właściciela
28.10. TV04 wymaga kolejności 2/3/4 węzłów odczytanej ze strzałek. TV05
sprawdza niezależnie 4/6/8 unikniętych uderzeń oraz 2/3/4 skuteczne kontry;
trafienie przez zapowiedź nie zwiększa liczby uników. TV06 wymaga oznaczenia,
a następnie oczyszczenia 3/4/5 miejsc według jawnych pomiarów. Zdrowych miejsc
nie wolno dotykać, samo oznaczenie nie jest oczyszczeniem. Stanowiska znajdują
się w rzeczywistej sali Phaser i używają istniejących interakcji/sterowania.
To ćwiczenia na wypożyczonym profilu, nie nowe obiekty fabularne na kontynencie.

Stopień dziedziny jest minimum wyników tych trzech prób; stopień II odblokowuje
istniejący `mv-earth`, bez zmiany jego kanonicznych mnożników. Kontrolery wyniku,
serwerowy intent i zapis używają wspólnego katalogu; jednorazowe nagrody pozostają
100/150/200 praktyki. Walidator wymaga poprawnego ledgeru i odblokowania mistrzostwa.
Nie zmieniano formatów zapisu 10/6 ani development v3. Panel pokazuje teraz obie
zaimplementowane dziedziny Planetarnych zamiast podpisywać wszystkie próby jedną.
Planetarni mogą zdobyć z 6 prób 2700 praktyki; przy poprzednich założeniach budżetu
katalogowego nadal brakuje 2700 do 17 800. Inne rasy pozostają na 3 próbach/1350,
z wcześniejszym niedoborem 4050. Nie jest to jeszcze pełny audyt osiągalności budżetu.
[Dowody i pozostała praca](zmiany/2026-11-03/ZMIANY.md#żywa-ziemia--tv04-tv05-tv06).

## Pierwsze próby rasowe — gałąź robocza 03.11.2026

W PR #90 dodano 12 kontrolerów / 36 stopni: TV10–12, TA01–03, TN07–09 i TP07–09.
Wynik wymaga faktycznych odpowiedzi, ruchu i trafień w sali wypożyczonego profilu,
a zatwierdza go właściciel aktywnej próby. Stopień dziedziny jest minimum trzech prób.
II Pieczęci odblokowuje `ma-seal`, II Konstrukcji `mn-barrier` + `mn-shield`,
II Pojedynku `mp-cuts`; Pamięć nie dostaje niezatwierdzonej premii bojowej.
To nie jest komplet 48 prób ani wszystkich interakcji dziedzin w świecie.
[Implementacja, migracje, testy i granice odbioru](zmiany/2026-11-03/ZMIANY.md#próby-rasowe--pierwsze-12-kontrolerów-i-36-stopni).

## Kontrolery fabuły i kronika — gałąź robocza 03.11.2026

Na `feature/complete-character-development` działają eskorty bojowe i obrona punktów
z rzeczywistymi obrażeniami, AI i zapisem punktów wznowienia. Integracje kontrolowane
poziomu 40 przechodzą 24 rozdziały i 24 projekty oraz zapisują sześć etapów broni
każdej rasy. Cztery testy rzeczywistej geometrii Superior potwierdzają bindingi i trasy.
Kronika pokazuje zdobyte świadectwa, tło i rzeczywistą decyzję; komplet opowieści ma
570–679 słów. Nie przyznaje brakujących jeszcze tytułów mistrzowskich.
[Zakres, wyniki, warunki testowe i pozostałe braki](zmiany/2026-11-03/ZMIANY.md#domykanie-rozwoju--partia-2-eskorty-obrona-i-kronika).
To gałąź robocza, bez scalenia i publikacji. W checkpointcie kontrolerów fabuły próby
nie były jeszcze wdrożone; aktualną partię 12 prób opisuje sekcja wyżej.

## Naprawy wyposażenia — gałąź robocza 03.11.2026

`feature/complete-character-development` usuwa błędne mapowanie bonusów HP/KI,
ruchu i krytyka oraz chroni przed leczeniem przez zmianę wyposażenia.
Obowiązuje zasada z §3.1 zlecenia: wzrost maksimum nie zwiększa bieżącego HP/KI,
a spadek jedynie przycina nadmiar. Wcześniejsza implementacja proporcji została
skorygowana; [odtworzenie i regresje](zmiany/2026-11-03/ZMIANY.md#korekta-zasobów-wyposażenia--zgodność-z-zleceniem).
To pierwsza partia domykania, bez publikacji i bez zamknięcia fabuł/prób.
[Implementacja, testy i dalsze prace](zmiany/2026-11-03/ZMIANY.md#domykanie-rozwoju--partia-1-statystyki-wyposażenia).

## Audyt kompletności — 03.11.2026

Na `main@13983467` pełny zakres rozwoju czterech ras pozostaje **NIEUKOŃCZONY**.
Późniejsze prace dostarczyły 46/46 grafik i 41 plików audio, ekwipunek/depozyt
i administrację. Nadal brakuje 48 prób rasowych, odblokowania 12 wariantów oraz
kontrolerów eskort bojowych/ochrony. Potwierdzono blokady H-V03, H-A05, H-N03
i H-P06 oraz błędne naliczanie części bonusów nowych przedmiotów (HP/KI/ruch/krytyk).
Pełny zestaw testów jednostkowych: 1088 PASS / 0 FAIL / 10 SKIP;
nie potwierdza ukończenia brakujących ścieżek gry.
[Raport, konkretne blokady, budżet praktyki i reprodukcja błędów](zmiany/2026-11-03/ZMIANY.md#audyt-kompletności-rozwoju-postaci--03112026).

Poniższe checkpointy z 28–29.10 opisują historię implementacji.

> **Stan po integracji 29.10.2026, `main@5cea48da`:** PR #55 i #61 są scalone przez #62 i opublikowane. Działają wspólny trening/egzaminy, częściowe dziedzictwa oraz nowe parametry Unik, szybkość ataku i Technika bez wzrostu za poziom. Portret otwiera rzeczywiste statystyki z prezentacją wartości i premii. Obowiązują formaty klasyczny9 i Superior5, opisane [w sekcji integracji](#integracja-oczekujących-gałęzi--29102026). Późne rozdziały i próby nie są ukończone, a pełna regresja walki nie ma zielonego odbioru. [Wyniki i publikacja](zmiany/2026-10-29/ZMIANY.md#stan-po-scaleniu-i-publikacji--aktualizacja-dokumentacji).

> **Audyt 28.10.2026, `main@30f7b8d5`:** Combat V3 scalono przez #48; w #51 scalono animacje HD czterech ras (klatki 256 px, skala wyświetlania zachowuje poprzednie proporcje). Nie jest to potwierdzenie płynnej, bezbłędnej walki. W pełnym Playwright PR #49 scenariusz Planetarnego w `e2e/three-races-pve.spec.ts:176` uzyskał 2 zamiast 3 zabójstw w 60 sekund (1 FAIL / 182 PASS). W nowszym WebGL #52 na `a4ee855e` stwierdzono 7 FAIL, wszystkie z timeoutem poszukiwania żywego przeciwnika przez `liveEnemy` w `e2e/fixtures.ts:223`; problem dotyczy m.in. Mędrców i Androidów. Przyczyny technicznej nie potwierdzono. **Nie zaliczać całego Combat V3; nie usuwać ani nie rozluźniać testów.** Dowody: [28.10](zmiany/2026-10-28/ZMIANY.md#audyt-niezależny-28102026--stan-po-pr-52).

## Symulacje CPU — checkpoint 23.10.2026

Wstępny przebieg rzeczywistego `GameSession` i AI potworów objął 1392 scenariusze,
po 16 prób: 22 272 walki. Wyniki: 20 346 zwycięstw, 1487 śmierci i 439 timeoutów.
To porównanie czterech ras, trzech wariantów wyposażenia/zdolności i potworów
w pobliżu ich poziomu, nie ukończone dwa raporty rozwoju 1–20 oraz 20–40.
[Macierz i założenia](zmiany/2026-10-23/qa/cpu-game-content/balance.json),
[dane CSV](zmiany/2026-10-23/qa/cpu-game-content/balance-matrix.csv).

Osobne zakresy 1–20/20–40 są pracą w toku. Najwyższy poziom obecnego kanonicznego
potwora to 18. Wariant skalowanych przeciwników 20–40 w narzędziu jest propozycją
wyłącznie do symulacji; nie zmienia katalogu ani statystyk produkcyjnych.
Próba tej propozycji w QA jest wyraźnie oznaczona jako niepełna.
Model XP/h zakłada 30 s podróży i 5 s odpoczynku na walkę, sprzedaż materiałów
oraz koszt gospody; nie jest pomiarem czasu gry człowieka ani pełnej ekonomii.

Aktualizacja: 23.10.2026. Silnik ras i 40 potworów jest w kodzie; nie oznacza to
ukończonego rozmieszczenia potworów ani odbioru balansu. Nowe 98 zadań i rozszerzony
katalog ekwipunku są [projektem fabularnym](FABULA-I-EKWIPUNEK.md), nie obecną kampanią.

## Obowiązujące reguły

- Baza + przyrost × (L−1), zaokrąglenie statystyk całkowitych do najbliższej, połówki w górę.
- Obrażenia `max(1, ATK × mnożnik − DEF/2)`, bez zaokrąglania pojedynczego trafienia.
- Ruch: baza × `(1 + 0.05 × (min(L,20)−1))`; odstęp ataków nie rośnie z poziomem.
- Jeden punkt umiejętności na poziom, bez limitu 20 (decyzja właściciela 03.11.2026; limit 20 był punktem
  startowym pod późniejszy rozwój drzewek); korzeń kosztuje punkt. Poziom nie ma limitu gry;
  `LEVEL_MAX = 10 000` to bezpiecznik danych, nie reguła rozgrywki.
  29 węzłów na rasę, pary A7/A8, B7/B8, C7/C8 wykluczają się.
  Tryb KI: poziom 20 i dowolna zdolność ostateczna A9/B9/C9.
- Rangi węzłów: ID powtórzone w `skills` oznacza kolejny wydany punkt; korzeń ma jedną rangę.
  **Decyzja właściciela 12.11.2026 na gałęzi bilansu:** pierwsza premia węzła wynosi połowę
  poprzedniej, każdy następny punkt dodaje 10% tej nowej bazy. Dla starego bonusu `B`:
  `B(r) = B × 0,5 × (1 + 0,1 × (r−1))`, a nie procent składany. Przykład: 10% → 5%, 5,5%, 6%.
  Wartości historycznego aneksu i `nodes.generated.ts` pozostają źródłem sprzed tej decyzji;
  aktualne skalowanie obsługuje wspólny `rankScaling.ts`, opisy obu drzewek `nodePresentation.ts`.
  Zwykły atak pozostaje odniesieniem ×1: dla sumy obrażeń zdolności `D≥1` bonus jest liczony
  jako `1 + (D−1) × 0,5 × (1 + 0,1 × (r−1))`; serie dzielą tę sumę na istniejącą liczbę trafień.
  Leczenie, tarcze, DOT i dodatkowe trafienia są bonusami liczonymi od zera. Zachowano punkty,
  poprzedników, wykluczenia, warunek KI, bazowe koszty/odnowienia i bazowe statystyki ras.
  Stała geometria, podstawowe efekty zdolności i dwustanowe wybory (np. limit ładunku,
  wyłączenie przegrzania, gwarantowany krytyk) nie stają się premiami procentowymi.
  Odbicie/spowolnienie/osłabienie nadal mają limit 90%, ogłuszenie bonusowe 3 s, cooldown minimum 10%.
  [Decyzja i pomiary](zmiany/2026-11-12/ZMIANY.md#2-nowe-skalowanie-premii-drzewka--decyzja-i-pomiar).
- Pierwszy reset do poziomu 10 darmowy; kolejne 50 × poziom monet.
- Krytyk ×1,5; mikstura 40% maks. HP, cooldown 6 s; regeneracja poza walką 0,3% maks. HP/s.
- Dzień modelu potworów 8 minut (ostatnie 3 to noc); nie jest to pełny zegar świata.
- Pokonanie gracza kosztuje 10% postępu do następnego poziomu (`DEATH_XP_LOSS`, decyzja właściciela
  07.11.2026). Karę liczymy od `player.xp`, który jest licznikiem wewnątrz poziomu, więc śmierć nigdy
  nie cofa poziomu; przy zerowym postępie kara wynosi zero i komunikat o niej nie pada.
- Bestiariusz 07.11.2026: każdy z 40 potworów nakłada co najmniej jeden efekt statusowy, a statystyki
  z `roster.json` idą w górę rampą od poziomu potwora (1–4: HP ×1,5 ATK ×1,3 DEF ×1,15; 6–10: ×1,9 ×1,8
  ×1,2; 12–18: ×2,2 ×2,3 ×1,25). `xp` bez zmian — to osobna decyzja właściciela.
- Materiały: 30 typów po 99 sztuk, skup `round(2 + 1.5 × poziom źródła)`.
  Założenia spoza aneksu zatwierdzono przez właściciela 23.10.2026.

## Obecny ekwipunek, zadania i zapisy

| ID       | Przedmiot            | ATK | DEF | Kup / sprzedaj |
| -------- | -------------------- | --: | --: | -------------: |
| `potion` | Mikstura życia       |   0 |   0 |          8 / 3 |
| `tusk`   | Kieł dzika           |   0 |   0 |       brak / 5 |
| `sword`  | Ostrze strażnika     |   8 |   0 |        40 / 18 |
| `vest`   | Kamizelka podróżnika |   0 |   3 |        25 / 10 |

Obecne ulepszenie miecza: jednorazowo +4 ATK za 15 monet. Od 01.11.2026 wdrożono pełny 8-slotowy ekwipunek postaci (`head`, `weapon`, `armor`, `offhand`, `hands`, `ring`, `amulet`, `feet`) zintegrowany z panelem `DiabloInventory`, 40-slotową torbę podróżną (`bagItems`) oraz miejski depozyt (`DepotPanel`: skarbiec na złoto i skrzynia magazynowa na ekwipunek) obsługujący katalog przedmiotów V2 oraz przedmioty klasyczne.
Nie zastępować tych liczb propozycjami z księgi przygody bez osobnego wdrożenia.
XP do następnego poziomu: `100 + 60 × (L−1)` (bez górnego limitu poziomu); dojście do 20: 12 160 XP.

Klasyczny zapis v9 obejmuje umiejętności, materiały, resety, wnętrze, osobisty depozyt, rozwój ras, nowy trening i nadpisania GM. Wczytuje v1/v3/v4/v5/v6/v7/v8/v9; Superior zapisuje v5 i czyta v1–v5. Surowe kopie wcześniejszych zapisów pozostają zachowane, a walidacja chroni nieznane/nowsze dane, konflikt kart oraz przed usunięciem istniejącego rozwoju lub treningu. Szczegóły kluczy i testów: [integracja](#integracja-oczekujących-gałęzi--29102026).
Depozyt jest prywatny dla lokalnego slotu na danej domenie, nie serwerowy.
Przeniesienie ostatniego miecza przenosi również ulepszenie; wyposażona ostatnia
sztuka nie opuszcza plecaka. Limity i ilości sprawdzane przed mutacją.

Verdantia ma etap miejski: wprowadzenie daje jednorazowo 40 XP i 40 monet,
zadanie ekwipunku nie wymaga polowania, nowego zadania zabijania dzików nie przyjmuje
się w mieście. Dawne postępy są zachowane. Aetheria/Nexus/Pyra mają bezpieczne
miasto wewnątrz kontynentu z dotychczasową walką poza nim. Granice: [świat](SWIAT-I-MIASTA.md).

## Źródła i implementacja

`docs/design/data/character-progression-1-20.json` → `scripts/gen-kit-nodes.py` →
`src/game/kit/nodes.generated.ts`. Logika w `kit/base.ts`, czterech kitach,
`progression.ts` i `balance.ts`. `art/production/enemies/roster.json` →
`scripts/gen-monster-base.py` → `monsters/base.generated.ts`; AI w `system.ts`,
statusy w `fx.ts`, materiały w `materials.ts`, integracja w `session.ts`.

## Statystyki ras i drzewka

Źródło: [JSON aneksu](design/data/character-progression-1-20.json). Węzły są w kodzie,
a nazwy krain i szybkość uwzględniają późniejsze decyzje właściciela.

| Parametr  | Planetarni               | Mędrcy                   | Androidy                 | Legendy                  |
| --------- | ------------------------ | ------------------------ | ------------------------ | ------------------------ |
| HP        | 125 / +36 na poziom      | 100 / +28 na poziom      | 115 / +34 na poziom      | 140 / +42 na poziom      |
| KI        | 50 / +4 na poziom        | 80 / +7 na poziom        | 60 / +5 na poziom        | 40 / +3 na poziom        |
| ATK       | 12 / +4 na poziom        | 14 / +4.6 na poziom      | 12 / +3.8 na poziom      | 14 / +4.6 na poziom      |
| DEF       | 5 / +2.4 na poziom       | 3 / +1.6 na poziom       | 7 / +3 na poziom         | 4 / +2 na poziom         |
| Ruch j./s | 185 / wzrost schodkowy\* | 170 / wzrost schodkowy\* | 175 / wzrost schodkowy\* | 170 / wzrost schodkowy\* |
| KI/s      | 1.0 / +0.05 na poziom    | 2.0 / +0.1 na poziom     | 1.2 / +0.06 na poziom    | 0.8 / +0.04 na poziom    |
| Krytyk %  | 5 / +0.25 na poziom      | 5 / +0.2 na poziom       | 8 / +0.4 na poziom       | 6 / +0.3 na poziom       |
| Odstęp ms | 650 / stały              | 800 / stały              | 700 / stały              | 750 / stały              |

\* **Wzrost prędkości ruchu (decyzja właściciela 11.11.2026, zastępuje flat +5%/poziom z capem 20):**
addytywny procent **bazy rasy** na poziom, schodkowo: **poziomy 2–9: +5%, 10–19: +4%, 20–29: +3,5%,
30+: +3%**, **bez capu poziomu** (wzrost trwa dalej). Mnożnik: poz. 10 = ×1,44; poz. 20 = ×1,835;
poz. 30 = ×2,18; poz. 60 = ×3,08. Końcowa prędkość (z bonusami ekwipunku/buffów) ma **twardy limit
1200 j./s** (`MAX_MOVE_SPEED`, wspólny klient/serwer). Źródło: `src/game/kit/balance.ts`
(`speedGrowth`, `SPEED_GROWTH_TIERS`, `MAX_MOVE_SPEED`); cap nakładany w `src/game/kit/base.ts`.
Interwał ataku nadal nie rośnie z poziomem.

### Planetarni — Verdantia

Mobilny wojownik wręcz. Adaptacja do terenu.

Gałęzie: A — Szlak Wędrowca, B — Żywa Ziemia, C — Pieśń Korzeni.

| Kod / nazwa                | Typ      | Poz. min. | Wymaga (jedno z) | Efekt źródłowy                                                                                  |
| -------------------------- | -------- | --------: | ---------------- | ----------------------------------------------------------------------------------------------- |
| R / Cios Szlaku            | starting |         1 | —                | Atak wręcz ×1,0 co 650 ms; trzeci cios serii ×1,3. Bez kosztu Ki.                               |
| A1 / Szybki Unik           | active   |         2 | R                | Zryw w wybranym kierunku (160 j.), 0,4 s nietykalności; 8 Ki; odn. 6 s.                         |
| A2 / Lekki Krok            | passive  |         4 | A1               | +6% szybkości ruchu.                                                                            |
| A3 / Pęd Szlaku            | passive  |         4 | A1               | Po uniku następny atak zadaje +25% obrażeń (5 s).                                               |
| A4 / Wir Energii           | active   |         7 | A2 lub A3        | Wirujący atak wokół postaci ×1,8, promień 140 j.; 18 Ki; odn. 10 s.                             |
| A5 / Wiatr w Plecy         | passive  |        10 | A4               | Po pokonaniu wroga +15% szybkości ruchu przez 4 s.                                              |
| A6 / Oko Zwiadowcy         | passive  |        10 | A4               | +5% szansy krytyku.                                                                             |
| A7 / Cios z Cienia         | choice   |        13 | A5               | Pierwszy atak po uniku zawsze jest krytyczny. Wyklucza A8.                                      |
| A8 / Nieuchwytny           | choice   |        13 | A6               | Odnowienie Uniku −30%, po uniku +20% obrony przez 1 s. Wyklucza A7.                             |
| A9 / Burza Wędrowca        | ultimate |        16 | A7 lub A8        | Seria 5 szybkich uderzeń w pobliskich wrogów, łącznie ×4,0; 35 Ki; odn. 30 s.                   |
| B1 / Impuls Ziemi          | active   |         2 | R                | Uderzenie w ziemię ×1,4, promień 120 j., spowolnienie 30% na 2 s; 10 Ki; odn. 6 s.              |
| B2 / Adaptacja             | passive  |         4 | B1               | Bonus zależny od terenu: las +30% regeneracji Ki, skały +10% obrony, woda +8% szybkości.        |
| B3 / Kamienna Skóra        | passive  |         4 | B1               | +8% obrony.                                                                                     |
| B4 / Kruszący Stąp         | active   |         7 | B2 lub B3        | Skok i uderzenie ×2,0, ogłuszenie 1 s; 18 Ki; odn. 10 s.                                        |
| B5 / Rezonans              | passive  |        10 | B4               | Impuls Ziemi uderza drugi raz po 0,5 s za 60% obrażeń.                                          |
| B6 / Żyła Ziemi            | passive  |        10 | B4               | Impuls Ziemi zwraca 5 Ki za każdego trafionego wroga (maks. 15).                                |
| B7 / Głaz Strażnik         | choice   |        13 | B5               | Kruszący Stąp tworzy osłonę pochłaniającą 15% maks. życia przez 5 s. Wyklucza B8.               |
| B8 / Trzęsienie            | choice   |        13 | B6               | Impuls Ziemi: promień +40% i ogłuszenie 0,5 s. Wyklucza B7.                                     |
| B9 / Gniew Doliny          | ultimate |        16 | B7 lub B8        | Ogromne uderzenie obszarowe ×4,0, ogłuszenie 1,5 s; 35 Ki; odn. 30 s.                           |
| C1 / Korzenny Oddech       | active   |         2 | R                | Leczy 12% maks. życia w ciągu 4 s; 12 Ki; odn. 12 s.                                            |
| C2 / Zielona Krew          | passive  |         4 | C1               | +10% maks. życia.                                                                               |
| C3 / Leśna Cierpliwość     | passive  |         4 | C1               | Poza walką regeneracja życia 1% maks. na sekundę.                                               |
| C4 / Tarcza Liści          | active   |         7 | C2 lub C3        | Tarcza pochłaniająca 18% maks. życia przez 5 s; 18 Ki; odn. 12 s.                               |
| C5 / Korzenie Odporności   | passive  |        10 | C4               | Czas trwania efektów kontroli na postaci −25%.                                                  |
| C6 / Ziarno Życia          | passive  |        10 | C4               | Leczenie z Korzennego Oddechu +30%.                                                             |
| C7 / Strażnik Gaju         | choice   |        13 | C5               | Tarcza Liści odbija 20% obrażeń wręcz. Wyklucza C8.                                             |
| C8 / Dar Lasu              | choice   |        13 | C6               | Korzenny Oddech zwraca 15 Ki. Wyklucza C7.                                                      |
| C9 / Pieśń Korzeni         | ultimate |        16 | C7 lub C8        | Leczy 40% maks. życia i daje tarczę 20% na 6 s; 35 Ki; odn. 45 s.                               |
| T / Forma Rezonansu Świata | ki-mode  |        20 | A9 lub B9 lub C9 | 20 s: +20% Ataku, +15% Obrony, +10% szybkości ruchu; aura jako osobny efekt; 50 Ki; odn. 120 s. |

### Mędrcy — Aetheria

Mag dystansowy i wsparcie. Kręgi światła.

Gałęzie: A — Pieczęcie, B — Kręgi i Bariery, C — Skupienie.

| Kod / nazwa             | Typ      | Poz. min. | Wymaga (jedno z) | Efekt źródłowy                                                                                       |
| ----------------------- | -------- | --------: | ---------------- | ---------------------------------------------------------------------------------------------------- |
| R / Pocisk Ki           | starting |         1 | —                | Pocisk dystansowy ×1,0 co 800 ms, zasięg 420 j. Bez kosztu Ki.                                       |
| A1 / Pieczęć Energii    | active   |         2 | R                | Znak na celu; po 3 s wybucha za ×2,0; 12 Ki; odn. 8 s.                                               |
| A2 / Znak Wiedzy        | passive  |         4 | A1               | Wrogowie z pieczęcią przyjmują +10% obrażeń.                                                         |
| A3 / Szybka Pieczęć     | passive  |         4 | A1               | Odnowienie Pieczęci Energii −20%.                                                                    |
| A4 / Strumień Ki        | active   |         7 | A2 lub A3        | Kanałowany promień 3 s, łącznie ×2,4 (co 0,5 s); 20 Ki; odn. 12 s.                                   |
| A5 / Echo Pieczęci      | passive  |        10 | A4               | Wybuch Pieczęci rani też pobliskich wrogów za 50% obrażeń.                                           |
| A6 / Precyzja Mędrca    | passive  |        10 | A4               | +8% szansy krytyku.                                                                                  |
| A7 / Złoty Krąg         | choice   |        13 | A5               | Wybuch Pieczęci tworzy krąg obrażeń o promieniu 120 j. Wyklucza A8.                                  |
| A8 / Pieczęć Skupienia  | choice   |        13 | A6               | Wybuch Pieczęci zwraca 15 Ki. Wyklucza A7.                                                           |
| A9 / Sąd Światła        | ultimate |        16 | A7 lub A8        | Po 1,5 s słup światła w dużym obszarze ×4,2; 35 Ki; odn. 30 s.                                       |
| B1 / Świetlista Bariera | active   |         2 | R                | Tarcza pochłaniająca 15% maks. życia przez 4 s; 12 Ki; odn. 10 s.                                    |
| B2 / Kontrola Kręgu     | passive  |         4 | B1               | Zdolności zostawiają krąg światła (5 s): +10% obrony postaci w jego obrębie.                         |
| B3 / Gęste Światło      | passive  |         4 | B1               | Bariera trwa o 2 s dłużej.                                                                           |
| B4 / Krąg Spowolnienia  | active   |         7 | B2 lub B3        | Krąg na 5 s: wrogowie w nim −40% szybkości; 18 Ki; odn. 12 s.                                        |
| B5 / Odbicie            | passive  |        10 | B4               | Bariera odbija 15% obrażeń z pocisków.                                                               |
| B6 / Strażnik Kręgu     | passive  |        10 | B4               | Wrogowie w kręgach zadają −10% obrażeń.                                                              |
| B7 / Kopuła             | choice   |        13 | B5               | Pojemność Bariery +30%. Wyklucza B8.                                                                 |
| B8 / Lustro             | choice   |        13 | B6               | Bariera odbija pierwszy atak wroga w całości. Wyklucza B7.                                           |
| B9 / Świątynia Światła  | ultimate |        16 | B7 lub B8        | Wielki krąg na 8 s: +30% obrony postaci, wrogowie −30% szybkości; 35 Ki; odn. 40 s.                  |
| C1 / Skupienie KI       | active   |         2 | R                | Kanałowanie 3 s: odnawia 30% maks. Ki (przerywane ruchem lub trafieniem); odn. 15 s.                 |
| C2 / Głęboki Oddech     | passive  |         4 | C1               | +15% maks. Ki.                                                                                       |
| C3 / Mądrość Strażników | passive  |         4 | C1               | Koszty Ki zdolności −8%.                                                                             |
| C4 / Medytacja Bojowa   | active   |         7 | C2 lub C3        | Kanałowanie 3 s: leczy 20% maks. życia; 10 Ki; odn. 15 s.                                            |
| C5 / Czysty Umysł       | passive  |        10 | C4               | Czas trwania efektów kontroli na postaci −25%.                                                       |
| C6 / Strumień Wiedzy    | passive  |        10 | C4               | Po Skupieniu KI następna zdolność zadaje +25% obrażeń (6 s).                                         |
| C7 / Dar Mędrca         | choice   |        13 | C5               | Medytacja Bojowa leczy o 50% więcej. Wyklucza C8.                                                    |
| C8 / Skupienie Mistrza  | choice   |        13 | C6               | Skupienie KI nie jest przerywane ruchem. Wyklucza C7.                                                |
| C9 / Pełnia Skupienia   | ultimate |        16 | C7 lub C8        | 8 s: zdolności nie kosztują Ki i zadają +30% obrażeń; 20 Ki; odn. 60 s.                              |
| T / Forma Oświecenia    | ki-mode  |        20 | A9 lub B9 lub C9 | 20 s: +25% Ataku, odnowienia zdolności −30%, +15% Obrony; aura jako osobny efekt; 50 Ki; odn. 120 s. |

### Androidy — Nexus-9

Precyzyjny strzelec z tarczami. Ładunek Rdzenia.

Gałęzie: A — Systemy Celownicze, B — Pancerz i Tarcze, C — Rdzeń.

| Kod / nazwa                | Typ      | Poz. min. | Wymaga (jedno z) | Efekt źródłowy                                                                                                                                                   |
| -------------------------- | -------- | --------: | ---------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| R / Strzał Impulsowy       | starting |         1 | —                | Strzał ×1,0 co 700 ms, zasięg 360 j.; każdy strzał +4 Ładunku Rdzenia (maks. 100). Przy 100 przegrzanie: 2 s bez strzałów. Ładunek opada o 6/s poza strzelaniem. |
| A1 / Namierzanie           | active   |         2 | R                | Oznacza cel na 6 s: +15% szansy krytyku przeciw niemu; 8 Ki; odn. 8 s.                                                                                           |
| A2 / Kalibracja            | passive  |         4 | A1               | +6% szansy krytyku.                                                                                                                                              |
| A3 / Stabilizatory         | passive  |         4 | A1               | Zasięg strzałów +15%.                                                                                                                                            |
| A4 / Salwa Precyzyjna      | active   |         7 | A2 lub A3        | Trzy strzały w oznaczony cel, łącznie ×2,2; 18 Ki; odn. 10 s.                                                                                                    |
| A5 / Analiza Słabości      | passive  |        10 | A4               | Oznaczeni wrogowie mają −10% obrony.                                                                                                                             |
| A6 / Szybkie Przeładowanie | passive  |        10 | A4               | Odstęp strzałów −8%.                                                                                                                                             |
| A7 / Snajper               | choice   |        13 | A5               | +40% obrażeń przeciw oznaczonym, odstęp strzałów +10%. Wyklucza A8.                                                                                              |
| A8 / Rój                   | choice   |        13 | A6               | Strzał rozdziela się na 2 dodatkowe pobliskie cele (po 40% obrażeń). Wyklucza A7.                                                                                |
| A9 / Protokół Egzekucji    | ultimate |        16 | A7 lub A8        | Strzał ×4,0 w oznaczony cel, ×6,0 gdy cel ma poniżej 30% życia; 35 Ki; odn. 30 s.                                                                                |
| B1 / Tarcza Plazmowa       | active   |         2 | R                | Tarcza pochłaniająca 18% maks. życia przez 5 s; 12 Ki; odn. 10 s.                                                                                                |
| B2 / Płyty Pancerne        | passive  |         4 | B1               | +8% obrony.                                                                                                                                                      |
| B3 / Generator Tarczy      | passive  |         4 | B1               | Pojemność Tarczy +25%.                                                                                                                                           |
| B4 / Impuls Odpychający    | active   |         7 | B2 lub B3        | Fala ×1,2 odpycha pobliskich wrogów i ogłusza na 0,5 s; 18 Ki; odn. 12 s.                                                                                        |
| B5 / Protokół Adaptacji    | passive  |        10 | B4               | Tarcza Plazmowa odbija 25% obrażeń z pocisków.                                                                                                                   |
| B6 / Samonaprawa           | passive  |        10 | B4               | Regeneracja życia 0,5% maks. na sekundę.                                                                                                                         |
| B7 / Tarcza Kolcowa        | choice   |        13 | B5               | Tarcza odbija 30% obrażeń wręcz. Wyklucza B8.                                                                                                                    |
| B8 / Tarcza Modułowa       | choice   |        13 | B6               | Odnowienie Tarczy −35%. Wyklucza B7.                                                                                                                             |
| B9 / Fortyfikacja          | ultimate |        16 | B7 lub B8        | 6 s: +60% obrony i odporność na efekty kontroli; 35 Ki; odn. 40 s.                                                                                               |
| C1 / Wyładowanie Rdzenia   | active   |         2 | R                | Zużywa cały Ładunek: obrażenia ×(1,0 + Ładunek/50), do ×3,0 przy 100, w linii przed postacią; 15 Ki; odn. 8 s.                                                   |
| C2 / Zarządzanie Rdzeniem  | passive  |         4 | C1               | Przegrzanie trwa 1 s zamiast 2 s; Ładunek opada o 50% szybciej.                                                                                                  |
| C3 / Radiatory             | passive  |         4 | C1               | Każdy strzał dodaje o 15% mniej Ładunku.                                                                                                                         |
| C4 / Rozładowanie Awaryjne | active   |         7 | C2 lub C3        | Zeruje Ładunek i leczy 10% maks. życia; 0 Ki; odn. 20 s.                                                                                                         |
| C5 / Rezerwowy Akumulator  | passive  |        10 | C4               | +12% maks. Ki.                                                                                                                                                   |
| C6 / Optymalizacja         | passive  |        10 | C4               | Koszt Ki Wyładowania Rdzenia −20%.                                                                                                                               |
| C7 / Przeciążony Rdzeń     | choice   |        13 | C5               | Maks. Ładunek 150 (Wyładowanie do ×4,0); przegrzanie przy 150. Wyklucza C8.                                                                                      |
| C8 / Stabilny Rdzeń        | choice   |        13 | C6               | Przegrzanie nigdy nie następuje; maks. Ładunek 70. Wyklucza C7.                                                                                                  |
| C9 / Przeciążenie Systemu  | ultimate |        16 | C7 lub C8        | 6 s: zdolności nie kosztują Ki, +40% obrażeń; potem 2 s wyłączenia (brak akcji); 35 Ki; odn. 45 s.                                                               |
| T / Forma Pełnego Rdzenia  | ki-mode  |        20 | A9 lub B9 lub C9 | 20 s: +25% Ataku, +15% Obrony, przegrzanie wyłączone; aura jako osobny efekt; 50 Ki; odn. 120 s.                                                                 |

### Legendy — Pyra

Wojownik w zwarciu i burst. Żar.

Gałęzie: A — Ogień Walki, B — Żelazna Wola, C — Wybuch KI.

| Kod / nazwa                   | Typ      | Poz. min. | Wymaga (jedno z) | Efekt źródłowy                                                                                                                         |
| ----------------------------- | -------- | --------: | ---------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| R / Uderzenie Żaru            | starting |         1 | —                | Cios wręcz ×1,0 co 750 ms; każde trafienie +4 Żaru (maks. 100). Żar daje +0,1% obrażeń za punkt (maks. +10%) i opada o 5/s poza walką. |
| A1 / Ogniste Cięcie           | active   |         2 | R                | Kombinacja 3 cięć, łącznie ×1,8; 10 Ki; odn. 6 s.                                                                                      |
| A2 / Rozgrzane Ostrza         | passive  |         4 | A1               | Cięcia podpalają na 3 s (łącznie 30% Ataku).                                                                                           |
| A3 / Łańcuch Ciosów           | passive  |         4 | A1               | Po 3 trafieniach z rzędu odstęp ataków −10% na 4 s.                                                                                    |
| A4 / Szarża Płomienia         | active   |         7 | A2 lub A3        | Doskok (200 j.) i cięcie ×2,2; 18 Ki; odn. 10 s.                                                                                       |
| A5 / Rozżarzone Pięści        | passive  |        10 | A4               | +8% Ataku.                                                                                                                             |
| A6 / Okrucieństwo             | passive  |        10 | A4               | +6% szansy krytyku.                                                                                                                    |
| A7 / Taniec Płomieni          | choice   |        13 | A5               | Ogniste Cięcie ma 5 cięć (łącznie ×2,6). Wyklucza A8.                                                                                  |
| A8 / Pojedynkowicz            | choice   |        13 | A6               | +25% obrażeń, gdy w zasięgu 200 j. jest tylko jeden wróg. Wyklucza A7.                                                                 |
| A9 / Tysiąc Cięć              | ultimate |        16 | A7 lub A8        | Seria 8 cięć, łącznie ×4,2; 35 Ki; odn. 30 s.                                                                                          |
| B1 / Przełamanie              | active   |         2 | R                | Cios kruszący ×1,5, ogłuszenie 1,2 s i zniszczenie osłon wroga; 12 Ki; odn. 8 s.                                                       |
| B2 / Hartowana Skóra          | passive  |         4 | B1               | +8% obrony.                                                                                                                            |
| B3 / Honor Wojownika          | passive  |         4 | B1               | +10% maks. życia.                                                                                                                      |
| B4 / Płomienny Szał           | active   |         7 | B2 lub B3        | 8 s: +30% Ataku, −20% obrony; 18 Ki; odn. 25 s.                                                                                        |
| B5 / Żelazna Wola             | passive  |        10 | B4               | W Szale odporność na ogłuszenie.                                                                                                       |
| B6 / Krew Legendy             | passive  |        10 | B4               | Po pokonaniu wroga leczy 3% maks. życia.                                                                                               |
| B7 / Wściekłość               | choice   |        13 | B5               | Szał trwa o 4 s dłużej i daje dodatkowe +10% Ataku. Wyklucza B8.                                                                       |
| B8 / Kontrolowany Żar         | choice   |        13 | B6               | Szał nie obniża obrony. Wyklucza B7.                                                                                                   |
| B9 / Ostatni Płomień          | ultimate |        16 | B7 lub B8        | 5 s: pierwszy śmiertelny cios zostawia 1 punkt życia i leczy 30% maks. życia; 35 Ki; odn. 90 s.                                        |
| C1 / Wybuch Ki                | active   |         2 | R                | Eksplozja wokół postaci ×1,8, promień 150 j.; 15 Ki; odn. 8 s.                                                                         |
| C2 / Żar                      | passive  |         4 | C1               | Żar rośnie o 50% szybciej i opada 2× wolniej.                                                                                          |
| C3 / Ognisty Oddech           | passive  |         4 | C1               | Wybuch Ki podpala na 4 s (łącznie 40% Ataku).                                                                                          |
| C4 / Eksplozja Żaru           | active   |         7 | C2 lub C3        | Zużywa cały Żar: obszarowo ×(1,0 + Żar/50), do ×3,0 przy 100; 20 Ki; odn. 12 s.                                                        |
| C5 / Szybkie Rozżarzenie      | passive  |        10 | C4               | Walka zaczyna się z 20 Żaru.                                                                                                           |
| C6 / Nieugaszony              | passive  |        10 | C4               | Przy 100 Żaru regeneracja Ki +50%.                                                                                                     |
| C7 / Wulkan                   | choice   |        13 | C5               | Eksplozja Żaru: promień +50%. Wyklucza C8.                                                                                             |
| C8 / Detonator                | choice   |        13 | C6               | Eksplozja Żaru: +25% obrażeń, promień −20%. Wyklucza C7.                                                                               |
| C9 / Ognisty Kataklizm        | ultimate |        16 | C7 lub C8        | Kolumna ognia w dużym obszarze ×4,5 i podpalenie na 5 s; 35 Ki; odn. 30 s.                                                             |
| T / Forma Płomiennego Legendy | ki-mode  |        20 | A9 lub B9 lub C9 | 20 s: +30% Ataku, Żar utrzymuje się na 100; aura jako osobny efekt; 50 Ki; odn. 120 s.                                                 |

## Tabele rozwoju ras 1–60 — przelicznik właściciela (05.11.2026)

Źródło: [KI_Legends_Tabele_Rozwoju_Ras_1-60.xlsx](design/source-annexes/KI_Legends_Tabele_Rozwoju_Ras_1-60.xlsx), SHA-256 `b82984e26cc84e03ef849c45be866a669adc3ff4f8e3f2e47b31426b50ad4abb`. Arkusze: progi XP, cztery rasy, porównanie.
Poziomy 1–20 przepisano z księgi (rozdz. 15); **poziomy 21–60 to ekstrapolacja oznaczona w arkuszu „DO BALANSU”**. Wzór: HP/KI/ATK/DEF = baza + stały krok na poziom; ruch i KI/s = baza × (1 + 5% × (poziom − 1)); krytyk = baza + krok; tempo ataku stałe na rasę (650/800/700/750 ms); XP do następnego poziomu = 100 + 60 × (L − 1); 1 punkt drzewka na poziom.
Stan: tylko plik źródłowy i opis. Gra nadal kończy kampanię na poziomie 20, a generowane `base.generated.ts` nie zostały zmienione; wdrożenie poziomów 21–60 wymaga decyzji właściciela i testów balansu.

## Bestiariusz i ograniczenia

Kanoniczne są 40 potworów właściciela z HTML i `roster.json`. Dawna alternatywna
lista 20 przeciwników została usunięta. Osiem bossów z księgi jest nowym projektem.
Paczki `deliveries/enemy-*` nie są zainstalowane; nowe spawny dopiero po ukończeniu
kontynentów. Istniejące dziki poza miastami nie oznaczają ukończenia nowego bestiariusza.
Nie wszystkie słabości mają wykonalny typ ataku (np. woda/zimno).

### Losowy łup z katalogu przedmiotów (01.11.2026)

Źródło: `src/game/items/loot.ts`, wywołanie w `MonsterSystem.rollLoot` (ten sam kod w
przeglądarce i w autorytatywnym serwerze `/ws/online`), testy `src/test/catalog-loot.test.ts`.

- Losowo wypadają tylko słabe przedmioty: pospolite i niepospolite (`DROP_RARITIES` w `loot.ts`).
  Przedmioty rzadkie, epickie i legendarne nie mają losowego źródła u potworów, podobnie jak 12 kluczy
  fabularnych (`category: "quest"`, K-01…K-12 — nagrody kampanii). Pierwotna wersja z 01.11.2026 dawała
  każdemu przedmiotowi katalogu źródło dropu; została zawężona do słabych przedmiotów.
- Pula potwora: przedmioty jego kontynentu (`sourceContinent`; „all”/„neutral” — każdy
  kontynent), których poziom mieści się w oknie [poziom − 3, poziom + 5] względem poziomu
  potwora. Przedmiot bez poziomu dostaje poziom z rzadkości (pospolity 1, niepospolity 5,
  rzadki 9, epicki 13, legendarny 17); poziom powyżej 18 liczy się jako 18.
- Każde zabicie potwora (bez przywołańców i klonów) daje 2% szansy (`DROP_CHANCE`, wcześniej 8%) na jeden
  przedmiot. Wybór w puli jest ważony rzadkością: pospolity 50, niepospolity 25. Dotychczasowe materiały
  potworów i złoto losują się jak wcześniej.
- Potwory wysokich poziomów (okno [poziom − 3, poziom + 5] nie obejmuje żadnego słabego przedmiotu) mają
  pustą pulę i nie gubią przedmiotów z katalogu; test `catalog-loot` zakłada to jawnie. Czy tak ma zostać,
  czeka na decyzję właściciela.
- Przedmiot trafia do 40-polowej torby (`bagItems`, stos do 99); przy pełnej torbie
  zostaje na ziemi. Na ziemi świeci kolorem rzadkości.
- Panel `/admin` (katalog przedmiotów) pokazuje dla każdego przedmiotu potwory, poziom i
  dokładną szansę na pokonanie.
- Łup bossów pozostaje podglądem: ich identyfikatory nagród nie należą do katalogu.

#### Łup otwiera się jednym działaniem (15.11.2026)

Wszystko, co zostawił jeden pokonany przeciwnik (materiały, przedmiot z katalogu, monety), to jeden łup: wpisy `Loot`
mają wspólne pole `drop` i leżą w jednym punkcie. Polecenie `{type:"loot", id}` (id dowolnego wpisu; protokół bez zmian)
**otwiera cały łup** (`GameSession.openLoot`): zabiera każdą pozycję, która mieści się w plecaku, i wszystkie monety, a
zawartość zapisuje w `lootReceipt` (nazwa, ilość, rzadkość, `kept`). Pozycja, na którą zabrakło miejsca albo pełnego stosu
(99), zostaje w łupie bez monet i jest oznaczona w panelu jako „brak miejsca”; otwarcie po zrobieniu miejsca zabiera
resztę. Wcześniej monety wpisu z niemieszczącym się przedmiotem zostawały w łupie razem z nim. Interfejs pokazuje
`lootReceipt` w małym panelu obok bohatera (`LootHud`), a scena odtwarza rozbłysk; testy: `loot-drop`, `loot-hud`.

<!-- BESTIARY:START -->

### Kontrakt grafiki potworów

Paczka: 8 kierunków × 52 klatki = 416; master 512² RGBA, klient 128²,
profil `enemy` 84×84, origin `(0.5,0.8)`. Ruch/stan nie zmienia statystyk.
Kierunki lewe są odbiciami prawych; asymetria projektu też jest odbijana.
Punkt stóp w masterze `(256,409.6)`, latające unoszą się o 36 px i lądują przy śmierci.
Animacja jest deformacją obrazu, nie pełnym ruchem ręcznie animowanych kończyn.
Kontrola raportu: 416 klatek, brak violations i pustej alfy, zgodne hashe/marginesy.
Skala S/M/L: 0.62/0.80/0.98; shrink w raporcie przy zbyt małym marginesie.
W świecie v2 rozmiar na ekranie nie wynika z tej skali (sprite'y wypełniają ramkę niezależnie od klasy), tylko z pomiaru ciała i
mnożników w `src/game/monsters/visualSize.ts` (opt-out `?ki-monster-sizes=0`); szczegóły: `docs/zmiany/2026-11-05/ZMIANY.md`.
Wiązanie `<świat>.enemy.<slug>`; pełna mapa `art/production/enemies/bindings.json`.
Silnik danych/AI jest zaimplementowany. Wszystkie 40 istniejących dostaw
zainstalowano na `feature/superior-runtime-20261023` po bezstratnym pakowaniu
pustych marginesów do wersji 1.0.1. Wyprawa aktywuje osobno wygenerowane spawny
i pobiera potrzebne atlasy; zwykłe mapy nie ładują pełnej biblioteki. Nie zmieniono
statystyk ani oryginalnych paczek 1.0.0. Bossowie nie należą do tej czterdziestki.

| Archetyp  | Ruch                                                         | Śmierć                                      |
| --------- | ------------------------------------------------------------ | ------------------------------------------- |
| `blob`    | podskok: ściska się i wyciąga w pionie, odbija się od ziemi  | rozpłaszcza się i ciemnieje                 |
| `quad`    | kłus: unoszą się naprzemiennie łapy, lekki przechył korpusu  | przewraca się na bok (z boku) lub do przodu |
| `crawl`   | drobne kroki: szybkie drżenie odnóży, korpus ledwo się unosi | przewraca się na grzbiet, odnóża w górze    |
| `slither` | fala: fala biegnąca wzdłuż ciała                             | opada i spłaszcza się                       |
| `plant`   | kołysanie: kołysze się od podstawy, korzeń nieruchomy        | wygina się i opada                          |
| `turret`  | prawie bez ruchu: drżenie górnej części, korpus stoi         | przechyla się i ciemnieje (wygaszenie)      |
| `fly`     | trzepot: unosi się i opada, skrzydła na zmianę               | spada na ziemię przechylony                 |
| `hover`   | unoszenie: pływa w górę i w dół, lekkie pulsowanie           | gaśnie i opada na ziemię                    |
| `stomp`   | ciężki krok: podskok i nacisk kolejnych łap                  | opada na ziemię, spłaszcza się              |

### Pełne dane 40 potworów

#### Verdantia

**Mchowy Szlamak** (`verdant-mchowy-szlamak`, poz. 1) — archetyp `blob` (podskok), rozmiar mały (0,62).

- Wygląd: a round moss covered slime with translucent green jelly body, tufts of moss and tiny mushrooms on top, two big glossy dull eyes.
- Statystyki: HP 110, ATK 6, DEF 5, XP 16; prędkość 0.5, zasięg 90, agro 250.
- Zachowanie: Błąka się w promieniu 300 j. od gniazda. Nie atakuje pierwszy; po zaczepieniu goni powoli, a po 6 s bez trafienia wraca i regeneruje HP.
- Umiejętności: Oblepienie (zwarcie, CD 5 s): −20% szybkości gracza przez 3 s
- Słabość: Ogień +30% obrażeń. Łup: Mchowa galaretka, Zielone ziele.
- Animacja: chód — ściska się i wyciąga w pionie, odbija się od ziemi; śmierć — rozpłaszcza się i ciemnieje.

**Cierniowy Wilk** (`verdant-cierniowy-wilk`, poz. 2) — archetyp `quad` (kłus), rozmiar średni (0,80).

- Wygląd: a lean dark green wolf with long sharp thorns along its spine and tail, vines wrapped around its legs, glowing amber eyes, snarling.
- Statystyki: HP 100, ATK 16, DEF 5, XP 24; prędkość 1.2, zasięg 90, agro 400.
- Zachowanie: Poluje w grupach po 2–3. Okrąża cel i atakuje z flanki; przy HP poniżej 25% wycofuje się na 4 s.
- Umiejętności: Skok na cel (CD 6 s): 120% ATK; krwawienie 12% ATK/s przez 4 s; Wycie (1× na walkę): wzywa 1 sojusznika z okolicy
- Słabość: Obrażenia obszarowe (grupa). Łup: Cierń wilka, Skóra wilcza.
- Animacja: chód — unoszą się naprzemiennie łapy, lekki przechył korpusu; śmierć — przewraca się na bok (z boku) lub do przodu.

**Liściak Skrytobójca** (`verdant-lisciak-skrytobojca`, poz. 4) — archetyp `crawl` (drobne kroki), rozmiar średni (0,80).

- Wygląd: a mantis like leaf assassin insect with two leaf shaped blade arms, leaf shaped wings, camouflage green body, sharp glowing eyes.
- Statystyki: HP 142, ATK 30, DEF 5, XP 42; prędkość 1.1, zasięg 90, agro 200.
- Zachowanie: Nieruchomy i niewidoczny w krzakach. Wyskakuje, gdy gracz wejdzie w 200 j.; po pierwszym ciosie ucieka i chowa się na 8 s.
- Umiejętności: Cios z ukrycia (×2 obrażeń, tylko pierwszy atak); Krwawienie (3 s)
- Słabość: Ujawnia się po trafieniu obszarowym. Łup: Zielone ostrze, Sok liściaka.
- Animacja: chód — szybkie drżenie odnóży, korpus ledwo się unosi; śmierć — przewraca się na grzbiet, odnóża w górze.

**Korzeniowy Pełzacz** (`verdant-korzeniowy-pelzacz`, poz. 6) — archetyp `slither` (fala), rozmiar duży (0,98).

- Wygląd: a long writhing serpent made of twisted brown tree roots, a bulb shaped head with small yellow flowers and a lamprey mouth.
- Statystyki: HP 484, ATK 36, DEF 16, XP 60; prędkość 0.4, zasięg 160, agro 300.
- Zachowanie: Ukryty pod ziemią. Wynurza się pod graczem, unieruchamia go i wraca pod ziemię na 4 s (nietykalny).
- Umiejętności: Oplątanie (CD 10 s): unieruchomienie 2 s; Wybuch korzeni (obszar 120 j.)
- Słabość: Ogień; w chwili wynurzenia +25% obrażeń. Łup: Żywy korzeń, Nasiona.
- Animacja: chód — fala biegnąca wzdłuż ciała; śmierć — opada i spłaszcza się.

**Grzybowy Zarodnik** (`verdant-grzybowy-zarodnik`, poz. 8) — archetyp `plant` (kołysanie), rozmiar średni (0,80).

- Wygląd: a giant red capped mushroom creature with white spots, a small angry face on its stalk, clouds of spores puffing from the cap, short root legs.
- Statystyki: HP 703, ATK 41, DEF 13, XP 76; prędkość 0, zasięg 350, agro 350.
- Zachowanie: Stacjonarny. Rzuca chmury zarodników w stronę gracza, nigdy się nie przemieszcza. Po śmierci wybucha chmurą.
- Umiejętności: Chmura zarodników (CD 7 s): obszar 150 j., trucizna 5 s; Wybuch po śmierci
- Słabość: Ogień +40%; szybkie zabicie z daleka. Łup: Zarodniki, Czerwony grzyb.
- Animacja: chód — kołysze się od podstawy, korzeń nieruchomy; śmierć — wygina się i opada.

**Bursztynowa Osa** (`verdant-bursztynowa-osa`, poz. 10) — archetyp `fly` (trzepot), rozmiar średni (0,80).

- Wygląd: a big amber colored wasp with translucent veined wings and a glowing amber stinger, black and gold stripes, flying.
- Statystyki: HP 452, ATK 70, DEF 12, XP 80; prędkość 1.4, zasięg 300, agro 450.
- Zachowanie: Lata nad celem, nurkuje i dystansuje się. Po 3 atakach odlatuje na 3 s. Poniżej 40% HP przyzywa 2 małe osy.
- Umiejętności: Żądło (CD 3 s): lekka trucizna; Rój (1× na walkę): 2 małe osy
- Słabość: Obrażenia obszarowe. Łup: Bursztyn, Żądło osy.
- Animacja: chód — unosi się i opada, skrzydła na zmianę; śmierć — spada na ziemię przechylony.

**Skalny Jeleń** (`verdant-skalny-jelen`, poz. 12) — archetyp `quad` (kłus), rozmiar duży (0,98).

- Wygląd: a powerful stag with stone plated hide, grey rock antlers, moss on its back and glowing green eyes.
- Statystyki: HP 1307, ATK 90, DEF 35, XP 118; prędkość 1, zasięg 100, agro 300.
- Zachowanie: Pasie się i jest nieagresywny do czasu ataku. Po zaczepieniu szarżuje w linii prostej.
- Umiejętności: Szarża (CD 8 s): 150% ATK + ogłuszenie 1 s; Tupnięcie (obszar)
- Słabość: Po chybionej szarży odsłonięty 2 s (−30% DEF). Łup: Poroże, Skalna skóra.
- Animacja: chód — unoszą się naprzemiennie łapy, lekki przechył korpusu; śmierć — przewraca się na bok (z boku) lub do przodu.

**Leśny Pająk** (`verdant-lesny-pajak`, poz. 14) — archetyp `crawl` (drobne kroki), rozmiar średni (0,80).

- Wygląd: a forest spider with dark green carapace marked with leaf patterns, long spindly legs and silk strands.
- Statystyki: HP 1135, ATK 110, DEF 26, XP 119; prędkość 0.9, zasięg 280, agro 400.
- Zachowanie: Zastawia do 3 sieci w promieniu 300 j., wabi gracza i atakuje z dystansu. Poza siecią porusza się wolniej.
- Umiejętności: Sieć: spowolnienie 40% przez 4 s; Plwocina (CD 6 s): trucizna
- Słabość: Ogień niszczy sieci i zadaje +30%. Łup: Jedwab pająka, Jad.
- Animacja: chód — szybkie drżenie odnóży, korpus ledwo się unosi; śmierć — przewraca się na grzbiet, odnóża w górze.

**Puchacz Pyłowy** (`verdant-puchacz-pylowy`, poz. 16) — archetyp `fly` (trzepot), rozmiar średni (0,80).

- Wygląd: a large horned owl with dusty grey brown feathers, glowing yellow eyes, wings spread and trailing a cloud of dust.
- Statystyki: HP 1219, ATK 145, DEF 22, XP 140; prędkość 1.3, zasięg 120, agro 500.
- Zachowanie: Aktywny nocą; w dzień ma 50% promienia agro. Krąży i nurkuje na cele z HP poniżej 60%.
- Umiejętności: Nurkowanie (CD 5 s): 130% ATK; Pył w oczy: −25% celności na 4 s
- Słabość: Po nurkowaniu wolniejszy przez 1 s. Łup: Pióro puchacza, Pył.
- Animacja: chód — unosi się i opada, skrzydła na zmianę; śmierć — spada na ziemię przechylony.

**Strażnik Ruin** (`verdant-straznik-ruin`, poz. 18) — archetyp `stomp` (ciężki krok), rozmiar duży (0,98).

- Wygląd: an ancient overgrown stone golem with moss and vines on its shoulders, glowing green runes and a heavy stone hammer fist.
- Statystyki: HP 3186, ATK 138, DEF 72, XP 218; prędkość 0.6, zasięg 100, agro 300.
- Zachowanie: Patroluje stałą trasę w ruinach. Po wykryciu blokuje ścieżkę; nie opuszcza obszaru (leash 500 j.).
- Umiejętności: Cios młotem (CD 6 s, telegraf 1 s): 180% ATK; ogłuszenie 0,7 s; Kamienna skóra (CD 20 s): −40% obrażeń przez 4 s
- Słabość: Obrażenia KI +25%. Łup: Kamień runiczny, Fragment ruin.
- Animacja: chód — podskok i nacisk kolejnych łap; śmierć — opada na ziemię, spłaszcza się.

#### Aetheria

**Świetlik Pieczęci** (`aether-swietlik-pieczeci`, poz. 1) — archetyp `hover` (unoszenie), rozmiar mały (0,62).

- Wygląd: a floating glowing orb spirit of gold and emerald light with a small ring of runes orbiting it.
- Statystyki: HP 64, ATK 8, DEF 2, XP 13; prędkość 0.7, zasięg 250, agro 300.
- Zachowanie: Dryfuje wokół wyznaczonej pieczęci. Strzela iskrą z dystansu i utrzymuje odległość, nie opuszcza strefy pieczęci.
- Umiejętności: Iskra (CD 2,5 s): obrażenia KI; oślepienie: −20% celności na 3 s
- Słabość: Obrażenia fizyczne +20%. Łup: Pył światła.
- Animacja: chód — pływa w górę i w dół, lekkie pulsowanie; śmierć — gaśnie i opada na ziemię.

**Pergaminowy Strażnik** (`aether-pergaminowy-straznik`, poz. 2) — archetyp `stomp` (ciężki krok), rozmiar średni (0,80).

- Wygląd: a tall robed guardian made of folded parchment scrolls with glowing gold runes written on it and a blank mask for a face.
- Statystyki: HP 126, ATK 13, DEF 5, XP 24; prędkość 0.8, zasięg 300, agro 300.
- Zachowanie: Stoi w bibliotece. Po wykryciu rzuca runami z dystansu i przesuwa się za osłony.
- Umiejętności: Runa (CD 4 s); Zapieczętowanie (CD 15 s): blokada umiejętności gracza na 2 s
- Słabość: Ogień +30%. Łup: Karta pergaminu.
- Animacja: chód — podskok i nacisk kolejnych łap; śmierć — opada na ziemię, spłaszcza się.

**Kryształowy Motyl** (`aether-krysztalowy-motyl`, poz. 4) — archetyp `fly` (trzepot), rozmiar średni (0,80).

- Wygląd: a large butterfly with prism crystal wings that refract emerald and pale gold light, delicate crystal antennae.
- Statystyki: HP 123, ATK 16, DEF 12, XP 27; prędkość 1.2, zasięg 90, agro 250.
- Zachowanie: Łopocze po okolicy i nie atakuje pierwszy. Po trafieniu odbija część obrażeń w napastnika.
- Umiejętności: Odbicie (pasywne): 15% obrażeń wraca; Pyłek: oślepienie 2 s
- Słabość: Obrażenia obszarowe i KI omijają odbicie. Łup: Skrzydło kryształowe.
- Animacja: chód — unosi się i opada, skrzydła na zmianę; śmierć — spada na ziemię przechylony.

**Szmaragdowy Wąż** (`aether-szmaragdowy-waz`, poz. 6) — archetyp `slither` (fala), rozmiar średni (0,80).

- Wygląd: an emerald green serpent with gold markings, a jewel on its forehead and a raised hooded neck.
- Statystyki: HP 372, ATK 43, DEF 12, XP 57; prędkość 1, zasięg 100, agro 350.
- Zachowanie: Czai się w trawie. Atakuje dwukrotnie i wycofuje się; nie ściga dalej niż 400 j.
- Umiejętności: Ukąszenie: trucizna 5 s (do 3 stacków); Syk: −20% szybkości gracza
- Słabość: Obrażenia KI +20%. Łup: Szmaragdowa łuska.
- Animacja: chód — fala biegnąca wzdłuż ciała; śmierć — opada i spłaszcza się.

**Duch Bibliotekarza** (`aether-duch-bibliotekarza`, poz. 8) — archetyp `hover` (unoszenie), rozmiar średni (0,80).

- Wygląd: a translucent ghost of an old librarian with round spectacles, a floating robe trailing into wisps, pale blue white glow, holding a book.
- Statystyki: HP 401, ATK 45, DEF 5, XP 59; prędkość 0.9, zasięg 250, agro 300.
- Zachowanie: Przenika przez regały (ignoruje kolizje) i dryfuje do gracza. Po pierwszej śmierci powraca raz z 30% HP.
- Umiejętności: Uciszenie (CD 12 s): blokada umiejętności 3 s; Szept: −15% obrażeń gracza przez 4 s
- Słabość: Obrażenia KI +50%, fizyczne −40%. Łup: Eter bibliotekarza.
- Animacja: chód — pływa w górę i w dół, lekkie pulsowanie; śmierć — gaśnie i opada na ziemię.

**Złoty Skarabeusz** (`aether-zloty-skarabeusz`, poz. 10) — archetyp `crawl` (drobne kroki), rozmiar mały (0,62).

- Wygląd: a golden scarab beetle with an ornate engraved shell set with emerald gems and strong front legs.
- Statystyki: HP 969, ATK 54, DEF 37, XP 100; prędkość 0.7, zasięg 90, agro 300.
- Zachowanie: Maszeruje powoli w zwarciu. Po 3 otrzymanych trafieniach zwija się na 3 s (−70% obrażeń).
- Umiejętności: Rozbicie bariery: usuwa osłonę gracza; Taran (CD 9 s)
- Słabość: Obrażenia KI +30%; po zwinięciu odkryty. Łup: Złoty pancerz, Skarabeusz.
- Animacja: chód — szybkie drżenie odnóży, korpus ledwo się unosi; śmierć — przewraca się na grzbiet, odnóża w górze.

**Lew Świątyni** (`aether-lew-swiatyni`, poz. 12) — archetyp `quad` (kłus), rozmiar duży (0,98).

- Wygląd: a living cream marble temple lion statue with gold ornament, emerald eyes and a carved mane.
- Statystyki: HP 1492, ATK 106, DEF 38, XP 136; prędkość 1, zasięg 100, agro 350.
- Zachowanie: Posąg aktywowany wejściem w strefę. Walczy do końca; nie goni dalej niż 450 j. i wraca na postument.
- Umiejętności: Ryk (CD 14 s): strach 1,5 s; Pazur: 150% ATK
- Słabość: Runa na karku: trafienie w plecy +25%. Łup: Kamień świątynny.
- Animacja: chód — unoszą się naprzemiennie łapy, lekki przechył korpusu; śmierć — przewraca się na bok (z boku) lub do przodu.

**Oko Wiedzy** (`aether-oko-wiedzy`, poz. 14) — archetyp `hover` (unoszenie), rozmiar średni (0,80).

- Wygląd: a floating giant eye in an ornate golden frame with a ring of glowing runes and an emerald iris.
- Statystyki: HP 1021, ATK 92, DEF 22, XP 103; prędkość 0.5, zasięg 400, agro 450.
- Zachowanie: Lewituje i prawie nie atakuje. Oznacza gracza i wzmacnia sojuszników; po 2 trafieniach ucieka.
- Umiejętności: Znak (CD 10 s): +20% obrażeń od sojuszników; Promień skupienia (CD 6 s); Wzmocnienie: +15% obrażeń sojusznika
- Słabość: Priorytetowy cel do zabicia. Łup: Soczewka wiedzy.
- Animacja: chód — pływa w górę i w dół, lekkie pulsowanie; śmierć — gaśnie i opada na ziemię.

**Marionetka Rytuału** (`aether-marionetka-rytualu`, poz. 16) — archetyp `stomp` (ciężki krok), rozmiar średni (0,80).

- Wygląd: a ritual puppet with wooden jointed limbs held by glowing strings, a white mask with gold lines and an ornate ceremonial robe.
- Statystyki: HP 1626, ATK 136, DEF 32, XP 153; prędkość 0.9, zasięg 100, agro 350.
- Zachowanie: Agresywna, nigdy się nie wycofuje. Po zniszczeniu nici (poniżej 30% HP) traci część szybkości.
- Umiejętności: Combo 3 ciosów; Nić energii (CD 12 s): przyciąga cel
- Słabość: Obrażenia fizyczne +15%. Łup: Nić eteru, Maska rytuału.
- Animacja: chód — podskok i nacisk kolejnych łap; śmierć — opada na ziemię, spłaszcza się.

**Mgielny Żuraw** (`aether-mgielny-zuraw`, poz. 18) — archetyp `fly` (trzepot), rozmiar duży (0,98).

- Wygląd: a tall crane made of mist and pale feathers with a long beak and long legs, fog trailing from its wings.
- Statystyki: HP 1593, ATK 150, DEF 32, XP 156; prędkość 1.1, zasięg 350, agro 500.
- Zachowanie: Krąży nad sanktuarium, rzuca mgłę i zniża się do ataku. Ucieka poniżej 20% HP.
- Umiejętności: Mgła: widoczność −50% przez 5 s; Szpon z powietrza (CD 5 s)
- Słabość: Ataki dystansowe. Łup: Pióro mgły.
- Animacja: chód — unosi się i opada, skrzydła na zmianę; śmierć — spada na ziemię przechylony.

#### Nexus-9

**Dron Zwiadowca** (`nexus-dron-zwiadowca`, poz. 1) — archetyp `hover` (unoszenie), rozmiar mały (0,62).

- Wygląd: a small scout drone with a silver body, a single blue glowing lens and two spinning rotors.
- Statystyki: HP 56, ATK 8, DEF 2, XP 12; prędkość 1.1, zasięg 250, agro 450.
- Zachowanie: Patroluje stałą trasę. Po wykryciu gracza piszczy i wzywa 1 sojusznika, następnie strzela krótkimi seriami.
- Umiejętności: Wiązka (CD 3 s); oznacza cel: +12% otrzymywanych obrażeń na 6 s; Alarm (1× na walkę)
- Słabość: Obrażenia elektryczne +30%. Łup: Złom, Moduł optyczny.
- Animacja: chód — pływa w górę i w dół, lekkie pulsowanie; śmierć — gaśnie i opada na ziemię.

**Pełzacz Serwisowy** (`nexus-pelzacz-serwisowy`, poz. 2) — archetyp `crawl` (drobne kroki), rozmiar mały (0,62).

- Wygląd: a six legged maintenance crawler robot with small repair arms, a welding tool and orange service lights on a silver body.
- Statystyki: HP 114, ATK 9, DEF 6, XP 19; prędkość 0.7, zasięg 90, agro 250.
- Zachowanie: Trzyma się innych maszyn i naprawia je. Sam atakuje tylko wtedy, gdy nie ma kogo naprawiać.
- Umiejętności: Naprawa (CD 6 s): 5% HP/s sojusznikom w 200 j.; Kleszcze; osłabienie: −12% obrażeń gracza na 5 s
- Słabość: Priorytetowy cel; elektryczne +30%. Łup: Zestaw naprawczy.
- Animacja: chód — szybkie drżenie odnóży, korpus ledwo się unosi; śmierć — przewraca się na grzbiet, odnóża w górze.

**Skaner Gąsienicowy** (`nexus-skaner-gasienicowy`, poz. 4) — archetyp `stomp` (ciężki krok), rozmiar duży (0,98).

- Wygląd: a slow tracked scanner robot with a big lens turret on caterpillar treads and a sensor dish.
- Statystyki: HP 266, ATK 20, DEF 12, XP 44; prędkość 0.5, zasięg 400, agro 450.
- Zachowanie: Wolny. Utrzymuje dystans 300 j. i cofa się, gdy gracz podejdzie.
- Umiejętności: Wiązka skanująca (CD 5 s): rosnące obrażenia przy kolejnych trafieniach; oślepienie: −25% celności na 4 s; Namierzenie: +20% obrażeń następnego ataku
- Słabość: Martwy kąt z tyłu +25%. Łup: Gąsienica, Soczewka.
- Animacja: chód — podskok i nacisk kolejnych łap; śmierć — opada na ziemię, spłaszcza się.

**Pająk Spawalniczy** (`nexus-pajak-spawalniczy`, poz. 6) — archetyp `crawl` (drobne kroki), rozmiar średni (0,80).

- Wygląd: a robotic welding spider with a plasma torch on its abdomen, sparks, and graphite legs with blue joints.
- Statystyki: HP 372, ATK 47, DEF 12, XP 60; prędkość 1, zasięg 150, agro 350.
- Zachowanie: Wspina się po konstrukcjach i spada na cel. Zostawia strefy gorącego metalu.
- Umiejętności: Łuk spawalniczy (CD 5 s); podpalenie: 12% ATK/s przez 3 s; Strefa żaru: obrażenia przez 4 s
- Słabość: Obrażenia elektryczne +20%. Łup: Elektroda, Złom.
- Animacja: chód — szybkie drżenie odnóży, korpus ledwo się unosi; śmierć — przewraca się na grzbiet, odnóża w górze.

**Wieżyczka Autonomiczna** (`nexus-wiezyczka-autonomiczna`, poz. 8) — archetyp `turret` (prawie bez ruchu), rozmiar średni (0,80).

- Wygląd: a stationary autonomous turret on a wide base with twin rotating gun barrels and a blue targeting light.
- Statystyki: HP 752, ATK 63, DEF 25, XP 96; prędkość 0, zasięg 450, agro 500.
- Zachowanie: Nieruchoma. Obraca się 90°/s, więc można ją obejść z flanki. Strzela seriami; po 12 strzałach przegrzewa się.
- Umiejętności: Seria 3 pocisków (CD 4 s); spowolnienie −20% na 3 s; Przegrzanie: wyłączona na 3 s
- Słabość: Flankowanie i przegrzanie. Łup: Cewka, Lufa.
- Animacja: chód — drżenie górnej części, korpus stoi; śmierć — przechyla się i ciemnieje (wygaszenie).

**Rój Nanitów** (`nexus-roj-nanitow`, poz. 10) — archetyp `blob` (podskok), rozmiar średni (0,80).

- Wygląd: a shifting blob of liquid silver nanites with glowing blue particles swirling inside it.
- Statystyki: HP 517, ATK 54, DEF 12, XP 72; prędkość 1.2, zasięg 90, agro 350.
- Zachowanie: Po otrzymaniu obrażeń rozdziela się na 2 części po 40% HP (maks. 1×). Jeśli obie żyją po 6 s, łączą się z powrotem.
- Umiejętności: Nanoprzeżarcie: −10% DEF gracza (do 3 stacków)
- Słabość: Obrażenia obszarowe, EMP. Łup: Nanopył.
- Animacja: chód — ściska się i wyciąga w pionie, odbija się od ziemi; śmierć — rozpłaszcza się i ciemnieje.

**Pies Łowca** (`nexus-pies-lowca`, poz. 12) — archetyp `quad` (kłus), rozmiar średni (0,80).

- Wygląd: a sleek robotic hunting hound with silver armor plates, a blue visor for eyes and hydraulic legs.
- Statystyki: HP 933, ATK 113, DEF 22, XP 113; prędkość 1.4, zasięg 90, agro 600.
- Zachowanie: Wybiera cel z najniższym HP w grupie i goni go do końca; ignoruje innych.
- Umiejętności: Skok (CD 6 s); Szarpnięcie: 120% ATK; krwawienie 15% ATK/s przez 4 s
- Słabość: Ogłuszenia i spowolnienia. Łup: Siłownik, Czujnik.
- Animacja: chód — unoszą się naprzemiennie łapy, lekki przechył korpusu; śmierć — przewraca się na bok (z boku) lub do przodu.

**Strażnik Rdzenia** (`nexus-straznik-rdzenia`, poz. 14) — archetyp `stomp` (ciężki krok), rozmiar duży (0,98).

- Wygląd: a heavy armored android guard with a glowing energy core on its chest and a plasma shield on its arm.
- Statystyki: HP 1929, ATK 120, DEF 51, XP 162; prędkość 0.8, zasięg 120, agro 350.
- Zachowanie: Chroni wyznaczony obiekt; nie goni dalej niż 500 j. Poniżej 50% HP aktywuje tarczę plazmową.
- Umiejętności: Tarcza plazmowa (CD 25 s): absorbuje 25% max HP; Cios impulsowy (CD 6 s); ogłuszenie 0,5 s
- Słabość: Obrażenia elektryczne zdejmują tarczę 2× szybciej. Łup: Rdzeń energii, Płyta pancerna.
- Animacja: chód — podskok i nacisk kolejnych łap; śmierć — opada na ziemię, spłaszcza się.

**Latarnia Plazmowa** (`nexus-latarnia-plazmowa`, poz. 16) — archetyp `hover` (unoszenie), rozmiar średni (0,80).

- Wygląd: a floating lantern drone with a glowing plasma core inside a cage of rings and crackling sparks.
- Statystyki: HP 1355, ATK 166, DEF 26, XP 159; prędkość 0.3, zasięg 450, agro 500.
- Zachowanie: Wolno dryfuje. Ładuje wyładowanie przez 2,5 s (widoczne ostrzeżenie), które trzeba przerwać lub uniknąć.
- Umiejętności: Wyładowanie plazmy (CD 9 s): 250% ATK, obszar; uciszenie: blokuje zdolności na 5 s; Iskra
- Słabość: Przerwanie ładowania ogłusza ją na 2 s. Łup: Rdzeń plazmy.
- Animacja: chód — pływa w górę i w dół, lekkie pulsowanie; śmierć — gaśnie i opada na ziemię.

**Kruk Danych** (`nexus-kruk-danych`, poz. 18) — archetyp `fly` (trzepot), rozmiar średni (0,80).

- Wygląd: a robotic raven with wing feathers made of glowing blue data lines and a silver beak.
- Statystyki: HP 1274, ATK 138, DEF 29, XP 136; prędkość 1.3, zasięg 300, agro 500.
- Zachowanie: Lata wysoko. Zakłóca interfejs i oznacza gracza maszynom; ucieka poniżej 30% HP.
- Umiejętności: Zakłócenie (CD 14 s): ukrywa minimapę na 4 s; Znak łowcy: +15% obrażeń maszyn
- Słabość: Obrażenia elektryczne +30%. Łup: Pamięć danych.
- Animacja: chód — unosi się i opada, skrzydła na zmianę; śmierć — spada na ziemię przechylony.

#### Pyra

**Węgielek** (`pyra-wegielek`, poz. 1) — archetyp `blob` (podskok), rozmiar mały (0,62).

- Wygląd: a small rolling lump of glowing coal with ember cracks, sparks and a cute angry face.
- Statystyki: HP 92, ATK 9, DEF 3, XP 16; prędkość 0.6, zasięg 90, agro 250.
- Zachowanie: Powoli toczy się do celu. Po śmierci eksploduje (40% ATK w 120 j.).
- Umiejętności: Kontakt ognia: palenie 3 s; Wybuch po śmierci
- Słabość: Woda/zimno +30%. Łup: Węgiel.
- Animacja: chód — ściska się i wyciąga w pionie, odbija się od ziemi; śmierć — rozpłaszcza się i ciemnieje.

**Ognista Salamandra** (`pyra-ognista-salamandra`, poz. 2) — archetyp `slither` (fala), rozmiar średni (0,80).

- Wygląd: a fire salamander with red orange skin, flames licking along its back and a long tail.
- Statystyki: HP 100, ATK 16, DEF 3, XP 24; prędkość 1.2, zasięg 100, agro 400.
- Zachowanie: Szybko biega i zostawia płonący ślad na 3 s. Unika walki z grupami.
- Umiejętności: Ugryzienie: palenie 3 s; Ślad ognia
- Słabość: Woda/zimno +30%. Łup: Łuska salamandry.
- Animacja: chód — fala biegnąca wzdłuż ciała; śmierć — opada i spłaszcza się.

**Popielny Wilk** (`pyra-popielny-wilk`, poz. 4) — archetyp `quad` (kłus), rozmiar średni (0,80).

- Wygląd: a grey ash wolf with cinder like fur crumbling into ash and glowing ember eyes.
- Statystyki: HP 183, ATK 23, DEF 7, XP 40; prędkość 1.2, zasięg 90, agro 450.
- Zachowanie: Stado po 3. Wyłania się z popiołu i atakuje z flanki; poniżej 30% HP chowa się w popiele i regeneruje przez 5 s.
- Umiejętności: Skok (CD 6 s); Obłok popiołu: widoczność −30% przez 4 s
- Słabość: Obrażenia obszarowe. Łup: Popielne futro.
- Animacja: chód — unoszą się naprzemiennie łapy, lekki przechył korpusu; śmierć — przewraca się na bok (z boku) lub do przodu.

**Skalny Berserker** (`pyra-skalny-berserker`, poz. 6) — archetyp `stomp` (ciężki krok), rozmiar duży (0,98).

- Wygląd: a hulking rock berserker with basalt armor plates, crimson war paint and huge stone fists.
- Statystyki: HP 484, ATK 50, DEF 13, XP 70; prędkość 1, zasięg 100, agro 350.
- Zachowanie: Atakuje bez wycofania. Im mniej HP, tym więcej obrażeń (do +40% poniżej 30% HP).
- Umiejętności: Młot (CD 5 s); kruszy obronę: −10% DEF (2 warstwy) na 6 s; Wściekłość (poniżej 50% HP): +20% szybkości ataku
- Słabość: Ogłuszenia; zabić szybko. Łup: Skalny kastet.
- Animacja: chód — podskok i nacisk kolejnych łap; śmierć — opada na ziemię, spłaszcza się.

**Magmowy Krab** (`pyra-magmowy-krab`, poz. 8) — archetyp `crawl` (drobne kroki), rozmiar średni (0,80).

- Wygląd: a giant lava crab with an obsidian shell split by glowing magma cracks and two huge claws.
- Statystyki: HP 752, ATK 45, DEF 34, XP 83; prędkość 0.6, zasięg 100, agro 300.
- Zachowanie: Ustawia się bokiem. Od frontu przyjmuje −60% obrażeń, z tyłu i boków jest podatny.
- Umiejętności: Kleszcze (CD 5 s); Zalew magmą: strefa 4 s; przyklejona magma: −30% szybkości na 4 s
- Słabość: Atak z tyłu +40%; woda. Łup: Magmowy pancerz.
- Animacja: chód — szybkie drżenie odnóży, korpus ledwo się unosi; śmierć — przewraca się na grzbiet, odnóża w górze.

**Żarowy Nietoperz** (`pyra-zarowy-nietoperz`, poz. 10) — archetyp `fly` (trzepot), rozmiar średni (0,80).

- Wygląd: a fiery bat with ember glowing wing membranes, orange veins and sharp fangs.
- Statystyki: HP 452, ATK 65, DEF 12, XP 76; prędkość 1.4, zasięg 100, agro 500.
- Zachowanie: Roje po 3. Krążą nad kraterami i atakują nurkując, po czym unikają kontrataku.
- Umiejętności: Nurkowanie (CD 4 s); Iskry: palenie 2 s
- Słabość: Obrażenia obszarowe. Łup: Skrzydło żaru.
- Animacja: chód — unosi się i opada, skrzydła na zmianę; śmierć — spada na ziemię przechylony.

**Golem Ruin** (`pyra-golem-ruin`, poz. 12) — archetyp `stomp` (ciężki krok), rozmiar duży (0,98).

- Wygląd: an obsidian rubble golem with glowing lava seams, jagged shoulders and a stone head.
- Statystyki: HP 1866, ATK 122, DEF 50, XP 165; prędkość 0.5, zasięg 120, agro 300.
- Zachowanie: Powolny, ciosy telegrafowane 1,5 s. Poniżej 50% HP odrzuca odłamki w obszarze.
- Umiejętności: Miażdżenie (CD 7 s): 220% ATK; powalenie: ogłuszenie 0,9 s; Odłamki (obszar)
- Słabość: Obrażenia KI +20%. Łup: Obsydian.
- Animacja: chód — podskok i nacisk kolejnych łap; śmierć — opada na ziemię, spłaszcza się.

**Płomień-Duch** (`pyra-plomien-duch`, poz. 14) — archetyp `hover` (unoszenie), rozmiar średni (0,80).

- Wygląd: a floating flame spirit with a skull like face, swirling fire and two burning eyes.
- Statystyki: HP 909, ATK 138, DEF 15, XP 124; prędkość 0.8, zasięg 400, agro 450.
- Zachowanie: Unosi się nad areną, trzyma dystans i rzuca kule. Po śmierci zostawia strefę ognia na 5 s.
- Umiejętności: Kula ognia (CD 3,5 s); Pierścień ognia (CD 12 s)
- Słabość: Woda/zimno +40%. Łup: Esencja płomienia.
- Animacja: chód — pływa w górę i w dół, lekkie pulsowanie; śmierć — gaśnie i opada na ziemię.

**Byk Areny** (`pyra-byk-areny`, poz. 16) — archetyp `quad` (kłus), rozmiar duży (0,98).

- Wygląd: an arena bull with armored horns, a black and crimson plate harness, steam from its nostrils.
- Statystyki: HP 2440, ATK 156, DEF 45, XP 201; prędkość 1, zasięg 100, agro 400.
- Zachowanie: Tupie przez 1 s, potem szarżuje w linii prostej. Po chybieniu uderza w ścianę i ogłusza się na 2,5 s.
- Umiejętności: Szarża (CD 9 s): 200% ATK + ogłuszenie; Tupnięcie
- Słabość: Unik szarży = okno na atak. Łup: Róg areny.
- Animacja: chód — unoszą się naprzemiennie łapy, lekki przechył korpusu; śmierć — przewraca się na bok (z boku) lub do przodu.

**Skorpion Obsydianowy** (`pyra-skorpion-obsydianowy`, poz. 18) — archetyp `crawl` (drobne kroki), rozmiar średni (0,80).

- Wygląd: an obsidian scorpion with glass black shell, big pincers and a glowing red stinger on a curled tail.
- Statystyki: HP 1912, ATK 172, DEF 55, XP 184; prędkość 1, zasięg 150, agro 400.
- Zachowanie: Zakopuje się w piasku i wynurza tuż obok gracza. Trucizna kumuluje się.
- Umiejętności: Żądło: trucizna (do 5 stacków); Pułapka piaskowa
- Słabość: Woda/zimno +20%; ogon pęka po 3 trafieniach. Łup: Szkło obsydianowe.
- Animacja: chód — szybkie drżenie odnóży, korpus ledwo się unosi; śmierć — przewraca się na grzbiet, odnóża w górze.

Prawa do referencji i checkpointów: [licencje](LICENCJE.md). Kontrola grafiki nie jest odbiorem praw.

<!-- BESTIARY:END -->

## Umiejętności — uzupełnienia implementacyjne

Złoty Krąg: 0,4 ATK/s przez 3 s; Kataklizm podpala łącznie 50% ATK przez 5 s.
Strumień KI nie przerywa się ruchem/trafieniem; Skupienie i Medytacja mają własne
warunki przerwania. Salwa Precyzyjna i Protokół Egzekucji wymagają oznaczenia celu.
Zdolności i efekty pozostają proceduralne, dopóki nie zostaną zaimportowane paczki.
Manekin używa realnych kosztów KI i cooldownów, liczy bezpośrednie trafienia przy
0 obrony, bez XP/złota/łupu; nie jest pełnym symulatorem DOT i kontroli.

## Osobna generacja spawnów całej planety

Decyzja właściciela 23.10.2026: generować spawny jako osobny etap po danych
geometrii, dróg, osad i wnętrz. Generator `scripts/worldgen/spawn_generate.py`
wiąże wynik z sumą manifestu terenu i katalogu bestiariusza. Nie modyfikuje
statystyk 40 potworów, źródłowych map ani zapisów gracza. Zasady bezpieczeństwa,
streamingu i ograniczenia integracji: [świat](SWIAT-I-MIASTA.md#pełna-generacja-superior-na-cpu--23102026).
Wygenerowany spawn nie jest aktywnym przeciwnikiem w aktualnie opublikowanej grze.

## Audyt mechaniki walki — feat/combat, 26.10.2026

Baza: `origin/main` `3ffddcd82249f5cb5923b0deb594bf1621721ffa`.
Zmiany dotyczą lokalnego PvE, kitów, AI, adaptera bossów i budżetu prezentacji.
Nie zmieniono statystyk, XP ani danych generowanych aneksu/bestiariusza.

### Węzły i naprawy

Każdy z 116 węzłów otrzymał osobny test działania oraz osobny test wymagań
i kosztów. [Rejestr węzeł → stan](zmiany/2026-10-26/qa/combat/nodes-register.csv)
i [wynik testów kontraktów](zmiany/2026-10-26/qa/combat/nodes-tests.json).
Testy obejmują efekty, mnożniki, promienie, koszty KI, cooldowny, wymagania
poziomów, rodziców i wykluczające się wybory. Dotychczasowe testy pozostają.

Naprawione rozbieżności:

- Forma Oświecenia nie skraca własnego bazowego cooldownu 120 s do 84 s:
  koszt i cooldown są ustalane przed aktywowaniem nowego buffa.
- Tryb KI jest sprawdzany również przy wykonaniu: poziom 20 i A9/B9/C9.
- Mędrzec B2 tworzy krąg także po zdolnościach wspierających/kanałowanych.
- Premia C6 Mędrca zostaje przechwycona przy rzucaniu pieczęci; wygaśnięcie
  buffa przed detonacją nie odbiera prawidłowo uzyskanej premii.
- Chybienie/zerowe obrażenia Legendy nie dają Żaru ani serii.
- Shutdown blokuje także ruch (wcześniejszy warunek sprawdzał ujemny lockMs).
- Bezpośrednie trafienia i celowane umiejętności respektują widoczność.
- Ukryty atak/wyjście spod ziemi nie rozpoczyna się na graczu w mieście.
  Każdy krok, także lot/przenikanie, respektuje bezpieczne granice.

### AI i wydajność

40 definicji ma osobne deterministyczne scenariusze wykrywania, atakowania,
bezpiecznych granic i powrotu. Nie dodano spawnów ani nie zmieniono map.
AI wykonuje maksymalnie 32 jednostki na tick (lub mniej, jeśli host ma niższy
limit). Poza 1800 jednostek bezczynne AI zasypia; rozpoczęty powrót do domu
może dokończyć się w ramach tego samego limitu. Kolejność jest deterministyczna.
Statusy/cooldowny śpiących jednostek nadal upływają, stare casty są anulowane.

Limit stref walki: 64; limit obiektów efektów: 96. Dekoracje są usuwane przed
ostrzeżeniami. Obejmuje teksty, sprite'y, kręgi, pociski zastępcze i cięcia;
wynik obrażeń nie zależy od liczby wyświetlonych efektów. Test gęstej sceny:
60 potworów, 1200 kroków po 50 ms;
[pomiar CPU](zmiany/2026-10-26/qa/combat/dense-scene.json).
To pomiar Node, nie FPS ani RAM fizycznego telefonu. PERF-01 pozostaje otwarty
dla pomiaru Androida i odbioru zachowania dużego tłumu.

### Bossowie — wykonywalny podgląd, nie rozmieszczenie na planecie

W `PREVIEW_SWITCHES` dodano `ki-bosses`. Próba działa wyłącznie na
`/scripts/playtest.html?ki-bosses=1&ki-boss=ygdrasha`. Inne ID:
`thorgar`, `arcykaplan-pustki`, `aurelith`, `arbiter-zero`, `hydra-rdzen`,
`kharzul`, `pyrrhax`. Wybrać rasę i rozpocząć przygodę.

`bosses/playtest.ts` tworzy tymczasową arenę w istniejącym silniku.
Gated adapter rozruchu w src/routes/index.tsx pomija przygotowanie zapisanego
świata dla tej próby; przyciski podróży nie mają wówczas aktywnego runtime planety.
Postać próbna otrzymuje poziom bossa, legalną gałąź umiejętności i istniejący
miecz/kamizelkę — wyłącznie w pamięci. Sesja nie ma SaveStore, nie zapisuje obrażeń/ekwipunku/XP i nie zmienia
plików świata. Próba używa obecnej grafiki zastępczej przeciwnika.
Adapter `bosses/runtime.ts` wiąże statystyki katalogowe z MonsterSystem:
progi HP i mnożniki faz, odblokowane zestawy ataków, odnowienia,
telegrafy i obszary. Przejście fazy nie cofa się po leczeniu w walce;
powrót do domu rozpoczyna nową próbę od fazy 1.
Przywołania Szlamaków/wilków/nanitów, szarża, krwawienie, tarcza,
przełamanie i buff są mapowane jawnie na istniejące mechaniki.

Katalog nie określa wszystkich parametrów wykonawczych. `BOSS_PREVIEW`
i jawne adaptery zawierają wartości podglądu: domyślny promień AoE 250,
leash 1200 oraz czas/pojemność prototypowych osłon i buffów. To nie nowe
zatwierdzone statystyki produkcyjne. Narracyjne mechaniki, takie jak
fizyczne głowy Hydry, filary, sekwencja trzech Świetlików, lot/kruszenie
areny czy ciągły kanał Oddechu Eteru, wymagają odrębnych kontraktów.
Nie deklarujemy pełnego wdrożenia tych opisów przez ogólny adapter ataku.

Łup losuje katalogowe ID/ilości/szanse raz na śmierć. Trafia do tymczasowego
`session.bossRewards`, widocznego w komunikacie i telemetrii debugowej.
Nowe ID nie są wciskane do zapisu v5 jako nieznane materiały. Powiązanie ich
z produkcyjnym ekwipunkiem, nagrodą XP i questami wymaga zatwierdzenia
kontraktu przedmiotów oraz pracy w zastrzeżonych modułach — pozostaje
do integracji przez właściciela tych modułów. GAME-02 nie jest odbiorem
wyglądu, roli ani końcowego balansu ośmiu bossów.

### Symulacja i decyzje właściciela

Narzędzie `scripts/combat/simulate-balance.ts` przenosi istniejący przebieg CPU
bez edycji zastrzeżonego scripts/worldgen, dodając `--bosses true`.
Powtórzenie: `npx tsx scripts/combat/simulate-balance.ts --trials 16 --output /tmp/combat-monsters`;
dla bossów dodać `--bosses true` i osobny katalog. Macierz obejmuje rasy,
trzy profile wyposażenia i poziomy w pobliżu poziomu przeciwnika.

[Podsumowanie](zmiany/2026-10-26/qa/combat/balance-summary.json):
22272 walki ze zwykłymi potworami: 20351 zwycięstw, 1478 śmierci, 443 timeouty;
3840 prób bossów: 1214 zwycięstw, 2626 śmierci, zero timeoutów.
Pełne macierze JSON/CSV leżą w tym samym QA. Seed, 16 prób/scenariusz, krok 50 ms
i bot bez ludzkich uników to warunki eksperymentu, nie telemetria graczy.
Gospodarka bossów w macierzy nie jest nagrodą produkcyjną — ich łup jest tymczasowy.

Wnioski do decyzji: Mędrcy mają najniższy wynik z bossami (169/960),
Legendy najwyższy (446/960). Najpierw potrzebne są próby ręczne z unikami
i uzgodnienie parametrów ataków, potem ewentualna propozycja zmiany balansu.
Nie dostosowano liczb do wyników bota. GAME-04: nie importowano grafik ani aur,
ponieważ assets są poza zakresem tej gałęzi.

## Integracja sterowania Argona — 26.10.2026

Baza audytu: main `062b57b73600264ab354018a624c2b132f8bc08c`, po scalonym PR #29.
Gałąź: `feature/argon-combat-mobile-integration`. Oryginalny ZIP właściciela
zabezpieczono w `deliveries/argon-20261026/` wraz z SHA-256 każdego źródła.
Przeanalizowano także `deliveries/argon-20261024/quests-v2-src-only.patch`.

### Audyt i decyzje

CombatSandbox jest osobną symulacją Canvas/React: pociski poruszają się o wartości
na klatkę, koszty i cooldowny żyją w React, XP używa `level * 60`, a śmierć nie
korzysta z kontraktu sesji Phaser. Nie włączamy tego silnika. Aktualny GameSession
i cztery kity już obsługują ataki, combo Planetarnego, dash A1, kanały, tarcze,
statusy, reakcje, śmierć/odrodzenie i progresję według aneksu właściciela.

`skillTrees.ts` ma 29 alternatywnych węzłów na rasę, lecz zero wspólnych ID
z kanonem, cztery gałęzie zamiast trzech i inne statystyki (np. HP Planetarnego
165 zamiast 125). Brak równoważnych wymagań poziomów i kosztów nauki.
Nie przenosimy nazw, zależności, premii ani nowych mechanik rasowych tego pliku.
Natomiast `progression.ts`, używany przez HudShowcaseModal, zgadza się z kanonem
w ID, nazwach, wymaganiach poziomów, rodzicach i wykluczeniach wszystkich 116 węzłów.
Dowód: [porównanie drzewek](zmiany/2026-10-26/qa/argon-combat/tree-comparison.json).
Istniejący GraphicSkillTree już czyta kanoniczne węzły, więc nie dodano drugiego.

### Faktyczne zmiany runtime

| Funkcja                          | Stan przed                                     | Zmiana                                                                              | Dowód działania                                           |
| -------------------------------- | ---------------------------------------------- | ----------------------------------------------------------------------------------- | --------------------------------------------------------- |
| Ruch i atak/skill dwoma kciukami | każda komenda HUD zerowała joystick            | komendy ability zachowują wskaźnik ruchu                                            | argon-mobile.spec.ts: cztery rasy i cztery rozdzielczości |
| Naciśnięcie akcji                | click po zwolnieniu palca                      | pointerdown, jeden właściciel wskaźnika, bez podwójnego click; klawiatura zachowana | combat-action.test.tsx i testy CDP                        |
| Anulowanie dotyku                | anulowany krótki dotyk mógł wykonać akcję mapy | wasCanceled nie wywołuje interactAt; pointercancel zwalnia ruch                     | argon-mobile.spec.ts                                      |
| Menu i okna                      | niejednolite zwalnianie wejścia                | otwarcie menu zwalnia joystick; dialog/depozyt/pauza/śmierć czyszczą ruch           | argon-mobile.spec.ts i regresja stage3                    |
| KI i cooldowny                   | koszt w tytule, czas w ikonie                  | widoczny koszt KI w każdej technice, wartości z AbilityInfo                         | argon-mobile.spec.ts, argon-combat.test.ts                |
| Zadanie v2 w HUD                 | pasek pokazywał stare zadania                  | krótki tytuł aktywnego zadania/stadium z istniejącego questsV2                      | test dziennika i reload w argon-mobile.spec.ts            |
| Drzewka i zapisy                 | kanoniczne kity i walidowane zapisy            | bez zmiany formatu; dodatkowe testy v4→v5, umiejętności i konfliktu kart            | argon-combat.test.ts: cztery rasy                         |

HUD zachowuje obecną oprawę manga i strony technik; dostęp do HP/KI/XP/celu,
ekwipunku, drzewek, dziennika i mapy pozostaje w dotychczasowych komponentach.
Nowe małe komponenty CombatAction i CombatQuestSummary ograniczają zakres
wspólnego GameHud.tsx. Nie zmieniono DiabloInventory, GraphicSkillTree ani
QuestsV2Journal, generatorów świata, geometrii i plików *.generated.ts.

### Świadomie nieprzeniesione rozwiązania

- Alternatywny balans skillTrees oraz projectile/AI/XP sandboxa: sprzeczne
  z kanonem lub dublujące działający silnik; cooldowny i obrażenia zostają w kitach.
- Udawane zasoby, tarcze i ultimate z makiet: HUD pokazuje realny stan sesji.
- D-pad: działający analogowy joystick Phaser pozostaje podstawowym sterowaniem.
- Nowe deformacje sprite'ów i czyszczenie tła: istnieją już atlasy i kontrakty
  siedmiu stanów w ośmiu kierunkach, ich zastąpienie zmieniłoby oprawę poza zadaniem.
- Dane sprzętu i nowych baz ras z Argona: nie zastępują zatwierdzonego ekwipunku.

Zapis v5 i starsze v1/v3/v4, zapis Superior oraz oddzielny dziennik questsV2
nie otrzymały nowej migracji ani resetu; testy sprawdzają istniejące ścieżki odczytu
i kopię bajtów przed migracją. Nie przenosi się save z sandboxa do gry.
Fizyczny Android/iPhone pozostaje niezweryfikowany w tym środowisku.
Wyniki końcowe i SHA należy odczytać z dziennika 26.10 i PR.

### Zastąpiony dokument QUESTS-V2

Dostarczony wcześniej osobny dokument miał opisy makiet jako wdrożeń i stare
rozmiary map. Jego niezmienione bajty zachowano w
[źródle historycznym](zmiany/2026-10-26/qa/argon-combat/quests-v2-source.txt),
aby przywrócić wymagane 10 aktywnych dokumentów bez utraty materiału.
Aktualnie questsV2 jest podłączony w superiorRuntime wyłącznie dla
`?ki-world-v2=1`: rozmowy, odkrycia, wejścia do miast i zabójstwa zasilają tracker,
a QuestsV2Journal czyta jego oddzielny zapis `ki_legends_save_v5`.
Nie wszystkie zadania mają wsparcie runtime; oznaczenia ograniczeń są w dzienniku.

## Combat V3 — mapa zależności i granice zmian

Baza audytu: `f2575faa62137fbcb4b842b9d3d56ba53b7be35d`, gałąź
`feature/combat-diablo-v3`. Polecenia z niezmienionych CombatAction, klawiatury,
myszy i joysticka → `GameSession.command/use` → kanoniczny `Kit.use` → cztery
kity → `KitPort` → `MonsterSystem.damage` → pojedyncze `killed`, XP/łup/questy.
Aktualizacja Phaser → sesja (czas, statusy, ruch) → MonsterSystem (nawigacja,
AI, trafienia) → zdarzenia → ActorAnimation/efekty. Superior dostarcza nawigację,
bezpieczne osady i ograniczony streaming przeciwników; zapis pozostaje osobnym
adapterem. Te same moduły obsługują zwykłą grę i testy.

Dozwolona powierzchnia: interpretacja poleceń walki w sesji/kitach, geometria
trafień, czas życia akcji/pocisków, AI i prezentacja zdarzeń. Niezmienniki:
wejście i multitouch, HUD/CSS, generowane liczby, geometria/generatory świata,
atlasy, formaty zapisów, prywatne `/test`. Kliknięcie celu zachowuje istniejące
jawne polecenie autoataku; sam przycisk ataku nie powinien uruchamiać chodzenia.
Jedyny istniejący klip `attack` nie jest trzema różnymi animacjami combo.

Potwierdzone w kodzie przed poprawkami: pickFoe preferuje wybrany cel aż do
reach+400 i wybiera zastępczy do reach+120; przycisk R poza zasięgiem włącza
podchodzenie; śmierć nie usuwa timerów i kanału kitu; cast wroga obraca się ku
bieżącej pozycji podczas ostrzeżenia, szarża ponownie namierza przy końcu
ostrzeżenia; pociski są natychmiastowymi obrażeniami z późniejszą dekoracją.
Stan wdrożenia i wykonane testy będą zapisane w dzienniku dnia.

### Combat V3 — wykonanie akcji i geometria (gałąź do audytu, 27.10.2026)

Zmiany pozostają w istniejących `GameSession`, `Kit` i `MonsterSystem`. Moduły
`combat/targeting.ts`, `projectiles.ts` i `enemyState.ts` są pomocnicze; ostatni tylko
odczytuje stan dotychczasowego AI. Nie powstał drugi silnik ani nowy format zapisu.

- Wybór celu następuje przy poleceniu. Jawny żywy cel ma pierwszeństwo, jeśli spełnia
  faktyczny zasięg i widoczność. Asysta zapamiętuje ostatni prawidłowy cel w stożku
  120°, rozstrzyga remisy przez ID i nie obraca bohatera co klatkę. Usunięto tolerancje
  `reach + 400` / `reach + 120`. Sam przycisk R nie rozpoczyna podejścia po błędzie
  zasięgu; zachowano wcześniejsze, jawne polecenie wyboru przeciwnika myszą/dotykiem,
  które już przed V3 uruchamiało podejście i powtarzanie ataku.
- Jedno miejsce bufora przyjmuje polecenie najwyżej 160 ms przed końcem cooldownu;
  wpis wygasa po 180 ms czasu symulacji. Przy wykonaniu ponownie sprawdzane są KI,
  blokady i dostępność umiejętności. Pauza, anulowanie, utrata fokusu, śmierć i zmiana
  wnętrza czyszczą oczekujące wejście. Anulowanie nie oddaje KI i cooldownów.
  Przycisk wyłączony przez obecny HUD nadal nie emituje polecenia — bufor nie zmienia
  zachowania przycisków ani przypisania klawiszy.
- Zwykłe pociski Mędrca/Androida, serie Androida A4/A9 oraz pociski przeciwników
  mają stały kierunek, ograniczony czas lotu i test przecięcia odcinka z hurtboxem
  (promień 18 jednostek). Przeszkoda kończy lot. Obrażenia są rozliczane raz przy
  kontakcie, po usunięciu pocisku z aktywnej listy. Cel, który zejdzie z toru, unika
  trafienia. Pule po 96 pocisków odzyskują obiekty; nie są to pociski samonaprowadzające.
  Wiązki, pieczęcie, obszary i efekty pośrednie zachowują własny kontrakt. Treningowy
  manekin nadal rozlicza trafienie bez lotu. Pocisk bada wybrany cel, nie przechwytuje
  innych jednostek po drodze; to jawne ograniczenie tej implementacji.
- `foesIn` uwzględnia promień i widoczność od środka efektu. Serie i kanałowanie
  sprawdzają położenie/życie celu ponownie przy kolejnym trafieniu. Śmierć usuwa
  opóźnione akcje, obszary i kanały gracza, wrogie ataki oraz pociski. Nie zeruje
  zapłaconych cooldownów. Nagrody nadal pochodzą z dotychczasowego zdarzenia śmierci.
- Zwykły atak wroga rezerwuje kanoniczny cooldown na początku przygotowania.
  Windup to mniejsza z wartości: 25% cooldownu i 140 ms (300 ms dla wolnych, ciężkich jednostek).
  Kierunek jest zapamiętany, trafienie wymaga aktualnej geometrii i LOS, a recovery
  trwa 120 ms. Szarża/doskok celują w zapowiedziany punkt; szarża sprawdza przecięcie
  odcinka. Stun/death/return przerywają oczekujący cios. Dotychczasowe gatunki, levele,
  parametry ataków, nawigacja, ograniczenia miasta i leash pozostają źródłem AI.
- Sąsiedzi rozdzielają się łagodnie, z kontrolą nawigacji i obszaru dozwolonego.
  Nie przesuwa to nieruchomych, ogłuszonych ani przygotowujących atak potworów.
  Istniejący knockback porusza się krokami do 8 jednostek i zatrzymuje na przeszkodzie;
  nie dodano odrzutu umiejętnościom, które go nie miały, ani nie wymyślono mas potworów.
- Symulacja nadgania do 1000 ms w krokach maksymalnie 50 ms. Próbki 16/50/100/250 ms
  sprawdzają czas cooldownu i regenerację KI. Ponadsekundowe zawieszenie jest celowo
  ograniczone. Dotychczasowy limit kroku wejścia/ruchu Phaser (100 ms) nie jest zmieniony;
  nie deklarujemy identycznego ręcznego ruchu przy klatkach dłuższych niż 100 ms.

### Prezentacja i ograniczenia odbioru V3

Ruch może przejąć prezentację zwykłego ataku po 160 ms, bez kolejnego trafienia lub
skrócenia cooldownu. Istniejące klipy `hit`/`death` i dotychczasowe priorytety pozostają.
Maksymalnie 18 etykiet obrażeń jest jednocześnie widocznych; limit dotyczy wyłącznie
rysowania. Krytyki mają odrębny kolor. Pociski prezentują zdarzenia rzeczywistego lotu.
Nie zmieniono assetów, atlasów, joysticka, HUD-u, przypisań ani multitouch.

Bohaterowie mają jeden istniejący klip ataku na kierunek. Nie deklarujemy trzech nowych
animacji combo; istniejąca kanoniczna seria Planetarnych działa bez zwiększenia DPS.
Nie dodano globalnego hit-stopu. Ocena odczuwalnej jakości, fizyczny Android/iOS i
sprzętowe WebGL wymagają osobnego odbioru; headless Chromium tego nie zastępuje.
Wyniki, SHA i pozostałe problemy: [dziennik 27.10](zmiany/2026-10-27/ZMIANY.md).

## Indywidualne parametry w Coder — 28.10.2026

Na polecenie właściciela edytor postaci administratora/GM ma indywidualne nadpisania
maksymalnego HP/KI, ataku, obrony, szybkości ruchu, regeneracji KI, szansy krytycznej,
odstępu ataków i zasięgu ataku podstawowego. Nie zmienia to kanonicznych statystyk
ras, drzewek ani wzorów dla pozostałych postaci. Wartości są końcowe i stałe dla
wskazanych pól; pozostawienie pustego pola lub reset przywraca zwykłe obliczenia.
Zakresy techniczne są w `src/game/characterStats.ts` (m.in. ruch 1–2000 jednostek/s,
odstęp ataków 200–10000 ms). Zmiana szybkości nadal respektuje nawigację i kolizje.
Opis zapisu i uprawnień: [architektura](ARCHITEKTURA-I-TESTY.md#coder-parametry-postaci-i-teleport-gm-z-atlasu--28102026).

## Rozwój ras — gałąź robocza 28.10.2026

Nowe zlecenie właściciela zachowano bez zmian w
[źródle](design/racial-development-owner-2026-10-28.txt), SHA-256
`03ea87f725815adab2d74cba84da87a52adfc5cd650600c6a3202f68742359ed`.
To specyfikacja docelowa, a nie potwierdzenie dostarczenia całego zakresu.

Pierwszy wspólny moduł `src/game/development/` rozszerza istniejące kity:
pięć dyscyplin 0–30, łączny limit 90, koszt kolejnego stopnia `50 + 10*r`,
5850 praktyki za jedną maksymalną dyscyplinę. Premie HP/KI/ATK/DEF dodaje się
na niezaokrąglonej bazie przed dotychczasowym zaokrągleniem; sprzęt, talenty
oraz buffy nie mnożą dodatku treningowego. Kontrola KI odejmuje 0,002 za stopień
od istniejącego mnożnika. Wyświetlany koszt i pobranie korzystają z jednej funkcji.
Zmiana treningu lub konfiguracji jedynie ogranicza HP/KI w dół; nie leczy,
nie zmienia ruchu ani odstępu ataków i nie resetuje instancji kita.

**Rozbieżność źródła:** kanoniczna Legenda 20 ma ATK przed zaokrągleniem
`14 + 19*4,6 = 101,4`. Przy sile 30 poprawne zastosowanie wskazanego wzoru daje
`roundHalfUp(101,4 + 101,4*0,12) = 114`, nie 113 z przykładu promptu.
Zachowano kanon i regułę niezaokrąglonej bazy. HP z wytrzymałością 30 daje 1079.

Egzaminy mają 30 definicji parametrów i pięć różnych kontrolerów celów:
okna trafień, fizyczna trasa z przeszkodami, uporządkowane węzły KI ze źródłem,
zapowiedzi z ruchem/osłoną i budżet celnych działań. Każda próba tworzy tę samą
produkcyjną klasę `GameSession`, z legalnym profilem poziomu 20, bez portu zapisu. Obrona używa C4 z legalnymi
poprzednikami u Planetarnych, B1 u Mędrców/Androidów, a ruchu i uniku u Legend.
Zmiany ekwipunku i drzewka są w tym profilu blokowane. Próba przygotowawcza
jest bezpłatna i bez nagrody; egzamin wymaga poprzedniego progu. Zaliczenie
weryfikuje należącą do sesji instancję próby i wypłaca 250 praktyki tylko raz.
Cały wynik i księga nagród przechodzą przez jeden zapis CAS przed publikacją stanu.
Zatwierdzanie nie podmienia tożsamości obiektu gracza używanego przez aktywny tick.

Stan rozwoju jest opcjonalnym polem postaci; brak pola oznacza dokładnie stary
balans. Aktualny zapis rozwoju ma wersję domenową 2, kopertę Superior v3 i kopertę
historycznej mapy v7. Fundament PR #55 używał domeny v1 / Superior v2 / mapy v6;
odczyt zachowuje jego księgę i normalizuje nowe, puste dziedzictwo w pamięci.
Przed zapisem powstają niezmieniane później kopie `ki-legends:recovery:before-superior-v3:<klucz slotu>`
i `ki-legends:recovery:before-v7:<klucz>`; zachowano również wcześniejsze bramki kopii v2/v6. Brak miejsca na kopię/zapis lub konflikt
karty nie przyznaje praktyki ani stopnia. Nowszy stan rozwoju i nieznane jego pola
blokują odczyt/zapis, pozostawiając oryginalne bajty.

Bestiariusz ma osobne etapy dla 40 gatunków: kontakt wzrokowy do 650 j. z LOS,
obserwowany atak żywego przeciwnika, badanie jego rzeczywistego śladu do 130 j.
i pokonanie gatunku po badaniu. Pierwsza aplikacja wiedzy daje 50 praktyki poprzez
stały klucz biznesowy. Jest to wdrożony uproszczony cel wyprawy; specyficzne próby
zachowania gatunków nadal wymagają rozbudowy. Po przeładowaniu ślad trzeba ponownie
zaobserwować; poziom wiedzy jest trwały. Atlas nie generuje odkryć.

Przygotowano modyfikatory 12 wariantów kitów i sześciu identyfikatorów modułów.
Warianty mają koszty i kompromisy w wykonaniu realnych A1/B1/C1; nie zmieniają
kanonicznych węzłów. **Nie są jeszcze odblokowywane pełną ścieżką 48 prób**.
Pięć modułów ma efekty statystyczne/bojowe; skaner ma zarezerwowany identyfikator,
a docelowe badanie instalacji pozostaje otwarte. Nie traktować zamkniętych kart
w panelu jako ukończonej zawartości rasy. Dokładny zakres i testy: dziennik 28.10.

### Dziedzictwa — kolejny checkpoint roboczy PR #55

`development/heritage/catalog.ts` zawiera 24 rozdziały i 24 projekty, po sześć na
rasę, z polskimi rozmowami, dokumentami, pytaniami, zgodami i równymi nagrodami wyborów.
Łączne tabelaryczne nagrody rozdziałów jednej rasy to 2100 XP / 1700 praktyki;
projekty dają 1200 praktyki, bez XP i monet. Definicja nie oznacza zaliczenia rozdziału
w grze. Runtime obsługuje fizyczne rozmowy, inspekcje, uporządkowane zagadki,
odzyskiwanie gwarantowanych części, receptury, zgody, nazwanie broni i procedury
kowalskie, wymagania ukończenia projektów oraz obserwację rzeczywistego żywego gatunku.
Każda czynność sprawdza bieżący cel/revision, pozycję, przestrzeń i LOS.

Cały kandydat postaci zawiera równocześnie postęp, zużycie, praktykę, XP, monety,
wybór i jednorazowy klucz `heritage:<ID>:v1`. Dopiero udany zapis CAS publikuje wynik.
Historia ukończonych celów zachowuje decyzje o anonimowości. Nowe dane nie pochodzą
z globalnego `questsV2`. Pierwszy rozdział wymaga faktycznej slotowej flagi ukończenia
starego prologu, bez ponownego wypłacania jego nagrody i bez wymagania M24.

Próba kontroli ciosu używa rzeczywistych trafień kita w neutralny, tymczasowy cel:
trzy oddzielone okna, zakaz trafienia podczas zatrzymania i osobny stan poddania.
Nie zabija rozmówcy, nie daje XP/łupu/praktyki za cios i nie przechodzi przez sam timer.
Pociski używają produkcyjnego `Projectiles`; usunięty cel unieważnia trafienie w locie.
To kontroler etapu fabularnego w obecnej sali, nie komplet 48 wypożyczanych prób rasowych.
Eskorty, obrona obiektów/fale, pełny pomiar instalacji, 48 prób i ich odblokowania
nadal wymagają dalszego runtime oraz odbioru. Skaner jest odblokowywany przez H-N01,
ale jego docelowe sprawdzanie instalacji nadal nie jest ukończone; chłodzenie ma
warunek H-N02 + P-N1. Nie uznawać tego za całe mistrzostwo Androida.

### Pomiary i pierwszy projekt — kolejna partia PR #55

Stanowisko P-N5 rejestruje rzeczywiste trafienia produkcyjnego kita w trzy odrębne
neutralne cele. Pokazuje obrażenia, bieżące ATK/KI oraz faktyczny zasób rasy; nie
wymyśla temperatury instalacji. Odczyty dotyczą bieżącej wizyty, a zapis utrwala
ukończone cele. Nieudany zapis CAS pozostawia cel do ponowienia i nie dopisuje
odczytu. Nie ma nagród za pojedynczy strzał, leczenia ani resetowania cooldownów.
To pomiar zestawu, nie ukończony system inspekcji instalacji skanerem.

Pierwsze projekty czterech kultur mają testy integracyjne rzeczywistych poleceń
GameSession po ukończeniu ich własnego pierwszego rozdziału. Poprawiono utratę
celu ćwiczebnego po poleceniu ruchu oraz możliwość wyjścia/zapisania zaliczonej
próby przy resztkowym znaczniku walki i otwartym, pauzującym panelu. Uprawnienie
wyniku nadal pochodzi wyłącznie z należącego do sesji kontrolera próby.
Rozszerzony scenariusz przeglądarkowy projektu pozostaje do wykonania.

Nagroda fabularna na technicznym limicie poziomu 100 ogranicza XP tak samo jak
istniejąca ścieżka nagradzania. Bez tego przy XP=6039 nagroda 100 dawała XP=6139,
którego kolejny odczyt odmawiał. Paragon zachowuje nominalną nagrodę 100 XP;
naprawa nie zmienia krzywej poziomów ani kanonicznych nagród.

Skaner Androida ma teraz interaktywny odczyt stanu znanej instalacji projektu w
bieżącej przestrzeni: widoczność do 650 j., odczyt po podejściu do 130 j. i LOS.
Pokazuje rzeczywisty postęp/odbiór projektu, bez udawanych parametrów technicznych,
leczenia, praktyki lub odkrywania mapy. Jest to wdrożony lokalny zakres skanera;
pozostałe rodzaje instalacji i pełne próby diagnostyczne nadal wymagają pracy.
Optyka używa wspólnego zasięgu R w kicie, podglądzie i rozpoczęciu ataku; nie
rozciąga zasięgu aktywnych technik.

### Spokojne dostawy z punktami wznowienia — następna partia PR #55

Cele `escort` z `combat=false` mają faktycznie poruszającego się towarzysza,
sprawdzoną lokalną trasę i zapis CAS każdego punktu. Obie jednostki muszą dotrzeć
w pobliże punktu i mieć LOS; sam upływ czasu nie wystarcza. NPC czeka po oddaleniu
gracza, a opuszczenie przestrzeni/porzucenie przerywa wizytę. Po reloadzie cel
wskazuje ostatni zatwierdzony punkt, z którego można wznowić dostawę. Nie ma
praktyki, XP, monet ani leczenia za punkty; działa dotychczasowa nagroda rozdziału.
Nie ma nowego przycisku HUD, zmiany joysticka ani teleportowania bohatera.

`combat=true` nie korzysta z tego kontrolera: jednostka dostawy nie jest odbiorcą
obrażeń i nie udajemy w ten sposób eskorty bojowej. Obrona obiektów, fale i pełne
chronione jednostki wciąż są otwarte. Test integracyjny H-V02 legalnie kończy H-V01
i P-V1, sprawdza błąd zapisu punktu, reload w połowie trasy i odbiera broń stopnia 2.
To test GameSession na kontrolowanej mapie, nie zaliczony jeszcze scenariusz
przeglądarkowy późnego rozdziału.

## Parametry trenowane i podgląd postaci — 29.10.2026

Gałąź `feature/character-statistics-training` (bez publikacji): portret otwiera okno
rzeczywistych parametrów. Rozbicie: baza rasowa/poziom, trening, zdolności,
wyposażenie, efekty czasowe i końcowe nadpisanie GM. Suma składników odpowiada
runtime, np. zwykłe ostrze wnosi +8 ataku, ulepszenie kolejne +4.

Nowe parametry **nie rosną przy awansie poziomu**. Trening w Domu Treningu:
Unik przez skuteczne przemieszczenie unikiem, szybkość ataku przez trafienia R w
manekin, Technika przez trafienia poznanymi zdolnościami. Maksymalnie jeden punkt
ćwiczenia na sekundę; wymagane `20 + 5 × ranga` punktów do następnej rangi, limit100.
Postęp zatwierdzany jest po ticku, po koszcie KI, i tylko po udanym zapisie, gdy
sesja ma storage. Zatrzymanie/wyjście/śmierć odrzucają oczekujące ćwiczenie.
Nie ma XP, monet, leczenia ani resetu cooldownu za samo rozpoczęcie treningu.

Współczynniki implementacyjne nowych parametrów (nie liczby z aneksu właściciela):
jedna ranga Uniku daje 0,1 pkt proc., szybkości ataku +0,25%, Techniki +1 punkt.
Przedmioty mogą dodatkowo określać `statBonuses`; nie zmieniono premii istniejących
przedmiotów. Buff runtime może określać `dodgeAdd`, `attackSpeedPct`, `techniqueAdd`.
Łączny pasywny Unik ma techniczny limit50%; dotyczy zwykłych ciosów/pocisków,
nie stałych obrażeń i obrażeń okresowych. Odstęp ataków zachowuje minimum200ms.

Punkt Techniki: +0,05 pkt proc. krytyka (maks.+5), +0,25% obrażeń oznaczonych tagiem
`ki` (maks.+25%), +0,05 pkt proc. szansy ponowienia (maks.5%). Brak dodatkowego
mnożnika dla ataków czysto fizycznych, ognistych lub elektrycznych. Ponowienie
zeruje odnowienie po poprawnym użyciu zdolności; następne użycie znów płaci KI,
wymaga odblokowania i normalnej walidacji. Transformacje i kanałowanie są
wyłączone; jedna premia ponowienia na pierwotne okno cooldownu danej zdolności.
Kanon bazowych ras, drzewek, kosztów i odnowień pozostaje bez zmian.

Zapis klasyczny8 czyta1/3/4/5/8, Superior4 czyta1/4. Zachowuje surowy poprzedni
payload przed migracją; starszy runtime odrzuci nowszy format, zamiast usunąć
trening. Był to stan oddzielnych gałęzi przed scaleniem; PR55 jest już zintegrowany z nowym treningiem. Bieżące formaty to klasyczny9 i Superior5, opisane poniżej. Nie przywracać wcześniejszych writerów.

## Integracja oczekujących gałęzi — 29.10.2026

Na polecenie właściciela połączono kandydatów PR55 i61, zachowując rozwój ras,
trening, bronie dziedzictwa, warianty i moduły, GM oraz nowe trzy parametry.
Autorytatywny format po integracji: **klasyczny9** (czyta1/3/4/5/6/7/8/9),
**Superior5** (czyta1/2/3/4/5). Starsze numery w sekcjach historycznych dotyczą
oddzielnych gałęzi przed integracją. Wersję podniesiono, aby starszy runtime nie
zapisał z powrotem postaci po cichym usunięciu jednego z systemów rozwoju.
Zabezpieczono również jawne usunięcie istniejącego treningu/rozwoju przy zapisie.

Nowe rozbicie statystyk włącza wcześniejsze dyscypliny i moduły rozwoju do warstwy
treningu, zachowuje premię faktycznie wyposażonej broni dziedzictwa i nakłada GM
na końcu. Dodano osiem przypadków migracji obu systemów i zachowania ustawień GM.
PR55 pozostaje **częściowym zakresem funkcjonalnym**, nawet po technicznej integracji:
brakuje późnych prób, rozdziałów i ochron/eskort bojowych wyszczególnionych w planie.
Nie deklarujemy pełnej kampanii ani włączenia ataków na zwykłych NPC.

## Zwięzłe statystyki — korekta właściciela 29.10.2026

W oknie postaci parametr ma jedną linię: `Atak: X`. Tylko przy niezerowej premii
wyposażenia pojawia się obok czerwone `+ Y` (dla kary znak minus). Nie wyświetla
się etykiety „Baza” ani osobnych składników treningu, zdolności, efektów i GM.

`X` uwzględnia bieżący rozwój oraz pozostałe efekty bez osobno pokazanego wkładu
wyposażenia; `X + Y` równa się rzeczywistej wartości końcowej. Dzięki temu premia
nie jest liczona wizualnie drugi raz. Końcowe nadpisanie GM wyświetla jedną
ustaloną wartość, bez fikcyjnej premii przedmiotu. Wewnętrzne obliczenia i
`statBreakdown` pozostają dostępne dla silnika; nie zmieniono balansu ani zapisów.

## Pamięć Mędrców — kontynuacja PR #90, 06.11.2026

TA10 **Fragment i źródło** wymaga przypisania 3/4/5 fragmentów do źródeł, które
zawierają dane świadectwo. TA11 **Granice świadectwa** ocenia 2/3/4 twierdzenia
niepotwierdzone dokumentami; brak potwierdzenia nie oznacza dowodu fałszu.
TA12 **Kronika z niewiadomą** wymaga odtworzenia 3/4/5 zdarzeń w kolejności
wynikającej z relacji i pozostawienia autora dopisku jako nieustalonego.
Dopisanie autorstwa Sorze lub usunięcie informacji o niewiadomej przerywa próbę.

Materiały są jawnie oznaczonymi kartami ćwiczebnymi, nie nowym kanonem katastrofy.
Próby używają istniejących stanowisk, fizycznego podejścia, odczytu i zatwierdzania
odpowiedzi z oczekiwaną rundą. Każda pomyłka kończy tę próbę; ponowienie jest bezpłatne.
Stary/zdublowany numer rundy, odpowiedź z oddalenia lub w pauzie nie przyznaje postępu.
Publiczny snapshot zawiera dokumenty i możliwości wyboru, bez wewnętrznego klucza odpowiedzi.

Nowa dziedzina `source-memory` ma oddzielną rangę 0–3 i nazwę Pamięć, bez mieszania
z Pamięcią Korzeni Planetarnych. Ranga wymaga wszystkich trzech prób na danym
stopniu. Nie daje czwartego bonusu bojowego ani punktów drzewka. Pierwsze zaliczenie
każdego stopnia daje 100/150/200 praktyki, raz na stabilny klucz i postać.
Wynik przechodzi istniejący CAS klienta lub serwerowe intenty oraz wspólny ledger.
Nie zmieniono struktur ani numerów kopert (rozwój 3, klasyczny 10, Superior 6);
starszy runtime odrzuca nieznane ID prób zamiast usuwać je z zapisu.

Katalog ma 27/48 prób i 81/144 stopni. Mędrcy mają 9/12 prób oraz 4050 praktyki
z prób. Brakujące Skupienie to 1350 praktyki do katalogowego celu 17 800 dla rasy;
późne wyprawy, funkcje dziedzin w terenie i pełny odbiór kampanii nadal są otwarte.
[Wyniki i ograniczenia kontroli](zmiany/2026-11-06/ZMIANY.md).

## Dziedziny w terenie i późne wyprawy — kontynuacja 11.11.2026

Na gałęzi PR #145, poza kompletem 48 prób / 144 stopni, działają:

- **48 zastosowań w świecie**: po trzy stopnie czterech dziedzin każdej rasy.
  Dostęp wymaga faktycznej rangi dziedziny i wcześniejszego etapu pracy.
  Kontakty wskazuje Rozwój → Świat; polecenie „Podejdź” prowadzi zwykłą nawigacją
  do obiektu albo przez drzwi do istniejącego budynku.
- Szlaki/znaczniki, miejscowe układy i rozdział zasobów, odczyt poznanych źródeł,
  pomiary faktycznych trafień i konfiguracji, pełne kanały C1, kontrola Ładunku/Żaru,
  przełamania, powstrzymanie ciosu oraz bojowe eskorty/ochrona. Obiekty korzystają
  z własnej postaci, kosztów i cooldownów; nie wypożyczają profilu sali prób.
  Stan etapów i niewielkich miejscowych obiektów odtwarza zapis; nie ma dodatkowej
  praktyki, ukrytych statystyk ani generowania nowych kontynentów.
- **Księga Zrozumienia**: 12 fragmentów w czterech rozdziałach. Wpis wymaga
  zakończonego celu źródłowego i zapisanej decyzji rozdziału Mędrców. Nie ma
  losowego dropu ani ujawniania tekstów przyszłych rozdziałów.
- **32 osobne warianty** ośmiu istniejących gatunków na poziomach 22/28/34/40.
  Statystyki wariantów są kopiami na spotkanie według wzorów §10.2 źródła
  właściciela. Kanonicznych 40 definicji nie nadpisano. Wariant ma osobny wpis
  poznania/pokonania i nie przyznaje ponownie 50 praktyki za gatunek.
- **48 wypraw**: cztery zalecane poziomy × trzy układy × cztery rasy. Układy:
  ciężki przeciwnik, para uzupełniających się przeciwników, trzy fale przy
  chronionym punkcie. Wymagane rozdziały IV/V, bez twardej bramki poziomu.
  Pokonania przyznają zwykły XP, atomowo z wpisem wariantu; cel nie daje
  dodatkowej nagrody. Po przerwaniu znikają wyłącznie aktorzy tej wyprawy.
  Chroniony punkt ma prototypowe HP ×4 względem ciężkiego wariantu i wymaga
  zachowania 50% HP; jest to konfiguracja nowej aktywności, nie zmiana bestiariusza.

Aktywny cel i okna działań pokazuje istniejący pasek celu, również na poziomym
telefonie. Escortowane postacie używają nawigacji z wyłączeniem miast.
Atlasy tymczasowych przeciwników mają dzierżawy w istniejącym streamingu;
renderer oczekuje na gotowe klatki, nie przerywając symulacji. Nie powstał drugi
silnik walki ani nowe instancje GPU.

Zmieniony format: **rozwój 4, zapis klasyczny 11, Superior 7**. Odczyt starszych
wersji nie nadpisuje bajtów. Pierwszy poprawny zapis tworzy kopię sprzed migracji;
nowe pola zaczynają puste. Zachowano CAS, odmowę zapisu nieznanych wersji/pól,
postacie, ekwipunek, umiejętności, wybory, geometrię i rejestr spawnów. Wspólna
funkcja XP usuwa dawny osobny limit poziomu 100 w nagrodach dziedzictwa i używa
już zatwierdzonego technicznego limitu 10 000, bez zmiany krzywej doświadczenia.

Test integracji z zadeklarowanym poziomem/rangami nie jest dowodem zdobycia
całej kampanii od poziomu 1. Pomiary balansu nie określają czasu ludzkiego
czytania ani nie potwierdzają jeszcze celów 25–35 / 40–60 / 60–90 godzin.
Aktualny odbiór i rozróżnienie tych dowodów: [dziennik 11.11](zmiany/2026-11-11/ZMIANY.md#19-dziedziny-w-świecie-i-późne-wyprawy).

## Jedzenie i regeneracja życia — port Android, 16.11.2026

Zlecenie właściciela: zwierzęta, które nie atakują i dają jedzenie; jedzenie ma regenerować życie; 10 zwierząt i 10 produktów; wyliczenie, ile życia odrasta na
sekundę i jak długo. **Stan (16.11.2026, późniejsza aktualizacja):** mechanika jedzenia, dane i grafiki wszystkich 10 zwierząt oraz 10 ikon produktów są w grze Android. Poniższy opis „nie mają grafiki” dotyczy stanu sprzed dostarczenia plansz. Zwierzęta nie są jeszcze
rozmieszczane w świecie**; produkty nie mają ikon (ekrany pokazują samą nazwę).

**Co było.** Wszystkie 40 potworów jest wrogami; tylko trzy (Mchowy Szlamak, Kryształowy Motyl, Skalny Jeleń) atakują dopiero po sprowokowaniu. Naturalna regeneracja to
0,3 % maks. HP na sekundę poza walką (przez 5 s po ciosie nie działa), czyli pełne życie z zera po 333 s (5,6 min) niezależnie od poziomu; Legenda poz. 10 (518 HP) odzyskuje 1,55 HP/s,
Mędrzec poz. 10 (352 HP) 1,06 HP/s. Mikstura życia leczy 40 % od razu (odnowienie 6 s). Pięć istniejących „jedzeń” (chleb, zupa, bulion, racja, herbata) w porcie leczyło po stałe 50 HP.

**Zasada.** Mikstura to narzędzie awaryjne, jedzenie to narzędzie podtrzymujące: zjedzony posiłek daje status „Najedzenie”, który co sekundę leczy część maks. HP przez określony czas, **także w walce**
(naturalna regeneracja w walce stoi). Poza walką jedzenie dodaje się do naturalnych 0,3 %/s. Jeden posiłek naraz: nowy zastępuje stary tylko, gdy ma więcej do oddania, inaczej gra odmawia
(„Jesteś jeszcze najedzony.”); przy pełnym życiu posiłek jest odrzucany (nic się nie marnuje); kolejny kęs po 2 s.

**Dziesięć produktów** (źródło: `scripts/godot/prepare_food.py` → `data/food.json`; liczby w % maks. HP, w nawiasach Legenda poz. 10 = 518 HP):

| Poziom | Produkt | Zwierzę (świat) | %/s | Czas | Łącznie | Legenda 10 |
|---|---|---|---|---|---|---|
| 1 | Udziec zająca | Zając Łąkowy (Verdantia) | 0,50 | 30 s | 15 % | 2,6 HP/s, 78 HP |
| 1 | Jajka leśne (sklep 12 mon.) | Kura Leśna (Verdantia) | 0,40 | 45 s | 18 % | 2,1 HP/s, 93 HP |
| 1 | Jajko hodowlane (sklep 12 mon.) | Bio-kura Hodowlana (Nexus) | 0,35 | 40 s | 14 % | 1,8 HP/s, 73 HP |
| 2 | Ser kozi (sklep 40 mon.) | Koza Skalna (Pyra) | 0,50 | 60 s | 30 % | 2,6 HP/s, 155 HP |
| 2 | Mięso jaszczura | Jaszczur Popielny (Pyra) | 0,60 | 45 s | 27 % | 3,1 HP/s, 140 HP |
| 2 | Mleko księżycowe (sklep 48 mon.) | Owca Księżycowa (Aetheria) | 0,40 | 90 s | 36 % | 2,1 HP/s, 186 HP, +25 % regeneracji KI |
| 3 | Szynka dzicza | Dzik Mchowy (Verdantia) | 0,70 | 60 s | 42 % | 3,6 HP/s, 218 HP |
| 3 | Pieczony bażant | Bażant Żarowy (Pyra) | 0,80 | 60 s | 48 % | 4,1 HP/s, 249 HP |
| 3 | Gołąb w ziołach | Gołąb Pergaminowy (Aetheria) | 0,90 | 60 s | 54 % | 4,7 HP/s, 280 HP |
| 3 | Racja białkowa | Bio-królik Hodowlany (Nexus) | 1,00 | 60 s | 60 % | 5,2 HP/s, 311 HP |

Poza walką z posiłkiem i regeneracją naturalną razem: od 3,4 HP/s (Jajko hodowlane) do 6,7 HP/s (Racja białkowa) dla Legendy poz. 10; w walce samo jedzenie: od 1,8 do 5,2 HP/s.
Dla Mędrca poz. 10 wartości są proporcjonalnie niższe (HP 352). Najlepsze posiłki (42–60 %) pochodzą tylko z polowania, proste (poziom 1–2) kupisz w sklepie.

**Zwierzęta** (dane w `food.json`: `attacks: false`, `aggro: 0`, `flees: true`; do świata trafiają dopiero, gdy ich grafika jest w `data/animals.json`): Zając Łąkowy, Kura Leśna, Dzik Mchowy (Verdantia); Koza Skalna, Jaszczur Popielny, Bażant Żarowy (Pyra);
Owca Księżycowa, Gołąb Pergaminowy (Aetheria); Bio-królik i Bio-kura Hodowlana (Nexus). Nigdy nie atakują, uciekają po ciosie, wracają po 40–90 s, każde daje dokładnie jeden produkt.
**Zachowanie w świecie (gotowe i przetestowane na zastępczym arkuszu jelenia, nie na docelowej grafice):** zwierzę jest potworem z cechą `peaceful` (`scripts/animals.gd`, `monster.gd`): nie atakuje i nie
zauważa bohatera, po ciosie ucieka zygzakiem przez ok. 5 s z prędkością równą „fleeSpeed” razy prędkość bohatera (170 px/s), potem wraca w okolicę domu; po zabiciu daje dokładnie jeden produkt i 0 XP.
Dziesięć sztuk każdego gatunku rozmieszcza się w krainach jego świata, zawsze w tych samych miejscach, poza miastami (`animals.gd`). Aktywny status „Najedzony” widać w liście zadań pod mapką
(„Najedzony · 42 s”, „+0,8% życia na sekundę”). Potok grafik: `ingest_creature_sheet.py` → `scripts/godot/prepare_animals.py` (konwersja i `data/animals.json`; sprawdzona na zastępczej paczce).
**Grafika (dostarczył właściciel 16.11.2026):** plansze 4×3 (chód, ucieczka, upadek), `art/production/animals/zwierze-A-xx.jpg` + 10 ikon `ikona-F-xx.png`; `scripts/godot/prepare_animals.py` wycina pozy po kształtach (nie po siatce), usuwa białe tło z miękkim brzegiem, trzyma jedną skalę na arkusz i jedną linię podłoża, zapisuje bezstratny atlas `assets/monsters/<świat>-animal-a-xx.webp` i `data/animals.json` (klipy `idle`, `walk`, `run`, `hit`, `death`, `respawn`; kierunki w lewo to odbicie), ikony do `assets/icons/items/F-xx.webp`. Zwierzę pojawia się tylko, gdy jego arkusz jest na urządzeniu (`animals.gd: sheet_exists`): arkusze jadą w paczkach treści świata, a `animals.json` w APK, więc starsze wydanie treści po prostu nie pokaże zwierząt. Rozmiar na ekranie (`TARGET_BODY` w skrypcie) liczony względem wzrostu bohatera (ok. 143 px: kura ok. ¼, zając 0,3, gołąb 0,2, koza i owca ponad ½, dzik 0,65; po uwadze właściciela, że kura była wielkości postaci) i do dalszego dostrojenia na telefonie. **Czego brakuje:** dźwięki zwierząt; prompty: `art/pipeline/prompts/zwierzeta/PROMPTY-ZWIERZETA-v1.md`.
Wartości są propozycją do oceny na urządzeniu; równowaga względem mikstur nie była badana w walce.

