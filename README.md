# KI Legends – AI Studio
Lekki snapshot gałęzi `studio` do pracy nad webową wersją gry. Nie jest gałęzią wdrożeniową.

```sh
npm ci
npm run dev
```

Użyj Node.js 24 LTS. Vite słucha na porcie 3000 lub na porcie ze zmiennej `PORT`.
Do testowania funkcji wymagających backendu uzupełnij własny plik `.env.local` na podstawie `.env.example`.
Nie wysyłaj kluczy produkcyjnych do AI Studio.

Cały `src/` i podstawowe assety są lokalne. Brakujące statyczne pliki z `/game/` w podglądzie są pobierane z publicznego `kilegends.pl`; lokalny plik ma pierwszeństwo. Podgląd potrzebuje dostępu do tej domeny. Nowe lub zmienione assety, które nie są jeszcze publiczne, dodawaj lokalnie, pilnując limitu mniej niż 1000 śledzonych plików (`git ls-files | wc -l`).

Do pełnego builda produkcyjnego, pełnych testów, generowania assetów i Androida użyj `main`. Nie scalaj tego odchudzonego snapshotu do `main`.
