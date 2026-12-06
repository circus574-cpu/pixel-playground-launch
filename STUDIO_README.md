# KI Legends — Gałąź robocza `studio` dla Google AI Studio

Ta gałąź jest zsynchronizowanym, lekkim wycinkiem produkcyjnej gałęzi `main` przygotowanym specjalnie pod limit **1 000 plików** Google AI Studio.

- **Commit bazowy z `main`:** `e9d5c8ff` (2026-12-06 — zawiera `PR #213` / `OTA 1.14.49` aktywna walka 60 Hz, 110 zadań, balans progresji 1–50 oraz `PR #214` / `OTA 1.14.50` pełne 48/144 Prób Rasowych w Godot i na serwerze).
- **Liczba plików:** `677` (ponad **320 plików zapasu** do limitu 1 000).

## Co zawiera ta gałąź
1. **Cały kod webowy, serwerowy i logiki gry (`src/`):**
   - `src/routes/`, `src/components/` (strona główna Anime/Manga, `/konto`, `/admin` z zakładką *Balans i Progres 1–50* oraz Godview, `/mapa`), `src/server/godot/` (autorytatywna ekonomia, balans, 48 Prób Rasowych, handel, rzemiosło, questy), `src/game/` (wszystkie zadania, rasy, potwory, drzewka, 48 kanonicznych Prób Rasowych, `progressionBalance.ts`), `src/lib/`, `src/integrations/`, `src/assets/`.
2. **Kluczowe skrypty i dane gry Android/Godot (`ports/`):**
   - Wszystkie skrypty `ports/godot-isometric-world/scripts/*.gd` (`world.gd`, `combat_engine_iso.gd`, `boss_ai_iso.gd`, `combat_vfx.gd`, `interior_room.gd`, `labyrinth_room.gd`, `racial_trials_engine.gd`, `racial_trials_room.gd`, `quest_engine_iso.gd`, `quest_journal.gd`, `world_events_iso.gd`, `rpg_hud.gd`, `premium_minimap.gd`, `actor_view.gd`, `forged_ui.gd`, `world_audio.gd` i pozostałe).
   - Wszystkie pliki danych `ports/godot-isometric-world/data/*.json` (w tym `quests.json` i `racial_trials.json`), `ports/godot-isometric-world/regions/*/buildings.json` oraz testy `ports/godot-isometric-world/tests/*.gd`.
   - Kluczowe skrypty i JSON-y hosta APK `ports/godot-pyra/scripts/{boot,content,net,ki_lang,title_screen,gate_screen,race_screen,service_screen,character_select,game_menu,online}.gd` oraz `ports/godot-pyra/data/{quests,monsters,bosses,economy,rooms,hero}.json`.
3. **Niezbędne zasoby podglądu webowego (`public/`):** czcionki (`Cinzel`, `Alegreya`), grafiki ras (`origins-v1`), 8 portretów bossów, `brand/*`, ikony i `admin-world/*`.
4. **Kluczowe testy, baza i dokumentacja:** aktywne testy Vitest w `src/test/`, `drizzle/`, `art/production/enemies/*.json`, `AGENTS.md` oraz główne dokumenty w `docs/`.

## Zasady pracy w Google AI Studio (WAŻNE)
- **NIE nadpisuj ani nie scalaj gałęzi `studio` bezpośrednio w `main`** — celowo pominięto tu binaria `.pck` (`deliveries/`), ciężkie tekstury świata (`public/game/worlds/`), `.github/workflows/` i pliki wdrożeniowe VPS.
- Dostarczaj zmiany jako czystą łatkę `.patch` (`git diff`) lub archiwum zmienionych/nowych plików względem `main` (`e9d5c8ff`), bez usuwania nieobecnych tu zasobów.
- Zachowuj `AGENTS.md`, blokadę alokacji punktów w `spd` oraz pełną zgodność z `tsc --noEmit` i `npm run build`.
