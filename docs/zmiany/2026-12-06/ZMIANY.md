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

