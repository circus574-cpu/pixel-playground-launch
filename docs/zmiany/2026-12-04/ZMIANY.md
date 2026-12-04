
## 1. Stopka i ukrycie wycofanych postaci w panelu admina

- Stopka ekranu wyboru postaci: „Gra MMORPG ANIME PvE.” oraz „Wszelkie prawa zastrzeżone 2026 Maffer.” (decyzja właściciela).
- `/admin` → Postacie (live): postacie usunięte (`retired`) nie są wyświetlane ani liczone; usunięto etykietę „WYCOFANA”.
- Ponowne wgranie OTA 1.14.43 z `atlas=true`, aby panel Świat Superior przestał zwracać HTTP 503 dla atlasu Androida.

## 2. Kamera 3D WebGL w panelu Świat Superior, nowe dźwięki menu i stopka strony głównej (OTA 1.14.44)

- **Kamera 3D WebGL (`AdminGodotLiveViewport.tsx`)**: zastąpiono płaski widok 2D prawdziwą kamerą perspektywiczną Three.js WebGL nad rzeczywistą mapą kontynentu z atlasu Androida (`region.image`) z wykrywaniem oceanu vs. lądu (koniec z drzewami i latarniami na oceanie), animowaną wodą 3D, budynkami 3D, bossami/potworami/NPC i graczami na żywo oraz skrótami `★ Stolica`, `👑 Boss`, `↻ Obrót 3D`.
- **Dźwięki klikania w menu (Android OTA 1.14.44 + Web)**: zastąpiono ostre, długie (442–766 ms, 3–9 kHz) pliki `click/confirm/close/cancel/tab.mp3` czystymi, subtelnymi, krótkimi dźwiękami UI (38–180 ms, 380–840 Hz) oraz obniżono głośność kliknięć w `gate_screen.gd`, `service_screen.gd`, `character_select.gd`.
- **Stopka strony głównej (`landingCopy.ts`)**: zaktualizowano do „Gra MMORPG ANIME PvE. Wszelkie prawa zastrzeżone 2026 Maffer.” (oraz wersja EN).
