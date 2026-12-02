# 2026-12-02 — Porządki przedpremierowe: synchronizacja gałęzi (`main` + `1.14.40`), pipeline release APK, weryfikacja 8 bossów Meshy i aktualizacja dokumentacji

Przeprowadzono pełne porządki przed publicznym otwarciem **KI Legends**, przyjmując aktualną działającą grę na produkcji (**`OTA 1.14.40` LIVE**) za wzorzec dla kodu i dokumentacji.

### 1. Porządek z gałęziami i commitami (bez przepisywania opublikowanej historii)

- Zsynchronizowano główną gałąź roboczą `feat/isometric-world-2d-terrain3d-20261118` z aktualnym `origin/main` (commit `5463bd1a` — m.in. utwardzenie podpisywania APK `9f14ff4c` i doprecyzowanie bazowych vs produkcyjnych statystyk bestiariusza) oraz z faktyczną aktywną gałęzią produkcyjną `origin/release/android-superior-1.14.40` (`5fb8dbb9` — 8 przygód na rubieżach, 8 grafik bossów Meshy, prywatny atlas administratora, widoczność wyłącznie wyuczonych przycisków umiejętności i gating Lotu GM).
- Rozwiązano jedyny konflikt scalenia w [`src/routes/admin.tsx`](../../../src/routes/admin.tsx) (zachowując aktywną zakładkę `superior-world` i usunięcie przestarzałej zakładki lokalnych postaci z `7af3a04c`).
- Posprzątano 3 lokalne, w pełni zmergowane gałęzie robocze (`feat/android-audit-stage2/3/4-20261126`).
- Zinwentaryzowano **277 zdalnych gałęzi** na GitHubie (wskazując konkretne gałęzie do zachowania vs archiwalne do usunięcia po decyzji właściciela).

### 2. Przygotowanie pipeline'u release Android APK

- Ulepszono [`.github/workflows/godot-android-apk.yml`](../../../.github/workflows/godot-android-apk.yml):
  - dodano wybór `build_mode` (`auto` / `release` / `debug`; domyślnie `release` przy skonfigurowanych sekretach `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_USER`, `ANDROID_KEYSTORE_PASS` oraz obowiązkowo na `main`),
  - dodano tymczasowe, bezpieczne wstrzykiwanie `keystore/release*` i eksport `--export-release "Android"` (z automatycznym przywracaniem `export_presets.cfg` i czyszczeniem klucza w `trap`),
  - dodano weryfikację `apksigner verify --verbose --print-certs`, kontrolę `aapt2 dump badging` (sprawdzenie `pl.kilegends.godot.pyra`, `versionCode='101'` i twardy zakaz `application-debuggable` w trybie `release`) oraz zapis `SHA256SUMS.txt` w artefakcie.
- Zaktualizowano metadane wersji do `1.14.40` w [`ports/godot-pyra/project.godot`](../../../ports/godot-pyra/project.godot) i [`ports/godot-pyra/export_presets.cfg`](../../../ports/godot-pyra/export_presets.cfg), zachowując `version/code=101` (pełna zgodność z `core-c101` OTA) oraz `custom_user_dir_name` (ochrona cache pobranych paczek na telefonach testerów).

### 3. Weryfikacja 8 bossów Meshy oraz dostosowanie 10 dokumentów do aktualnej gry

- **Weryfikacja 8 bossów (Meshy):** potwierdzono, że od `OTA 1.14.39`/`1.14.40` wszystkie 8 kanonicznych bossów (`ygdrasha`, `thorgar`, `arcykaplan-pustki`, `aurelith`, `arbiter-zero`, `hydra-rdzen`, `kharzul`, `pyrrhax`) ma już w grze nowe **8-kierunkowe arkusze wyrenderowane z modeli 3D Meshy** ([`boss_visuals.gd`](../../../ports/godot-isometric-world/scripts/boss_visuals.gd), `assets/monsters/boss-premium/*.webp`). **Nie mają jednak animacji szkieletowych z Meshy**: źródłowe `.glb` (zarchiwizowane na `feat/android-boss-models-20261128`, `validation.json`) mają `animations = 0` i `skins = 0`, więc w grze działa obecnie 1 statyczna klatka na kierunek + proceduralny ruch w [`actor_view.gd`](../../../ports/godot-isometric-world/scripts/actor_view.gd) (`_update_boss_motion`).
- **Synchronizacja dokumentacji:** zaktualizowano wszystkie 10 tematycznych dokumentów w `docs/` (`INDEX.md`, `ZASADY.md`, `RASY-I-POSTACIE.md`, `ROZWOJ-I-WALKA.md`, `SWIAT-I-MIASTA.md`, `GPU-I-ZASOBY.md`, `ARCHITEKTURA-I-TESTY.md`, `FABULA-I-EKWIPUNEK.md`, `LICENCJE.md`, `PLAN-I-ZADANIA.md`), aby na górze każdego dokumentu widniał spójny, prawdziwy stan aktualnej gry (`OTA 1.14.40`), bez naruszania historycznych zapisów i chronionych dowodów.
- **Weryfikacja:** `python3 scripts/docs/check_documentation.py`, `npm run typecheck`, `npm run assets:check`, `npx vitest run src/test/admin-readability.test.tsx src/server/world/androidOverview.test.ts` oraz testy Godot (`audit_gamemaster.gd`, `boss_premium_art.gd`, `hud_visibility.gd`).
