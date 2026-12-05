# 2026-12-05 — Android, wymagane konto i obecność graczy
## 1. Logowanie wymagane do wejścia do gry na Androidzie

- Produkcyjny klient 1.14.45 wpuszczał do lokalnego świata po pominięciu logowania lub błędzie pobierania postaci. Taki świat omijał autorytatywną postać i połączenie z kanałem obecności. Publiczne `/ws/godot/status` zwracało `canEnter=true` także bez sesji.
- Android przechodzi przez logowanie również wtedy, gdy zasoby są już na telefonie. Świat publiczny wymaga postaci zalogowanego konta zwróconej przez `/ws/godot/characters`. Błąd pobrania postaci pozostawia gracza w menu. Istniejące pliki postaci lokalnych pozostają na dysku. Podgląd serwisowy zachowuje kontrolę uprawnień administratora.
- Test Godot sprawdza blokadę gościa oraz odmowę uruchomienia lokalnej postaci po awarii pobierania listy. Test HTTP/WebSocket na testowym PostgreSQL sprawdza uprawnienia, wzajemną widoczność dwóch kont na tej samej mapie i obecność obu postaci w panelu administratora.
- Kandydat OTA 1.14.46 zmienia tylko trzy skrypty startowe w `core-c101`. Pozostałe 37 paczek ma identyczne SHA-256 jak w produkcyjnej 1.14.45.
