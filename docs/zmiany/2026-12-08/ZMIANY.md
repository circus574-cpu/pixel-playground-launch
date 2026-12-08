# 2026-12-08 — Naprawa responsywnego nagłówka i przycisków strony głównej (`kilegends.pl`)

## 1. Naprawa przepełnienia i zawijania przycisków w górnym pasku nawigacji (`Landing.tsx`, `landing.css`)

- **Przyczyna zgłoszonego błędu:** Na wąskich ekranach (smartfony, tryb „Wersja na komputer” ~980 px oraz mniejsze laptopy 960–1150 px) wszystkie elementy paska `.ki-topbar-inner` (logo `KI LEGENDS`, 5 linków nawigacji, przełącznik `PL | EN`, przycisk `📥 Pobierz APK` oraz przyciski konta / `Admin` lub `Wejdź do gry`) nie miały `white-space: nowrap` ani mobilnego menu rozwijanego. Powodowało to łamanie napisów na 2 linie (`KI / LEGENDS`, `4 / Rasy`, `Mapa / 3D`), ucinanie pomarańczowych przycisków CTA po prawej stronie ekranu oraz wypychanie karty z grafiką kluczową poza prawą krawędź widoku hero.
- **Wdrożone poprawki (`src/components/landing/Landing.tsx`, `src/components/landing/landing.css`):**
  - Wymuszono `white-space: nowrap; flex-shrink: 0` dla logo, linków oraz wszystkich przycisków w pasku nawigacji, a także `box-sizing: border-box` i `min-width: 0` w `.ki-topbar-inner` oraz `.ki-hero-content`.
  - Wprowadzono czytelną hierarchię przycisków w `.ki-topbar-right`: główny pomarańczowy przycisk APK (`📥 APK` na wąskich telefonach, `📥 Pobierz APK` od `820 px`), stonowany przycisk konta (`.ki-topbar-ghost`, z bezpiecznym skracaniem długiego nicku `text-overflow: ellipsis`) i dedykowany przycisk `Admin` (`.ki-topbar-admin`).
  - Dodano responsywne menu mobilne/tabletowe (`☰` / `✕` + `.ki-mobile-drawer`) dla szerokości `< 1160 px`, dzięki czemu na telefonach i tabletach górny pasek mieści się zawsze w jednej linii z zerowym przepełnieniem poziomym (`overflow = 0 px`), a wszystkie linki i akcje są dostępne po jednym kliknięciu.
  - Przesunięto dwukolumnowy układ hero (treść + plakat) na próg `min-width: 1024 px` oraz dopasowano skalę nagłówka `KI LEGENDS` (`clamp(2.35rem, 8vw, 4.9rem)`) i siatkę kart platformowych (`repeat(2, minmax(0, 1fr))` od `720 px`), eliminując ucinanie plakatu po prawej stronie.
- **Weryfikacja:**
  - Headless Chromium QA na szerokościach `360 px`, `390 px` (z zamkniętym i otwartym menu), `980 px` oraz `1280 px` — `0 px` przepełnienia poziomego i brak zawijania przycisków.
  - `npm run typecheck`, ESLint, Prettier, `npm run assets:check`, `python3 scripts/docs/check_documentation.py` oraz `npm run build` — wszystkie zaliczone.
