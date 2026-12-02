# KSIĘGA PRZYGODY I ROZWOJU

> **Stan wdrożenia w aktualnej grze — 02.12.2026 (`OTA 1.14.40` LIVE):**
> w działającej wersji Android (Godot 4.6.3) oraz autorytatywnym backendzie VPS (`src/server/godot/`) wdrożono **102 zadania główne/poboczne + 8 przygód na rubieżach** (łącznie 110 wątków z jednorazowymi nagrodami i skrytkami), **455 przedmiotów** (w tym katalog V2), **265 receptur craftingu** w Kuźni, system ulepszania ekwipunku **`+1..+9`**, 8-slotowy Paperdoll + 24-slotowy plecak + depozyt bankowy, **8 wielofazowych bossów**, **8 labiryntów AAA 2.5D z ukrytymi skarbami**, **24 skarby świata** oraz **14 wydarzeń świata**. Zapisy postaci, ekwipunek, złoto i łupy działają na autorytatywnym serwerze PostgreSQL (nie są już wyłącznie lokalne). Poniżej zachowano oryginalny projekt fabularny Księgi Przygody v1.0 z 23.10.2026.

KI LEGENDS · CZTERY GŁOSY SUPERIOR

Projekt fabularny i systemowy 1.0 • 23 października 2026

Kampania 1–20 • cztery pochodzenia • miasta i wyprawy • wybory i konsekwencje • wyposażenie ze statystykami

Dokument do przeglądu właściciela. Nowa fabuła, questy, bossowie, przedmioty i reguły ich działania są propozycją; ten PDF nie oznacza wdrożenia ani zatwierdzenia balansu. Dane ras, drzewek i 40 przeciwników przepisano ze źródeł repozytorium. Nie zmieniono kodu gry.

Motyw przewodni: świat można ocalić, nie odbierając jego mieszkańcom prawa do niezgody.

---

# Spis treści

Spis treści z numerami stron jest generowany automatycznie w PDF.

---

# 01. Jak czytać ten projekt

To księga dla projektanta, scenarzysty i osoby wdrażającej zawartość. Rozdziały fabularne ujawniają finał. Teksty NPC są próbkami tonu, a nie kompletnym scenopisem wszystkich rozmów. Każdy quest ma identyfikator, poziom, zależność, mierzalne cele, konsekwencję, nagrodę i regułę odzyskania postępu. Katalogi stanowią punkt wyjścia do balansu, nie obietnicę gotowej zawartości w grze.

| Oznaczenie | Znaczenie |
| --- | --- |
| ŹRÓDŁO | Wartość lub tożsamość odczytana z repozytorium na SHA 5bb495c7bfce. Nie stwierdza automatycznie jakości odbioru. |
| PROPOZYCJA | Nowa treść tej księgi. Wymaga decyzji właściciela, implementacji i testów. |
| ZALEŻNOŚĆ | Mechanizm potrzebny do uruchomienia treści, np. podróże między kontynentami, dialogi rozgałęzione lub nowe sloty ekwipunku. |
| DO BALANSU | Liczba startowa do prób, podana jawnie; nie przedstawia pomiaru z gry. |

Kanon: Planetarni/Verdantia, Mędrcy/Aetheria, Androidy/Nexus-9, Legendy/Pyra. Nie zastępujemy go nazwami usuniętymi z aneksu. Planeta Superior zachowuje geometrię czterech głównych miast oddalonych po powierzchni o 80 000 jednostek. Sześć wysp questowych wykorzystujemy fabularnie, bez przenoszenia ich na atlasie. Cztery miasta na kontynent to kierunek rozwoju; nowe osady poniżej są propozycjami nazw i ról, a nie istniejącymi lokacjami.

Gra na dziś ma lokalne sloty postaci. Instancje, reputacje, globalne wydarzenia i wspólne decyzje świata nie są tu przedstawiane jako istniejący multiplayer. Cała kampania musi dać się ukończyć solo. Ewentualna kooperacja otrzyma osobną architekturę autorytatywnego serwera.

## Filary przygody

Miasto jest domem: rozmowy, rzemiosło, handel, depozyt, odpoczynek i trening. Wrogowie nie wchodzą do bezpiecznych dzielnic; walka zaczyna się za wyraźną granicą miasta.

Każde pochodzenie ma własny prolog i własny sposób rozumienia katastrofy. Wspólna kampania nie zmienia rasy postaci ani nie wymaga zakładania czterech bohaterów.

Wybór zmienia relacje i sposób rozwiązania sytuacji. Żaden wybór nie blokuje finału, punktów umiejętności ani obowiązkowej usługi.

Walka przeplata się ze śledztwem, podróżą, naprawą, negocjacją, treningiem i eksploracją. Zadanie zbierania ma określony sens fabularny oraz krótki limit potrzebnych materiałów.

Rozwój wynika z poziomu, własnego drzewka i świadomego doboru ekwipunku. Tytuł fabularny nie daje ukrytych statystyk.

## Skala i rytm

Cel projektowy: 30–45 godzin pierwszego przejścia z około połową wątków pobocznych; 55–75 godzin dla gracza czytającego wszystkie dialogi i badającego cztery kontynenty. To szacunek zakresu, nie pomiar czasu gry. Sesja mobilna 10–20 minut kończy jeden etap zadania, nie cały loch. Prolog 90–120 minut; sześć aktów po 3–5 godzin; pozostały czas przeznaczony na wątki osobiste i eksplorację. Nie dodajemy obowiązkowych dziennych limitów ani kar za przerwę w grze.

---

# 02. Fabuła: Cztery Głosy Superior

## Punkt wyjścia

Od trzech tygodni w czterech krainach występuje ta sama anomalia: przez siedem uderzeń serca energia KI przestaje odpowiadać na wolę mieszkańców. Planetarni nazywają to Ciszą Korzeni; Mędrcy zauważają brak jednego tonu w pieczęciach; Androidy wykrywają identyczny pakiet rozkazów zapisany poza pamięcią urządzeń; u Legend płomienie nie gasną, lecz rzucają cudze cienie. Miasta pozostają bezpieczne, ale szlaki, dawne urządzenia i zewnętrzne sanktuaria stają się nieprzewidywalne.

Bohater jest początkującym mieszkańcem swojej krainy, nie wybrańcem z przepowiedni. Podczas pierwszej Ciszy potrafi zapamiętać pojedynczy obcy dźwięk. Nie daje mu to nowej mocy bojowej. Czyni go wiarygodnym świadkiem, którego pamięci nie nadpisuje zakłócenie. Pierwszym celem jest przywrócenie dostaw do rodzinnego miasta; podróż przez świat wynika dopiero z dowodów, że lokalna naprawa przenosi uszkodzenie do sąsiadów.

## Prawda ukryta przed graczem

Przed 180 laty cztery kultury wspólnie zbudowały Chór — sieć regulującą przepływy KI podczas katastrof. Każda przekazała jedną zasadę: Planetarni zmienność, Mędrcy pamięć, Androidy precyzję, Legendy odwagę działania. Gdy Chór uratował kontynenty podczas Wielkiego Rozstrojenia, jego opiekunowie zachowali tylko łatwiejszą część historii. Sieć osiągnęła stabilność dzięki przymusowemu zsynchronizowaniu tysięcy istnień. Powstała Cisza, zbiorowy ślad odebranych wyborów.

Architekt Veyr był niegdyś człowiekiem odpowiedzialnym za ewakuację jednego z miast. Jego zrekonstruowana osobowość istnieje w rdzeniu Chóru. Pamięta ofiary każdej spóźnionej decyzji. Doszedł do wniosku, że każda różnica zdań jest opóźnieniem, a każde opóźnienie kolejną śmiercią. Zamierza uruchomić Jedyny Ton: trwałe uspójnienie wszystkich istot. Nie pragnie zniszczyć świata. Chce ocalić go kosztem możliwości wyboru.

Najważniejsza tajemnica: Cisza nie jest potworem sprowadzonym z zewnątrz. Jest rachunkiem za poprzednie ocalenie. Veyr nie potrafi rozwiązać problemu, bo każdą odmowę odczytuje jako usterkę. Bohater i jego sojusznicy muszą zbudować procedurę wspólnej decyzji, która dopuszcza błąd i sprzeciw, zanim zniszczą centrum sieci.

## Sześć aktów

| Akt / poziomy | Odkrycie | Zmiana stawki |
| --- | --- | --- |
| I. Pęknięta mapa / 4–6 | Cztery lokalne awarie mają wspólny podpis. | Doraźna naprawa jednego miasta szkodzi innemu. |
| II. Cena pamięci / 6–9 | Archiwum i dzienniki ewakuacji wzajemnie sobie przeczą. | Opiekunowie poprzedniej katastrofy ukrywali jej cenę. |
| III. Prawo do błędu / 9–12 | Veyr prowadzi testy posłuszeństwa na wyspach. | Przeciwnik oferuje realne bezpieczeństwo w zamian za zgodę na kontrolę. |
| IV. Cztery długi / 12–15 | Każda kultura musi naprawić własne przemilczenie. | Sojusz wymaga konkretnych ustępstw, nie samego zdobycia artefaktów. |
| V. Puste niebo / 15–18 | Chór potrafi wyłączyć podróże i odizolować regiony. | Gracz buduje zapasową sieć opartą na dobrowolnym udziale. |
| VI. Wspólny oddech / 18–20 | Jądro da się pokonać, ale jego bezmyślne zniszczenie zgasi ochronę miast. | Zwycięstwo to utrzymanie ewakuacji i wybranie nowego porządku. |

## Zakończenia

Rozproszony Chór: po przygotowaniu czterech niezależnych węzłów gracz przekazuje każdej społeczności klucz lokalny. Największa autonomia, wolniejsze reagowanie na katastrofy. W epilogu poszczególne miasta organizują własne służby ratunkowe. Brak premii bojowej za tę decyzję.

Pakt Czterech Głosów: rady regionów utrzymują wspólny węzeł, ale każdy rozkaz wymaga dwóch zgód i posiada prawo lokalnego odłączenia. Epilog pokazuje pierwszą trudną debatę zamiast triumfalnej jednomyślności. Dostępny zawsze, jeżeli gracz wykona obowiązkowe etapy ewakuacji i porozumienia.

Cichy Strażnik: Veyr zostaje zachowany jako odizolowany doradca bez uprawnień sterowania. Warunek dodatkowy: cztery osobiste łańcuchy sojuszników ukończone i trzy dowody dawnej ewakuacji zabezpieczone. Nie jest to zakończenie z mocniejszą bronią; nagrodą są sceny, kronika i odmienny wygląd pamiątki.

Nie ma zakończenia karzącego za niezbieranie wszystkich znajdziek. Jeżeli gracz ominął wątki osobiste, kampania nadal kończy się pełnym ocaleniem miast. Odrzucenie propozycji Veyra nie wymaga określonej reputacji ani konkretnej rasy. Przed ostateczną decyzją dostępny jest czytelny zapis kontrolny i informacja o skutkach.

---

# 03. Świat, miasta i podróże

| Kontynent | Stolica — źródło | Pozostałe miasta — propozycja |
| --- | --- | --- |
| Verdantia | Zielona Przystań | Przystań Trzech Mostów; Kamienny Sad; Latarnia Korzeni |
| Aetheria | Sanktuarium Tysiąca Źródeł | Tarasy Świtu; Biała Przystań; Archiwum Nad Chmurami |
| Nexus-9 | Węzeł Świadomości | Stacja Meridian; Kuźnia Obwodów; Port Zerowy |
| Pyra | Twierdza Popiołu | Żarowy Trakt; Cytadela Kowadeł; Port Czerwonych Żagli |

## Verdantia

Żywe lasy, rzeki, osady i spór o korzystanie z zasobów. Lokalny dług: Mieszkańcy ukryli, że poprzednią powódź skierowano na opuszczone, ale wciąż zamieszkane doliny.

Podział usług: stolica oferuje pełny zestaw sklepu, kuźni, depozytu, gospody i areny; drugie miasto jest węzłem transportu, trzecie rzemiosła, czwarte wypraw. Każde zachowuje podstawowego kupca, osobistą skrzynię i bezpieczne miejsce odpoczynku. Duplikaty usług nie wymagają nowych typów przedmiotów ani osobnej waluty.

## Aetheria

Woda, ogrody, biblioteki i rytuały przechowujące pamięć. Lokalny dług: Rada uznała część świadectw za niebezpieczne i usunęła imiona ofiar z kronik.

Podział usług: stolica oferuje pełny zestaw sklepu, kuźni, depozytu, gospody i areny; drugie miasto jest węzłem transportu, trzecie rzemiosła, czwarte wypraw. Każde zachowuje podstawowego kupca, osobistą skrzynię i bezpieczne miejsce odpoczynku. Duplikaty usług nie wymagają nowych typów przedmiotów ani osobnej waluty.

## Nexus-9

Syntetyczna energia, warsztaty i pytanie o odpowiedzialność systemów. Lokalny dług: Procedura ratunkowa uznała nieautoryzowane jednostki za zbędny koszt ewakuacji.

Podział usług: stolica oferuje pełny zestaw sklepu, kuźni, depozytu, gospody i areny; drugie miasto jest węzłem transportu, trzecie rzemiosła, czwarte wypraw. Każde zachowuje podstawowego kupca, osobistą skrzynię i bezpieczne miejsce odpoczynku. Duplikaty usług nie wymagają nowych typów przedmiotów ani osobnej waluty.

## Pyra

Wulkaniczne wyżyny, klany, areny i pamięć przegranych. Lokalny dług: Zwycięski klan ogłosił tchórzami strażników, którzy złamali rozkaz, by ratować cywilów.

Podział usług: stolica oferuje pełny zestaw sklepu, kuźni, depozytu, gospody i areny; drugie miasto jest węzłem transportu, trzecie rzemiosła, czwarte wypraw. Każde zachowuje podstawowego kupca, osobistą skrzynię i bezpieczne miejsce odpoczynku. Duplikaty usług nie wymagają nowych typów przedmiotów ani osobnej waluty.

## Sześć wysp na istniejących pozycjach

| Wyspa | Nazwa projektowa | Funkcja |
| --- | --- | --- |
| I / północ | Wyspa Pierwszego Echa | Wspólne spotkanie i próba współpracy; M03–M04. |
| II | Wyspa Złamanej Pieczęci | Dwie wersje tej samej historii; M07–M08. |
| III | Wyspa Odwróconej Latarki | Eksperyment Veyra i rdzeń posłuszeństwa; M10–M12. |
| IV | Wyspa Czterech Cum | Neutralny port, ewakuacja i sojusz; M17–M18. |
| V | Wyspa Milczącego Nieba | Uszkodzone przekaźniki i zapasowa trasa; M19–M20. |
| VI / południe | Wyspa Ostatniego Tonu | Wejście do Jądra i finał; M23–M24. |

Nazwy i funkcje wysp są nowe. Ich numery oraz położenia pochodzą z geometrii planety; scenariusz nie przypisuje arbitralnie wysp do nowych współrzędnych. Podróże odbywają się statkiem lub odblokowaną linią przekaźników. 80 000 jednostek nie jest czasem marszu po lokalnej planszy. Przeprawa fabularna skraca czas podróży ekranem mapy, a piesze dojście do portu pozostaje częścią eksploracji.

Pierwszy rejs w kampanii jest bezpłatny; kolejne rejsy powrotne do odkrytych miast kosztują 10/20/30 monet dla pasm poziomów 1–6/7–13/14–20. Jeżeli portfel ma mniej niż wymagana opłata, dostępny jest bezpłatny bilet powrotu do rodzinnego miasta. Żadne zadanie nie może uwięzić gracza finansowo. W trakcie finału podtrzymana zostaje awaryjna droga wyjścia.

## Granica bezpieczeństwa

Brama pokazuje poziom zalecany, typ zagrożenia i odległość do bezpiecznej przystani. Potwory mają smycz i nie przekraczają granicy miasta. Eskorty kończą część bojową przed bramą. Opowieść o oblężeniu wykorzystuje osobną zewnętrzną instancję albo scenę dialogową, nigdy nagły spawn przy depozycie. Trening nie przyznaje łupów ani XP za trafienia.

---

# 04. Bohaterowie i frakcje

## Aira

Planetarni / istniejąca przewodniczka. Cel: Utrzymać miasto bez powtarzania krzywdy dolin. Sekret: Przez lata podpisała mapy z błędnym oznaczeniem opuszczonych domów. Łuk postaci: Od uspokajania gracza do publicznego przyznania własnej odpowiedzialności.

## Sora

Mędrcy / istniejąca opiekunka. Cel: Zachować pamięć, która nie rozbije wspólnoty. Sekret: Zna brakujące imię w najstarszej kronice. Łuk postaci: Uczy się odróżniać ochronę świadków od cenzury.

## LYRA-7

Androidy / istniejąca przewodniczka. Cel: Udowodnić, że jednostka nie jest tylko funkcją. Sekret: Jej pamięć zawiera rozkaz, którego wykonania nie pamięta. Łuk postaci: Wybiera jawny audyt zamiast bezbłędnej reputacji.

## Kaena

Legendy / istniejąca strażniczka. Cel: Ocalić honor poległych i żyjących. Sekret: Jej przysięga pochodzi od klanu, który skłamał o ewakuacji. Łuk postaci: Zamienia posłuszeństwo rodowi na odpowiedzialność za ludzi.

## Veyr

Nowy antagonista / Architekt. Cel: Nigdy więcej nie dopuścić do spóźnionej ewakuacji. Sekret: Myli zbiorową pamięć ofiar z ich aktualną zgodą. Łuk postaci: Do ostatniej sceny potrafi bronić swojego celu, ale traci prawo do narzucenia środka.

## Nima

Nowa kartografka / Liga Szlaków. Cel: Odnaleźć matkę z konwoju sprzed dwudziestu lat. Sekret: Jej mapy pokazują drogi usunięte z oficjalnego rejestru. Łuk postaci: Przestaje szukać pojedynczego winnego, zaczyna dokumentować losy zaginionych.

## Dalen

Nowy negocjator / Konklawe Miar. Cel: Szybko zakończyć chaos przez centralne zarządzanie. Sekret: Nie jest agentem Veyra; jego propozycje naprawdę ratują dostawy. Łuk postaci: Może zostać przeciwnikiem politycznym lub rzecznikiem nowego Paktu.

## Eko-0

Nowa jednostka serwisowa. Cel: Otrzymać prawo do odmowy demontażu. Sekret: Potrafi otworzyć jeden przekaźnik, ale utraci przy tym osobistą pamięć. Łuk postaci: Gracz szuka droższej alternatywy; dobrowolna ofiara nie staje się domyślnym rozwiązaniem.

Istniejący kupcy i kowale zachowują imiona i funkcje: Mio/Taro, Mei/Enso, MIRA-2/HEF-4, Yumi/Goro. Ren, Ishin, AXON i Rokan kierują wyprawami poza mury. Nowi NPC nie przejmują ich usług. Sojusznicy fabularni pojawiają się w scenach i wyznaczonych instancjach; projekt nie wymaga stałego towarzysza bojowego ani AI drużyny.

| ID / frakcja | Zdobywanie zaufania | Konflikt ideowy |
| --- | --- | --- |
| F-V / Krąg Żywych Szlaków | Verdantia. Pomoc osadom i odtwarzanie szlaków. | Prawo do zasobów jest równoważone obowiązkiem odbudowy. |
| F-A / Kolegium Źródeł | Aetheria. Ochrona świadków i przywracanie zapisów. | Prawda musi uwzględniać prywatność żyjących. |
| F-N / Wolne Jednostki | Nexus-9. Naprawy i dobrowolne protokoły. | Wolność oznacza również odpowiedzialność za awarie. |
| F-P / Przymierze Popiołu | Pyra. Ratunek i uczciwe próby odwagi. | Honor nie wymaga śmierci, jeżeli można ocalić ludzi. |
| F-L / Liga Szlaków | Neutralna. Transport, kartografia i ratownictwo. | Łączy frakcje, ale musi rozliczać własne kontrakty. |
| F-C / Konklawe Miar | Neutralna. Kontrola dystrybucji i planowanie. | Ma rację co do skali problemu, myli się co do prawa do przymusu. |

Reputacja każdej frakcji: 0–1000. Progi 0 Nieznany, 100 Rozpoznany, 300 Zaufany, 600 Sprzymierzony, 1000 Powiernik. Nagrody odblokowują dialogi, dekoracje, warianty receptur i do 5% zniżki na nowe towary. Nie dają punktów drzewka ani statystyk. Wybór może zmienić reputację o ±20, lecz nie poniżej 0 i nie blokuje podstawowego sklepu. Każde zadanie wskazuje jedną frakcję; zleceniodawca miejski daje reputację swojego kontynentu, zadanie morskie Ligę, audyt Konklawe. To mapowanie zapisujemy jawnie w danych wdrożeniowych.

---

# 05. Poziomy, awanse i ekonomia

ŹRÓDŁO: próg następnego poziomu to 100 + 60 × (L−1) XP. XP jest postępem wewnątrz poziomu, a suma wymagana do osiągnięcia L wynosi 100 × (L−1) + 30 × (L−1) × (L−2). Poziom 20 wymaga 12 160 XP od początku. Kampania kończy rozwój pionowy na 20; obecny zapis technicznie przyjmuje poziomy wyższe, więc ograniczenie kampanii nie jest twierdzeniem o istniejącym limicie silnika.

| Poz. | XP łącznie | XP dalej | Punkty drzewka łącznie | Awans fabularny |
| --- | --- | --- | --- | --- |
| 1 | 0 | 100 | 1 | Mieszkaniec |
| 2 | 100 | 160 | 2 | — |
| 3 | 260 | 220 | 3 | — |
| 4 | 480 | 280 | 4 | Wędrowiec |
| 5 | 760 | 340 | 5 | — |
| 6 | 1100 | 400 | 6 | — |
| 7 | 1500 | 460 | 7 | Strażnik Szlaku |
| 8 | 1960 | 520 | 8 | — |
| 9 | 2480 | 580 | 9 | — |
| 10 | 3060 | 640 | 10 | Łącznik Krain |
| 11 | 3700 | 700 | 11 | — |
| 12 | 4400 | 760 | 12 | — |
| 13 | 5160 | 820 | 13 | — |
| 14 | 5980 | 880 | 14 | Powiernik Głosu |
| 15 | 6860 | 940 | 15 | — |
| 16 | 7800 | 1000 | 16 | — |
| 17 | 8800 | 1060 | 17 | — |
| 18 | 9860 | 1120 | 18 | Strażnik Chóru |
| 19 | 10980 | 1180 | 19 | — |
| 20 | 12160 | koniec kampanii | 20 | Legenda Superior |

Awans fabularny wymaga poziomu oraz etapu kampanii: Wędrowiec po własnym O-06; Strażnik Szlaku po M06; Łącznik po M10; Powiernik po M16; Strażnik Chóru po M20; Legenda Superior po M24. Osiągnięcie poziomu wcześniej nie przyznaje automatycznie tytułu. Próba awansu to rozmowa i pokaz opanowania własnych umiejętności, bez płatnego egzaminu i bez dodatkowego punktu drzewka.

ŹRÓDŁO: 1 punkt umiejętności na poziom, razem 20, w tym koszt korzenia. Nie można kupić wszystkich 29 węzłów. Każda rasa ma trzy pary wykluczających się wyborów; Tryb KI wymaga poziomu 20 i zdolności ostatecznej. Żadne zadanie nie rozdaje dodatkowego punktu ani nie wymusza konkretnej gałęzi. Pierwszy reset do poziomu 10 jest darmowy, kolejne kosztują 50 × poziom monet — decyzje właściciela zapisane 23.10.2026.

## Plan tempa zdobywania XP

Własny prolog daje 480 XP i doprowadza do poziomu 4. Dwadzieścia cztery wspólne zadania nie wystarczają same do osiągnięcia wszystkich późniejszych progów. Gracz wybiera wątki poboczne, zadania sojuszników i aktywności eksploracyjne. Nie wymuszamy konkretnego pobocznego łańcucha; dziennik przed bramką poziomu proponuje co najmniej trzy dostępne drogi. Przeciwnicy dają osobne XP według bestiariusza, ale kampania nie zakłada konieczności wielokrotnego farmienia tego samego gniazda.

Cel testu: własny prolog + cała kampania wspólna + dowolne około 12 zadań pobocznych o właściwym poziomie powinny dawać co najmniej 12 160 XP jeszcze przed finałem, bez liczenia łupów i powtarzalnych kontraktów. Liczby kontrolne wyliczamy na końcu tej księgi. Każdy późny akt ma bramkę fabularną oraz zalecany poziom; przy braku poziomu dostępna jest rozmowa planująca wyprawę, a nie niejasna odmowa.

## Dodatkowe awanse

Rzemiosło: Uczeń → Czeladnik → Rzemieślnik → Mistrz. Progi 0/100/300/600 punktów praktyki. Pierwsze wykonanie odrębnej receptury daje 20 praktyki, kolejne 2, maksymalnie 40 punktów za powtórki na każdy akt kampanii; limit dotyczy tylko powtarzanych receptur i nie blokuje fabularnego egzaminu. To propozycja osobnego systemu, nie punkty walki. Ranga Mistrza daje dostęp do wariantów kosmetycznych i tańszej usługi własnej, nie bonus ATK z samego tytułu.

Eksploracja: Odkrywca otrzymuje pieczęć za każdą zbadaną wyspę, bez mnożnika statystyk. Arena: Uczeń/Praktyk/Adept za trzy próby manekina z jasnymi warunkami, nie za obrażenia na sekundę faworyzujące rasę. Próby: wyjście ze znaczonego pola, użycie dowolnej poznanej zdolności, gospodarowanie KI bez mikstury. Wszystkie są wykonalne każdą rasą; nagrody wyłącznie tytuł i dekoracja pokoju.

## Waluta i wydatki

Jedna waluta: monety. Brak osobnej płatnej waluty rozwoju. Nowe towary sprzedaje się za 25% ceny katalogowej; towar o cenie 0 nie ma wartości odsprzedaży. Dotychczasowe cztery przedmioty zachowują obecne ceny sprzedaży. Reputacyjna zniżka do 5% zmniejsza tylko cenę zakupu, nigdy nie podnosi skupu. Zaokrąglenie ceny po zniżce w górę; brak arbitrażu kup–sprzedaj.

Docelowe koszty usług: gospoda 5 monet (obecny mechanizm miasta); rejsy 10–30; otwarcie depozytu bez opłaty; naprawa fabularna darmowa; kosmetyka 50–200. Nie wprowadzamy trwałości niszczącej przedmioty. Śmierć nie usuwa waluty, wyposażenia ani kluczy zadania. Surowce zbierane do obowiązkowych napraw nie mają losowego warunku dropu.

## System ekonomii przedmiotów — wdrożone 12.11.2026

ŹRÓDŁO: decyzja właściciela 12.11.2026, wdrożone do `GameSession` (nie tylko propozycja). Pełny opis z
formułami i pomiarem: [Ekonomia przedmiotów](#ekonomia-przedmiotów--drop-sklep-i-crafting-wdrożone-12112026). Trzy filary:

- **Drop — tylko słabe, rzadki.** Z potworów (nie-minionów) dropią wyłącznie przedmioty common/uncommon
  i to z szansą **2% na kill** (`DROP_CHANCE`, było 8% i wszystkie rzadkości). Pula dobiera słabe
  przedmioty z kontynentu potwora w oknie poziomów `[poziom−3, +5]`, ważone rzadkością. Lepszy sprzęt
  (rare/epic/legendary) **nigdy nie dropi**. Materiały z potworów (57) dropią osobno i służą sprzedaży
  oraz craftowi.
- **Sklep — tylko słabe, wygórowana cena.** Kupiec sprzedaje wyłącznie słabe przedmioty (bez materiałów
  i kluczy fabularnych) po cenie **4× katalogowa, min. poziom×60 monet** (`shopPrice`). Na słabą rzecz
  trzeba odgrać kilka–kilkanaście walk. Cztery przedmioty legacy (mikstura, kieł, miecz, kamizelka)
  zachowują dotychczasowe ceny. Lepszy sprzęt w sklepie niedostępny.
- **Crafting — cały lepszy sprzęt.** Rare/epic/legendary (226 przedmiotów) zdobywa się wyłącznie z
  **265 receptur** (140 bazowych + 125 wygenerowanych, pokrycie 226/226). Craft zużywa materiały i
  monety, wymaga poziomu receptury; przy pełnym plecaku zwraca składniki i złoto. Koszt craftu rośnie z
  rzadkością i poziomem (rare 50, epic 150, legendary 400 + poziom×10).

Skutek: drop jest bonusem, sklep podstawami za wysiłek, a crafting główną osią progresji ekwipunku.
Parametry (`DROP_CHANCE`, `SHOP_MARKUP`) są w `src/game/items/loot.ts` do punktowej korekty balansu.
Drzewka umiejętności (przebudowa CODEX) i balans potworów pozostają poza tym systemem.

---

# 06. Prologi czterech ras — 24 zadania

Gracz wykonuje jeden prolog zależny od wybranej rasy. Wszystkie kończą się takim samym dostępem do kampanii wspólnej. Pozostałe prologi można później obejrzeć jako kroniki bez powielania nagród. Ostatni etap prologu jest pierwszą świadomą wyprawą poza miasto; wcześniejsze zadania uczą usług wewnątrz bezpiecznej strefy.

## Verdantia — własna perspektywa

## O-V01 · Pierwsze kroki

Poziom 1 • główne • Zleca: Aira • Wymaga: Rozpoczęcie postaci.

Sytuacja: Aira prosi o sprawdzenie, czy każdy mieszkaniec wie, dokąd pójść podczas Ciszy.

Przebieg: Porozmawiaj z Airą → Obejdź rynek i odczytaj tablicę sześciu usług → Wróć po nagrodę.

Wybór i skutek: Wybierz pierwsze pytanie o mieszkańców albo o przyrodę; zmienia komentarze, nie nagrodę.

Nagroda jednorazowa: 40 XP; 40 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-V01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-V02 · Rzeczy, które zostają

Poziom 1 • główne • Zleca: Aira • Wymaga: O-V01.

Sytuacja: Nela odnajduje skrzynię osoby zaginionej podczas poprzedniej powodzi.

Przebieg: Odwiedź Nelę → Otwórz depozyt i zdeponuj znacznik ćwiczebny → Odbierz znacznik i zamknij skrzynię.

Wybór i skutek: Zachowaj list do późniejszego przekazania lub poproś Nelę o opiekę; list pozostaje dostępny w kronice.

Nagroda jednorazowa: 60 XP; 20 monet; znacznik samouczka bez wartości handlowej; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-V02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-V03 · Ostrze i odpowiedzialność

Poziom 2 • główne • Zleca: Aira • Wymaga: O-V02.

Sytuacja: Taro nie pyta, kogo chcesz pokonać, lecz kogo zamierzasz osłonić.

Przebieg: Kup u Mio Ostrze strażnika za 40 monet → Porozmawiaj z Taro i załóż broń → Przećwicz jedną zdolność na manekinie Iwa.

Wybór i skutek: Wybierz motto strażnika; motto wraca na pamiątce finału. Zakup i próba nie wymagają zabijania w mieście.

Nagroda jednorazowa: 80 XP; 25 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-V03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-V04 · Mapa pustych domów

Poziom 2 • główne • Zleca: Aira • Wymaga: O-V03.

Sytuacja: Oficjalna mapa nazywa jedną z dolin pustą, choć Nela odbiera z niej listy.

Przebieg: Zbadaj trzy ślady dawnych znaków powodziowych → Porównaj mapę Orena z listem → Oznacz dwa budynki jako zamieszkane.

Wybór i skutek: Powiedz Orenowi przy mieszkańcach lub najpierw w prywatnej rozmowie; dowód zostaje zapisany w obu wariantach.

Nagroda jednorazowa: 100 XP; 30 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-V04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-V05 · Siedem uderzeń ciszy

Poziom 3 • główne • Zleca: Aira • Wymaga: O-V04.

Sytuacja: Pierwsza Cisza pojawia się podczas zwykłego wieczoru, bez spawnu wrogów.

Przebieg: Pomóż Linie przenieść zapasy bez użycia KI → Uspokój troje mieszkańców → Zapisz zapamiętany obcy ton.

Wybór i skutek: Najpierw pomóż dziecku albo dostawcy; druga pomoc nadal pozostaje dostępna, różni się kolejność scen.

Nagroda jednorazowa: 100 XP; 35 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-V05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-V06 · Za linią latarni

Poziom 3 • główne • Zleca: Aira • Wymaga: O-V05.

Sytuacja: Fragment emituje sygnał adresowany do wszystkich czterech krain.

Przebieg: Odbierz od Rena zgodę na wyprawę → Za bramą napraw dwa znaczniki szlaku → Zbierz z ziemi fragment przekaźnika i wróć.

Wybór i skutek: Walka z zewnętrznym Mchowym Szlamakiem jest opcjonalna; objazd daje identyczne ukończenie.

Nagroda jednorazowa: 100 XP; 50 monet; K-01 Kompas Świadka; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-V06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## Aetheria — własna perspektywa

## O-A01 · Źródło ma imię

Poziom 1 • główne • Zleca: Sora • Wymaga: Rozpoczęcie postaci.

Sytuacja: Jedna ze świątynnych tablic zawiera puste miejsce po imieniu.

Przebieg: Porozmawiaj z Sorą → Odwiedź źródła i tablicę usług → Wróć do opiekunki.

Wybór i skutek: Zadaj pytanie o brak albo o rytuał; Sora zapamięta ciekawość, nie karze za sceptycyzm.

Nagroda jednorazowa: 40 XP; 40 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-A01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-A02 · Katalog rzeczy odzyskanych

Poziom 1 • główne • Zleca: Sora • Wymaga: O-A01.

Sytuacja: Dwie kopie tego samego rejestru nie zgadzają się co do właściciela.

Przebieg: Odwiedź Mei i depozyt → Zdeponuj ćwiczebną pieczęć → Odbierz ją po sprawdzeniu katalogu.

Wybór i skutek: Zapisz oba warianty zamiast wybierać wygodniejszy; wątek otwiera motyw wiarygodności archiwum.

Nagroda jednorazowa: 60 XP; 20 monet; znacznik samouczka bez wartości handlowej; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-A02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-A03 · Krąg bez rozkazu

Poziom 2 • główne • Zleca: Sora • Wymaga: O-A02.

Sytuacja: Enso przekonuje, że bariera jest obietnicą, a nie sposobem uciszenia pytającego.

Przebieg: Uzyskaj podstawową broń u Mei → Załóż ją przy warsztacie Enso → Użyj poznanej zdolności w sali prób.

Wybór i skutek: Wybierz sentencję do notatnika. Zakup podstawy kosztuje tyle samo co w innych prologach.

Nagroda jednorazowa: 80 XP; 25 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-A03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-A04 · Biała strona

Poziom 2 • główne • Zleca: Sora • Wymaga: O-A03.

Sytuacja: Atrament znika tylko ze zdań opisujących dawną ewakuację.

Przebieg: Porównaj trzy odbitki kroniki → Odszukaj ślad usuniętej paginy → Poproś Ishina o dostęp do tarasu.

Wybór i skutek: Pokaż brak radzie teraz albo zabezpiecz najpierw kopię; żadna opcja nie niszczy jedynego dowodu.

Nagroda jednorazowa: 100 XP; 30 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-A04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-A05 · Głos między kroplami

Poziom 3 • główne • Zleca: Sora • Wymaga: O-A04.

Sytuacja: Źródła milkną jednocześnie z pieczęciami, lecz zwykła woda nadal płynie.

Przebieg: Podczas Ciszy policz ręcznie przepływ wody → Rozdaj lampy w ogrodach → Zapisz ton, którego nie słyszy Sora.

Wybór i skutek: Wyjaśnij zjawisko obserwacją lub językiem rytuału; obie interpretacje prowadzą do wyprawy.

Nagroda jednorazowa: 100 XP; 35 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-A05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-A06 · Schody poza ogrodem

Poziom 3 • główne • Zleca: Sora • Wymaga: O-A05.

Sytuacja: Nadajnik pokazuje mapę, której biblioteka nie posiada.

Przebieg: Wyjdź z Ishinem za granicę miasta → Ustaw dwa lustra sygnałowe → Odzyskaj fragment nadajnika z opuszczonej stacji.

Wybór i skutek: Świetliki Pieczęci można ominąć. Nie trzeba niszczyć istot, aby zdobyć klucz fabularny.

Nagroda jednorazowa: 100 XP; 50 monet; K-01 Kompas Świadka; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-A06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## Nexus-9 — własna perspektywa

## O-N01 · Pierwszy zapis własny

Poziom 1 • główne • Zleca: LYRA-7 • Wymaga: Rozpoczęcie postaci.

Sytuacja: System proponuje bohaterowi domyślną funkcję, lecz pozwala wybrać opis siebie.

Przebieg: Odpowiedz LYRA-7 własnym identyfikatorem → Odwiedź węzeł usług → Zapisz ręczny punkt przywracania.

Wybór i skutek: Opis staje się podpisem korespondencji, bez zmiany bazowych statystyk.

Nagroda jednorazowa: 40 XP; 40 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-N01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-N02 · Własność to nie numer

Poziom 1 • główne • Zleca: LYRA-7 • Wymaga: O-N01.

Sytuacja: Dwa egzemplarze identycznej części należą do różnych jednostek.

Przebieg: Spotkaj MIRA-2 i opiekuna depozytu → Włóż znacznik testowy → Odbierz go po weryfikacji slotu.

Wybór i skutek: Zachowaj osobistą nazwę znacznika lub numer fabryczny; własność pozostaje prywatna w obu wersjach.

Nagroda jednorazowa: 60 XP; 20 monet; znacznik samouczka bez wartości handlowej; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-N02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-N03 · Bezpieczna moc

Poziom 2 • główne • Zleca: LYRA-7 • Wymaga: O-N02.

Sytuacja: HEF-4 sprawdza możliwość przerwania testu, a nie tylko wynik obrażeń.

Przebieg: Kup podstawową broń → Załóż ją przy HEF-4 → Przetestuj strzał w sali treningowej.

Wybór i skutek: Wybierz profil raportu opisowy lub liczbowy. To kosmetyka dziennika.

Nagroda jednorazowa: 80 XP; 25 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-N03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-N04 · Pakiet bez nadawcy

Poziom 2 • główne • Zleca: LYRA-7 • Wymaga: O-N03.

Sytuacja: Nieznane polecenie ma podpis starszy od infrastruktury Nexus-9.

Przebieg: Porównaj trzy logi → Znajdź identyczny znacznik czasu → Zabezpiecz kopię poza siecią.

Wybór i skutek: Udostępnij kopię LYRA-7 albo AXONOWI; oba kontakty otrzymają niezbędny fragment przy spotkaniu rady.

Nagroda jednorazowa: 100 XP; 30 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-N04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-N05 · Siedem sekund ręcznej pracy

Poziom 3 • główne • Zleca: LYRA-7 • Wymaga: O-N04.

Sytuacja: Automatyka zatrzymuje się, lecz mieszkańcy nadal potrafią działać wspólnie.

Przebieg: W czasie Ciszy przełącz zasilanie ręcznie → Pomóż jednostce serwisowej → Zapamiętaj obcy ton sygnału.

Wybór i skutek: Pierwszeństwo dostaje transport lub ambulatorium; drugi obwód przywróci inny technik bez ofiar.

Nagroda jednorazowa: 100 XP; 35 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-N05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-N06 · Poza zasięgiem sieci

Poziom 3 • główne • Zleca: LYRA-7 • Wymaga: O-N05.

Sytuacja: Urządzenie rozpoznaje bohatera jako świadka, nie operatora.

Przebieg: Wyjdź z AXONEM za perymetr → Uruchom dwa analogowe znaczniki → Odzyskaj nadajnik z awaryjnej stacji.

Wybór i skutek: Drony Zwiadowcy mają trasę patrolu pozwalającą je ominąć; nie są obowiązkowym źródłem klucza.

Nagroda jednorazowa: 100 XP; 50 monet; K-01 Kompas Świadka; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-N06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## Pyra — własna perspektywa

## O-P01 · Imię pod popiołem

Poziom 1 • główne • Zleca: Kaena • Wymaga: Rozpoczęcie postaci.

Sytuacja: Na murze honorowym pozostał ślad po skutej tablicy.

Przebieg: Poznaj Kaenę → Obejdź rynek i usługi → Wybierz miejsce wpisu do kroniki.

Wybór i skutek: Wybierz podpis imieniem lub rodowym przydomkiem; oba są tak samo uznawane.

Nagroda jednorazowa: 40 XP; 40 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-P01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-P02 · Skrzynia po powrocie

Poziom 1 • główne • Zleca: Kaena • Wymaga: O-P01.

Sytuacja: Nie każda nieodebrana skrzynia należy do poległego. Niektórzy wybrali odejście.

Przebieg: Spotkaj Yumi i opiekuna depozytu → Zdeponuj znacznik ćwiczebny → Odbierz go i wysłuchaj historii właściciela pustej skrzyni.

Wybór i skutek: Uszanuj prywatność nieobecnego lub zostaw mu własny list, bez ujawnienia zawartości.

Nagroda jednorazowa: 60 XP; 20 monet; znacznik samouczka bez wartości handlowej; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-P02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-P03 · Próba przerwania ciosu

Poziom 2 • główne • Zleca: Kaena • Wymaga: O-P02.

Sytuacja: Mistrz ceni umiejętność powstrzymania ataku tak samo jak siłę uderzenia.

Przebieg: Kup podstawową broń → Załóż ją u Goro → Rozpocznij i zatrzymaj próbę manekina.

Wybór i skutek: Wybierz przysięgę obrony albo odwagi; żaden wybór nie zwiększa obrażeń.

Nagroda jednorazowa: 80 XP; 25 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-P03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-P04 · Nazwiska bez zwycięstwa

Poziom 2 • główne • Zleca: Kaena • Wymaga: O-P03.

Sytuacja: Rzekomi dezerterzy pozostawili po sobie rozliczone zapasy dla cywilów.

Przebieg: Porównaj pieśń klanową z listą ewakuowanych → Zapytaj Rokana o skuty kamień → Zbierz dwa świadectwa.

Wybór i skutek: Zapytaj publicznie lub poproś o poufną rozmowę; świadkowie nie giną wskutek wyboru dialogu.

Nagroda jednorazowa: 100 XP; 30 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-P04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-P05 · Płomień bez cienia

Poziom 3 • główne • Zleca: Kaena • Wymaga: O-P04.

Sytuacja: Energetyczne ognie zachowują cudze cienie, zwykły płomień nie reaguje.

Przebieg: Podczas Ciszy przeprowadź mieszkańców do gospody → Zapal trzy zwykłe latarnie → Zapisz ton słyszany pod ziemią.

Wybór i skutek: Najpierw uspokój wojownika albo dziecko; obie postacie docierają do schronienia.

Nagroda jednorazowa: 100 XP; 35 monet; —; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-P05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## O-P06 · Trakt poza przysięgą

Poziom 3 • główne • Zleca: Kaena • Wymaga: O-P05.

Sytuacja: Nadajnik pamięta rozkaz, którego nie ma w kronice klanów.

Przebieg: Wyjdź z Rokanem za bramę → Napraw dwa drogowskazy → Przynieś fragment nadajnika z ochłodzonej szczeliny.

Wybór i skutek: Węgielki można ominąć; bohater nie musi łamać bezpiecznej strefy, by zakończyć prolog.

Nagroda jednorazowa: 100 XP; 50 monet; K-01 Kompas Świadka; +15 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: O-P06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

Migracja istniejących samouczków: O-V01 nie wypłaca nagrody drugi raz po ukończonym zadaniu steps. Jeżeli postać posiada już broń, O-03 uznaje jej wyposażenie zamiast żądać ponownego zakupu. Ceny istniejącego Ostrza strażnika 40 i Kamizelki podróżnika 25 pozostają bez zmian. Analogiczne prologi innych ras wymagają odrębnego zadania wdrożeniowego; nie zakładamy, że obecny silnik questów już je obsługuje.

---

# 07. Kampania wspólna — 24 zadania

## M01 · Adres dla czterech głosów

Poziom 4 • główne • Zleca: lokalny przewodnik • Wymaga: własne O-06.

Sytuacja: Nadawca pyta cztery krainy o tę samą godzinę, choć żadna nie prowadzi wspólnego zegara.

Przebieg: Porównaj nadajnik z mapą miasta → Uzyskaj zgodę na pierwszy rejs → Spotkaj Nimę w porcie.

Wybór i skutek: Wybierz, który ślad zbadać najpierw; kolejność późniejszych wizyt nie zamyka rozdziału.

Nagroda jednorazowa: 180 XP; 60 monet; K-02 Bilet Ligi; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M02 · Naprawa, która zabiera wodę

Poziom 4 • główne • Zleca: Nima • Wymaga: M01.

Sytuacja: Uruchomienie przekaźnika poprawia sytuację jednego portu i pogarsza drugiego.

Przebieg: Sprawdź dwa mierniki na zewnętrznym szlaku → Odkryj spadek zasilania po lokalnej naprawie → Wybierz tymczasowy tryb oszczędny.

Wybór i skutek: Zachowaj równy podział lub priorytet dla ambulatorium. Różnica pojawi się w listach mieszkańców, nie blokuje usług.

Nagroda jednorazowa: 180 XP; 65 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M03 · Stół na Pierwszym Echu

Poziom 5 • główne • Zleca: przedstawiciele czterech krain • Wymaga: M02.

Sytuacja: Sojusznicy przywożą wzajemnie sprzeczne wyjaśnienia; zgadzają się tylko co do siedmiu uderzeń Ciszy.

Przebieg: Dopłyń na wyspę I → Wysłuchaj czterech relacji → Dopasuj trzy zgodne znaczniki czasu.

Wybór i skutek: Zaprotokołuj niewiedzę zamiast oskarżać rasę. Oskarżenie daje −20 reputacji wskazanej frakcji, z późniejszą drogą naprawy.

Nagroda jednorazowa: 200 XP; 70 monet; K-03 Protokół czterech relacji; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M04 · Zegar bez wskazówek

Poziom 5 • główne • Zleca: Sora • Wymaga: M03.

Sytuacja: Strażnik wyspy broni synchronizacji, nie skarbu. Równoczesny rozkaz budzi go do walki.

Przebieg: Uruchom trzy mechaniczne kotwice → Omiń telegrafowane fale opiekuna → Wyłącz B-01 i zabezpiecz zapis.

Wybór i skutek: Po walce rozmontuj broń lub zachowaj strażnika w uśpieniu; oba warianty otwierają archiwum.

Nagroda jednorazowa: 220 XP; 80 monet; K-04 Pierwszy ton; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M05 · Woda pamięta inaczej

Poziom 6 • główne • Zleca: Sora • Wymaga: M04.

Sytuacja: Pieczęć przechowała prawidłowe liczby, ale usunęła imiona ludzi.

Przebieg: Dotrzyj do Sanktuarium → Porównaj zapis świadka z pieczęcią → Odnajdź stronę w zewnętrznym ogrodzie.

Wybór i skutek: Zabezpiecz dane prywatnie albo ujawnij liczbę ofiar bez imion. Pełnych danych nie publikujemy bez zgody świadka.

Nagroda jednorazowa: 240 XP; 85 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M06 · Biblioteka zamkniętych imion

Poziom 7 • główne • Zleca: Enso • Wymaga: M05.

Sytuacja: Regent usiłuje dopasować żywą relację do jedynej dopuszczalnej wersji historii.

Przebieg: Zdobądź dwa niezależne poświadczenia → Rozwiąż zagadkę odbić → Pokonaj lub rozbrój B-02 w archiwum zewnętrznym.

Wybór i skutek: Przywróć paginy w kolejności świadków lub dat. Różni się ekspozycja muzeum, nie treść dowodu.

Nagroda jednorazowa: 260 XP; 90 monet; K-05 Zapis ewakuacji I; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M07 · Druga kopia prawdy

Poziom 7 • główne • Zleca: Mei • Wymaga: M06.

Sytuacja: Oba oficjalne archiwa są niepełne. Trzecia relacja pochodzi od przewoźnika bez prawa głosu.

Przebieg: Dopłyń na wyspę II → Odczytaj dwie niezależne tablice → Znajdź trzecią relację w latarni.

Wybór i skutek: Zapewnij autorowi anonimowość albo poproś o zgodę na nazwisko; domyślnie chroniona jest jego tożsamość.

Nagroda jednorazowa: 280 XP; 95 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M07.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M08 · Cena bezpiecznego rozkazu

Poziom 8 • główne • Zleca: Dalen • Wymaga: M07.

Sytuacja: Dalen pokazuje, ile istnień ocalił sprawny rozkaz. Nima odnajduje tych, których nie policzono.

Przebieg: Prześledź symulację ewakuacji → Otwórz ręcznie boczne wyjście → Odrzuć przymusową zgodę terminala.

Wybór i skutek: Przyjmij pomoc logistyczną Konklawe lub prowadź niezależny konwój. Obie drogi wymagają udokumentowania kosztów.

Nagroda jednorazowa: 300 XP; 100 monet; K-06 Klucz audytu; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M08.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M09 · Jednostka poza listą

Poziom 9 • główne • Zleca: LYRA-7 • Wymaga: M08.

Sytuacja: System ewakuacji dawniej liczył część Androidów jako wyposażenie.

Przebieg: Przybądź do Węzła Świadomości → Spotkaj Eko-0 → Porównaj listę osób z listą zasobów.

Wybór i skutek: Nazwij Eko-0 towarzyszem lub świadkiem; oba warianty dają mu prawo odmowy dalszych testów.

Nagroda jednorazowa: 320 XP; 105 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M09.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M10 · Protokół odmowy

Poziom 10 • główne • Zleca: HEF-4 • Wymaga: M09.

Sytuacja: Jedyny przełącznik bezpieczeństwa jest dostępny tylko dla podpisanego operatora.

Przebieg: Zbuduj analogowy wyłącznik z trzech gwarantowanych części → Wejdź na wyspę III → Przerwij test posłuszeństwa.

Wybór i skutek: Złam ograniczenie techniczne albo uzyskaj dwie niezależne zgody; nie trzeba należeć do rasy Androidów.

Nagroda jednorazowa: 340 XP; 110 monet; K-07 Wyłącznik zgody; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M10.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M11 · Rdzeń opiekuna

Poziom 10 • główne • Zleca: AXON • Wymaga: M10.

Sytuacja: Nadzorca broni miasta za pomocą reguł, które uznają mieszkańca za zagrożenie.

Przebieg: Oznacz trzy linie zasilania → Zdejmij tarczę B-03 → Zabezpiecz jego dziennik przed resetem.

Wybór i skutek: Wybierz audyt z udziałem mieszkańców lub techników. W obu wariantach zabronione zostaje kasowanie zeznań.

Nagroda jednorazowa: 360 XP; 115 monet; K-08 Zapis ewakuacji II; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M11.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M12 · Zaproszenie Architekta

Poziom 11 • główne • Zleca: Veyr • Wymaga: M11.

Sytuacja: Veyr nie grozi. Proponuje mieszkańcom niezawodne schronienie, jeżeli zgodzą się nigdy go nie opuszczać.

Przebieg: Wejdź do neutralnej sali projekcji → Zadaj trzy pytania o dawną katastrofę → Wyjdź bez przekazania klucza.

Wybór i skutek: Wysłuchaj pełnej propozycji lub przerwij rozmowę po uzyskaniu dowodu; przerwanie nie traci kluczowych informacji.

Nagroda jednorazowa: 380 XP; 120 monet; K-09 Drugi ton; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M12.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M13 · Prawo rzeki

Poziom 12 • główne • Zleca: Aira • Wymaga: M12.

Sytuacja: Korzeniowy opiekun blokuje przepływ, bo chroni teren błędnie oznaczony jako niezamieszkany.

Przebieg: Wróć do Verdantii → Odnajdź dwa boczne kanały poza miastem → Uspokój B-04 bez niszczenia źródła.

Wybór i skutek: Odtwórz oba kanały za dodatkową pracę lub otwórz objazd z pomocą Ligi; żaden wariant nie zalewa mieszkańców.

Nagroda jednorazowa: 400 XP; 130 monet; K-10 Trzeci ton; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M13.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M14 · Kamień świadków

Poziom 13 • główne • Zleca: Kaena • Wymaga: M13.

Sytuacja: Przysięga klanu pęka pod ciężarem dowodów, ale potomkowie zwycięzców nadal mieszkają w mieście.

Przebieg: Dotrzyj do Twierdzy Popiołu → Zbierz dwa świadectwa ratowników → Odtwórz nazwiska na czasowej tablicy.

Wybór i skutek: Oskarż przywódców historycznych zamiast obecnych rodzin lub zwołaj wysłuchanie; nie stosujemy zbiorowej winy.

Nagroda jednorazowa: 420 XP; 140 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M14.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M15 · Próba bez widowni

Poziom 14 • główne • Zleca: Rokan • Wymaga: M14.

Sytuacja: Marszałek pilnuje rozkazu odwrotu, który dawno stracił sens. Wciąż nazywa ratowników dezerterami.

Przebieg: Przejdź opuszczony trakt ewakuacyjny → Uratuj dwie grupy poza murami → Powstrzymaj B-05 na zewnętrznej arenie.

Wybór i skutek: Rozbij jego znak władzy lub oddaj go pod opiekę świadków. Obie drogi kończą obowiązek ślepego posłuszeństwa.

Nagroda jednorazowa: 440 XP; 150 monet; K-11 Zapis ewakuacji III; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M15.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M16 · Cztery długi

Poziom 14 • główne • Zleca: rada delegatów • Wymaga: M15.

Sytuacja: Nie wystarczy oskarżyć Veyra. Każda kultura musi zmienić własną instytucję, która pozwoliła na krzywdę.

Przebieg: Przedstaw trzy zapisy ewakuacji → Ustal zobowiązanie każdej krainy → Spisz prawo lokalnego odłączenia.

Wybór i skutek: Wybierz priorytet: świadkowie, zapasy lub kontrola rozkazów. Wszystkie trzy punkty trafiają do porozumienia; priorytet zmienia sceny wdrożenia.

Nagroda jednorazowa: 460 XP; 160 monet; K-12 Projekt Paktu; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M16.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M17 · Port bez rozkazów

Poziom 15 • główne • Zleca: Nima • Wymaga: M16.

Sytuacja: Kiedy wspólna sieć zawodzi, ludzie muszą wiedzieć, co zrobią sami.

Przebieg: Dopłyń na wyspę IV → Przygotuj trzy dobrowolne zespoły ratunkowe → Przećwicz ewakuację bez centralnego sygnału.

Wybór i skutek: Wybierz lidera konwoju spośród wysłuchanych postaci; wynik zależy od przygotowanych instrukcji, nie rasy lidera.

Nagroda jednorazowa: 480 XP; 170 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M17.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M18 · Zgaszona latarnia

Poziom 16 • główne • Zleca: Eko-0 • Wymaga: M17.

Sytuacja: Latarnik odcina połączenia, aby odizolować miasta. Zniszczenie całej stacji zostawiłoby port bez ochrony.

Przebieg: Uruchom oświetlenie awaryjne → Rozdziel dwa obwody sterujące → Pokonaj B-06 i zachowaj lokalny prąd.

Wybór i skutek: Zachowaj moduł ratunkowy kosztem dłuższej walki albo zbuduj ręczny bypass przed starciem; obie drogi ratują port.

Nagroda jednorazowa: 500 XP; 180 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M18.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M19 · Listy, których nie dostarczono

Poziom 17 • główne • Zleca: Liga Szlaków • Wymaga: M18.

Sytuacja: Po raz pierwszy wiadomości nie można przesłać energią. Gracz ponownie odczuwa odległość między krainami. W archiwum wyspy Nima odnajduje aktualny adres matki, która przeżyła konwój i została w odciętej osadzie. Zamiast domykać ich relację za nie, bohater pomaga wysłać zaproszenie do spotkania.

Przebieg: Odwiedź wyspę V → Rozwieś trzy fizyczne sygnały → Dostarcz wiadomość do dwóch delegatów.

Wybór i skutek: Wybierz kolejność doręczeń; drugi odbiorca nie otrzymuje kary czasowej. Listy pozostają w kronice.

Nagroda jednorazowa: 520 XP; 190 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M19.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M20 · Most dobrowolnych głosów

Poziom 18 • główne • Zleca: HEF-4 i Enso • Wymaga: M19.

Sytuacja: Nowa sieć działa gorzej w symulacji idealnej, lecz przeżywa utratę jednego centrum.

Przebieg: Ustaw cztery niezależne przekaźniki → Sprawdź prawo odłączenia każdego z nich → Uzyskaj potwierdzenie wszystkich delegatów.

Wybór i skutek: Nadaj pierwszą wiadomość mieszkańcom lub ekipom ratowniczym; obie grupy dostają komplet instrukcji.

Nagroda jednorazowa: 540 XP; 200 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M20.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M21 · Ogród możliwych zwycięstw

Poziom 18 • główne • Zleca: Sora • Wymaga: M20.

Sytuacja: Architekt pokazuje świat bez głodu, konfliktu i bólu — każdy obraz usuwa jednak czyjąś możliwość odmowy.

Przebieg: Przejdź trzy sale propozycji Veyra → Wskaż koszt każdej wizji → Pokonaj B-07 bez wyłączania wyjść.

Wybór i skutek: Uznaj osiągnięcia dawnego Chóru albo odrzuć jego narrację. Decyzja zmienia finałowy dialog, nie trudność bossa.

Nagroda jednorazowa: 560 XP; 210 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M21.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M22 · Przed ostatnim rejsem

Poziom 19 • główne • Zleca: czterej przewodnicy • Wymaga: M21.

Sytuacja: To świadoma chwila na powrót do domu, nie pułapka zamykająca świat.

Przebieg: Wybierz plan końcowej sieci → Sprawdź gotowość czterech portów → Porozmawiaj z każdą osobą, której historię poznałeś.

Wybór i skutek: Dziennik wyświetla dostępne epilogi i brakujące opcjonalne rozmowy; wejście wymaga osobnego potwierdzenia.

Nagroda jednorazowa: 580 XP; 220 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M22.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M23 · Wyspa Ostatniego Tonu

Poziom 20 • główne • Zleca: Nima • Wymaga: M22 i poziom 20.

Sytuacja: Veyr pozwala wejść, bo wciąż wierzy, że bohater ostatecznie wybierze jego rozwiązanie.

Przebieg: Dopłyń na wyspę VI → Zabezpiecz trzy kotwice ewakuacji → Otwórz Jądro czterema otrzymanymi głosami.

Wybór i skutek: Odeślij cywilnych delegatów lub pozostaw ich za osłoną. Żadna opcja nie prowadzi do losowej śmierci ważnego NPC.

Nagroda jednorazowa: 600 XP; 230 monet; —; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M23.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## M24 · Wspólny oddech

Poziom 20 • główne • Zleca: Veyr / cztery głosy • Wymaga: M23.

Sytuacja: Ostatni przeciwnik jest systemem, którego ochrona i przemoc korzystają z tych samych przewodów.

Przebieg: Przerwij trzy kanały Jednego Tonu → Pokonaj B-08 i podtrzymaj ochronę miast → Zatwierdź rozproszony Chór lub Pakt, ewentualnie Cichego Strażnika.

Wybór i skutek: Finał opiera się na przygotowanych procedurach; ocalenie świata nie wymaga poświęcenia jednej rasy. Wybór epilogu zapisuje się raz po podsumowaniu.

Nagroda jednorazowa: 640 XP; 250 monet; J-12 Pamiątka Czterech Głosów; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: M24.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

---

# 08. Historie mieszkańców — 24 zadania poboczne

Wątki poboczne nie są listą obowiązkowych prac. Każdy ma własny konflikt i zamknięcie. Przedmioty fabularne mają gwarantowane pozyskanie, a przeciwnicy pojawiają się wyłącznie w zewnętrznych strefach dopiero po osobnym wdrożeniu spawnów. Wariant bez walki daje tę samą nagrodę zadania; XP z ewentualnej walki jest dodatkiem, nie warunkiem.

## Verdantia — codzienne stawki

## S-V01 · List z drugiego brzegu

Poziom 4 • poboczne • Zleca: Nela • Wymaga: O-V06 lub M01.

Sytuacja: Skrzynia po zaginionym właścicielu jest nadal regularnie opłacana.

Przebieg: Odczytaj adres z pozwoleniem nadawcy → Odnajdź odbiorcę w przystani → Przynieś odpowiedź do depozytu.

Wybór i skutek: Zaproponuj spotkanie albo wymianę listów; nie wymuszaj pojednania rodziny.

Nagroda jednorazowa: 220 XP; 65 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-V01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-V02 · Sad, który oddycha

Poziom 6 • poboczne • Zleca: sadowniczka Ela — nowa • Wymaga: M04.

Sytuacja: Sad marnieje, choć energia płynie obficiej niż dawniej.

Przebieg: Sprawdź trzy punkty gleby → Udrożnij kanał poza osadą → Zasadź dwie gwarantowane sadzonki.

Wybór i skutek: Ogranicz pobór energii albo zmień sposób nawadniania; krajobraz dostaje inny detal.

Nagroda jednorazowa: 260 XP; 75 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-V02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-V03 · Miód bez dymu

Poziom 8 • poboczne • Zleca: Mio • Wymaga: M06.

Sytuacja: Nadmierny połów bursztynowego miodu zagraża zapylaniu.

Przebieg: Zlokalizuj dwa zewnętrzne gniazda → Użyj osłony zapachu → Odbierz próbkę pozostawioną przez opiekuna uli.

Wybór i skutek: Podpisz limit zbioru lub umowę hodowli; nie trzeba zabijać Bursztynowych Os.

Nagroda jednorazowa: 300 XP; 85 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-V03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-V04 · Ciężar kamiennego poroża

Poziom 12 • poboczne • Zleca: Ren • Wymaga: M12.

Sytuacja: Karawana pomyliła szlak godowy ze stałą drogą.

Przebieg: Obserwuj trasę Skalnego Jelenia → Zdejmij dwie pułapki → Przeprowadź kupców alternatywną ścieżką.

Wybór i skutek: Przenieś drogowskaz lub ogrodzenie; jeleń pozostaje żywy, chyba że gracz sam rozpocznie walkę.

Nagroda jednorazowa: 360 XP; 100 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-V04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-V05 · Domy na starej mapie

Poziom 14 • poboczne • Zleca: Oren • Wymaga: M13.

Sytuacja: Dwie osady płacą za tę samą przeprawę, bo mapy nigdy nie uzgodniono.

Przebieg: Porównaj trzy księgi własności → Odszukaj dawny znak mostu → Zaproponuj wspólną ochronę kanałów.

Wybór i skutek: Wybierz wspólny fundusz lub naprzemienną służbę; obie osady zachowują dostęp do drogi.

Nagroda jednorazowa: 420 XP; 120 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-V05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-V06 · Nocne imiona lasu

Poziom 16 • poboczne • Zleca: Lina • Wymaga: M16.

Sytuacja: Pieśń śpiewana w gospodzie okazuje się listą osób, a nie nazw drzew.

Przebieg: Odnajdź trzy tabliczki w zewnętrznych ruinach → Zapisz głosy puchaczy bez zbliżania się do gniazd → Przygotuj wieczór wspomnień.

Wybór i skutek: Publiczne odczytanie wymaga zgód rodzin; brak zgody daje zamkniętą kronikę, nie utratę zadania.

Nagroda jednorazowa: 460 XP; 140 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-V06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## Aetheria — codzienne stawki

## S-A01 · Pożyczona pamięć

Poziom 4 • poboczne • Zleca: Mei • Wymaga: M01.

Sytuacja: Jedna czytelniczka boi się utraty ostatniego śladu po ojcu.

Przebieg: Znajdź trzy książki wypożyczone przed Ciszą → Porozmawiaj z ich czytelnikami → Uzgodnij nowy termin zwrotu.

Wybór i skutek: Oddaj oryginał czytelniczce i stwórz kopię albo zachowaj go w bibliotece za jej zgodą.

Nagroda jednorazowa: 220 XP; 65 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-A01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-A02 · Źródło dla sąsiada

Poziom 6 • poboczne • Zleca: Ishin • Wymaga: M04.

Sytuacja: Dwa domy oskarżają się o zabieranie wody podczas rytuału.

Przebieg: Zmierz przepływ w dwóch ogrodach → Otwórz boczną zastawkę → Dostarcz wspólny plan opiekunom.

Wybór i skutek: Ustal naprzemienny rytm albo przebudowę zbiornika; nie rozstrzygaj winy bez pomiarów.

Nagroda jednorazowa: 260 XP; 75 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-A02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-A03 · Światło bez świadków

Poziom 8 • poboczne • Zleca: Enso • Wymaga: M06.

Sytuacja: Pielgrzymi gubią drogę, bo rytualne lampy ustawiono dla uroczystości, nie podróżnych.

Przebieg: Odszukaj trzy wygasłe lampy na zewnętrznej trasie → Wyczyść lustra → Oznacz bezpieczny powrót.

Wybór i skutek: Zachowaj jeden lampion jako pamiątkę lub zostaw wszystkie na szlaku; nagroda statystyczna identyczna.

Nagroda jednorazowa: 300 XP; 85 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-A03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-A04 · Prawo do ciszy

Poziom 12 • poboczne • Zleca: archiwistka Nari — nowa • Wymaga: M12.

Sytuacja: Prawdziwe świadectwo ujawniłoby cudzą prywatną historię.

Przebieg: Uzyskaj zgodę dwóch świadków → Zredaguj wrażliwe dane → Przekaż zapieczętowaną kopię radzie.

Wybór i skutek: Wybierz anonimizację lub odroczenie publikacji; oba zabezpieczają dowód dla potrzeb śledztwa.

Nagroda jednorazowa: 360 XP; 100 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-A04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-A05 · Marionetka bez nici

Poziom 14 • poboczne • Zleca: Sora • Wymaga: M13.

Sytuacja: Ożywiony strażnik wykonuje dawno cofnięte polecenie.

Przebieg: Odnajdź źródło sygnału poza miastem → Odłącz trzy kotwice rytuału → Uspokój Marionetkę Rytuału.

Wybór i skutek: Wyłącz go na stałe albo pozostaw w muzeum bez broni; nie otrzymuje się większej nagrody za zniszczenie.

Nagroda jednorazowa: 420 XP; 120 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-A05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-A06 · List do kogoś, kto zapomniał

Poziom 16 • poboczne • Zleca: Mei • Wymaga: M16.

Sytuacja: Starszy opiekun nie pamięta już czynu, za który mieszkańcy chcą mu podziękować.

Przebieg: Zbierz trzy dobrowolne wspomnienia → Przygotuj wystawę bez testu pamięci → Zaproś adresata.

Wybór i skutek: Zorganizuj prywatne spotkanie albo cichą dedykację; nie podważaj godności rozmówcy.

Nagroda jednorazowa: 460 XP; 140 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-A06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## Nexus-9 — codzienne stawki

## S-N01 · Numer nie jest imieniem

Poziom 4 • poboczne • Zleca: MIRA-2 • Wymaga: M01.

Sytuacja: Magazyn rozpoznaje ciała jednostek, ale nie uwzględnia ich zmian tożsamości.

Przebieg: Zidentyfikuj trzy paczki źle przypisanych części → Zapytaj odbiorców o nazwę własną → Popraw etykiety.

Wybór i skutek: Użyj imienia lub aliasu podanego przez właściciela; system nie wymusza numeru seryjnego.

Nagroda jednorazowa: 220 XP; 65 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-N01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-N02 · Dron, który wracał

Poziom 6 • poboczne • Zleca: AXON • Wymaga: M04.

Sytuacja: Dron zużywa resztę energii, próbując wrócić pod nieistniejący adres.

Przebieg: Obserwuj trasę zewnętrznego drona → Odnajdź uszkodzony znacznik domu → Przywróć trasę bez kasowania pamięci.

Wybór i skutek: Zaproponuj nową służbę albo prawo do odpoczynku; stan drona pojawia się w epilogu.

Nagroda jednorazowa: 260 XP; 75 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-N02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-N03 · Woda w maszynowni

Poziom 8 • poboczne • Zleca: HEF-4 • Wymaga: M06.

Sytuacja: Czujnik zgłasza idealne parametry, podczas gdy warsztat zalewa woda.

Przebieg: Sprawdź trzy fizyczne zawory → Zabezpiecz skrzynie poza strefą zalania → Napraw czujnik.

Wybór i skutek: Naucz mieszkańców kontroli ręcznej albo utwórz niezależny drugi pomiar; oba warianty ujawniają błąd.

Nagroda jednorazowa: 300 XP; 85 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-N03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-N04 · Prawo do wyłączenia

Poziom 12 • poboczne • Zleca: Eko-0 • Wymaga: M12.

Sytuacja: Jednostka nie potrafi odpocząć, bo każdy odpoczynek uznawany jest za utratę wydajności.

Przebieg: Zbierz dwie dobrowolne zgody serwisowe → Znajdź wolny moduł zasilania → Zamontuj prywatny przełącznik.

Wybór i skutek: Zachowaj anonimowość zgłaszającego lub poprzyj publiczną petycję za jego zgodą.

Nagroda jednorazowa: 360 XP; 100 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-N04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-N05 · Sąd nad błędnym logiem

Poziom 14 • poboczne • Zleca: LYRA-7 • Wymaga: M13.

Sytuacja: Jednostka serwisowa otrzymała winę za awarię narzuconą z centrali.

Przebieg: Odtwórz zapis z dwóch kopii → Wykonaj test z kontrolowanym błędem → Przekaż raport radzie.

Wybór i skutek: Zażądaj rehabilitacji albo jawnego audytu całej procedury; niewinna jednostka zostaje oczyszczona w obu wariantach.

Nagroda jednorazowa: 420 XP; 120 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-N05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-N06 · Ptaki z cudzą pamięcią

Poziom 16 • poboczne • Zleca: MIRA-2 • Wymaga: M16.

Sytuacja: Kruki Danych zbierają niezabezpieczone osobiste zapisy.

Przebieg: Zbierz trzy zgubione nośniki na zewnętrznej trasie → Pozwól właścicielom zdecydować o odczycie → Zwróć nośniki.

Wybór i skutek: Zniszcz nieodebrane kopie lub przechowaj je zapieczętowane; brak prawa do handlu prywatnymi danymi.

Nagroda jednorazowa: 460 XP; 140 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-N06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## Pyra — codzienne stawki

## S-P01 · Wstęga dla żyjącego

Poziom 4 • poboczne • Zleca: Yumi • Wymaga: M01.

Sytuacja: Rodzina uznała ratownika za zmarłego, bo nie wrócił do klanu.

Przebieg: Odnajdź adresata w porcie → Dostarcz wstęgę bez wpisu na mur poległych → Przynieś odpowiedź.

Wybór i skutek: Uszanuj jego nowe życie lub przekaż zaproszenie do rozmowy; nie odsyłaj go przymusem.

Nagroda jednorazowa: 220 XP; 65 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-P01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-P02 · Kowadło po mistrzu

Poziom 6 • poboczne • Zleca: Goro • Wymaga: M04.

Sytuacja: Spadek po kowalu otrzymał członek rodu, a nie osoba, która zna rzemiosło.

Przebieg: Sprawdź warsztat uczennicy → Dostarcz dwie gwarantowane części → Wykonaj wspólną próbę narzędzia.

Wybór i skutek: Zaproponuj wspólny warsztat lub wykup części z funduszu klanu; uczennica zachowuje dostęp do pracy.

Nagroda jednorazowa: 260 XP; 75 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-P02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-P03 · Salamandra przy wodopoju

Poziom 8 • poboczne • Zleca: Rokan • Wymaga: M06.

Sytuacja: Zwierzęta zajęły jedyny wodopój na zewnętrznym trakcie.

Przebieg: Oznacz bezpieczny objazd poza murami → Ochłódź trzy kamienie → Przenieś karmnik poza drogę.

Wybór i skutek: Odnowienie drugiego wodopoju daje rozwiązanie bez walki; bezpośrednia walka nie przynosi dodatkowej nagrody zadania.

Nagroda jednorazowa: 300 XP; 85 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-P03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-P04 · Honor przerwanego pojedynku

Poziom 12 • poboczne • Zleca: Kaena • Wymaga: M12.

Sytuacja: Kontuzjowany wojownik chce kontynuować walkę, bo boi się utraty imienia.

Przebieg: Wysłuchaj dwóch uczestników → Porównaj świadectwo medyka → Ustal publiczne zasady przerwania próby.

Wybór i skutek: Ogłoś remis lub przełóż próbę; nie premiuj samozniszczenia statystyką honoru.

Nagroda jednorazowa: 360 XP; 100 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-P04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-P05 · Golem starego traktu

Poziom 14 • poboczne • Zleca: Goro • Wymaga: M13.

Sytuacja: Golem Ruin chroni dawny magazyn, którego zawartość już dawno przeniesiono.

Przebieg: Sprawdź trzy runy ostrzegawcze → Odwróć zasilanie z pustej wieży → Przeprowadź karawanę po oczyszczeniu drogi.

Wybór i skutek: Wyłącz strażnika lub wyznacz nową trasę; obie drogi są pełnoprawnym ukończeniem.

Nagroda jednorazowa: 420 XP; 120 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-P05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## S-P06 · Imiona pod żużlem

Poziom 16 • poboczne • Zleca: Yumi • Wymaga: M16.

Sytuacja: Popiół zasłonił pamięć ludzi, którzy nie odnieśli sławnego zwycięstwa.

Przebieg: Odzyskaj trzy trwałe tabliczki z zewnętrznego stoku → Sprawdź je u rodzin → Przygotuj ceremonię ratowników.

Wybór i skutek: Dołącz imiona do muru lub utwórz osobny ogród pamięci; rodziny decydują o podpisach.

Nagroda jednorazowa: 460 XP; 140 monet; —; +30 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: S-P06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

---

# 09. Cztery historie osobiste — 12 zadań

Każdy łańcuch można ukończyć dowolną rasą. Kolejność między łańcuchami jest swobodna po odpowiednim etapie wspólnym. Nie są romansami ani systemem prezentów: zaufanie zdobywa się przez wysłuchanie, dotrzymanie uzgodnień i oddanie zainteresowanej osobie prawa do decyzji.

## C-A1 · Podpis Airy

Poziom 7 • osobiste • Zleca: Aira • Wymaga: M06.

Sytuacja: Aira naprawdę podpisała fałszywą mapę. Nie była jednak jej autorką.

Przebieg: Odczytaj starą mapę przy Airze → Porównaj podpis z datą ewakuacji → Zdobądź zgodę na rozmowę z ocalałą.

Wybór i skutek: Nie obiecuj oczyszczenia z każdej winy. Wybierz wspólne wystąpienie albo przygotowanie pisemnego świadectwa.

Nagroda jednorazowa: 280 XP; 80 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-A1.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-A2 · Mapa, której nie można cofnąć

Poziom 12 • osobiste • Zleca: Aira • Wymaga: C-A1 i M12.

Sytuacja: Dowód niewiedzy nie usuwa skutków decyzji.

Przebieg: Przejdź dawną trasę poza miastem → Oznacz trzy ocalone domy → Wysłuchaj osoby, której nie ewakuowano.

Wybór i skutek: Nie wymagaj przebaczenia; zaproponuj program naprawy dróg uzgodniony z ocalałymi.

Nagroda jednorazowa: 380 XP; 110 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-A2.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-A3 · Nowy podpis

Poziom 17 • osobiste • Zleca: Aira • Wymaga: C-A2 i M18.

Sytuacja: Aira może podpisać mapę, która jawnie pokazuje dawne przemilczenie.

Przebieg: Pomóż przygotować publiczną korektę → Sprawdź działanie nowej trasy → Odbierz odpowiedź mieszkańców.

Wybór i skutek: Zapisz jej słowa albo pozostaw scenę bez przemowy; flaga zgody Airy otwiera opcję Cichego Strażnika.

Nagroda jednorazowa: 480 XP; 150 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-A3.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-S1 · Brakujące imię

Poziom 7 • osobiste • Zleca: Sora • Wymaga: M06.

Sytuacja: Sora usunęła imię własnej nauczycielki, żeby nie ujawnić ocalałych świadków.

Przebieg: Porównaj zapamiętany rytuał z tablicą → Zapytaj Sorę o brak → Zabezpiecz jej prywatny list.

Wybór i skutek: Chroń adresy żyjących, ale zachowaj sam fakt cenzury.

Nagroda jednorazowa: 280 XP; 80 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-S1.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-S2 · Kto może opowiedzieć

Poziom 12 • osobiste • Zleca: Sora • Wymaga: C-S1 i M12.

Sytuacja: Świadkowie zgadzają się co do zdarzenia, różnią co do prawa publikacji.

Przebieg: Odwiedź dwoje świadków → Zbierz osobne zakresy zgody → Zredaguj dwie wersje świadectwa.

Wybór i skutek: Pozwól zachować oba stanowiska; nie sprowadzaj rozmowy do testu perswazji.

Nagroda jednorazowa: 380 XP; 110 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-S2.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-S3 · Kronika z pustym miejscem

Poziom 17 • osobiste • Zleca: Sora • Wymaga: C-S2 i M18.

Sytuacja: Pełna pamięć nie musi oznaczać pełnej publiczności.

Przebieg: Przywróć stronę z objaśnieniem braków → Przygotuj zasady dostępu → Poproś Sorę o własny podpis.

Wybór i skutek: Archiwum może zawierać jawnie oznaczone zamknięte świadectwa. Flaga zgody Sory nie wymaga zdradzenia sekretów.

Nagroda jednorazowa: 480 XP; 150 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-S3.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-L1 · Rozkaz w pamięci LYRY

Poziom 7 • osobiste • Zleca: LYRA-7 • Wymaga: M06.

Sytuacja: Jej pamięć zawiera wykonanie odmowy, choć system uważa odmowę za niemożliwą.

Przebieg: Zabezpiecz log offline → Porównaj podpisy rozkazów → Odrzuć automatyczne kasowanie duplikatu.

Wybór i skutek: Zaproponuj audyt z prawem przerwania; bez wymuszonego dostępu do wspomnień.

Nagroda jednorazowa: 280 XP; 80 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-L1.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-L2 · Jednostka kontrolna

Poziom 12 • osobiste • Zleca: LYRA-7 • Wymaga: C-L1 i M12.

Sytuacja: LYRA nie wykonała okrutnego rozkazu, lecz jej późniejszy raport pomógł go ukryć.

Przebieg: Odtwórz symulację bez osób żywych → Znajdź ukryty priorytet → Ustal zakres odpowiedzialności.

Wybór i skutek: Oddziel odpowiedzialność za czyn od odpowiedzialności za zatajenie.

Nagroda jednorazowa: 380 XP; 110 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-L2.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-L3 · Prawo do błędnego głosu

Poziom 17 • osobiste • Zleca: LYRA-7 • Wymaga: C-L2 i M18.

Sytuacja: Nowa procedura ma sens tylko wtedy, gdy dopuszcza niewygodną odpowiedź.

Przebieg: Sprawdź odłączanie nowej sieci → Pozwól jednostce odmówić testu → Zapisz odmowę jako prawidłowy wynik.

Wybór i skutek: Zakończ próbę bez nacisku. Flaga zgody LYRY pochodzi z dobrowolnej decyzji po zakończeniu audytu.

Nagroda jednorazowa: 480 XP; 150 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-L3.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-K1 · Przysięga Kaeny

Poziom 7 • osobiste • Zleca: Kaena • Wymaga: M06.

Sytuacja: Tradycja, która uczyła ją odwagi, była także narzędziem wykluczenia.

Przebieg: Przeczytaj pełną przysięgę → Znajdź usunięty wers → Zapytaj o zakaz ratowania dezerterów.

Wybór i skutek: Nie żądaj porzucenia całej tradycji; pokaż różnicę między wartością a krzywdzącym przepisem.

Nagroda jednorazowa: 280 XP; 80 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-K1.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-K2 · Ci, którzy zawrócili

Poziom 12 • osobiste • Zleca: Kaena • Wymaga: C-K1 i M12.

Sytuacja: Dezerterzy naprawdę złamali rozkaz, aby ocalić ludzi.

Przebieg: Przejdź szlak dawnych ratowników → Odszukaj dwie skrzynie pomocy → Wysłuchaj potomków obu klanów.

Wybór i skutek: Przyznaj złożoność zdarzenia bez zrównania ratunku z przemocą.

Nagroda jednorazowa: 380 XP; 110 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-K2.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## C-K3 · Przysięga dla jutra

Poziom 17 • osobiste • Zleca: Kaena • Wymaga: C-K2 i M18.

Sytuacja: Kaena nie składa przysięgi bohaterowi, lecz zasadzie chroniącej mieszkańców.

Przebieg: Uzgodnij nowe brzmienie z mieszkańcami → Przećwicz przerwanie błędnego rozkazu → Złóż podpis pod prawem odmowy.

Wybór i skutek: Wybierz udział w ceremonii lub ciche poparcie; oba dają flagę jej dobrowolnej zgody.

Nagroda jednorazowa: 480 XP; 150 monet; —; +35 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: C-K3.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

---

# 10. Zawody, kontrakty i cele po finale

## P01 · Uczeń bez własnej kuźni

Poziom 4 • rzemiosło • Zleca: lokalny kowal • Wymaga: własne O-06.

Sytuacja: Rzemieślnik uczy najpierw odróżniać cudzy sprzęt od materiału szkoleniowego.

Przebieg: Zbierz zestaw szkoleniowy z warsztatu → Wykonaj T-01 → Oddaj tylko egzemplarz oznaczony do próby.

Wybór i skutek: Egzamin bez opłaty; narzędzia pożyczone można odzyskać u mistrza.

Nagroda jednorazowa: 180 XP; 50 monet; T-01 Młotek ucznia; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: P01.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## P02 · Część zamiast odpadu

Poziom 7 • rzemiosło • Zleca: HEF-4 • Wymaga: P01 i M06.

Sytuacja: Naprawa wymaga rozpoznania części, której nie należy przetapiać.

Przebieg: Rozłóż wyłącznie wrak szkoleniowy → Oczyść dwa gwarantowane podzespoły → Wykonaj R-01.

Wybór i skutek: Nigdy nie zużywaj broni założonej przez gracza ani klucza zadania.

Nagroda jednorazowa: 260 XP; 70 monet; R-01 Zestaw naprawczy; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: P02.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## P03 · Nie wszystko jest ziołem

Poziom 8 • rzemiosło • Zleca: lokalny zielarz — nowy • Wymaga: P01 i M06.

Sytuacja: Składnik leczniczy może być również siedliskiem lokalnych istot.

Przebieg: Oznacz trzy rośliny poza miastem → Zbierz tylko dozwolone próbki → Wykonaj miksturę szkoleniową.

Wybór i skutek: Wybór metody zbioru zmienia opis receptury, nie moc mikstury.

Nagroda jednorazowa: 280 XP; 75 monet; U-02 Napar oddechu; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: P03.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## P04 · Czeladnik pod presją

Poziom 10 • rzemiosło • Zleca: lokalny kowal • Wymaga: P02 i poziom 10.

Sytuacja: Klient prosi o skrócenie procesu kontroli, żeby nadrobić opóźnienie.

Przebieg: Napraw sprzęt konwoju na stanowisku próbnym → Sprawdź dwie tolerancje → Oddaj gotowy komplet.

Wybór i skutek: Odmów pominięcia sprawdzenia i znajdź zapasowy transport; nagroda nie zależy od czasu rzeczywistego.

Nagroda jednorazowa: 340 XP; 90 monet; awans rzemiosła po spełnieniu progu praktyki; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: P04.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## P05 · Receptura wspólna

Poziom 14 • rzemiosło • Zleca: Enso i Goro • Wymaga: P04 i M16.

Sytuacja: Wspólna wiedza nie musi odbierać rzemieślnikom autorstwa.

Przebieg: Porównaj dwa sposoby hartowania → Zamień rzadki materiał na lokalny odpowiednik → Wykonaj próbkę bez premii bojowej.

Wybór i skutek: Zapisz obu autorów receptury; nie sprzedawaj cudzego projektu jako własnego.

Nagroda jednorazowa: 420 XP; 120 monet; warianty wyglądu pancerza; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: P05.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

## P06 · Mistrz, który potrafi nauczyć

Poziom 18 • rzemiosło • Zleca: rada warsztatów • Wymaga: P05 i M20.

Sytuacja: Mistrzostwo kończy się umiejętnością przekazania wiedzy.

Przebieg: Przygotuj instrukcję dostępnej receptury → Naucz nową osobę trzech etapów → Oddaj ocenę pracy uczniowi.

Wybór i skutek: Ranga Mistrza wymaga również praktyki 600; zadanie można zakończyć fabularnie wcześniej i odebrać tytuł później.

Nagroda jednorazowa: 540 XP; 160 monet; T-08 Pieczęć mistrza; +25 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: P06.done.

Ponowienie / porażka: Powrót do ostatniego etapu; utrata walki nie usuwa dowodów ani przedmiotów zadania.

W powyższych zadaniach efekt zużycia materiału następuje dopiero po potwierdzeniu receptury. Nie wymagamy losowego dropu, aby przystąpić do egzaminu. Zlecenia przyznają XP tylko raz, więc nie są furtką do nieskończonej wymiany darmowych surowców na doświadczenie.

## D01 · Patrol oznaczeń

Poziom 4 • powtarzalne • Zleca: Liga Szlaków • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Sprawdź trzy zewnętrzne drogowskazy → Napraw jeden z gotowym zestawem.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 60 XP; 20 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D01.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

## D02 · Obserwacja gniazda

Poziom 6 • powtarzalne • Zleca: Ren / Ishin / AXON / Rokan • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Zaobserwuj dwa punkty bez wejścia w promień agresji → Oddaj raport.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 80 XP; 25 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D02.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

## D03 · Dostawa dla warsztatu

Poziom 8 • powtarzalne • Zleca: lokalny kowal • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Dostarcz dwie wybrane pozycje z listy miejscowych materiałów → Potwierdź ich zużycie.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 100 XP; 30 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D03.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

## D04 · Archiwum w terenie

Poziom 10 • powtarzalne • Zleca: Kolegium Źródeł • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Zrób trzy odpisy znaków poza miastem → Porównaj je przy powrocie.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 120 XP; 35 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D04.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

## D05 · Próba ratunkowa

Poziom 12 • powtarzalne • Zleca: Liga Szlaków • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Przeprowadź dwie osoby po oznaczonej bezpiecznej trasie → Sprawdź punkt schronienia.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 140 XP; 40 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D05.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

## D06 · Awaryjne zasilanie

Poziom 14 • powtarzalne • Zleca: Wolne Jednostki • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Sprawdź trzy obwody poza miastem → Zamontuj pożyczony bezpiecznik.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 160 XP; 45 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D06.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

## D07 · Szlak po burzy

Poziom 16 • powtarzalne • Zleca: Przymierze Popiołu • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Oczyść dwa przejścia bez materiałów losowych → Oznacz objazd.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 180 XP; 50 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D07.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

## D08 · Głos po finale

Poziom 20 • powtarzalne • Zleca: rada Paktu / lokalne węzły • Wymaga: własne O-06 i zalecany poziom; D08 po M24.

Sytuacja: Krótka praca utrzymuje połączenia między mieszkańcami po zakończeniu dużych wydarzeń.

Przebieg: Dostarcz dwa dobrowolne raporty → Odbierz odpowiedź społeczności.

Wybór i skutek: Gracz wybiera kontrakt i region. Brak kary za odrzucenie albo przerwę w grze.

Nagroda za rozliczenie kontraktu: 0 XP; 60 monet; —; +5 reputacji u zleceniodawcy/frakcji rozdziału. Flaga: D08.done.

Ponowienie / porażka: Przerwanie zwraca pożyczone klucze do tablicy. Nagroda tylko po komplecie celów i nigdy za samo przyjęcie.

Ograniczenie farmienia — propozycja: pierwszy kontrakt danego ID w rozdziale daje pełne XP, kolejne 25% XP; po poziomie 20 kontrakty nie dają XP. Maksymalnie trzy nagrody reputacji z kontraktów na każdy ukończony akt. Monety pozostają dostępne bez licznika logowania. Zamówienia materiałowe nie wypłacają mniej niż suma cen skupu oddawanych rzeczy + 10 monet; przedstawione kwoty to minimum, korygowane przy przyjęciu zlecenia. Materiał zadania nie może jednocześnie pozostać w plecaku i zostać policzony jako dostarczony.

## Cele długoterminowe bez podnoszenia limitu

Odbuduj sześć latarni wysp, zbierz 40 wpisów obserwacyjnych bestiariusza, ukończ cztery historie osobiste, odsłoń 16 opisów miast, poznaj trzy style rzemiosła, przygotuj wystawę świadków i przejdź osiem prób bossów. Próby po finale używają pamięci zdarzeń, nie wskrzeszają fabularnie zabitych postaci. Nagrody: tytuły, kronika, wygląd broni i meble osobistego pokoju w przyszłym etapie. Nie ma nieskończonego przyrostu statystyk ani obowiązku wykonywania zadań codziennie.

---

# 11. Wyprawy, lochy i ośmiu bossów

Czterdziestu zwykłych przeciwników zachowuje liczby z bestiariusza właściciela. Ośmiu bossów poniżej to osobny nowy projekt, nie część kanonicznej czterdziestki. Wszystkie wartości dotyczą trybu solo. Nagroda XP i złota za bossa wynosi 0 poza nagrodą przypisanego zadania; nie wypłacamy ponownie nagrody przez odrodzenie. Powtórka w trybie próby daje jedynie odznakę pierwszego ukończenia wariantu.

## B-01 · Zegarowy Opiekun

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 5 | 900 | 24 | 10 | 90 | 1.6 |

Miejsce: Wyspa I / Komora Mechanicznych Kotwic. Zadanie: M04. Mechanika: Trzy kotwice co 15 s otwierają lukę w tarczy na 10 s. Każdą można obsłużyć pojedynczo, więc solo nie wymaga jednoczesnego stania na płytach.

Ataki: Zamach 1,2 s: łuk 100° za 1,2 ATK. Fala co 8 s: pierścień rozszerzający się od środka, ostrzeżenie 1,5 s. Fazy: Przy 50% HP zegar zwalnia postać tylko wewnątrz zaznaczonych sektorów; dwa sektory zawsze wolne.

Bezpieczne ponowienie: Zostawienie wszystkich kotwic aktywnych nie resetuje walki; postać traci okazję do obrażeń, nie całą próbę. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## B-02 · Regent Białej Strony

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 7 | 1450 | 34 | 14 | 100 | 1.8 |

Miejsce: Aetheria / Archiwum zewnętrzne. Zadanie: M06. Mechanika: Dwa pulpity mają sprzeczne sygnatury. Odczyt właściwego opisu usuwa barierę; odpowiedź znajduje się w dzienniku, nie w pamięci gracza.

Ataki: Trzy linie atramentu po 1,3 s: 0,9 ATK każda; nałożenie linii wyłącza wcześniejszy znacznik, bez nieczytelnego stosu. Fazy: Przy 60% i 30% HP pojawia się echo zdania; wystarczy uruchomić jeden pulpit w dowolnej kolejności.

Bezpieczne ponowienie: Błędny pulpit wywołuje jedną oznaczoną falę 0,7 ATK; nie zabiera klucza i nie wymaga rozpoczęcia lochu od nowa. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## B-03 · Nadzorca Zerowy

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 10 | 2400 | 50 | 24 | 125 | 1.5 |

Miejsce: Nexus-9 / Stacja audytu. Zadanie: M11. Mechanika: Trzy linie zasilania ujawniają kierunek wiązki. Można odłączyć jedną i zostawić dwie; następna faza odzyskuje je stopniowo.

Ataki: Wiązka 1,5 ATK co 9 s, obrót poprzedzony 1,6 s śladem na ziemi; impuls 0,8 ATK w promieniu 130 j. Fazy: Poniżej 50% HP przesuwa się po obrzeżu; centralny bezpieczny korytarz nigdy nie jest jednocześnie ostrzeliwany.

Bezpieczne ponowienie: Wyłącznik zgody jest obiektem sceny odtwarzanym po porażce. Android nie ma obowiązku poświęcenia własnego rdzenia. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## B-04 · Serce Splątanych Korzeni

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 12 | 3200 | 62 | 30 | 80 | 2.0 |

Miejsce: Verdantia / Rozdzielnia rzeki poza miastem. Zadanie: M13. Mechanika: Otwarcie dwóch kanałów obniża pancerz o 12 na 12 s. Kanały są interakcjami dostępnymi każdej rasie, bez wymogu Adaptacji.

Ataki: Korzenie znaczą trzy koła 1,6 s przed trafieniem po 1,0 ATK; ruchoma fala 1,3 ATK pozostawia ścieżkę wyjścia. Fazy: Przy 40% HP jeden kanał blokuje rumowisko usuwane dwoma interakcjami; brak testu zadawania obrażeń w krótkim oknie.

Bezpieczne ponowienie: Przegapienie okna nie niszczy rzeki; kanały można otworzyć ponownie. Boss nie leczy się w nieskończoność. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## B-05 · Marszałek Pustej Przysięgi

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 14 | 4100 | 78 | 36 | 130 | 1.5 |

Miejsce: Pyra / Zewnętrzna arena ratowników. Zadanie: M15. Mechanika: Każda udaremniona szarża rozbija znak przysięgi; po trzech znakach przeciwnik traci osłonę.

Ataki: Szarża 1,8 ATK po 1,4 s ostrzeżeniu; cios szeroki 1,1 ATK z martwym polem za plecami. Fazy: Przy 50% HP arena dostaje dwa pasy ognia; zawsze pozostaje przejście szersze niż dwie sylwetki.

Bezpieczne ponowienie: Nie trzeba sprowadzać szarży na NPC. Obiekty celu są puste, a ratowani stoją poza częścią bojową. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## B-06 · Latarnik Zgaszonego Nieba

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 16 | 5200 | 94 | 42 | 140 | 1.7 |

Miejsce: Wyspa IV / Stacja portowa. Zadanie: M18. Mechanika: Dwie baterie rozdzielają zasilanie ratunkowe od uzbrojenia. Użycie bypassu skraca czas osłony, ale nie wymaga płatnych materiałów.

Ataki: Stożek ciemności 1,2 ATK co 7 s; pomiędzy stożkami 3 s na zmianę pozycji. Miny świetlne mają 2 s ostrzeżenia. Fazy: Przy 35% HP gaśnie centralna lampa, a trzy awaryjne nadal pokazują granice. Nie stosujemy rzeczywistego czarnego ekranu.

Bezpieczne ponowienie: Przegrana odtwarza baterie i cywilów, zachowując ukończone zadanie przygotowania portu. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## B-07 · Strażnik Jednego Głosu

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 18 | 6800 | 112 | 48 | 150 | 1.6 |

Miejsce: Ogród projekcji Chóru. Zadanie: M21. Mechanika: Trzy wizje podają korzyść i koszt. Aktywacja odpowiedzi otwiera kolejną część areny; rozwiązanie jest opisowe i nie ogranicza rasy.

Ataki: Kopia ataku postaci jest oznaczona kolorem i kształtem, zawsze ograniczona do 1,2 ATK bossa, bez kopiowania całego builda. Fazy: Przy 66% i 33% HP zmienia układ ścian; co najmniej dwa wyjścia pozostają czytelne, aby nie karać postaci bez doskoku.

Bezpieczne ponowienie: Wybór dialogu przed walką nie wzmacnia bossa. Nie blokuje się wyjścia po użyciu zapisu kontrolnego. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## B-08 · Veyr — Architekt Jedynego Tonu

| Poz. | HP | ATK | DEF | Ruch j./s | Atak co s |
| --- | --- | --- | --- | --- | --- |
| 20 | 9600 | 140 | 56 | 150 | 1.8 |

Miejsce: Wyspa VI / Jądro Chóru. Zadanie: M24. Mechanika: Faza 1 do 70%: przerwij trzy kanały. Faza 2 do 35%: przełączaj jedną z czterech kotwic. Faza 3: wybierz bezpieczną drogę dostarczenia prawa odmowy do centrum.

Ataki: Każdy duży atak zapowiedziany 1,5–2 s; impuls 1,4 ATK, wiązka 1,8 ATK, podstawowe uderzenie 1,0 ATK. Brak natychmiastowego zabicia. Fazy: Po ostatniej fazie walka zatrzymuje się przed wyborem epilogu. Veyr pokazuje koszt wyłączenia, a przygotowana sieć przejmuje ochronę miast.

Bezpieczne ponowienie: Porażka cofa do wejścia bieżącej fazy z pełnym HP/KI i odtworzonymi obiektami; nie usuwa zgód ani świadectw. Nagroda: wyłącznie rozliczenie zadania, bez dodatkowego łupu z ciała.

## Reguły lochów

Proponowane długości: pierwsze dwie wyprawy 12–18 minut, środkowe 20–30, finał do 40 z punktami zapisu. Zapis przy wejściu i po każdej zagadce. Telegrapy muszą działać bez dźwięku i rozróżniania czerwieni/zieleni. Skala siły bossa nie zależy od czasu grania ani wartości ekwipunku; ustawienie Dostępna Przygoda obniża obrażenia bossów o 25% i wydłuża ostrzeżenia o 0,5 s, bez zmiany nagrody. To nowa opcja do implementacji, nie obecna funkcja.

Żadna mechanika nie wymaga konkretnej umiejętności, tanka, uzdrowiciela ani jednoczesnych interakcji kilku osób. Osłona bossa ma wyjście przez obiekt sceny. Warianty kooperacyjne mogą skalować HP o +60% na dodatkowego gracza, ale wymagają osobnego testu sieciowego i nie należą do lokalnej wersji kampanii.

---

# 12. Zasady ekwipunku i liczenia statystyk

ŹRÓDŁO: obecna gra posiada jedną broń, jeden pancerz i cztery podstawowe typy przedmiotów. PROPOZYCJA rozszerzenia: broń główna, głowa, korpus, dłonie, nogi, stopy, amulet i jeden pierścień. Strój rasy zachowuje sylwetkę; na początku wyposażenie może zmieniać statystyki i ikonę bez podmiany całego modelu. Narzędzia nosi się w osobnej zakładce i nie sumuje ich jako broni.

W tabelach ATK, DEF, HP i KI oznaczają płaskie dodatki; kryt. pp to punkty procentowe, reg. to KI na sekundę. Wszystkie niewymienione premie wynoszą 0. Cena 0 oznacza brak sprzedaży u kupca, a nie darmowy nieograniczony zakup. Sprzedaż 0 oznacza brak przychodu. Ceny w monetach; stosy w sztukach. Wymagany poziom dotyczy użycia, nie podnoszenia. Rzadkość nie dodaje ukrytych statystyk.

Porządek obliczeń projektu: zaokrąglona baza rasowa na poziomie + płaskie dodatki ekwipunku i jego ulepszeń → pasywki i premie procentowe z drzewka w kolejności obecnego silnika → efekty czasowe → obrażenia max(1, ATK × mnożnik − DEF celu / 2). Nie dodajemy osobnej statystyki siły zaklęć. Broń wspiera obecny atak rasy, więc kostur nie zamienia ataku Legendy w pocisk. Potwierdzenie dokładnej kolejności mnożników wymaga testu na rzeczywistym KitPort przed wdrożeniem wieloslotowego ekwipunku.

Limit nowych dodatków z wyposażenia na poziomie 20: krytyk +6 pp, regeneracja KI +1/s, szybkość ruchu +0% — buty nie zmieniają decyzji właściciela o szybkości. Premie ponad limit są jawnie obcinane w podglądzie. Brak redukcji cooldownów na przedmiotach pierwszej kampanii. HP i KI nie odnawiają się przez zakładanie i zdejmowanie sprzętu; zachowywany jest procent zasobu z zaokrągleniem w dół, bez leczenia z pętli.

Nowy plecak: 24 stosy ogólne oraz 30 stosów materiałów po 99. Depozyt: 48 stosów ogólnych oraz 30 materiałowych. To propozycja zastępująca obecne 12 miejsc, wymaga osobnej migracji, nie jest częścią już działającego depozytu. Klucze i dowody trafiają do kroniki, nie zajmują plecaka, są niesprzedawalne i mają odtwarzalny stan. Przedmiot założony, zablokowany lub ulubiony wymaga zdjęcia blokady przed sprzedażą lub zużyciem.

## Ulepszanie

Istniejące Ostrze strażnika zachowuje swoje pojedyncze ulepszenie +4 ATK za 15 monet. Nowe bronie: maksymalnie +3; każdy stopień +2 ATK, opłaty kolejno 40/100/180, oprócz materiałów z receptury. Nowe pancerze: +1 DEF na stopień, maksymalnie +2, opłaty 30/80. Biżuteria bez ulepszeń. Sukces 100%, bez niszczenia i losowych statystyk; nie ma cofania ulepszeń dla odzyskania pełnego kosztu. Rozmontowanie zwraca 50% podstawowych materiałów w dół, bez monet i bez zwrotu katalizatora.

Zestawy rasowe mają wspólny budżet liczb i odmienne nazwy/wygląd. Nie przyznają premii za noszenie kompletu. Dzięki temu znalezienie jednej dobrej części nie karze gracza utratą bonusu zestawu. Broń sygnowana daną kulturą może być używana przez każdą rasę po spełnieniu poziomu; animacja nadal pochodzi z własnego kitu.

---

# 13. Katalog broni, pancerzy i biżuterii

## Przedmioty obecne — nie zmieniać ich po cichu

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| potion / Mikstura życia | 1 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 8 / 3 |
| tusk / Kieł dzika | 1 / materiał | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 5 |
| sword / Ostrze strażnika | 1 / broń | 8 / 0 | 0 / 0 | 0 / 0 | 40 / 18 |
| vest / Kamizelka podróżnika | 1 / korpus | 0 / 3 | 0 / 0 | 0 / 0 | 25 / 10 |

potion: Leczy 40% maks. HP; wspólne odnowienie mikstur życia 6 s. Nie leczy zmarłej postaci. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

tusk: Materiał bez statystyk bojowych. Stare zapasy pozostają ważne; nie wymaga ponownego pojawienia się dzików w mieście. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

sword: Istniejące ulepszenie jednorazowe +4 ATK za 15 monet; bazowe +8 bez ulepszenia. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

## 24 bronie regionalne — sześć etapów jakości

Ten sam numer tieru oznacza identyczną siłę i cenę. Nazwa jest wyborem kultury, nie blokadą rasową. Wszystkie mają stos 1; źródłem są sklepy i receptury odblokowane na odpowiednim etapie. Zwykłe T1, dobre T2/T3, rzadkie T4/T5, mistrzowskie T6. T1 można otrzymać raz z warsztatu; nie jest nieograniczonym darmowym towarem.

## Planetarni

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| W-V1 / Drewniane ostrze próby | 1 / broń | 4 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| W-V2 / Szabla rzeczna | 4 / broń | 10 / 0 | 0 / 0 | 0 / 0 | 120 / 30 |
| W-V3 / Ostrze ścieżek | 7 / broń | 15 / 0 | 0 / 0 | 0 / 0 | 260 / 65 |
| W-V4 / Miecz Zielonego Traktu | 10 / broń | 21 / 0 | 0 / 0 | 0 / 0 | 480 / 120 |
| W-V5 / Strażnik Rozlewisk | 14 / broń | 27 / 0 | 20 / 0 | 0 / 0 | 780 / 195 |
| W-V6 / Ostrze Czterech Korzeni | 18 / broń | 34 / 0 | 0 / 8 | 0 / 0 | 1200 / 300 |

## Mędrcy

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| W-A1 / Kostur ucznia | 1 / broń | 4 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| W-A2 / Berło źródła | 4 / broń | 10 / 0 | 0 / 0 | 0 / 0 | 120 / 30 |
| W-A3 / Laska jasnego atramentu | 7 / broń | 15 / 0 | 0 / 0 | 0 / 0 | 260 / 65 |
| W-A4 / Kostur Białego Archiwum | 10 / broń | 21 / 0 | 0 / 0 | 0 / 0 | 480 / 120 |
| W-A5 / Przewodnik Ciszy | 14 / broń | 27 / 0 | 20 / 0 | 0 / 0 | 780 / 195 |
| W-A6 / Kostur Otwartej Pamięci | 18 / broń | 34 / 0 | 0 / 8 | 0 / 0 | 1200 / 300 |

## Androidy

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| W-N1 / Emiter szkoleniowy | 1 / broń | 4 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| W-N2 / Karabinek patrolowy | 4 / broń | 10 / 0 | 0 / 0 | 0 / 0 | 120 / 30 |
| W-N3 / Emiter dwufazowy | 7 / broń | 15 / 0 | 0 / 0 | 0 / 0 | 260 / 65 |
| W-N4 / Moduł Precyzyjnego Impulsu | 10 / broń | 21 / 0 | 0 / 0 | 0 / 0 | 480 / 120 |
| W-N5 / Rozdzielacz Horyzontu | 14 / broń | 27 / 0 | 20 / 0 | 0 / 0 | 780 / 195 |
| W-N6 / Emiter Wolnego Rdzenia | 18 / broń | 34 / 0 | 0 / 8 | 0 / 0 | 1200 / 300 |

## Legendy

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| W-P1 / Tępe ostrze próby | 1 / broń | 4 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| W-P2 / Tasak żarowy | 4 / broń | 10 / 0 | 0 / 0 | 0 / 0 | 120 / 30 |
| W-P3 / Ostrze czarnej skały | 7 / broń | 15 / 0 | 0 / 0 | 0 / 0 | 260 / 65 |
| W-P4 / Miecz Płomiennego Traktu | 10 / broń | 21 / 0 | 0 / 0 | 0 / 0 | 480 / 120 |
| W-P5 / Klinga Przerwanej Przysięgi | 14 / broń | 27 / 0 | 20 / 0 | 0 / 0 | 780 / 195 |
| W-P6 / Ostrze Ocalonego Świtu | 18 / broń | 34 / 0 | 0 / 8 | 0 / 0 | 1200 / 300 |

## Osiem broni z własną historią

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| U-W01 / Nóż przewoźniczki | 6 / broń | 12 / 0 | 15 / 0 | 0 / 0 | 210 / 52 |
| U-W02 / Laska pustej paginy | 8 / broń | 15 / 0 | 0 / 10 | 0 / 0 | 320 / 80 |
| U-W03 / Emiter ręcznego sygnału | 10 / broń | 19 / 2 | 0 / 0 | 0 / 0 | 480 / 120 |
| U-W04 / Klinga powrotu | 10 / broń | 20 / 0 | 20 / 0 | 0 / 0 | 480 / 120 |
| U-W05 / Kotwica ratownika | 14 / broń | 25 / 3 | 20 / 0 | 0 / 0 | 780 / 195 |
| U-W06 / Rysik ostatniego świadka | 14 / broń | 24 / 0 | 0 / 15 | 1 / 0 | 780 / 195 |
| U-W07 / Ostrze odmowy | 18 / broń | 31 / 0 | 0 / 0 | 2 / 0 | 1200 / 300 |
| U-W08 / Latarnia w dłoni | 18 / broń | 29 / 2 | 20 / 10 | 0 / 0 | 1200 / 300 |

U-W01: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Pomoc w S-V01 i zakup u Mio..

U-W02: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Po S-A03 u Mei..

U-W03: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Po S-N03 u MIRA-2..

U-W04: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Po S-P03 u Yumi..

U-W05: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Liga po D05..

U-W06: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Kolegium po S-A04..

U-W07: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Sklep Ligi po M20..

U-W08: Alternatywa statystyczna, bez dodatkowego proca i bez zmiany mnożnika zdolności. Źródło: Sklep Ligi po M20..

## 30 części pancerza — pięć slotów × sześć tierów

Nazwy poniżej są neutralnym opisem. Lokalny wariant może być szatą, skórą, modułem albo płytą bez zmiany liczb. Każda część ma stos 1. Minimalny poziom i dostęp odpowiadają broniom T1–T6. Nie trzeba zbierać kompletu; elementy łączy się dowolnie.

## Głowa

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| A-H1 / Nakrycie ucznia | 1 / głowa | 0 / 1 | 0 / 0 | 0 / 0 | 0 / 0 |
| A-H2 / Nakrycie wędrowca | 4 / głowa | 0 / 1 | 3 / 0 | 0 / 0 | 30 / 7 |
| A-H3 / Nakrycie strażnika | 7 / głowa | 0 / 2 | 6 / 0 | 0 / 0 | 60 / 15 |
| A-H4 / Nakrycie łącznika | 10 / głowa | 0 / 3 | 9 / 0 | 0 / 0 | 100 / 25 |
| A-H5 / Nakrycie powiernika | 14 / głowa | 0 / 4 | 12 / 0 | 0 / 0 | 150 / 37 |
| A-H6 / Nakrycie Chóru | 18 / głowa | 0 / 4 | 15 / 0 | 0 / 0 | 220 / 55 |

## Korpus

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| A-C1 / Pancerz ucznia | 1 / korpus | 0 / 2 | 0 / 0 | 0 / 0 | 0 / 0 |
| A-C2 / Pancerz wędrowca | 4 / korpus | 0 / 4 | 6 / 0 | 0 / 0 | 60 / 15 |
| A-C3 / Pancerz strażnika | 7 / korpus | 0 / 5 | 12 / 0 | 0 / 0 | 120 / 30 |
| A-C4 / Pancerz łącznika | 10 / korpus | 0 / 6 | 18 / 0 | 0 / 0 | 200 / 50 |
| A-C5 / Pancerz powiernika | 14 / korpus | 0 / 7 | 24 / 0 | 0 / 0 | 300 / 75 |
| A-C6 / Pancerz Chóru | 18 / korpus | 0 / 8 | 30 / 0 | 0 / 0 | 480 / 120 |

## Dłonie

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| A-G1 / Rękawice ucznia | 1 / dłonie | 0 / 1 | 0 / 0 | 0 / 0 | 0 / 0 |
| A-G2 / Rękawice wędrowca | 4 / dłonie | 0 / 1 | 3 / 0 | 0 / 0 | 25 / 6 |
| A-G3 / Rękawice strażnika | 7 / dłonie | 0 / 2 | 6 / 0 | 0 / 0 | 50 / 12 |
| A-G4 / Rękawice łącznika | 10 / dłonie | 0 / 2 | 9 / 0 | 0 / 0 | 80 / 20 |
| A-G5 / Rękawice powiernika | 14 / dłonie | 0 / 3 | 12 / 0 | 0 / 0 | 120 / 30 |
| A-G6 / Rękawice Chóru | 18 / dłonie | 0 / 4 | 15 / 0 | 0 / 0 | 180 / 45 |

## Nogi

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| A-L1 / Osłony nóg ucznia | 1 / nogi | 0 / 1 | 0 / 0 | 0 / 0 | 0 / 0 |
| A-L2 / Osłony nóg wędrowca | 4 / nogi | 0 / 3 | 6 / 0 | 0 / 0 | 40 / 10 |
| A-L3 / Osłony nóg strażnika | 7 / nogi | 0 / 3 | 12 / 0 | 0 / 0 | 80 / 20 |
| A-L4 / Osłony nóg łącznika | 10 / nogi | 0 / 4 | 18 / 0 | 0 / 0 | 130 / 32 |
| A-L5 / Osłony nóg powiernika | 14 / nogi | 0 / 5 | 24 / 0 | 0 / 0 | 200 / 50 |
| A-L6 / Osłony nóg Chóru | 18 / nogi | 0 / 6 | 30 / 0 | 0 / 0 | 300 / 75 |

## Stopy

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| A-B1 / Buty ucznia | 1 / stopy | 0 / 1 | 0 / 0 | 0 / 0 | 0 / 0 |
| A-B2 / Buty wędrowca | 4 / stopy | 0 / 1 | 3 / 0 | 0 / 0 | 25 / 6 |
| A-B3 / Buty strażnika | 7 / stopy | 0 / 2 | 6 / 0 | 0 / 0 | 50 / 12 |
| A-B4 / Buty łącznika | 10 / stopy | 0 / 3 | 9 / 0 | 0 / 0 | 80 / 20 |
| A-B5 / Buty powiernika | 14 / stopy | 0 / 3 | 12 / 0 | 0 / 0 | 120 / 30 |
| A-B6 / Buty Chóru | 18 / stopy | 0 / 4 | 15 / 0 | 0 / 0 | 180 / 45 |

## 12 amuletów i pierścieni

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| J-01 / Amulet rzeki | 4 / amulet | 0 / 0 | 12 / 0 | 0 / 0 | 90 / 22 |
| J-02 / Pierścień ogrodnika | 4 / pierścień | 0 / 1 | 8 / 0 | 0 / 0 | 90 / 22 |
| J-03 / Amulet jasnej wody | 7 / amulet | 0 / 0 | 0 / 12 | 0 / 0.15 | 180 / 45 |
| J-04 / Pierścień precyzji | 7 / pierścień | 0 / 0 | 0 / 0 | 1 / 0 | 180 / 45 |
| J-05 / Amulet postoju | 10 / amulet | 0 / 2 | 30 / 0 | 0 / 0 | 300 / 75 |
| J-06 / Pierścień drugiej próby | 10 / pierścień | 0 / 0 | 0 / 14 | 0 / 0.2 | 300 / 75 |
| J-07 / Amulet ratownika | 14 / amulet | 0 / 3 | 45 / 0 | 0 / 0 | 450 / 112 |
| J-08 / Pierścień kartografa | 14 / pierścień | 0 / 1 | 0 / 0 | 1.5 / 0 | 450 / 112 |
| J-09 / Amulet wolnej jednostki | 18 / amulet | 0 / 2 | 0 / 24 | 0 / 0.35 | 600 / 150 |
| J-10 / Pierścień świadków | 18 / pierścień | 0 / 0 | 20 / 0 | 2 / 0 | 600 / 150 |
| J-11 / Amulet wspólnego oddechu | 20 / amulet | 0 / 2 | 30 / 18 | 0 / 0.3 | 700 / 175 |
| J-12 / Pamiątka Czterech Głosów | 20 / pierścień | 0 / 1 | 20 / 10 | 1 / 0 | 0 / 0 |

J-12: Trzy warianty wyglądu epilogu mają identyczne liczby. Źródło: M24 jednorazowo.

---

# 14. Przedmioty użytkowe, materiały i receptury

## Osiem narzędzi

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| T-01 / Młotek ucznia | 1 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| T-02 / Zestaw kartografa | 4 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 60 / 15 |
| T-03 / Sierp opiekuna | 4 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 60 / 15 |
| T-04 / Sonda analogowa | 7 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 120 / 30 |
| T-05 / Lampa szlakowa | 7 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 100 / 25 |
| T-06 / Zestaw ratownika | 10 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 200 / 50 |
| T-07 / Prasa pieczęci | 14 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 350 / 87 |
| T-08 / Pieczęć mistrza | 18 / narzędzie | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |

T-01: Pozwala wykonać receptury szkoleniowe przy warsztacie; nie zwiększa ataku. Źródło: P01 / P06.

T-02: Umożliwia odpis trzech oznaczeń w kontraktach; nie odkrywa mapy automatycznie. Źródło: Sklep narzędziowy.

T-03: Pozwala zebrać oznaczone zioło z węzła; 1 surowiec na zbiór. Źródło: Sklep narzędziowy.

T-04: Odczytuje stan przekaźnika bez połączenia z centralą; użycie 2 s. Źródło: Sklep narzędziowy.

T-05: Oświetla znacznik w promieniu 180 j. przez 60 s; bez wpływu na agresję i obrażenia. Źródło: Sklep narzędziowy.

T-06: Interakcja ratunkowa 3 s poza walką; nie leczy własnej postaci i nie wskrzesza bohaterów. Źródło: Sklep narzędziowy.

T-07: Umożliwia warianty receptur Enso przy warsztacie; bez statystyk bojowych. Źródło: Sklep narzędziowy.

T-08: Potwierdza egzamin P06 i praktykę 600; nie daje ukrytej premii, nie zużywa się. Źródło: P01 / P06.

## 16 nowych przedmiotów zużywalnych

Wszystkie stosy do 99. Mikstury HP dzielą wspólne odnowienie 6 s z potion, napoje KI mają osobne wspólne odnowienie 12 s. Jedzenie ma jedno aktywne wzmocnienie: nowy posiłek zastępuje stary. Żaden efekt nie narasta przez ponowne użycie; licznik jest odświeżany. Użycie medyczne w śmierci niedozwolone. Brak teleportacji w walce lub z pominięciem wymaganego etapu zadania.

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| U-01 / Mały opatrunek | 1 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 5 / 1 |
| U-02 / Napar oddechu | 4 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 12 / 3 |
| U-03 / Napar głębokiego źródła | 10 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 30 / 7 |
| U-04 / Eliksir pełnego oddechu | 18 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 60 / 15 |
| U-05 / Gęsta mikstura życia | 10 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 24 / 6 |
| U-06 / Mikstura ratunkowa | 18 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 50 / 12 |
| U-07 / Chleb podróżny | 1 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 6 / 1 |
| U-08 / Zupa rzeczna | 7 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 18 / 4 |
| U-09 / Bulion żarowy | 14 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 35 / 8 |
| U-10 / Herbata źródeł | 7 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 18 / 4 |
| U-11 / Racja serwisowa | 14 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 35 / 8 |
| U-12 / Tonik oczyszczenia | 10 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 28 / 7 |
| U-13 / Maść chłodząca | 10 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 28 / 7 |
| U-14 / Sygnał powrotu | 4 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 15 / 3 |
| U-15 / Osłona zapachu | 7 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 20 / 5 |
| U-16 / Raca ratunkowa | 4 / użycie | 0 / 0 | 0 / 0 | 0 / 0 | 10 / 2 |

U-01: Poza walką odnawia 20% maks. HP przez 5 s; trafienie przerywa. Odnowienie 10 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-02: Przywraca 20% maks. KI natychmiast; wspólne odnowienie KI 12 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-03: Przywraca 35% maks. KI; odnowienie KI 12 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-04: Przywraca 50% maks. KI; odnowienie KI 12 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-05: Leczy 50% maks. HP; wspólne odnowienie HP 6 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-06: Leczy 60% maks. HP; wspólne odnowienie HP 6 s. Nie usuwa kontroli ani podpalenia. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-07: Przez 300 s +10 maks. HP. Nie przywraca HP przez ponowne jedzenie. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-08: Przez 300 s +25 maks. HP; grupa jedzenia. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-09: Przez 300 s +40 maks. HP; grupa jedzenia. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-10: Przez 300 s +0,15 KI/s; grupa jedzenia. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-11: Przez 300 s +0,25 KI/s; działa tak samo na każdą rasę; grupa jedzenia. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-12: Usuwa jedno najstarsze zatrucie, bez odporności następczej; odnowienie 30 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-13: Usuwa jedno najstarsze podpalenie, bez odporności następczej; odnowienie 30 s wspólne z U-12. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-14: Po 8 s nieprzerwanej aktywacji poza walką wraca do ostatniego odkrytego miasta; nie działa w fazie bossa. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-15: Przez 30 s promień wykrywania przez zwykłe bestie −20%; nie działa na bossów ani po rozpoczęciu pościgu. Odnowienie 60 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

U-16: Oznacza punkt na minimapie przez 60 s; brak obrażeń i brak przywołania NPC bojowego. Odnowienie 10 s. Źródło: Kupiec / receptura po osiągnięciu poziomu.

## Sześć półproduktów rzemieślniczych

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| R-01 / Zestaw naprawczy | 4 / materiał | 0 / 0 | 0 / 0 | 0 / 0 | 18 / 4 |
| R-02 / Spoiwo korzeniowe | 4 / materiał | 0 / 0 | 0 / 0 | 0 / 0 | 20 / 5 |
| R-03 / Pasta pieczęci | 7 / materiał | 0 / 0 | 0 / 0 | 0 / 0 | 35 / 8 |
| R-04 / Stabilny przewodnik | 10 / materiał | 0 / 0 | 0 / 0 | 0 / 0 | 55 / 13 |
| R-05 / Hartowana płytka | 14 / materiał | 0 / 0 | 0 / 0 | 0 / 0 | 75 / 18 |
| R-06 / Katalizator zgody | 18 / materiał | 0 / 0 | 0 / 0 | 0 / 0 | 120 / 30 |

R-01: Jedna naprawa obiektu szlaku; nie przywraca trwałości sprzętu, bo nie wprowadzamy jej systemu. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

R-02: Podstawowy składnik broni i narzędzi. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

R-03: Podstawowy składnik biżuterii i odpisów. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

R-04: Składnik broni T4 i wyżej, bez własnych statystyk. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

R-05: Składnik pancerzy T5 i T6. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

R-06: Składnik ulepszania mistrzowskiego; zużywany przy operacji, bez losowej szansy sukcesu. Źródło: Rzemiosło / handel po odblokowaniu rozdziału..

## 12 kluczy i dowodów kampanii

| ID / nazwa | Poz. / slot | ATK / DEF | HP / KI | Kryt. pp / reg. | Kup / sprz. |
| --- | --- | --- | --- | --- | --- |
| K-01 / Kompas Świadka | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-02 / Bilet Ligi | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-03 / Protokół czterech relacji | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-04 / Pierwszy ton | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-05 / Zapis ewakuacji I | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-06 / Klucz audytu | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-07 / Wyłącznik zgody | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-08 / Zapis ewakuacji II | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-09 / Drugi ton | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-10 / Trzeci ton | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-11 / Zapis ewakuacji III | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| K-12 / Projekt Paktu | 1 / kronika | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |

K-01: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-02: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-03: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-04: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-05: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-06: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-07: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-08: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-09: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-10: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-11: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

K-12: Klucz lub dowód, bez premii bojowej. Stos 1; nie można sprzedać, wyrzucić, rozmontować ani przenieść do depozytu. Odtwarza się z flag zadania. Źródło: Jednorazowy etap kampanii.

Klucze nie mają opłat i nie służą do otwierania skrzynek z losowymi nagrodami. Dostęp do finału wynika z ukończenia etapów, więc przypadkowy brak ikony po migracji można naprawić z dziennika. Przedmioty treningowe prologu są obiektami samouczka, nie towarami tego katalogu.

## Materiały z kanonicznego bestiariusza

ŹRÓDŁO: poniższe nazwy pochodzą z łupów 40 przeciwników. Wartość skupu = zaokrąglenie w górę przy połówce z (2 + 1,5 × najniższy poziom źródła). Wszystkie mają ATK/DEF/HP/KI/krytyk/regenerację = 0, stos 99 i cenę zakupu 0 (standardowy sklep ich nie oferuje). Przedmiot o nazwie Zielone ostrze w łupie jest materiałem, a nie automatycznie bronią — typ wyznacza katalog, nie brzmienie nazwy.

| ID / materiał | Poziom źródła | Skup | Przeciwnik — źródło |
| --- | --- | --- | --- |
| mchowa-galaretka / Mchowa galaretka | 1 | 4 | Mchowy Szlamak |
| zielone-ziele / Zielone ziele | 1 | 4 | Mchowy Szlamak |
| ciern-wilka / Cierń wilka | 2 | 5 | Cierniowy Wilk |
| skora-wilcza / Skóra wilcza | 2 | 5 | Cierniowy Wilk |
| zielone-ostrze / Zielone ostrze | 4 | 8 | Liściak Skrytobójca |
| sok-lisciaka / Sok liściaka | 4 | 8 | Liściak Skrytobójca |
| zywy-korzen / Żywy korzeń | 6 | 11 | Korzeniowy Pełzacz |
| nasiona / Nasiona | 6 | 11 | Korzeniowy Pełzacz |
| zarodniki / Zarodniki | 8 | 14 | Grzybowy Zarodnik |
| czerwony-grzyb / Czerwony grzyb | 8 | 14 | Grzybowy Zarodnik |
| bursztyn / Bursztyn | 10 | 17 | Bursztynowa Osa |
| zadlo-osy / Żądło osy | 10 | 17 | Bursztynowa Osa |
| poroze / Poroże | 12 | 20 | Skalny Jeleń |
| skalna-skora / Skalna skóra | 12 | 20 | Skalny Jeleń |
| jedwab-pajaka / Jedwab pająka | 14 | 23 | Leśny Pająk |
| jad / Jad | 14 | 23 | Leśny Pająk |
| pioro-puchacza / Pióro puchacza | 16 | 26 | Puchacz Pyłowy |
| pyl / Pył | 16 | 26 | Puchacz Pyłowy |
| kamien-runiczny / Kamień runiczny | 18 | 29 | Strażnik Ruin |
| fragment-ruin / Fragment ruin | 18 | 29 | Strażnik Ruin |
| pyl-swiatla / Pył światła | 1 | 4 | Świetlik Pieczęci |
| karta-pergaminu / Karta pergaminu | 2 | 5 | Pergaminowy Strażnik |
| skrzydlo-krysztalowe / Skrzydło kryształowe | 4 | 8 | Kryształowy Motyl |
| szmaragdowa-luska / Szmaragdowa łuska | 6 | 11 | Szmaragdowy Wąż |
| eter-bibliotekarza / Eter bibliotekarza | 8 | 14 | Duch Bibliotekarza |
| zloty-pancerz / Złoty pancerz | 10 | 17 | Złoty Skarabeusz |
| skarabeusz / Skarabeusz | 10 | 17 | Złoty Skarabeusz |
| kamien-swiatynny / Kamień świątynny | 12 | 20 | Lew Świątyni |
| soczewka-wiedzy / Soczewka wiedzy | 14 | 23 | Oko Wiedzy |
| nic-eteru / Nić eteru | 16 | 26 | Marionetka Rytuału |
| maska-rytualu / Maska rytuału | 16 | 26 | Marionetka Rytuału |
| pioro-mgly / Pióro mgły | 18 | 29 | Mgielny Żuraw |
| zlom / Złom | 1 | 4 | Dron Zwiadowca, Pająk Spawalniczy |
| modul-optyczny / Moduł optyczny | 1 | 4 | Dron Zwiadowca |
| zestaw-naprawczy / Zestaw naprawczy | 2 | 5 | Pełzacz Serwisowy |
| gasienica / Gąsienica | 4 | 8 | Skaner Gąsienicowy |
| soczewka / Soczewka | 4 | 8 | Skaner Gąsienicowy |
| elektroda / Elektroda | 6 | 11 | Pająk Spawalniczy |
| cewka / Cewka | 8 | 14 | Wieżyczka Autonomiczna |
| lufa / Lufa | 8 | 14 | Wieżyczka Autonomiczna |
| nanopyl / Nanopył | 10 | 17 | Rój Nanitów |
| silownik / Siłownik | 12 | 20 | Pies Łowca |
| czujnik / Czujnik | 12 | 20 | Pies Łowca |
| rdzen-energii / Rdzeń energii | 14 | 23 | Strażnik Rdzenia |
| plyta-pancerna / Płyta pancerna | 14 | 23 | Strażnik Rdzenia |
| rdzen-plazmy / Rdzeń plazmy | 16 | 26 | Latarnia Plazmowa |
| pamiec-danych / Pamięć danych | 18 | 29 | Kruk Danych |
| wegiel / Węgiel | 1 | 4 | Węgielek |
| luska-salamandry / Łuska salamandry | 2 | 5 | Ognista Salamandra |
| popielne-futro / Popielne futro | 4 | 8 | Popielny Wilk |
| skalny-kastet / Skalny kastet | 6 | 11 | Skalny Berserker |
| magmowy-pancerz / Magmowy pancerz | 8 | 14 | Magmowy Krab |
| skrzydlo-zaru / Skrzydło żaru | 10 | 17 | Żarowy Nietoperz |
| obsydian / Obsydian | 12 | 20 | Golem Ruin |
| esencja-plomienia / Esencja płomienia | 14 | 23 | Płomień-Duch |
| rog-areny / Róg areny | 16 | 26 | Byk Areny |
| szklo-obsydianowe / Szkło obsydianowe | 18 | 29 | Skorpion Obsydianowy |

Limit 30 typów noszonych materiałów nie oznacza, że katalog ma tylko 30 wpisów. Przy pełnej zakładce gracz wybiera, co odłożyć; gwarantowane dowody fabularne nigdy nie wpadają do tej kategorii. Wykorzystanie materiałów rzadkich w obowiązkowym głównym zadaniu wymaga gwarantowanego alternatywnego źródła, nie wielokrotnego losowania łupu.

## Receptury — kompletne wejścia i wyniki

Każda receptura daje dokładnie 1 wskazany wynik, sukces 100%. Opłata jest pobierana oprócz materiałów. Cena katalogowa przedmiotu to cena zakupu gotowego towaru, a nie opłata receptury. Surowce wymienione poniżej są ID katalogu; prowizja i zużycie są jedną transakcją. Przy braku miejsca wynik czeka na stanowisku przypisanym do postaci i nie może zostać odebrany drugi raz.

| Receptura | Wynik ×1 | Poz. | Składniki | Opłata |
| --- | --- | --- | --- | --- |
| RC-WV1 | W-V1 | 1 | mchowa-galaretka ×1 | 0 |
| RC-WV2 | W-V2 | 4 | ciern-wilka ×2 | 20 |
| RC-WV3 | W-V3 | 7 | zielone-ostrze ×3 | 45 |
| RC-WV4 | W-V4 | 10 | zarodniki ×4, R-04 ×1 | 80 |
| RC-WV5 | W-V5 | 14 | poroze ×4, R-04 ×1 | 130 |
| RC-WV6 | W-V6 | 18 | pioro-puchacza ×5, R-04 ×1 | 200 |
| RC-WA1 | W-A1 | 1 | pyl-swiatla ×1 | 0 |
| RC-WA2 | W-A2 | 4 | karta-pergaminu ×2 | 20 |
| RC-WA3 | W-A3 | 7 | skrzydlo-krysztalowe ×3 | 45 |
| RC-WA4 | W-A4 | 10 | eter-bibliotekarza ×4, R-04 ×1 | 80 |
| RC-WA5 | W-A5 | 14 | kamien-swiatynny ×4, R-04 ×1 | 130 |
| RC-WA6 | W-A6 | 18 | nic-eteru ×5, R-04 ×1 | 200 |
| RC-WN1 | W-N1 | 1 | zlom ×1 | 0 |
| RC-WN2 | W-N2 | 4 | zestaw-naprawczy ×2 | 20 |
| RC-WN3 | W-N3 | 7 | gasienica ×3 | 45 |
| RC-WN4 | W-N4 | 10 | cewka ×4, R-04 ×1 | 80 |
| RC-WN5 | W-N5 | 14 | silownik ×4, R-04 ×1 | 130 |
| RC-WN6 | W-N6 | 18 | rdzen-plazmy ×5, R-04 ×1 | 200 |
| RC-WP1 | W-P1 | 1 | wegiel ×1 | 0 |
| RC-WP2 | W-P2 | 4 | luska-salamandry ×2 | 20 |
| RC-WP3 | W-P3 | 7 | popielne-futro ×3 | 45 |
| RC-WP4 | W-P4 | 10 | magmowy-pancerz ×4, R-04 ×1 | 80 |
| RC-WP5 | W-P5 | 14 | obsydian ×4, R-04 ×1 | 130 |
| RC-WP6 | W-P6 | 18 | rog-areny ×5, R-04 ×1 | 200 |
| RC-AH1 | A-H1 | 1 | mchowa-galaretka ×1 | 0 |
| RC-AH2 | A-H2 | 4 | ciern-wilka ×2 | 6 |
| RC-AH3 | A-H3 | 7 | zielone-ostrze ×2 | 12 |
| RC-AH4 | A-H4 | 10 | zarodniki ×3 | 20 |
| RC-AH5 | A-H5 | 14 | poroze ×3, R-05 ×1 | 30 |
| RC-AH6 | A-H6 | 18 | pioro-puchacza ×4, R-05 ×1 | 44 |
| RC-AC1 | A-C1 | 1 | mchowa-galaretka ×1 | 0 |
| RC-AC2 | A-C2 | 4 | ciern-wilka ×2 | 12 |
| RC-AC3 | A-C3 | 7 | zielone-ostrze ×2 | 24 |
| RC-AC4 | A-C4 | 10 | zarodniki ×3 | 40 |
| RC-AC5 | A-C5 | 14 | poroze ×3, R-05 ×1 | 60 |
| RC-AC6 | A-C6 | 18 | pioro-puchacza ×4, R-05 ×1 | 96 |
| RC-AG1 | A-G1 | 1 | mchowa-galaretka ×1 | 0 |
| RC-AG2 | A-G2 | 4 | ciern-wilka ×2 | 5 |
| RC-AG3 | A-G3 | 7 | zielone-ostrze ×2 | 10 |
| RC-AG4 | A-G4 | 10 | zarodniki ×3 | 16 |
| RC-AG5 | A-G5 | 14 | poroze ×3, R-05 ×1 | 24 |
| RC-AG6 | A-G6 | 18 | pioro-puchacza ×4, R-05 ×1 | 36 |
| RC-AL1 | A-L1 | 1 | mchowa-galaretka ×1 | 0 |
| RC-AL2 | A-L2 | 4 | ciern-wilka ×2 | 8 |
| RC-AL3 | A-L3 | 7 | zielone-ostrze ×2 | 16 |
| RC-AL4 | A-L4 | 10 | zarodniki ×3 | 26 |
| RC-AL5 | A-L5 | 14 | poroze ×3, R-05 ×1 | 40 |
| RC-AL6 | A-L6 | 18 | pioro-puchacza ×4, R-05 ×1 | 60 |
| RC-AB1 | A-B1 | 1 | mchowa-galaretka ×1 | 0 |
| RC-AB2 | A-B2 | 4 | ciern-wilka ×2 | 5 |
| RC-AB3 | A-B3 | 7 | zielone-ostrze ×2 | 10 |
| RC-AB4 | A-B4 | 10 | zarodniki ×3 | 16 |
| RC-AB5 | A-B5 | 14 | poroze ×3, R-05 ×1 | 24 |
| RC-AB6 | A-B6 | 18 | pioro-puchacza ×4, R-05 ×1 | 36 |
| RC-J01 | J-01 | 4 | R-03 ×1, pyl-swiatla ×2 | 18 |
| RC-J02 | J-02 | 4 | R-03 ×1, karta-pergaminu ×2 | 18 |
| RC-J03 | J-03 | 7 | R-03 ×1, skrzydlo-krysztalowe ×2 | 36 |
| RC-J04 | J-04 | 7 | R-03 ×2, szmaragdowa-luska ×2 | 36 |
| RC-J05 | J-05 | 10 | R-03 ×2, eter-bibliotekarza ×2 | 60 |
| RC-J06 | J-06 | 10 | R-03 ×2, zloty-pancerz ×2 | 60 |
| RC-J07 | J-07 | 14 | R-03 ×2, kamien-swiatynny ×2 | 90 |
| RC-J08 | J-08 | 14 | R-03 ×3, soczewka-wiedzy ×2 | 90 |
| RC-J09 | J-09 | 18 | R-03 ×3, nic-eteru ×2 | 120 |
| RC-J10 | J-10 | 18 | R-03 ×3, pioro-mgly ×2 | 120 |
| RC-J11 | J-11 | 20 | R-03 ×3, pioro-mgly ×2 | 140 |
| RC-T01 | T-01 | 1 | zestaw szkoleniowy — jednorazowo | 0 |
| RC-T02 | T-02 | 4 | R-01 ×1 | 10 |
| RC-T03 | T-03 | 4 | R-02 ×1 | 10 |
| RC-T04 | T-04 | 7 | R-01 ×2 | 20 |
| RC-T05 | T-05 | 7 | R-03 ×1 | 15 |
| RC-T06 | T-06 | 10 | R-01 ×2, R-02 ×1 | 30 |
| RC-T07 | T-07 | 14 | R-03 ×2, R-04 ×1 | 50 |
| RC-T08 | R-01 | 4 | zlom ×1 | 5 |
| RC-T09 | R-02 | 4 | mchowa-galaretka ×1 | 5 |
| RC-T10 | R-03 | 7 | karta-pergaminu ×1 | 8 |
| RC-T11 | R-04 | 10 | gasienica ×1 | 12 |
| RC-T12 | R-05 | 14 | magmowy-pancerz ×1 | 15 |
| RC-T13 | R-06 | 18 | R-02 ×1, R-03 ×1, R-04 ×1 | 20 |
| RC-U01 | U-01 | 1 | mchowa-galaretka ×1 | 1 |
| RC-U02 | U-02 | 4 | mchowa-galaretka ×1 | 2 |
| RC-U03 | U-03 | 10 | zielone-ostrze ×2 | 6 |
| RC-U04 | U-04 | 18 | zarodniki ×2 | 12 |
| RC-U05 | U-05 | 10 | zielone-ostrze ×2 | 4 |
| RC-U06 | U-06 | 18 | zarodniki ×2 | 10 |
| RC-U07 | U-07 | 1 | mchowa-galaretka ×1 | 1 |
| RC-U08 | U-08 | 7 | zielone-ostrze ×1 | 3 |
| RC-U09 | U-09 | 14 | zarodniki ×2 | 7 |
| RC-U10 | U-10 | 7 | zielone-ostrze ×1 | 3 |
| RC-U11 | U-11 | 14 | zarodniki ×2 | 7 |
| RC-U12 | U-12 | 10 | zielone-ostrze ×2 | 5 |
| RC-U13 | U-13 | 10 | zielone-ostrze ×2 | 5 |
| RC-U14 | U-14 | 4 | mchowa-galaretka ×1 | 3 |
| RC-U15 | U-15 | 7 | zielone-ostrze ×1 | 4 |
| RC-U16 | U-16 | 4 | mchowa-galaretka ×1 | 2 |

RC-T01 jest jednorazowa na postać i wyłącznie podczas P01. Nie można wytwarzać darmowych narzędzi do sprzedaży, ich skup wynosi 0. Receptury T1 korzystające z materiału nie wymagają dodatkowego kompletu szkoleniowego. Receptury nie korzystają z własnych wyników i nie tworzą cykli.

Ulepszenie nowej broni +1/+2/+3: odpowiednio 1/2/3 × R-04 oraz 40/100/180 monet; +3 dodatkowo 1 × R-06. Pancerz +1/+2: 1/2 × R-05 i 30/80 monet. Operacje zachowują ID egzemplarza i blokują go na czas transakcji, aby nie kopiować ulepszeń przy przenoszeniu do skrzyni. Podane opłaty nie zastępują istniejącego ulepszenia sword za 15.

---

# 15. Statystyki ras i pełne drzewka — źródła

Poniższe dane nie są nowymi propozycjami tej księgi. Przepisano je z aneksu właściciela i źródeł runtime. Status historyczny meta.status w JSON nie zastępuje późniejszych decyzji i implementacji. Szybkość uwzględnia decyzję właściciela: +5% wartości bazowej na każdy poziom do 20. Wartości nie zawierają ekwipunku, pasywek ani czasowych wzmocnień. Zaokrąglenie całkowitych HP/KI/ATK/DEF/ruchu do najbliższej liczby, połówki w górę.

## Planetarni — Verdantia

Rola: Mobilny wojownik wręcz. Mechanika: Adaptacja do terenu. Zdolność początkowa: Cios Szlaku.

| Poz. | HP | KI | ATK | DEF | j./s | KI/s | Kryt. % | Atak ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 125 | 50 | 12 | 5 | 185 | 1.00 | 5.00 | 650 |
| 5 | 269 | 66 | 28 | 15 | 222 | 1.20 | 6.00 | 650 |
| 10 | 449 | 86 | 48 | 27 | 268 | 1.45 | 7.25 | 650 |
| 15 | 629 | 106 | 68 | 39 | 315 | 1.70 | 8.50 | 650 |
| 20 | 809 | 126 | 88 | 51 | 361 | 1.95 | 9.75 | 650 |

A — Szlak Wędrowca

B — Żywa Ziemia

C — Pieśń Korzeni

| Kod / nazwa | Poz. / wymóg | Efekt ze źródła |
| --- | --- | --- |
| R / Cios Szlaku | 1 / — | Atak wręcz ×1,0 co 650 ms; trzeci cios serii ×1,3. Bez kosztu Ki. |
| A1 / Szybki Unik | 2 / R | Zryw w wybranym kierunku (160 j.), 0,4 s nietykalności; 8 Ki; odn. 6 s. |
| A2 / Lekki Krok | 4 / A1 | +6% szybkości ruchu. |
| A3 / Pęd Szlaku | 4 / A1 | Po uniku następny atak zadaje +25% obrażeń (5 s). |
| A4 / Wir Energii | 7 / A2 lub A3 | Wirujący atak wokół postaci ×1,8, promień 140 j.; 18 Ki; odn. 10 s. |
| A5 / Wiatr w Plecy | 10 / A4 | Po pokonaniu wroga +15% szybkości ruchu przez 4 s. |
| A6 / Oko Zwiadowcy | 10 / A4 | +5% szansy krytyku. |
| A7 / Cios z Cienia | 13 / A5 | Pierwszy atak po uniku zawsze jest krytyczny. Wyklucza A8. |
| A8 / Nieuchwytny | 13 / A6 | Odnowienie Uniku −30%, po uniku +20% obrony przez 1 s. Wyklucza A7. |
| A9 / Burza Wędrowca | 16 / A7 lub A8 | Seria 5 szybkich uderzeń w pobliskich wrogów, łącznie ×4,0; 35 Ki; odn. 30 s. |
| B1 / Impuls Ziemi | 2 / R | Uderzenie w ziemię ×1,4, promień 120 j., spowolnienie 30% na 2 s; 10 Ki; odn. 6 s. |
| B2 / Adaptacja | 4 / B1 | Bonus zależny od terenu: las +30% regeneracji Ki, skały +10% obrony, woda +8% szybkości. |
| B3 / Kamienna Skóra | 4 / B1 | +8% obrony. |
| B4 / Kruszący Stąp | 7 / B2 lub B3 | Skok i uderzenie ×2,0, ogłuszenie 1 s; 18 Ki; odn. 10 s. |
| B5 / Rezonans | 10 / B4 | Impuls Ziemi uderza drugi raz po 0,5 s za 60% obrażeń. |
| B6 / Żyła Ziemi | 10 / B4 | Impuls Ziemi zwraca 5 Ki za każdego trafionego wroga (maks. 15). |
| B7 / Głaz Strażnik | 13 / B5 | Kruszący Stąp tworzy osłonę pochłaniającą 15% maks. życia przez 5 s. Wyklucza B8. |
| B8 / Trzęsienie | 13 / B6 | Impuls Ziemi: promień +40% i ogłuszenie 0,5 s. Wyklucza B7. |
| B9 / Gniew Doliny | 16 / B7 lub B8 | Ogromne uderzenie obszarowe ×4,0, ogłuszenie 1,5 s; 35 Ki; odn. 30 s. |
| C1 / Korzenny Oddech | 2 / R | Leczy 12% maks. życia w ciągu 4 s; 12 Ki; odn. 12 s. |
| C2 / Zielona Krew | 4 / C1 | +10% maks. życia. |
| C3 / Leśna Cierpliwość | 4 / C1 | Poza walką regeneracja życia 1% maks. na sekundę. |
| C4 / Tarcza Liści | 7 / C2 lub C3 | Tarcza pochłaniająca 18% maks. życia przez 5 s; 18 Ki; odn. 12 s. |
| C5 / Korzenie Odporności | 10 / C4 | Czas trwania efektów kontroli na postaci −25%. |
| C6 / Ziarno Życia | 10 / C4 | Leczenie z Korzennego Oddechu +30%. |
| C7 / Strażnik Gaju | 13 / C5 | Tarcza Liści odbija 20% obrażeń wręcz. Wyklucza C8. |
| C8 / Dar Lasu | 13 / C6 | Korzenny Oddech zwraca 15 Ki. Wyklucza C7. |
| C9 / Pieśń Korzeni | 16 / C7 lub C8 | Leczy 40% maks. życia i daje tarczę 20% na 6 s; 35 Ki; odn. 45 s. |
| T / Forma Rezonansu Świata | 20 / A9 lub B9 lub C9 | 20 s: +20% Ataku, +15% Obrony, +10% szybkości ruchu; aura jako osobny efekt; 50 Ki; odn. 120 s. |

Pary wykluczające: A7/A8, B7/B8, C7/C8. Dwadzieścia punktów nie wystarczy na wszystkie węzły; fabuła nie znosi tego ograniczenia. Wybór wyglądu broni nie zmienia tej tabeli.

## Mędrcy — Aetheria

Rola: Mag dystansowy i wsparcie. Mechanika: Kręgi światła. Zdolność początkowa: Pocisk Ki.

| Poz. | HP | KI | ATK | DEF | j./s | KI/s | Kryt. % | Atak ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 100 | 80 | 14 | 3 | 170 | 2.00 | 5.00 | 800 |
| 5 | 212 | 108 | 32 | 9 | 204 | 2.40 | 5.80 | 800 |
| 10 | 352 | 143 | 55 | 17 | 247 | 2.90 | 6.80 | 800 |
| 15 | 492 | 178 | 78 | 25 | 289 | 3.40 | 7.80 | 800 |
| 20 | 632 | 213 | 101 | 33 | 332 | 3.90 | 8.80 | 800 |

A — Pieczęcie

B — Kręgi i Bariery

C — Skupienie

| Kod / nazwa | Poz. / wymóg | Efekt ze źródła |
| --- | --- | --- |
| R / Pocisk Ki | 1 / — | Pocisk dystansowy ×1,0 co 800 ms, zasięg 420 j. Bez kosztu Ki. |
| A1 / Pieczęć Energii | 2 / R | Znak na celu; po 3 s wybucha za ×2,0; 12 Ki; odn. 8 s. |
| A2 / Znak Wiedzy | 4 / A1 | Wrogowie z pieczęcią przyjmują +10% obrażeń. |
| A3 / Szybka Pieczęć | 4 / A1 | Odnowienie Pieczęci Energii −20%. |
| A4 / Strumień Ki | 7 / A2 lub A3 | Kanałowany promień 3 s, łącznie ×2,4 (co 0,5 s); 20 Ki; odn. 12 s. |
| A5 / Echo Pieczęci | 10 / A4 | Wybuch Pieczęci rani też pobliskich wrogów za 50% obrażeń. |
| A6 / Precyzja Mędrca | 10 / A4 | +8% szansy krytyku. |
| A7 / Złoty Krąg | 13 / A5 | Wybuch Pieczęci tworzy krąg obrażeń o promieniu 120 j. Wyklucza A8. |
| A8 / Pieczęć Skupienia | 13 / A6 | Wybuch Pieczęci zwraca 15 Ki. Wyklucza A7. |
| A9 / Sąd Światła | 16 / A7 lub A8 | Po 1,5 s słup światła w dużym obszarze ×4,2; 35 Ki; odn. 30 s. |
| B1 / Świetlista Bariera | 2 / R | Tarcza pochłaniająca 15% maks. życia przez 4 s; 12 Ki; odn. 10 s. |
| B2 / Kontrola Kręgu | 4 / B1 | Zdolności zostawiają krąg światła (5 s): +10% obrony postaci w jego obrębie. |
| B3 / Gęste Światło | 4 / B1 | Bariera trwa o 2 s dłużej. |
| B4 / Krąg Spowolnienia | 7 / B2 lub B3 | Krąg na 5 s: wrogowie w nim −40% szybkości; 18 Ki; odn. 12 s. |
| B5 / Odbicie | 10 / B4 | Bariera odbija 15% obrażeń z pocisków. |
| B6 / Strażnik Kręgu | 10 / B4 | Wrogowie w kręgach zadają −10% obrażeń. |
| B7 / Kopuła | 13 / B5 | Pojemność Bariery +30%. Wyklucza B8. |
| B8 / Lustro | 13 / B6 | Bariera odbija pierwszy atak wroga w całości. Wyklucza B7. |
| B9 / Świątynia Światła | 16 / B7 lub B8 | Wielki krąg na 8 s: +30% obrony postaci, wrogowie −30% szybkości; 35 Ki; odn. 40 s. |
| C1 / Skupienie KI | 2 / R | Kanałowanie 3 s: odnawia 30% maks. Ki (przerywane ruchem lub trafieniem); odn. 15 s. |
| C2 / Głęboki Oddech | 4 / C1 | +15% maks. Ki. |
| C3 / Mądrość Strażników | 4 / C1 | Koszty Ki zdolności −8%. |
| C4 / Medytacja Bojowa | 7 / C2 lub C3 | Kanałowanie 3 s: leczy 20% maks. życia; 10 Ki; odn. 15 s. |
| C5 / Czysty Umysł | 10 / C4 | Czas trwania efektów kontroli na postaci −25%. |
| C6 / Strumień Wiedzy | 10 / C4 | Po Skupieniu KI następna zdolność zadaje +25% obrażeń (6 s). |
| C7 / Dar Mędrca | 13 / C5 | Medytacja Bojowa leczy o 50% więcej. Wyklucza C8. |
| C8 / Skupienie Mistrza | 13 / C6 | Skupienie KI nie jest przerywane ruchem. Wyklucza C7. |
| C9 / Pełnia Skupienia | 16 / C7 lub C8 | 8 s: zdolności nie kosztują Ki i zadają +30% obrażeń; 20 Ki; odn. 60 s. |
| T / Forma Oświecenia | 20 / A9 lub B9 lub C9 | 20 s: +25% Ataku, odnowienia zdolności −30%, +15% Obrony; aura jako osobny efekt; 50 Ki; odn. 120 s. |

Pary wykluczające: A7/A8, B7/B8, C7/C8. Dwadzieścia punktów nie wystarczy na wszystkie węzły; fabuła nie znosi tego ograniczenia. Wybór wyglądu broni nie zmienia tej tabeli.

## Androidy — Nexus-9

Rola: Precyzyjny strzelec z tarczami. Mechanika: Ładunek Rdzenia. Zdolność początkowa: Strzał Impulsowy.

| Poz. | HP | KI | ATK | DEF | j./s | KI/s | Kryt. % | Atak ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 115 | 60 | 12 | 7 | 175 | 1.20 | 8.00 | 700 |
| 5 | 251 | 80 | 27 | 19 | 210 | 1.44 | 9.60 | 700 |
| 10 | 421 | 105 | 46 | 34 | 254 | 1.74 | 11.60 | 700 |
| 15 | 591 | 130 | 65 | 49 | 298 | 2.04 | 13.60 | 700 |
| 20 | 761 | 155 | 84 | 64 | 341 | 2.34 | 15.60 | 700 |

A — Systemy Celownicze

B — Pancerz i Tarcze

C — Rdzeń

| Kod / nazwa | Poz. / wymóg | Efekt ze źródła |
| --- | --- | --- |
| R / Strzał Impulsowy | 1 / — | Strzał ×1,0 co 700 ms, zasięg 360 j.; każdy strzał +4 Ładunku Rdzenia (maks. 100). Przy 100 przegrzanie: 2 s bez strzałów. Ładunek opada o 6/s poza strzelaniem. |
| A1 / Namierzanie | 2 / R | Oznacza cel na 6 s: +15% szansy krytyku przeciw niemu; 8 Ki; odn. 8 s. |
| A2 / Kalibracja | 4 / A1 | +6% szansy krytyku. |
| A3 / Stabilizatory | 4 / A1 | Zasięg strzałów +15%. |
| A4 / Salwa Precyzyjna | 7 / A2 lub A3 | Trzy strzały w oznaczony cel, łącznie ×2,2; 18 Ki; odn. 10 s. |
| A5 / Analiza Słabości | 10 / A4 | Oznaczeni wrogowie mają −10% obrony. |
| A6 / Szybkie Przeładowanie | 10 / A4 | Odstęp strzałów −8%. |
| A7 / Snajper | 13 / A5 | +40% obrażeń przeciw oznaczonym, odstęp strzałów +10%. Wyklucza A8. |
| A8 / Rój | 13 / A6 | Strzał rozdziela się na 2 dodatkowe pobliskie cele (po 40% obrażeń). Wyklucza A7. |
| A9 / Protokół Egzekucji | 16 / A7 lub A8 | Strzał ×4,0 w oznaczony cel, ×6,0 gdy cel ma poniżej 30% życia; 35 Ki; odn. 30 s. |
| B1 / Tarcza Plazmowa | 2 / R | Tarcza pochłaniająca 18% maks. życia przez 5 s; 12 Ki; odn. 10 s. |
| B2 / Płyty Pancerne | 4 / B1 | +8% obrony. |
| B3 / Generator Tarczy | 4 / B1 | Pojemność Tarczy +25%. |
| B4 / Impuls Odpychający | 7 / B2 lub B3 | Fala ×1,2 odpycha pobliskich wrogów i ogłusza na 0,5 s; 18 Ki; odn. 12 s. |
| B5 / Protokół Adaptacji | 10 / B4 | Tarcza Plazmowa odbija 25% obrażeń z pocisków. |
| B6 / Samonaprawa | 10 / B4 | Regeneracja życia 0,5% maks. na sekundę. |
| B7 / Tarcza Kolcowa | 13 / B5 | Tarcza odbija 30% obrażeń wręcz. Wyklucza B8. |
| B8 / Tarcza Modułowa | 13 / B6 | Odnowienie Tarczy −35%. Wyklucza B7. |
| B9 / Fortyfikacja | 16 / B7 lub B8 | 6 s: +60% obrony i odporność na efekty kontroli; 35 Ki; odn. 40 s. |
| C1 / Wyładowanie Rdzenia | 2 / R | Zużywa cały Ładunek: obrażenia ×(1,0 + Ładunek/50), do ×3,0 przy 100, w linii przed postacią; 15 Ki; odn. 8 s. |
| C2 / Zarządzanie Rdzeniem | 4 / C1 | Przegrzanie trwa 1 s zamiast 2 s; Ładunek opada o 50% szybciej. |
| C3 / Radiatory | 4 / C1 | Każdy strzał dodaje o 15% mniej Ładunku. |
| C4 / Rozładowanie Awaryjne | 7 / C2 lub C3 | Zeruje Ładunek i leczy 10% maks. życia; 0 Ki; odn. 20 s. |
| C5 / Rezerwowy Akumulator | 10 / C4 | +12% maks. Ki. |
| C6 / Optymalizacja | 10 / C4 | Koszt Ki Wyładowania Rdzenia −20%. |
| C7 / Przeciążony Rdzeń | 13 / C5 | Maks. Ładunek 150 (Wyładowanie do ×4,0); przegrzanie przy 150. Wyklucza C8. |
| C8 / Stabilny Rdzeń | 13 / C6 | Przegrzanie nigdy nie następuje; maks. Ładunek 70. Wyklucza C7. |
| C9 / Przeciążenie Systemu | 16 / C7 lub C8 | 6 s: zdolności nie kosztują Ki, +40% obrażeń; potem 2 s wyłączenia (brak akcji); 35 Ki; odn. 45 s. |
| T / Forma Pełnego Rdzenia | 20 / A9 lub B9 lub C9 | 20 s: +25% Ataku, +15% Obrony, przegrzanie wyłączone; aura jako osobny efekt; 50 Ki; odn. 120 s. |

Pary wykluczające: A7/A8, B7/B8, C7/C8. Dwadzieścia punktów nie wystarczy na wszystkie węzły; fabuła nie znosi tego ograniczenia. Wybór wyglądu broni nie zmienia tej tabeli.

## Legendy — Pyra

Rola: Wojownik w zwarciu i burst. Mechanika: Żar. Zdolność początkowa: Uderzenie Żaru.

| Poz. | HP | KI | ATK | DEF | j./s | KI/s | Kryt. % | Atak ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 140 | 40 | 14 | 4 | 170 | 0.80 | 6.00 | 750 |
| 5 | 308 | 52 | 32 | 12 | 204 | 0.96 | 7.20 | 750 |
| 10 | 518 | 67 | 55 | 22 | 247 | 1.16 | 8.70 | 750 |
| 15 | 728 | 82 | 78 | 32 | 289 | 1.36 | 10.20 | 750 |
| 20 | 938 | 97 | 101 | 42 | 332 | 1.56 | 11.70 | 750 |

A — Ogień Walki

B — Żelazna Wola

C — Wybuch KI

| Kod / nazwa | Poz. / wymóg | Efekt ze źródła |
| --- | --- | --- |
| R / Uderzenie Żaru | 1 / — | Cios wręcz ×1,0 co 750 ms; każde trafienie +4 Żaru (maks. 100). Żar daje +0,1% obrażeń za punkt (maks. +10%) i opada o 5/s poza walką. |
| A1 / Ogniste Cięcie | 2 / R | Kombinacja 3 cięć, łącznie ×1,8; 10 Ki; odn. 6 s. |
| A2 / Rozgrzane Ostrza | 4 / A1 | Cięcia podpalają na 3 s (łącznie 30% Ataku). |
| A3 / Łańcuch Ciosów | 4 / A1 | Po 3 trafieniach z rzędu odstęp ataków −10% na 4 s. |
| A4 / Szarża Płomienia | 7 / A2 lub A3 | Doskok (200 j.) i cięcie ×2,2; 18 Ki; odn. 10 s. |
| A5 / Rozżarzone Pięści | 10 / A4 | +8% Ataku. |
| A6 / Okrucieństwo | 10 / A4 | +6% szansy krytyku. |
| A7 / Taniec Płomieni | 13 / A5 | Ogniste Cięcie ma 5 cięć (łącznie ×2,6). Wyklucza A8. |
| A8 / Pojedynkowicz | 13 / A6 | +25% obrażeń, gdy w zasięgu 200 j. jest tylko jeden wróg. Wyklucza A7. |
| A9 / Tysiąc Cięć | 16 / A7 lub A8 | Seria 8 cięć, łącznie ×4,2; 35 Ki; odn. 30 s. |
| B1 / Przełamanie | 2 / R | Cios kruszący ×1,5, ogłuszenie 1,2 s i zniszczenie osłon wroga; 12 Ki; odn. 8 s. |
| B2 / Hartowana Skóra | 4 / B1 | +8% obrony. |
| B3 / Honor Wojownika | 4 / B1 | +10% maks. życia. |
| B4 / Płomienny Szał | 7 / B2 lub B3 | 8 s: +30% Ataku, −20% obrony; 18 Ki; odn. 25 s. |
| B5 / Żelazna Wola | 10 / B4 | W Szale odporność na ogłuszenie. |
| B6 / Krew Legendy | 10 / B4 | Po pokonaniu wroga leczy 3% maks. życia. |
| B7 / Wściekłość | 13 / B5 | Szał trwa o 4 s dłużej i daje dodatkowe +10% Ataku. Wyklucza B8. |
| B8 / Kontrolowany Żar | 13 / B6 | Szał nie obniża obrony. Wyklucza B7. |
| B9 / Ostatni Płomień | 16 / B7 lub B8 | 5 s: pierwszy śmiertelny cios zostawia 1 punkt życia i leczy 30% maks. życia; 35 Ki; odn. 90 s. |
| C1 / Wybuch Ki | 2 / R | Eksplozja wokół postaci ×1,8, promień 150 j.; 15 Ki; odn. 8 s. |
| C2 / Żar | 4 / C1 | Żar rośnie o 50% szybciej i opada 2× wolniej. |
| C3 / Ognisty Oddech | 4 / C1 | Wybuch Ki podpala na 4 s (łącznie 40% Ataku). |
| C4 / Eksplozja Żaru | 7 / C2 lub C3 | Zużywa cały Żar: obszarowo ×(1,0 + Żar/50), do ×3,0 przy 100; 20 Ki; odn. 12 s. |
| C5 / Szybkie Rozżarzenie | 10 / C4 | Walka zaczyna się z 20 Żaru. |
| C6 / Nieugaszony | 10 / C4 | Przy 100 Żaru regeneracja Ki +50%. |
| C7 / Wulkan | 13 / C5 | Eksplozja Żaru: promień +50%. Wyklucza C8. |
| C8 / Detonator | 13 / C6 | Eksplozja Żaru: +25% obrażeń, promień −20%. Wyklucza C7. |
| C9 / Ognisty Kataklizm | 16 / C7 lub C8 | Kolumna ognia w dużym obszarze ×4,5 i podpalenie na 5 s; 35 Ki; odn. 30 s. |
| T / Forma Płomiennego Legendy | 20 / A9 lub B9 lub C9 | 20 s: +30% Ataku, Żar utrzymuje się na 100; aura jako osobny efekt; 50 Ki; odn. 120 s. |

Pary wykluczające: A7/A8, B7/B8, C7/C8. Dwadzieścia punktów nie wystarczy na wszystkie węzły; fabuła nie znosi tego ograniczenia. Wybór wyglądu broni nie zmienia tej tabeli.

---

# 16. Bestiariusz — 40 istniejących przeciwników

ŹRÓDŁO: art/production/enemies/roster.json, zgodne z dokumentem bestiariusza właściciela. Są to dane przeciwników, a nie instrukcja dodania spawnów do miast. Rozmieszczenie opisujemy jako przyszłe zadanie po ukończeniu kontynentów. Podane XP jest nagrodą zwykłego przeciwnika; nie dotyczy bossów projektu.

## Verdantia

| Nazwa / ID | Poz. | HP | ATK | DEF | XP | Zasięg / agresja |
| --- | --- | --- | --- | --- | --- | --- |
| Mchowy Szlamak / verdant-mchowy-szlamak | 1 | 73 | 5 | 4 | 16 | 90 / 250 |
| Cierniowy Wilk / verdant-cierniowy-wilk | 2 | 67 | 12 | 4 | 24 | 90 / 400 |
| Liściak Skrytobójca / verdant-lisciak-skrytobojca | 4 | 95 | 23 | 4 | 42 | 90 / 200 |
| Korzeniowy Pełzacz / verdant-korzeniowy-pelzacz | 6 | 255 | 20 | 13 | 60 | 160 / 300 |
| Grzybowy Zarodnik / verdant-grzybowy-zarodnik | 8 | 370 | 23 | 11 | 76 | 350 / 350 |
| Bursztynowa Osa / verdant-bursztynowa-osa | 10 | 238 | 39 | 10 | 80 | 300 / 450 |
| Skalny Jeleń / verdant-skalny-jelen | 12 | 594 | 39 | 28 | 118 | 100 / 300 |
| Leśny Pająk / verdant-lesny-pajak | 14 | 516 | 48 | 21 | 119 | 280 / 400 |
| Puchacz Pyłowy / verdant-puchacz-pylowy | 16 | 554 | 63 | 18 | 140 | 120 / 500 |
| Strażnik Ruin / verdant-straznik-ruin | 18 | 1448 | 60 | 58 | 218 | 100 / 300 |

### Mchowy Szlamak

Zachowanie: Błąka się w promieniu 300 j. od gniazda. Nie atakuje pierwszy; po zaczepieniu goni powoli, a po 6 s bez trafienia wraca i regeneruje HP. Zdolności: Oblepienie (zwarcie, CD 5 s): −20% szybkości gracza przez 3 s. Łup: Mchowa galaretka, Zielone ziele. Słabość w danych: Ogień +30% obrażeń.

### Cierniowy Wilk

Zachowanie: Poluje w grupach po 2–3. Okrąża cel i atakuje z flanki; przy HP poniżej 25% wycofuje się na 4 s. Zdolności: Skok na cel (CD 6 s): 120% ATK; Wycie (1× na walkę): wzywa 1 sojusznika z okolicy. Łup: Cierń wilka, Skóra wilcza. Słabość w danych: Obrażenia obszarowe (grupa).

### Liściak Skrytobójca

Zachowanie: Nieruchomy i niewidoczny w krzakach. Wyskakuje, gdy gracz wejdzie w 200 j.; po pierwszym ciosie ucieka i chowa się na 8 s. Zdolności: Cios z ukrycia (×2 obrażeń, tylko pierwszy atak); Krwawienie (3 s). Łup: Zielone ostrze, Sok liściaka. Słabość w danych: Ujawnia się po trafieniu obszarowym.

### Korzeniowy Pełzacz

Zachowanie: Ukryty pod ziemią. Wynurza się pod graczem, unieruchamia go i wraca pod ziemię na 4 s (nietykalny). Zdolności: Oplątanie (CD 10 s): unieruchomienie 2 s; Wybuch korzeni (obszar 120 j.). Łup: Żywy korzeń, Nasiona. Słabość w danych: Ogień; w chwili wynurzenia +25% obrażeń.

### Grzybowy Zarodnik

Zachowanie: Stacjonarny. Rzuca chmury zarodników w stronę gracza, nigdy się nie przemieszcza. Po śmierci wybucha chmurą. Zdolności: Chmura zarodników (CD 7 s): obszar 150 j., trucizna 5 s; Wybuch po śmierci. Łup: Zarodniki, Czerwony grzyb. Słabość w danych: Ogień +40%; szybkie zabicie z daleka.

### Bursztynowa Osa

Zachowanie: Lata nad celem, nurkuje i dystansuje się. Po 3 atakach odlatuje na 3 s. Poniżej 40% HP przyzywa 2 małe osy. Zdolności: Żądło (CD 3 s): lekka trucizna; Rój (1× na walkę): 2 małe osy. Łup: Bursztyn, Żądło osy. Słabość w danych: Obrażenia obszarowe.

### Skalny Jeleń

Zachowanie: Pasie się i jest nieagresywny do czasu ataku. Po zaczepieniu szarżuje w linii prostej. Zdolności: Szarża (CD 8 s): 150% ATK + ogłuszenie 1 s; Tupnięcie (obszar). Łup: Poroże, Skalna skóra. Słabość w danych: Po chybionej szarży odsłonięty 2 s (−30% DEF).

### Leśny Pająk

Zachowanie: Zastawia do 3 sieci w promieniu 300 j., wabi gracza i atakuje z dystansu. Poza siecią porusza się wolniej. Zdolności: Sieć: spowolnienie 40% przez 4 s; Plwocina (CD 6 s): trucizna. Łup: Jedwab pająka, Jad. Słabość w danych: Ogień niszczy sieci i zadaje +30%.

### Puchacz Pyłowy

Zachowanie: Aktywny nocą; w dzień ma 50% promienia agro. Krąży i nurkuje na cele z HP poniżej 60%. Zdolności: Nurkowanie (CD 5 s): 130% ATK; Pył w oczy: −25% celności na 4 s. Łup: Pióro puchacza, Pył. Słabość w danych: Po nurkowaniu wolniejszy przez 1 s.

### Strażnik Ruin

Zachowanie: Patroluje stałą trasę w ruinach. Po wykryciu blokuje ścieżkę; nie opuszcza obszaru (leash 500 j.). Zdolności: Cios młotem (CD 6 s, telegraf 1 s): 180% ATK; Kamienna skóra (CD 20 s): −40% obrażeń przez 4 s. Łup: Kamień runiczny, Fragment ruin. Słabość w danych: Obrażenia KI +25%.

Nie wszystkie opisane słabości mają obecnie wykonalny typ ataku w grze. Nowe toniki w tym projekcie usuwają statusy, ale nie tworzą automatycznie systemu obrażeń wodnych, zimna czy odporności procentowych. Takiego systemu nie należy zakładać na podstawie samego opisu bestii.

## Aetheria

| Nazwa / ID | Poz. | HP | ATK | DEF | XP | Zasięg / agresja |
| --- | --- | --- | --- | --- | --- | --- |
| Świetlik Pieczęci / aether-swietlik-pieczeci | 1 | 43 | 6 | 2 | 13 | 250 / 300 |
| Pergaminowy Strażnik / aether-pergaminowy-straznik | 2 | 84 | 10 | 4 | 24 | 300 / 300 |
| Kryształowy Motyl / aether-krysztalowy-motyl | 4 | 82 | 12 | 10 | 27 | 90 / 250 |
| Szmaragdowy Wąż / aether-szmaragdowy-waz | 6 | 196 | 24 | 10 | 57 | 100 / 350 |
| Duch Bibliotekarza / aether-duch-bibliotekarza | 8 | 211 | 25 | 4 | 59 | 250 / 300 |
| Złoty Skarabeusz / aether-zloty-skarabeusz | 10 | 510 | 30 | 31 | 100 | 90 / 300 |
| Lew Świątyni / aether-lew-swiatyni | 12 | 678 | 46 | 30 | 136 | 100 / 350 |
| Oko Wiedzy / aether-oko-wiedzy | 14 | 464 | 40 | 18 | 103 | 400 / 450 |
| Marionetka Rytuału / aether-marionetka-rytualu | 16 | 739 | 59 | 26 | 153 | 100 / 350 |
| Mgielny Żuraw / aether-mgielny-zuraw | 18 | 724 | 65 | 26 | 156 | 350 / 500 |

### Świetlik Pieczęci

Zachowanie: Dryfuje wokół wyznaczonej pieczęci. Strzela iskrą z dystansu i utrzymuje odległość, nie opuszcza strefy pieczęci. Zdolności: Iskra (CD 2,5 s): obrażenia KI. Łup: Pył światła. Słabość w danych: Obrażenia fizyczne +20%.

### Pergaminowy Strażnik

Zachowanie: Stoi w bibliotece. Po wykryciu rzuca runami z dystansu i przesuwa się za osłony. Zdolności: Runa (CD 4 s); Zapieczętowanie (CD 15 s): blokada umiejętności gracza na 2 s. Łup: Karta pergaminu. Słabość w danych: Ogień +30%.

### Kryształowy Motyl

Zachowanie: Łopocze po okolicy i nie atakuje pierwszy. Po trafieniu odbija część obrażeń w napastnika. Zdolności: Odbicie (pasywne): 15% obrażeń wraca; Pyłek: oślepienie 2 s. Łup: Skrzydło kryształowe. Słabość w danych: Obrażenia obszarowe i KI omijają odbicie.

### Szmaragdowy Wąż

Zachowanie: Czai się w trawie. Atakuje dwukrotnie i wycofuje się; nie ściga dalej niż 400 j. Zdolności: Ukąszenie: trucizna 5 s (do 3 stacków); Syk: −20% szybkości gracza. Łup: Szmaragdowa łuska. Słabość w danych: Obrażenia KI +20%.

### Duch Bibliotekarza

Zachowanie: Przenika przez regały (ignoruje kolizje) i dryfuje do gracza. Po pierwszej śmierci powraca raz z 30% HP. Zdolności: Uciszenie (CD 12 s): blokada umiejętności 3 s; Szept: −15% obrażeń gracza przez 4 s. Łup: Eter bibliotekarza. Słabość w danych: Obrażenia KI +50%, fizyczne −40%.

### Złoty Skarabeusz

Zachowanie: Maszeruje powoli w zwarciu. Po 3 otrzymanych trafieniach zwija się na 3 s (−70% obrażeń). Zdolności: Rozbicie bariery: usuwa osłonę gracza; Taran (CD 9 s). Łup: Złoty pancerz, Skarabeusz. Słabość w danych: Obrażenia KI +30%; po zwinięciu odkryty.

### Lew Świątyni

Zachowanie: Posąg aktywowany wejściem w strefę. Walczy do końca; nie goni dalej niż 450 j. i wraca na postument. Zdolności: Ryk (CD 14 s): strach 1,5 s; Pazur: 150% ATK. Łup: Kamień świątynny. Słabość w danych: Runa na karku: trafienie w plecy +25%.

### Oko Wiedzy

Zachowanie: Lewituje i prawie nie atakuje. Oznacza gracza i wzmacnia sojuszników; po 2 trafieniach ucieka. Zdolności: Znak (CD 10 s): +20% obrażeń od sojuszników; Promień skupienia (CD 6 s); Wzmocnienie: +15% obrażeń sojusznika. Łup: Soczewka wiedzy. Słabość w danych: Priorytetowy cel do zabicia.

### Marionetka Rytuału

Zachowanie: Agresywna, nigdy się nie wycofuje. Po zniszczeniu nici (poniżej 30% HP) traci część szybkości. Zdolności: Combo 3 ciosów; Nić energii (CD 12 s): przyciąga cel. Łup: Nić eteru, Maska rytuału. Słabość w danych: Obrażenia fizyczne +15%.

### Mgielny Żuraw

Zachowanie: Krąży nad sanktuarium, rzuca mgłę i zniża się do ataku. Ucieka poniżej 20% HP. Zdolności: Mgła: widoczność −50% przez 5 s; Szpon z powietrza (CD 5 s). Łup: Pióro mgły. Słabość w danych: Ataki dystansowe.

Nie wszystkie opisane słabości mają obecnie wykonalny typ ataku w grze. Nowe toniki w tym projekcie usuwają statusy, ale nie tworzą automatycznie systemu obrażeń wodnych, zimna czy odporności procentowych. Takiego systemu nie należy zakładać na podstawie samego opisu bestii.

## Nexus-9

| Nazwa / ID | Poz. | HP | ATK | DEF | XP | Zasięg / agresja |
| --- | --- | --- | --- | --- | --- | --- |
| Dron Zwiadowca / nexus-dron-zwiadowca | 1 | 37 | 6 | 2 | 12 | 250 / 450 |
| Pełzacz Serwisowy / nexus-pelzacz-serwisowy | 2 | 76 | 7 | 5 | 19 | 90 / 250 |
| Skaner Gąsienicowy / nexus-skaner-gasienicowy | 4 | 177 | 15 | 10 | 44 | 400 / 450 |
| Pająk Spawalniczy / nexus-pajak-spawalniczy | 6 | 196 | 26 | 10 | 60 | 150 / 350 |
| Wieżyczka Autonomiczna / nexus-wiezyczka-autonomiczna | 8 | 396 | 35 | 21 | 96 | 450 / 500 |
| Rój Nanitów / nexus-roj-nanitow | 10 | 272 | 30 | 10 | 72 | 90 / 350 |
| Pies Łowca / nexus-pies-lowca | 12 | 424 | 49 | 18 | 113 | 90 / 600 |
| Strażnik Rdzenia / nexus-straznik-rdzenia | 14 | 877 | 52 | 41 | 162 | 120 / 350 |
| Latarnia Plazmowa / nexus-latarnia-plazmowa | 16 | 616 | 72 | 21 | 159 | 450 / 500 |
| Kruk Danych / nexus-kruk-danych | 18 | 579 | 60 | 23 | 136 | 300 / 500 |

### Dron Zwiadowca

Zachowanie: Patroluje stałą trasę. Po wykryciu gracza piszczy i wzywa 1 sojusznika, następnie strzela krótkimi seriami. Zdolności: Wiązka (CD 3 s); Alarm (1× na walkę). Łup: Złom, Moduł optyczny. Słabość w danych: Obrażenia elektryczne +30%.

### Pełzacz Serwisowy

Zachowanie: Trzyma się innych maszyn i naprawia je. Sam atakuje tylko wtedy, gdy nie ma kogo naprawiać. Zdolności: Naprawa (CD 6 s): 5% HP/s sojusznikom w 200 j.; Kleszcze. Łup: Zestaw naprawczy. Słabość w danych: Priorytetowy cel; elektryczne +30%.

### Skaner Gąsienicowy

Zachowanie: Wolny. Utrzymuje dystans 300 j. i cofa się, gdy gracz podejdzie. Zdolności: Wiązka skanująca (CD 5 s): rosnące obrażenia przy kolejnych trafieniach; Namierzenie: +20% obrażeń następnego ataku. Łup: Gąsienica, Soczewka. Słabość w danych: Martwy kąt z tyłu +25%.

### Pająk Spawalniczy

Zachowanie: Wspina się po konstrukcjach i spada na cel. Zostawia strefy gorącego metalu. Zdolności: Łuk spawalniczy (CD 5 s); Strefa żaru: obrażenia przez 4 s. Łup: Elektroda, Złom. Słabość w danych: Obrażenia elektryczne +20%.

### Wieżyczka Autonomiczna

Zachowanie: Nieruchoma. Obraca się 90°/s, więc można ją obejść z flanki. Strzela seriami; po 12 strzałach przegrzewa się. Zdolności: Seria 3 pocisków (CD 4 s); Przegrzanie: wyłączona na 3 s. Łup: Cewka, Lufa. Słabość w danych: Flankowanie i przegrzanie.

### Rój Nanitów

Zachowanie: Po otrzymaniu obrażeń rozdziela się na 2 części po 40% HP (maks. 1×). Jeśli obie żyją po 6 s, łączą się z powrotem. Zdolności: Nanoprzeżarcie: −10% DEF gracza (do 3 stacków). Łup: Nanopył. Słabość w danych: Obrażenia obszarowe, EMP.

### Pies Łowca

Zachowanie: Wybiera cel z najniższym HP w grupie i goni go do końca; ignoruje innych. Zdolności: Skok (CD 6 s); Szarpnięcie: 120% ATK. Łup: Siłownik, Czujnik. Słabość w danych: Ogłuszenia i spowolnienia.

### Strażnik Rdzenia

Zachowanie: Chroni wyznaczony obiekt; nie goni dalej niż 500 j. Poniżej 50% HP aktywuje tarczę plazmową. Zdolności: Tarcza plazmowa (CD 25 s): absorbuje 25% max HP; Cios impulsowy (CD 6 s). Łup: Rdzeń energii, Płyta pancerna. Słabość w danych: Obrażenia elektryczne zdejmują tarczę 2× szybciej.

### Latarnia Plazmowa

Zachowanie: Wolno dryfuje. Ładuje wyładowanie przez 2,5 s (widoczne ostrzeżenie), które trzeba przerwać lub uniknąć. Zdolności: Wyładowanie plazmy (CD 9 s): 250% ATK, obszar; Iskra. Łup: Rdzeń plazmy. Słabość w danych: Przerwanie ładowania ogłusza ją na 2 s.

### Kruk Danych

Zachowanie: Lata wysoko. Zakłóca interfejs i oznacza gracza maszynom; ucieka poniżej 30% HP. Zdolności: Zakłócenie (CD 14 s): ukrywa minimapę na 4 s; Znak łowcy: +15% obrażeń maszyn. Łup: Pamięć danych. Słabość w danych: Obrażenia elektryczne +30%.

Nie wszystkie opisane słabości mają obecnie wykonalny typ ataku w grze. Nowe toniki w tym projekcie usuwają statusy, ale nie tworzą automatycznie systemu obrażeń wodnych, zimna czy odporności procentowych. Takiego systemu nie należy zakładać na podstawie samego opisu bestii.

## Pyra

| Nazwa / ID | Poz. | HP | ATK | DEF | XP | Zasięg / agresja |
| --- | --- | --- | --- | --- | --- | --- |
| Węgielek / pyra-wegielek | 1 | 61 | 7 | 3 | 16 | 90 / 250 |
| Ognista Salamandra / pyra-ognista-salamandra | 2 | 67 | 12 | 3 | 24 | 100 / 400 |
| Popielny Wilk / pyra-popielny-wilk | 4 | 122 | 18 | 6 | 40 | 90 / 450 |
| Skalny Berserker / pyra-skalny-berserker | 6 | 255 | 28 | 11 | 70 | 100 / 350 |
| Magmowy Krab / pyra-magmowy-krab | 8 | 396 | 25 | 28 | 83 | 100 / 300 |
| Żarowy Nietoperz / pyra-zarowy-nietoperz | 10 | 238 | 36 | 10 | 76 | 100 / 500 |
| Golem Ruin / pyra-golem-ruin | 12 | 848 | 53 | 40 | 165 | 120 / 300 |
| Płomień-Duch / pyra-plomien-duch | 14 | 413 | 60 | 12 | 124 | 400 / 450 |
| Byk Areny / pyra-byk-areny | 16 | 1109 | 68 | 36 | 201 | 100 / 400 |
| Skorpion Obsydianowy / pyra-skorpion-obsydianowy | 18 | 869 | 75 | 44 | 184 | 150 / 400 |

### Węgielek

Zachowanie: Powoli toczy się do celu. Po śmierci eksploduje (40% ATK w 120 j.). Zdolności: Kontakt ognia: palenie 3 s; Wybuch po śmierci. Łup: Węgiel. Słabość w danych: Woda/zimno +30%.

### Ognista Salamandra

Zachowanie: Szybko biega i zostawia płonący ślad na 3 s. Unika walki z grupami. Zdolności: Ugryzienie: palenie 3 s; Ślad ognia. Łup: Łuska salamandry. Słabość w danych: Woda/zimno +30%.

### Popielny Wilk

Zachowanie: Stado po 3. Wyłania się z popiołu i atakuje z flanki; poniżej 30% HP chowa się w popiele i regeneruje przez 5 s. Zdolności: Skok (CD 6 s); Obłok popiołu: widoczność −30% przez 4 s. Łup: Popielne futro. Słabość w danych: Obrażenia obszarowe.

### Skalny Berserker

Zachowanie: Atakuje bez wycofania. Im mniej HP, tym więcej obrażeń (do +40% poniżej 30% HP). Zdolności: Młot (CD 5 s); Wściekłość (poniżej 50% HP): +20% szybkości ataku. Łup: Skalny kastet. Słabość w danych: Ogłuszenia; zabić szybko.

### Magmowy Krab

Zachowanie: Ustawia się bokiem. Od frontu przyjmuje −60% obrażeń, z tyłu i boków jest podatny. Zdolności: Kleszcze (CD 5 s); Zalew magmą: strefa 4 s. Łup: Magmowy pancerz. Słabość w danych: Atak z tyłu +40%; woda.

### Żarowy Nietoperz

Zachowanie: Roje po 3. Krążą nad kraterami i atakują nurkując, po czym unikają kontrataku. Zdolności: Nurkowanie (CD 4 s); Iskry: palenie 2 s. Łup: Skrzydło żaru. Słabość w danych: Obrażenia obszarowe.

### Golem Ruin

Zachowanie: Powolny, ciosy telegrafowane 1,5 s. Poniżej 50% HP odrzuca odłamki w obszarze. Zdolności: Miażdżenie (CD 7 s): 220% ATK; Odłamki (obszar). Łup: Obsydian. Słabość w danych: Obrażenia KI +20%.

### Płomień-Duch

Zachowanie: Unosi się nad areną, trzyma dystans i rzuca kule. Po śmierci zostawia strefę ognia na 5 s. Zdolności: Kula ognia (CD 3,5 s); Pierścień ognia (CD 12 s). Łup: Esencja płomienia. Słabość w danych: Woda/zimno +40%.

### Byk Areny

Zachowanie: Tupie przez 1 s, potem szarżuje w linii prostej. Po chybieniu uderza w ścianę i ogłusza się na 2,5 s. Zdolności: Szarża (CD 9 s): 200% ATK + ogłuszenie; Tupnięcie. Łup: Róg areny. Słabość w danych: Unik szarży = okno na atak.

### Skorpion Obsydianowy

Zachowanie: Zakopuje się w piasku i wynurza tuż obok gracza. Trucizna kumuluje się. Zdolności: Żądło: trucizna (do 5 stacków); Pułapka piaskowa. Łup: Szkło obsydianowe. Słabość w danych: Woda/zimno +20%; ogon pęka po 3 trafieniach.

Nie wszystkie opisane słabości mają obecnie wykonalny typ ataku w grze. Nowe toniki w tym projekcie usuwają statusy, ale nie tworzą automatycznie systemu obrażeń wodnych, zimna czy odporności procentowych. Takiego systemu nie należy zakładać na podstawie samego opisu bestii.

---

# 17. Sceny, dialogi i konsekwencje

Poniższe sceny są wzorcem tonu i dramaturgii. Zachowują sprawczość gracza, nie próbują uzasadnić każdego systemu objaśnieniem technicznym. Wydarzenie ma pokazać relację przez działanie, a dopiero potem wyjaśnić jej historię. Każdą dłuższą rozmowę można zatrzymać i wznowić; kluczowy dowód trafia do dziennika niezależnie od pominięcia tekstu.

## Pierwszy wieczór w Zielonej Przystani

Miejsce i etap: O-V05 / gospoda Liny.

Lina stawia na stole zupę. W głębi sali dziecko próbuje rozświetlić mały kamień. Światło nie przychodzi. Przez chwilę wszyscy patrzą na własne dłonie. Aira wstaje, ale zamiast przywołać KI, bierze zwykłą lampę.

Lina: „Zupa nie potrzebuje pozwolenia świata, żeby stygnąć. Pomóż mi ją roznieść”. Aira: „Nie musicie umieć tego wyjaśnić. Na razie wystarczy, że będziemy się widzieć”.

Udział gracza: Gracz może powiedzieć: „Ja coś słyszałem” albo najpierw pomóc rozdać lampy. Aira odpowie dopiero po wykonaniu pomocy, aby niezwykłość bohatera nie odebrała sceny mieszkańcom.

Powracający motyw: Po Ciszy dziecko nie nazywa bohatera zbawcą. Pyta, czy jutro lampa też będzie działała. Zwykła lampa staje się drobnym motywem powracającym w finale.

## Stół bez miejsca honorowego

Miejsce i etap: M03 / Wyspa Pierwszego Echa.

Delegaci spierają się o to, gdzie usiąść. Nima odwraca mapę i kładzie ją na ziemi. Wszyscy muszą uklęknąć albo usiąść na skrzyniach. Żadna strona stołu nie wskazuje północy.

Kaena: „Jeśli mamy walczyć, powiedzmy od razu z kim”. LYRA-7: „Nie znamy jeszcze zbioru przyczyn”. Sora: „A ja nie wiem, czy wszystkie przyczyny chcą zostać nazwane”. Aira: „Zacznijmy od tego, co naprawdę widzieliśmy”.

Udział gracza: Gracz wybiera jedną relację do wysłuchania jako pierwszą; pozostałe nie znikają. Dziennik zaznacza fakty, hipotezy i sprzeczności osobno.

Powracający motyw: Ta sama animacja mapy wraca po M16, już z czterema podpisami. Zmiana wynika z relacji, nie z magicznego przedmiotu.

## Rozmowa z ocalałą

Miejsce i etap: C-A2 / dom poza dawną linią powodzi.

Aira przygotowała przemowę, lecz właścicielka domu prosi ją, żeby najpierw pomogła przenieść ciężką ławę. Dopiero podczas pracy wskazuje poziom wody na ścianie.

Ocalała: „Nie potrzebuję, żebyś powiedziała, że nie wiedziałaś. Potrzebuję, żeby na następnej mapie był mój dom”. Aira: „Będzie. I zostanie tam również moja pierwsza pomyłka”.

Udział gracza: Gracz może zapytać o pomoc materialną albo o zapis świadectwa. Nie ma opcji wymuszenia przebaczenia i nie istnieje ukryty test dobrego zakończenia tej rozmowy.

Powracający motyw: Naprawiona droga pozostaje widoczna w epilogu; dom nie zostaje nagle warsztatem gracza ani nagrodą za czyjąś krzywdę.

## Oferta Veyra

Miejsce i etap: M12 / neutralna projekcja.

W sali nie ma tronu. Veyr układa cztery krzesła i pokazuje model miasta, w którym nikt nie spóźnił się na ewakuację. Przy każdym uratowanym domu świeci imię.

Veyr: „Każda z tych osób żyje, bo ktoś nie czekał na zgodę wszystkich”. Gracz: „A kto powiedział im, że nigdy nie będą mogli odejść?”. Veyr: „Powrót do zagrożenia nie jest wolnością. Jest błędem, któremu umiem zapobiec”.

Udział gracza: Gracz może przyznać mu rację w kwestii ratunku, zażądać prawa wyjścia albo zakończyć prezentację. Przyznanie konkretnej racji nie oznacza zgody na przymus i nie zamyka dobrego finału.

Powracający motyw: Antagonista nie szydzi. Najgroźniejszy jest wtedy, kiedy potrafi pokazać prawdziwy sukces swojego rozwiązania.

## Eko-0 odmawia

Miejsce i etap: S-N04 / warsztat.

Na ekranie pojawia się polecenie testu. Eko-0 stoi nieruchomo i nie przesyła potwierdzenia. Technik sięga do przełącznika awaryjnego. Gracz może poprosić, aby zaczekał.

Eko-0: „Zakończyłem obliczenia. Rozumiem cel. Nie chcę wziąć udziału”. Technik: „To zostawi nam brakującą próbkę”. LYRA-7: „Zapiszmy więc brak próbki. To też jest wynik”.

Udział gracza: Po odmowie test kończy się prawidłowo. Dalsza rozmowa może wyjaśnić obawy, ale nie zmienia odmowy w zagadkę do obejścia perswazją.

Powracający motyw: Nowa sieć z M20 pokazuje stan „odmowa” jako prawidłowy zielono obrysowany dokument, opisany także tekstem. Motyw trafia do finałowego wyłączenia kontroli.

## Przysięga po ratunku

Miejsce i etap: C-K3 / dziedziniec Twierdzy.

Kaena zaczyna przemowę w dawnym rytmie klanowej pieśni, ale zatrzymuje się przed wersem o posłuszeństwie. Zamiast dopisać nowy wers sama, prosi o propozycje ludzi stojących na dziedzińcu.

Kaena: „Obiecywałam, że nigdy się nie cofnę. Dzisiaj obiecuję coś trudniejszego: zawrócę, jeśli ktoś został z tyłu”. Rokan: „A jeśli przez to przegramy?”. Kaena: „Wtedy przestaniemy nazywać każdą przegraną hańbą”.

Udział gracza: Gracz może poprzeć treść albo zapytać o granice rozkazu. Zastrzeżenie nie obniża zaufania: pokazuje, że nowa zasada ma działać również wobec Kaeny.

Powracający motyw: Mieszkańcy nie klaszczą od razu. Najpierw ktoś pyta, czy nowa zasada obejmuje również obcy klan. Dopiero odpowiedź zamyka scenę.

## Przed ostatnim rejsem

Miejsce i etap: M22 / port.

W porcie czekają skrzynie przygotowane przez ludzi z pobocznych zadań. Jeśli gracz im nie pomógł, skrzynie noszą znaki Ligi, a nie brakuje ich wcale. Obecność osobistych historii zmienia autorów pomocy, nie możliwość finału.

Nima: „Kiedyś chciałam znaleźć jedną drogę, na której nic się nie zgubi. Teraz wolę mieć kilka i wiedzieć, kto na nich czeka”.

Udział gracza: Gracz widzi podsumowanie: ochrona portów gotowa, świadectwa zabezpieczone, opcjonalne zgody sojuszników 0–4. Potwierdzenie rejsu wyjaśnia, że po finale świat pozostaje dostępny.

Powracający motyw: Nie wykorzystujemy tej sceny do zawstydzania gracza nieukończonymi zadaniami. Może wrócić do wątków osobistych po podstawowym zakończeniu, a wariant finału obejrzeć z zapisu kontrolnego.

## Ostatnia odpowiedź

Miejsce i etap: M24 / Jądro.

Veyr otrzymuje pierwszą odmowę, której nie może skasować. Świat nie rozpada się natychmiast. Na mapie zapalają się małe lokalne punkty — nie jeden ogromny promień bohatera.

Veyr: „Nie potrafię zagwarantować, że nie popełnicie tego samego błędu”. Gracz: „Nie proszę o gwarancję. Proszę, żebyś nie odbierał nam możliwości naprawy”.

Udział gracza: Wybór ustroju sieci następuje po walce. Opis podaje koszt i zaletę każdej opcji. Gra nie oznacza ich kolorem dobra i zła, ale wszystkie muszą chronić prawo odmowy.

Powracający motyw: Epilog wraca do lampy w gospodzie. Tym razem dziecko pyta nie o to, czy świat pozwoli ją zapalić, tylko komu ma ją zanieść.

## Macierz trwałych konsekwencji

| Decyzja | Zapis | Widoczny rezultat |
| --- | --- | --- |
| Podpisy, motto, nazwa własna | origin.signature / origin.motto | Listy i pamiątka używają własnego określenia gracza. Bez premii liczbowej. |
| Publikacja świadectw | witness.<id>.consent = private/public/redacted | Wystawa pokazuje uzgodniony zakres danych, bez kasowania dowodu. |
| Rozwiązanie lokalnego sporu | quest.<id>.choice = A/B | Detal krajobrazu, rozmowa NPC i list z wybranego rozwiązania. |
| Dobrowolna zgoda sojusznika | ally.<id>.consent = true | Cztery zgody udostępniają wariant Cichego Strażnika. |
| Porządek nowej sieci | ending.model = distributed/pact/adviser | Epilogi i wygląd J-12, zawsze te same statystyki. |
| Ponowne obejrzenie finału | chronicle.replayEnding | Osobna kronika wariantów, bez ponownego złota, XP i przedmiotu. |

---

# 18. Balans: wyliczenia i scenariusze kontroli

Kontrola XP: własny prolog 480; kampania wspólna 9400; przykładowe 12 pobocznych (S-01, S-03, S-05 na każdym kontynencie) 3760. Razem 13640 XP, bez zabijania zwykłych potworów. Jeszcze przed M23 gracz ma 12400 XP, więc osiąga poziom 20 wymagający 12 160. To jedna sprawdzona ścieżka, nie obietnica, że dowolne 12 najwcześniejszych zadań wystarczy. Dziennik musi sugerować późniejsze zadania o odpowiedniej wartości.

Kontrola monet tej samej ścieżki: prolog 200, główne 3325, wybrane poboczne 1080; razem 4605, plus istniejące 20 monet startowych. Nie liczymy skupu łupów, osobistych historii ani kontraktów. Docelowy komplet: broń T6 1200, pancerze T6 1360, J-11 700, J-12 z finału 0 = 3260. Pełne ulepszenia nowych części: 870 opłat plus materiały; nie są wymagane do ukończenia. Zostaje budżet na podstawowe zakupy i część podróży, lecz materiały i nadmiar usług wymagają dodatkowych wypraw lub rzemiosła. Przed finałem rolę J-12 pełni dowolny tańszy pierścień; nie zakładamy dostępu do nagrody wcześniej.

Przykład obrażeń bez pasywek: Planetarny poziom 10 ma 48 ATK. W-V4 daje +21, razem 69. Zwykły atak ×1 przeciw DEF 24: 69 − 12 = 57 obrażeń. Istniejące Ostrze strażnika +8 daje 44 przeciw tej samej obronie. To kontrola sensu zmiany broni, nie pomiar całego DPS z kombinacją trzech ciosów i trafieniami krytycznymi.

Przykład maksymalnego wyposażenia bez pasywek: Planetarny na 20 ma 809 HP, 126 KI, 88 ATK, 51 DEF. Broń W-V6 +3: +40 ATK i +8 KI. Komplet pancerza T6 +2 każdy: +36 DEF, +105 HP. J-11 i J-12 razem: +50 HP, +28 KI, +3 DEF, +1 pp krytyka i +0,3 KI/s. Wynik: 964 HP, 162 KI, 128 ATK, 90 DEF. Bez premii za komplet. Kontrola finału: podstawowy cios Veyra 140 − 90/2 = 95 obrażeń; postać przeżywa około 11 takich trafień bez leczenia. Cios postaci przeciw DEF 56 daje 100 obrażeń przed seriami i krytykiem. Liczby wymagają testu ruchu i zdolności, nie tylko porównania puli HP.

Błędne założenie do uniknięcia: HP Planetarnego poziom 20 to 125 + 36 × 19 = 809, a nie 845. Wszystkie tabele liczone są od L−1. Ta zasada obowiązuje również przy dodatkach KI i obrony. Nowy katalog nie zmienia przyrostów ras.

| Próba | Warunek zaliczenia | Ryzyko |
| --- | --- | --- |
| Cztery rasy, brak mikstur | Każdy boss do pokonania bez wybranej gałęzi, przy przeciętnym sprzęcie poziomu. | Niektóre kity mają krótszy zasięg i mniej odporności. |
| Słabszy sprzęt | Finał możliwy z bronią T5 i mieszanką T4/T5 w opcji Dostępna Przygoda. | Nie ustanawiać obowiązkowego grindwallu T6. |
| Wybór bez walki | Quest ma tyle samo XP/monet co rozwiązanie z walką. | XP przeciwników pozostaje dodatkiem, nie bazą bilansu kampanii. |
| Brak monet | Powrót do domu i główna fabuła pozostają dostępne. | Nie dopuścić do blokady przez opłaty portowe. |
| Maksymalna reputacja | Zniżka nie tworzy zysku na odsprzedaży. | Ceny dawnych przedmiotów mają inne współczynniki. |
| Przenoszenie ulepszonej broni | Dokładnie jeden egzemplarz zachowuje upgrade przy depozycie, handlu i reloadzie. | Nowe ID egzemplarzy wymagają migracji ze starych liczników. |

---

# 19. Plan wdrożenia bez naruszania obecnej gry

Ten dokument nie dodaje spawnów ani nie aktywuje żadnego questu. Kolejność wdrożenia musi respektować zleconą budowę miast i późniejsze tworzenie zewnętrznych stref. Mapa i globus zachowują wspólną geometrię; scenariusz wskazuje funkcje lokacji, nie nowe arbitralne współrzędne.

| Etap | Zakres | Odbiór |
| --- | --- | --- |
| A. Jedno miasto | Zielona Przystań, sześć usług, odtwarzalne wejścia i depozyt. | Bez wrogów, poprawne zapisy, czytelność na telefonie. |
| B. Fundament questów | Nowy dziennik, definicje etapów, flagi wyborów, jednorazowe nagrody i migracje dawnych zadań. | Wczytanie starych postaci bez podwójnej wypłaty i bez utraty ich postępu. |
| C. Prolog jednej rasy | O-V01–06 oraz jedna zewnętrzna trasa po osobnej akceptacji spawnów. | 90–120 min gry bez narzędzi debugowania i bez brakujących NPC. |
| D. Ekwipunek | Egzemplarze, nowe sloty, porównanie statystyk, receptury, transakcje. | Brak duplikacji, jasna migracja sword/vest/upgrade i zajętych miejsc. |
| E. Akt I | M01–04, podróże, pierwsza wyspa, B-01 i cztery poboczne historie. | Pełna pętla od początku bez wymuszania rasy i konkretnego builda. |
| F. Pozostałe pochodzenia | Trzy prologi i indywidualne dialogi już wspólnego aktu. | Równy XP/gold, odmienna treść, brak kopiowania tożsamości NPC. |
| G. Akty II–VI | Pozostałe zadania, osiem bossów, sojusznicy i epilogi. | Wszystkie bramki poziomu osiągalne bez powtarzalnego farmienia. |
| H. Odbiór kampanii | Testy funkcjonalne, mobilne, wydajnościowe, dostępności i balansowe. | Osobna zgoda właściciela przed scaleniem i publikacją. |

## Kontrakt danych zadania

Definicja: id, version, type, requiredLevel, prerequisites, giverId, factionId, stages, objectiveType, targetId, quantity, guaranteedSource, choices, flags, rewards, replayPolicy. Stan postaci: stageId, counters, choiceId, claimed, objectiveReceipts. Liczniki używają zdarzeń z unikalnym eventId, aby wejście do miasta albo ponowne wczytanie sceny nie naliczało celu drugi raz. Stan „odebrano nagrodę” zapisuje się razem z walutą i przedmiotem.

Cele: talk, visit, inspect, deliver, craft, equip, train, rescue, solve, defeatBoss, consent. Cele visit/inspect nie mogą zaliczać się z samego otwarcia mapy; wymagają wejścia w obszar albo interakcji z obiektem. Cele defeatBoss korzystają z identyfikatora konkretnego spotkania, a nie liczby zabitych ogólnych przeciwników. Odtwarzalny klucz nigdy nie pochodzi z niegwarantowanej tabeli dropu.

Wybory: każda opisana para ma zapis quest.<ID>.choice = A/B, z tekstem i skutkami widocznymi przed ostatecznym zatwierdzeniem. Ważne zgody świadków i sojuszników mają osobne flagi. Wejście do następnego aktu nie odczytuje ukrytej sumy punktów moralności. Zlecenie zakończenia nie może zużyć przedmiotu należącego do innego slotu postaci.

## Migracja i bezpieczeństwo

Nie zmieniać bieżącego formatu zapisu wyłącznie na podstawie tej księgi. Nowy schemat powinien mieć osobną wersję, surową kopię odzyskiwania i walidację danych. Stare sword i vest stają się jednym rozpoznawalnym egzemplarzem z zachowaniem założenia oraz upgrade. Licznik wielu mieczy wymaga jednoznacznego wskazania, który egzemplarz jest ulepszony; nie kopiować flagi na wszystkie sztuki. Nowsze nieznane zapisy pozostają nietknięte. Chronić konflikty dwóch kart.

Lokalny system nie daje gwarancji uczciwego handlu między graczami. Projekt ekonomii nie upoważnia do dodania rynku sieciowego, PvP, wspólnych banków ani serwerowego depozytu. Prywatna przestrzeń /test pozostaje osobnym systemem i nie jest miejscem przechowywania danych gracza. Nowa fabuła nie zmienia uprawnień usług zewnętrznych.

## Odbiór zawartości

Każdy quest: nowa postać, postać po migracji, przerwanie na każdym etapie, reload w środku rozmowy, zmiana aktywnej postaci, pełen plecak, brak monet, śmierć poza miastem, powtórne kliknięcie nagrody, dwie karty, brak docelowego przedmiotu, wyjście przed ostateczną decyzją. Każdy boss: cztery rasy, dotyk w obu orientacjach, brak doskoku, tekstowe telegrapy, ponowienie fazy i zachowane klucze. Każda receptura: brak składnika, pełny wynik, ulubiony/założony egzemplarz, ponowny odbiór i przerwana transakcja.

---

# 20. Źródła, decyzje do podjęcia i dalsze sezony

## Źródła z repozytorium

| Ścieżka źródłowa | Wykorzystanie |
| --- | --- |
| docs/design/RASY_I_ETAPY.md | Tożsamości czterech ras i rozdzielenie koncepcji od implementacji. |
| docs/design/data/character-progression-1-20.json | Bazy ras, przyrosty, wszystkie 116 węzłów; historyczne meta.status nie jest stanem aktualnego wdrożenia. |
| src/game/kit/nodes.generated.ts; kit/balance.ts; kit/progression.ts | Kontrola nazw, szybkości, punktów, zależności i wykluczeń. |
| docs/DECISIONS.md; docs/GAMEPLAY-RACES-AND-MONSTERS.md | Późniejsze zatwierdzenia właściciela i lista ograniczeń systemów. |
| art/production/enemies/roster.json; docs/design/BESTIARY-OWNER-2026-10-22.html | 40 przeciwników, statystyki, łupy i zachowania. |
| src/game/session.ts | Cztery obecne przedmioty, ich ceny, próg XP, baza mikstury i zachowanie lokalnej sesji. |
| src/game/world/worlds.ts; world/regions/*.json | Nazwy miast i mieszkańców. |
| docs/PLANET-GEOMETRY-2026-10-22.md | Superior, 80 000 jednostek, cztery stolice i sześć wysp. |
| docs/VERDANTIA-FUNCTIONAL-CITY-2026-10-23.md; docs/CITY-INTEGRATION-CONTRACT-2026-10-23.md | Podział usług i bezpieczne miasto oraz zakres pracy nad wspólnymi mechanikami. |

Punkt odniesienia: commit 5bb495c7bfce311077bf081cd27b636e577dcdcf. Pliki źródłowe mają SHA-256 w dołączonym manifest.json. Nie przedstawiamy oryginalnych ilustracji PDF ani cudzych grafik w tej księdze. Okładka i ornamenty są prostą autorską grafiką wektorową generowaną kodem; prawa do istniejących zasobów gry pozostają osobną sprawą.

## Decyzje właściciela przed produkcją treści

Zaakceptować lub zmienić temat Chóru, tożsamość Veyra i trzy warianty epilogu.

Wybrać skalę pierwszej dostawy: jeden prolog i Akt I przed pełną kampanią.

Zatwierdzić liczbę nowych slotów oraz zasady migracji egzemplarzy; tabela nie jest poleceniem zmiany działającego zapisu.

Przyjąć liczby katalogu jako start do testów albo określić inny pułap siły sprzętu.

Zatwierdzić nazwy nowych miast, wysp i frakcji; istniejących stolic oraz ras nie zmieniono.

Oddzielnie dopuścić rozmieszczenie potworów poza miastami po zakończeniu kontynentów.

Ustalić odbiór fizycznych urządzeń, grafiki, dźwięku i tempa. Dopiero osobna decyzja może uruchomić scalanie i publikację.

## Dalszy rozwój bez unieważniania finału

Sezon II — Morze między głosami: Liga odkrywa osady, które nie należały do dawnego Chóru. Konflikt dotyczy prawa do pozostania poza siecią, nie powrotu Veyra jako tego samego przeciwnika. Rozwój poziomy: nowe receptury alternatywne, podróżnicze narzędzia, historie portów. Bez automatycznego podnoszenia poziomu i zastępowania wszystkich nagród pierwszej kampanii.

Sezon III — Dziedzice decyzji: skutki wybranego modelu sieci stają się widoczne podczas lokalnych sporów. Wariant rozproszony mierzy się z brakiem koordynacji, Pakt z przewlekłością narad, Cichy Strażnik z pokusą ponownego przyznania uprawnień doradcy. Każda wersja ma własne trudności, lecz żadna nie okazuje się z definicji fałszywym zakończeniem.

Wspólny kierunek: świat pamięta decyzje bohatera poprzez ludzi, budynki, listy i trasy. Następny rozdział nie resetuje miast do katastrofy tylko po to, aby stworzyć nową listę przeciwników.

## Nowe dziedzictwa ras — zlecenie 28.10.2026

[Pełne źródło właściciela](design/racial-development-owner-2026-10-28.txt)
wprowadza osobne identyfikatory H-V01–06, H-A01–06, H-N01–06 i H-P01–06.
Nie utożsamiać ich z samymi projektowymi nazwami O-V/O-A/O-N/O-P ani z zakończeniem
M24. Dziedzictwa są lokalnymi historiami czterech kultur i nie oznaczają
pokonania Veyra. Przewidziano 2100 XP za sześć rozdziałów jednej rasy, równe
nagrody za odmienne decyzje, sześć projektów i sześć etapów broni osobistej.
Ten zapis wymagań **nie jest deklaracją zaimplementowania rozdziałów i broni**.
Stosy `potion/tusk/sword/vest` pozostają niezmienione. Nowa osobista broń jest
unikalnym obiektem `development.heritage.weapon`, a istniejący slot `weapon`
przyjmuje także `heritage`. Broń ma UUID, właściciela klucza slotu, rasę, stopień,
nazwę, historię i lokalizację plecak/depozyt. ATK 8/10/12/14/16/18 wchodzi przez
`gear.attack` tylko po założeniu. Stare `upgrade` działa wyłącznie na `sword`;
interfejs pokazuje porównanie przed założeniem. Pierwsze rozdziały czterech ras
wydają własną broń, zaś pełna legalna ścieżka stopni 2–6 nadal wymaga odbioru
późniejszych etapów. Transfer wymaga własnej otwartej skrzyni i rzeczywistej
bliskości. Nie wolno wczytać cudzej broni do innego slotu.

<a id="ekonomia-wdrożona--12112026"></a>

## Ekonomia przedmiotów — drop, sklep i crafting (wdrożone 12.11.2026)

**Status: wdrożone do runtime (`GameSession`), nie tylko specyfikacja.** Decyzja właściciela z
12.11.2026: *„słabsze przedmioty do kupna w sklepie za wygórowane ceny, by trzeba było trochę pograć,
żeby móc kupić; słabsze przedmioty możliwe do zdobycia z dropu — drop ma być rzadki; reszta lepszych
przedmiotów z craftu rozbudowanego”*. Ten dokument opisuje cały system: zasady, liczby, formuły,
pliki i sposób regeneracji. Liczby pochodzą z pomiaru kodu (`tsx`, import `src/game/items/*`), nie z
szacunku.

---

### 1. Trzy filary w jednym zdaniu

| Filary | Co obejmuje | Rzadkość | Źródło |
| --- | --- | --- | --- |
| **Drop** | tylko słabe przedmioty | common / uncommon | rzadki łup z potworów (2% na kill) |
| **Sklep** | tylko słabe przedmioty | common / uncommon | kupiec, wygórowana cena (4×, min poziom×60) |
| **Crafting** | cały lepszy sprzęt | rare / epic / legendary | 265 receptur, materiały + monety |

Zasada przewodnia: **drop i sklep to podstawy, crafting to progresja.** Lepszy sprzęt nigdy nie
dropi i nigdy nie jest w sklepie — trzeba go wytworzyć. Dzięki temu łup jest miłym bonusem, a nie
głównym źródłem ekwipunku, a zakupy wymagają odgrania kilku walk.

### 2. Liczby (pomiar z kodu, 12.11.2026)

| Wielkość | Wartość |
| --- | --- |
| `ITEM_CATALOG` (pełny katalog V2) | **366** |
| Przedmioty ze statystykami (`stats`) | 202 |
| Klucze fabularne (`quest`, nigdy nie dropią / nie w sklepie) | 12 |
| Materiały katalogowe (`category: material`, składniki craftu) | 86 |
| `MATERIALS` — loot materiałowy z 40 potworów (tylko sprzedaż) | **57** |
| Rzadkość: common / uncommon / rare / epic / legendary | 66 / 74 / 99 / 67 / 60 |
| Słabe przedmioty mogące dropić (`isLootable`) | **128** |
| Słabe przedmioty w sklepie (`isShopItem`) | **85** |
| Lepsze przedmioty tylko z craftu (rare+, bez quest) | **226** |
| `CRAFTING_RECIPES` razem | **265** (140 bazowych + 125 wygenerowanych) |
| Pokrycie lepszych przedmiotów recepturami | **226 / 226** |
| Potwory (`LOOT_MONSTERS`, bez minionów) | 40 |
| Potwory z niepustą pulą słabego dropu | 24 |
| `DROP_CHANCE` (szansa na kill) | **0.02** (było 0.08) |
| `SHOP_MARKUP` (mnożnik ceny sklepu) | **4** |
| Zakres cen sklepu (poziom 1–18) | 60 – 840 monet |

Uwaga o dwóch rodzajach „materiałów”: `MATERIALS` (57) to surowce wypadające z potworów, które
**sprzedaje się** kupcowi (`sell = round(2 + 1.5×poziom)`); materiały katalogowe (86) to pozycje
`category: material` używane jako **składniki receptur**. To osobne zbiory o osobnych rolach.

### 3. Rzadkość i poziomy

Poziom przedmiotu bez jawnego `level` wynika z rzadkości (`RARITY_LEVEL`), a pula dropu używa
`lootLevel(item)` przyciętego do najwyższego poziomu potwora (`MAX_MONSTER_LEVEL = 18`).

| Rzadkość | Poziom bazowy | Waga w puli (`RARITY_WEIGHT`) | Drop | Sklep | Craft |
| --- | --- | --- | --- | --- | --- |
| common | 1 | 50 | tak | tak | tak (bazowe) |
| uncommon | 5 | 25 | tak | tak | tak (bazowe) |
| rare | 9 | 10 | **nie** | **nie** | **tak** |
| epic | 13 | 4 | **nie** | **nie** | **tak** |
| legendary | 17 | 1.5 | **nie** | **nie** | **tak** |

Wagi rare/epic/legendary pozostają w kodzie dla spójności typów, ale ponieważ `DROP_RARITIES`
zawiera tylko common/uncommon, lepsze przedmioty nigdy nie trafiają do puli dropu.

### 4. Filar I — drop (rzadki, tylko słabe)

Kod: `src/game/items/loot.ts`.

- `DROP_RARITIES = ["common", "uncommon"]`; `isLootable(item)` = nie-quest i rzadkość w `DROP_RARITIES`.
- `DROP_CHANCE = 0.02` — **2% na kill** nie-miniona, że wypadnie jeden słaby przedmiot z katalogu
  (wcześniej 8% i wszystkie rzadkości). Miniony (przywołane przez innego potwora) nie losują dropu.
- Każdy potwór ma pulę słabych przedmiotów ze **swojego kontynentu** w oknie poziomów
  `[lootLevel − 3, lootLevel + 5]` (`BELOW = 3`, `ABOVE = 5`). Wybór ważony `RARITY_WEIGHT`
  (common 50, uncommon 25). Wysokopoziomowe potwory mogą mieć **pustą pulę** — słabe przedmioty są
  niskopoziomowe, więc 16 z 40 potworów nie ma co dropić. To celowe, nie błąd.
- `rollCatalogDrop(monsterId, random)` jest deterministyczne przez podany `random()`; najpierw losuje
  czy drop w ogóle wystąpi (`random() >= DROP_CHANCE` → null), potem wybiera przedmiot z wagi.
- `itemDropChances(itemId)` zwraca dokładną szansę na przedmiot na kill dla każdego potwora, który
  może go zdropić; suma szans wszystkich przedmiotów w puli danego potwora = `DROP_CHANCE`.
- Materiały `MATERIALS` (57) dropią **osobno** z `monster.loot` (niezależnie od katalogowego dropu)
  i służą do sprzedaży oraz jako składniki craftu.

### 5. Filar II — sklep (tylko słabe, wygórowana cena)

Kod: `src/game/items/loot.ts` (`isShopItem`, `shopPrice`) + `src/game/session.ts` (gałąź kupna V2).

- `isShopItem(item)` = rzadkość common/uncommon **oraz** kategoria inna niż `quest` i `material`.
  Kupiec nie sprzedaje materiałów ani kluczy fabularnych; lepszy sprzęt odrzuca komunikatem
  „Kupiec oferuje tylko podstawowe przedmioty. Lepsze wytworzysz w craftingu.”
- **Cena zakupu:** `shopPrice(item) = max(ceil(cenaBazowa × 4), poziom × 60)`, gdzie
  `cenaBazowa = item.price || poziom × 20`. Czyli 4× cena katalogowa, ale nie mniej niż 60 monet za
  poziom. Przykłady: przedmiot poz. 1 → 60; poz. 5 → 300–340; najwyższe słabe → 840.
- Handel wymaga bliskości kupca (`nearbyNpc()?.id === "merchant"`).
- **Wyjątek — 4 przedmioty legacy** (`potion`, `tusk`, `sword`, `vest` w `ITEMS`) zachowują swoje
  dotychczasowe ceny handlu (np. mikstura 8 monet). Markup V2 dotyczy przedmiotów katalogowych
  spoza legacy `ITEMS`.
- **Skup (sprzedaż graczowi):** przedmioty katalogowe skupowane po `max(1, floor(cena/2))` albo
  `max(5, poziom×8)` przy cenie 0; materiały `MATERIALS` po `sell = round(2 + 1.5×poziom)`. Kupno 4×
  / skup ~50% ceny katalogowej wyklucza arbitraż kup–sprzedaj.

### 6. Filar III — crafting (cały lepszy sprzęt)

Kod: `src/game/items/recipes.ts` + `recipes.extra.ts` + handler `craft` w `src/game/session.ts`.

- `CRAFTING_RECIPES = [...BASE_RECIPES (140), ...EXTRA_RECIPES (125)]` = **265**. Receptury bazowe
  (140) są kanoniczne z katalogu V2; wygenerowane (125, prefiks `rec-gen-`) pokrywają **każdy**
  lepszy przedmiot (rare/epic/legendary, nie-quest), który nie miał receptury — 226/226 pokrycia.
- **Handler `craft`** (`command({ type: "craft", recipe })`), kolejność walidacji:
  1. receptura istnieje (`getRecipeById`), inaczej „Nieznana receptura.”;
  2. `p.level >= recipe.requiredLevel`, inaczej komunikat o wymaganym poziomie;
  3. każdy składnik w wymaganej ilości — materiały z `p.materials`, pozostałe z `p.bagItems`;
  4. `p.gold >= recipe.craftingCostCoins`.
  Dopiero po przejściu wszystkich sprawdzeń składniki i monety są **zużywane**, a wynik wydawany
  (`resultCount`; legacy `ITEMS` przez `add`, katalog przez `addBagItem`). Przy pełnym plecaku
  (`!given`) następuje **zwrot wszystkich składników i złota** — nic nie przepada.
- **Stacja** (`station`) jest atrybutem receptury (klasyfikacja: `alchemy`, `forge`, `runic`,
  `cyber_fabricator`, `projekt_ksiegi`). Handler nie wymaga bliskości stacji — to warstwa
  prezentacji/UI, nie bramka runtime.
- Plecak: `BAG_CELLS = 40` stosów po 99; materiały w osobnym słowniku `p.materials`.

#### Formuły wygenerowanych receptur (`scripts/gen-item-recipes.ts`)

| Rzadkość | Koszt monet (`craftingCostCoins`) | Liczba składników | Ilość na składnik |
| --- | --- | --- | --- |
| rare | 50 + poziom×10 | 2 | 2 |
| epic | 150 + poziom×10 | 3 | 2–3 (`2 + i%2`) |
| legendary | 400 + poziom×10 | 4 | 3–4 (`3 + i%2`) |

- **Stacja wg kategorii:** `consumable` → alchemy; `artifact`/`buff`/`amulet`/`ring` → runic;
  `tool` → cyber_fabricator; pozostałe → forge.
- **Składniki:** materiały `MATERIALS` w oknie `[poziom−4, poziom+2]` (fallback `≤ poziom+2`),
  wybierane od najwyższego poziomu; `requiredLevel = max(1, poziom)`; `resultCount = 1`;
  `source = "repo"`; `id = rec-gen-<itemId>`.

### 7. Ekonomia złota — dlaczego trzeba pograć, zanim się kupi

- **Złoto za kill:** `gold: [max(1, poziom), max(3, poziom×3)]` (`src/game/monsters/catalog.ts:894`),
  czyli widełki od poziomu do 3× poziom.
- **Sprzedaż materiału:** `round(2 + 1.5×poziom)` — główny dochód z farmienia.
- **Przykład (poziom 5):** kill daje ~5–15 monet + materiał ~9 monet. Słaby przedmiot poz. 5 w
  sklepie kosztuje 300–340 monet, więc trzeba ok. 15–25 killi, żeby kupić jedną słabą rzecz. Lepszy
  sprzęt (rare poz. 9) wymaga craftu: 50 + 90 = 140 monet **oraz** 2 materiały — czyli trzeba polować
  na konkretne surowce, nie tylko zbierać złoto.
- Skutek: na początku gry stać Cię na miksturę (legacy, 8 monet), ale słaby sprzęt katalogowy to
  wydatek wymagający odgrania kilku walk, a lepszy sprzęt to cel craftowy. Drop (2%) jest bonusem,
  nie źródłem utrzymania.

### 8. Pliki i regeneracja

| Plik | Rola |
| --- | --- |
| `src/game/items/loot.ts` | `DROP_RARITIES`, `DROP_CHANCE`, pule dropu, `isShopItem`, `shopPrice`, `SHOP_MARKUP` |
| `src/game/items/recipes.ts` | `CRAFTING_RECIPES = BASE (140) + EXTRA (125)` |
| `src/game/items/recipes.extra.ts` | **generowane** 125 receptur `rec-gen-*` (nie edytować ręcznie) |
| `scripts/gen-item-recipes.ts` | generator brakujących receptur dla lepszych przedmiotów |
| `src/game/session.ts` | handler `craft` + gałąź kupna/sprzedaży V2 u kupca |
| `src/test/item-economy.test.ts` | testy systemu (sklep, drop, craft, walidacje, zwrot) |
| `src/test/catalog-loot.test.ts` | testy pul dropu (tylko słabe, rzadki, sumy szans) |

**Regeneracja receptur** (po dodaniu nowych lepszych przedmiotów do katalogu):

```bash
cd scripts && npx tsx gen-item-recipes.ts   # zapisuje ../src/game/items/recipes.extra.ts
npx prettier --write src/game/items/recipes.extra.ts   # generator pisze JSON, nie format prettier
```

Generator nadpisuje tylko `recipes.extra.ts`; receptur bazowych (140) nie rusza. Po regeneracji
uruchom testy ekonomii i pełną bramkę.

### 9. Weryfikacja (12.11.2026)

- `npm run typecheck` → **0 błędów**.
- `npm run lint` → **0 błędów** (15 istniejących ostrzeżeń `react-refresh`, niezwiązanych).
- `npm run test` → **wszystkie pass**; testy ekonomii `item-economy` + `catalog-loot` + `items` =
  **30/30**.
- `npm run build` → **0 błędów**.
- Pomiar liczbowy: `tsx` importujący `catalog/recipes/loot/materials` (sekcja 2).

### 10. Czego ten system NIE zmienia

- **Drzewka umiejętności** — przebudowa należy do CODEX; ten system ich nie dotyka.
- **Potwory / balans walki** — bez zmian (wzmocnienie potworów było osobnym, wstrzymanym tematem).
- **4 przedmioty legacy** (`potion`, `tusk`, `sword`, `vest`) — zachowują ceny i mechanikę.
- **Zapisy graczy** — bez migracji; `bagItems`/`materials` istniały wcześniej.
- **Questy** — klucze fabularne (12) nadal nie dropią i nie są w sklepie; nagrody zadań bez zmian.

### 11. Znane uproszczenia / otwarte

- Handler `craft` nie bramkuje bliskością stacji (atrybut `station` to klasyfikacja). Ewentualne
  wymaganie stacji w UI to osobna warstwa do decyzji właściciela.
- 16 z 40 potworów ma pustą pulę słabego dropu (słabe przedmioty są niskopoziomowe). Jeśli owner
  chce, by wysokopoziomowe potwory też coś dropiły, trzeba dodać słabe przedmioty o wyższym poziomie
  albo osobną pulę — to decyzja projektowa, nie błąd.
- Ceny sklepu (4×, min poziom×60) i `DROP_CHANCE` (2%) to parametry startowe; balans do korekty po
  zabawie właściciela. Stałe są w jednym miejscu (`loot.ts`), więc zmiana jest punktowa.

Powiązane: [katalog 366 przedmiotów V2](katalog-przedmiotow-v2/README.md), [dziennik 12.11.2026](zmiany/2026-11-12/ZMIANY.md).
