
## 1. Stopka i ukrycie wycofanych postaci w panelu admina

- Stopka ekranu wyboru postaci: „Gra MMORPG ANIME PvE.” oraz „Wszelkie prawa zastrzeżone 2026 Maffer.” (decyzja właściciela).
- `/admin` → Postacie (live): postacie usunięte (`retired`) nie są wyświetlane ani liczone; usunięto etykietę „WYCOFANA”.
- Ponowne wgranie OTA 1.14.43 z `atlas=true`, aby panel Świat Superior przestał zwracać HTTP 503 dla atlasu Androida.

## 2. Kamera 3D WebGL w panelu Świat Superior, nowe dźwięki menu i stopka strony głównej (OTA 1.14.44)

- **Kamera 3D WebGL (`AdminGodotLiveViewport.tsx`)**: zastąpiono płaski widok 2D prawdziwą kamerą perspektywiczną Three.js WebGL nad rzeczywistą mapą kontynentu z atlasu Androida (`region.image`) z wykrywaniem oceanu vs. lądu (koniec z drzewami i latarniami na oceanie), animowaną wodą 3D, budynkami 3D, bossami/potworami/NPC i graczami na żywo oraz skrótami `★ Stolica`, `👑 Boss`, `↻ Obrót 3D`.
- **Dźwięki klikania w menu (Android OTA 1.14.44 + Web)**: zastąpiono ostre, długie (442–766 ms, 3–9 kHz) pliki `click/confirm/close/cancel/tab.mp3` czystymi, subtelnymi, krótkimi dźwiękami UI (38–180 ms, 380–840 Hz) oraz obniżono głośność kliknięć w `gate_screen.gd`, `service_screen.gd`, `character_select.gd`.
- **Stopka strony głównej (`landingCopy.ts`)**: zaktualizowano do „Gra MMORPG ANIME PvE. Wszelkie prawa zastrzeżone 2026 Maffer.” (oraz wersja EN).

## 3. Audyt kolizji całego świata (5-agentowy swarm) + wyłączenie przydzielania szybkości ruchu (OTA 1.14.45)

- **Wyłączenie dodawania szybkości ruchu w statystykach postaci**:
  - `ports/godot-isometric-world/scripts/rpg_hud.gd`: usunięto przycisk `[+]` przy atrybucie Szybkość (statystyka pozostaje widoczna tylko do odczytu) oraz zablokowano `spend_free_stat_point("spd")`.
  - `src/server/godot/economy.ts`: serwer autorytatywny odrzuca akcję `allocate_stat` dla `"spd"` z błędem `INVALID_ACTION`.
- **Audyt kolizji i przejść kratka po kratce (Pyra, Verdantia, Aetheria, Nexus-9, Archipelag 1–6, 8 labiryntów, 24 wnętrza) + testy 7× w Godot 4.6.3 headless**:
  - `world.gd`: poszerzono strefę przejścia mostów (28u → 44u) i dodano stemplowanie wszystkich polilinii dróg (`roads`, promień 12u co 7u) w `_sanitize_walkable_grid()`. Wszystkie 309/309 dróg na 4 kontynentach (Aetheria 83/83 + odblokowana wyspa SW, Nexus-9 82/82, Pyra 52/52, Verdantia 92/92) przechodzą bez blokad.
  - `regions/aether/buildings.json`: przesunięto 2 potwory z wody na suchy brzeg oraz 1 faunę spoza ściany karczmy.
  - `regions/pyra/buildings.json` & `data/quests.json`: przesunięto 1 krzew surowcowy z lawy oraz 7 celów questów Pyry z oceanu na suchy ląd.
  - `regions/verdant/buildings.json`: przesunięto kotwicę etykiety sub-biomu `sakura` z jeziora na ląd.
  - `labyrinth_room.gd` & `world.gd`: poprawiono inicjalizację `exit_px` z `data["exit"]` oraz zsynchronizowano tytuły wysp 4–6 z `data/islands.json`.

## 4. Nowe ilustracje 4 ras na stronie głównej i ekranie wyboru ras

- Podmieniono wszystkie 4 ilustracje ras w `public/game/assets/origins-v1/` (`legend`, `planetary`, `android`, `sage` — warianty `480`, `960`, `full` WebP) oraz zaktualizowano metadane w `src/game/world/origin-art.json` na nowe obrazy dostarczone przez właściciela.
- Dodano kadrowanie `ORIGIN_ART_FOCUS` w `src/components/landing/Landing.tsx`, dzięki czemu każda postać (w tym szerokokątne sceny 16:9 Pyry, Aetherii i Nexus-9) jest idealnie wyśrodkowana na kartach ras.

## 5. Nowa strona anime także po rejestracji i zalogowaniu gracza

- Po założeniu konta lub zalogowaniu gracz pozostaje na nowej stronie głównej anime (`Landing.tsx`) z kartą powitalną, statusem konta Android i przyciskiem uruchomienia przeglądarkowego Prototypu Beta (`/?graj=1`), zamiast automatycznego przerzucania na stary ekran wyboru postaci.

## 6. Ostre ilustracje anime HD wszystkich 8 bossów i naprawa ucinania kart

- Wygenerowano i podmieniono wszystkie 8 ilustracji bossów w `public/game/bosses/premium/*.webp` (`768×1024`, pełne sylwetki anime w proporcji `3:4` wierne modelom 3D z gry, zero pikselozy): Pyrrhax, Kharzul, Ygdrasha, Thorgar, Aurelith, Arcykapłan Pustki, Arbiter Zero, Hydra-Rdzeń.
- Rozszerzono `BOSS_SHOWCASE` (`landingCopy.ts`) do wszystkich 8 bossów z dokładnymi poziomami z `data/bosses.json` (15/20).
- Naprawiono CSS `.ki-boss-art` (`landing.css`) i `.ki-superior-boss-media` (`android-superior.css`): zastąpiono sztywną wysokość `230px` (która ucinała dolne 25% bossów w CSS Grid) pełną proporcją `aspect-ratio: 3 / 4` oraz równą siatką 4×2 na PC / 2×4 na telefonie.

## 7. Spójny styl Anime/Manga na całym serwisie (/konto, /admin, Prototyp Beta, /regulamin, /prywatnosc)

- `src/components/account/account.css`, `src/routes/konto.tsx`, `src/routes/admin.tsx`, `src/components/landing/LegalPage.tsx`: ujednolicono cały serwis z nowym motywem Ki Legends Anime (tło graficzne anime, przyklejony górny pasek `KI LEGENDS`, szklane panele w kolorze głębokiego granatu z obramowaniem złoto-cyjanowym, gradientowe przyciski ognistego złota, avatary/odznaki ról, czytelny układ na telefonie).
- `src/components/game/character-selection.css`: zaktualizowano ekran wyboru postaci Prototypu Beta (`/?graj=1`) do tej samej palety anime z pełnokadrowym kadrowaniem ilustracji 4 ras i nowym przyciskiem CTA.

## 8. Pobieranie aplikacji Android (APK) prosto ze strony głównej i panelu konta

- Dodano endpoint `/downloads/ki-legends.apk` (oraz `/ws/godot/apk`) w `deploy/Caddyfile` i `src/server/gameServer.ts`, strumieniujący podpisane APK z wolumenu `/data/godot-content/apk/ki-legends.apk` z obsługą `Range` (206) i automatycznym fallbackiem do GitHub Release.
- Dodano workflow `.github/workflows/publish-android-apk.yml` publikujący zweryfikowane podpisane APK jednocześnie na GitHub Release (`v1.14-android`) i na wolumen VPS.
- Dodano przyciski bezpośredniego pobierania `📥 Pobierz APK na Androida (76 MB)` na stronie głównej (`Landing.tsx` — górny pasek, Hero, sekcja platform i karta konta) oraz na `/konto`.
