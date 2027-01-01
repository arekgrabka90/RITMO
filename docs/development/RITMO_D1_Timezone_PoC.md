# RITMO D1: PoC stref czasowych (IANA i pakiet `timezone`)

*PoC z 8–10.12.2026 · gałąź `m0-a1` · **bez zmian produkcyjnych, Etap 2 nie jest rozpoczęty***

Dokument roboczy do decyzji D1 = A (Accepted 8.12.2026, `RITMO_Decisions_Register.md`). Oznaczenia: **Z** = potwierdzone testem w CI, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta.

## 1. Co zrobiono (i czego nie)

- **Zmiany w repozytorium:** `napiwnik/test/poc/d1_timezone_poc_test.dart` (nowy test) i jedna linia w `napiwnik/pubspec.yaml`: pakiet `timezone` w **`dev_dependencies`** (zakres `>=0.9.4 <1.0.0`). **Żadna zmiana w `lib/`**, pakiet nie trafia do aplikacji. Wycofanie PoC to usunięcie pliku testu i tej jednej linii.
- Pakiet przejdzie do `dependencies` dopiero w Etapie 2, po osobnej zgodzie.
- Testy podają strefy jawnie, więc **wynik nie zależy od strefy maszyny CI** (wymóg E2-K2 z „Etapy 1–3”).
- Z pakietu użyto tylko: `initializeTimeZones` (baza `latest_all`), `getLocation` i `TZDateTime` (odpowiedź na chwilę UTC). Reguły wyboru godziny z czasu lokalnego (`resolveLocal`) są własnym kodem testu.

## 2. Wyniki (testy przechodzą w CI, **Z**)

Dowody: GitHub Actions dla głowy `6c67db5`: `checks` [`48258310947`](https://github.com/arekgrabka90/RITMO/actions/runs/48258310947/job/148145471189) i [`48258304932`](https://github.com/arekgrabka90/RITMO/actions/runs/48258304932/job/148145452056), `build` [`48258304903`](https://github.com/arekgrabka90/RITMO/actions/runs/48258304903/job/148145455268) oraz tymczasowe zadania diagnostyczne `diag-pubget`, `diag-analyze-poc` i `diag-test-poc` (wszystkie `success`). Późniejsze commity dokumentacyjne nie zmieniają kodu, a ostatni znany przebieg `checks` na gałęzi (po tych commitach, z testem PoC w drzewie) jest `success`: [`48387421279`](https://github.com/arekgrabka90/RITMO/actions/runs/48387421279/job/148601584949). Logi nie były czytane, więc liczba testów nie jest znana. Wyniki poniżej to treść asercji, które przeszły.

**Europe/Warsaw, zmiana czasu 2026 (domyślna strefa):**

| Przypadek | Wynik |
| --- | --- |
| zmiana 22:00–06:00 w noc 28→29.03.2026 (wiosna, 02:00 → 03:00) | **7 h** (420 min) |
| zmiana 22:00–06:00 w noc 24→25.10.2026 (jesień, 03:00 → 02:00) | **9 h** (540 min) |
| ta sama zmiana w zwykłą noc | 8 h |
| dotychczasowy czas nominalny aplikacji | 8 h we wszystkie noce: różnica +60 min wiosną i −60 min jesienią względem rzeczywistości |
| godzina 02:30 w noc wiosenną (29.03.2026) | **nie istnieje** (0 chwil UTC) |
| godzina 02:30 w noc jesienną (25.10.2026) | **niejednoznaczna**: 2 chwile UTC co 60 min, pierwsza w czasie letnim (UTC+2), druga w zimowym (UTC+1) |
| zmiana od 01:30 do 02:30 tej nocy | 60 min przy wyborze pierwszej godziny, 120 min przy drugiej |
| zmiana od 01:30 do 04:30 tej nocy | 4 h rzeczywiście, a zegar pokazuje różnicę 3 h |
| własność: każda chwila (co 15 min) w obu dobach zmiany czasu → czas lokalny → powrót | zawsze 1 lub 2 chwile, i zawsze zawiera wyjściową |

**Strefy z całego świata (D1: nie tylko Warszawa):** zgadzają się przesunięcia w styczniu i lipcu 2026 dla 13 stref, m.in. Europe/London, America/New_York, America/Los_Angeles, Asia/Kolkata (+5:30), Asia/Kathmandu (+5:45), Asia/Tokyo, Australia/Sydney (lato w styczniu), Australia/Lord_Howe (DST o **30 minut**), Pacific/Chatham (+12:45/+13:45), America/Sao_Paulo (bez DST), Pacific/Honolulu, Pacific/Kiritimati (+14). 10 wybranych identyfikatorów z różnych regionów jest znanych. Nieznany identyfikator (np. `Europe/Nowhere`) jest odrzucany wyjątkiem, więc zapisany `timezone_id` można walidować.

**Model zapisu (chwila UTC plus identyfikator strefy):** ta sama zapisana chwila daje inną datę lokalną w Warszawie i w Nowym Jorku (np. 29.03 00:30 i 28.03 19:30), a sama się nie zmienia. Ten sam plan „22:00” w Londynie i w Warszawie to dwie różne chwile (różnica 60 min), więc strefa musi być zapisana razem ze zmianą.

**Sonda `intl` (poza D1, dla D21–D23):** `intl` formatuje liczby, waluty i daty wg lokalizacji (sprawdzono pl, de, en_US dla separatorów liczb i nazw miesięcy). **Nie sprawdzono** pierwszego dnia tygodnia z `intl` (próba odczytu została usunięta po błędzie, bo nie byłem pewien API).

## 3. Wnioski dla Etapu 2 (**Rekomendacja**)

1. **Nigdy nie budować chwili z czasu lokalnego bez rozstrzygnięcia godziny** (luka lub dwie możliwości). Potrzebna jest funkcja typu `resolveLocal` oraz zasada wyboru (D26, warianty: `RITMO_D25_D26_Time_Options.md`). PoC nie sprawdza, jak sam konstruktor `TZDateTime(...)` zachowuje się w luce i w godzinie niejednoznacznej, więc **nie należy na nim polegać bez osobnego testu** (N).
2. Czas zmiany trzeba liczyć z różnicy chwil UTC, a nie z minut nominalnych (obecna reguła myli się o ±60 min w dwie noce w roku w Polsce).
3. Test DST musi wymuszać strefę (jak PoC), bo CI działa w UTC.
4. Walidacja zapisanego `timezone_id` przez `getLocation` z zachowaniem w razie błędu (np. powrót do strefy profilu) jest możliwa.

## 4. Ograniczenia i elementy niezweryfikowane (**N**)

- **Wykrywanie strefy telefonu** i wybór strefy z kraju i lokalizacji: pakiet `timezone` służy do bazy stref i ich reguł i prawdopodobnie nie zawiera mapowania kraj→strefa (z pamięci o pakiecie, dokumentacji nie czytano w tej sesji), więc to osobna decyzja D20.
- **Rozmiar** bazy stref w APK i różnica między `latest_all` a mniejszą bazą (nie mierzono), wpływ na czas startu i pamięć na telefonie (D24). W produkcji dane `latest_all` są częścią kodu aplikacji, więc rozmiar to realna zmiana APK.
- Wersja pakietu rozwiązana przez `pub` (logi nieczytelne, a zakres w `pubspec.yaml` jest szeroki) i wersja danych stref (tzdata) oraz reguły po 2026.
- **Zachowanie na prawdziwym telefonie** (PoC działa tylko w testach na maszynie CI) i migracja bazy (zapis `timezone_id`, zmiany dotychczasowe bez strefy, D25).
- Interfejs wyboru strefy i zachowanie przy zmianie strefy użytkownika (D25).
- Konstruktor `TZDateTime(...)` w luce i godzinie niejednoznacznej (patrz wyżej).
- Wydajność (np. wielokrotne wyznaczanie chwil dla dużej liczby zmian).
- Pierwszy dzień tygodnia z lokalizacji (D23).

## 5. Przebieg PoC (jawnie)

Pierwsze dwa przebiegi CI dla PoC były **czerwone**. Przyczyną były moje błędy w teście: jedno oczekiwanie liczbowe (5 h zamiast 4 h dla zmiany 01:30→04:30 w noc jesienną) i użycie fragmentów API pakietu i `intl`, których nie byłem pewien (który z nich dał błąd kompilacji, nie ustalono, bo logi są nieczytelne). Po tymczasowym workflow diagnostycznym (osobne zadania na pobranie zależności, analizę i test; usunięty w `0adc868`) ustalono, że zależność i generowanie projektu działają, a błąd jest w pliku testu. Test uproszczono do minimalnego API (`6c67db5`) i przeszło całe CI. **„Wynik PoC” to wynik asercji z ostatniej wersji, a nie dowolnego wcześniejszego przebiegu.**

## 6. Ocena końcowa (10.12.2026)

**Status: PoC wykonany, wyniki potwierdzone w CI w zakresie z punktu 2, bez zmian produkcyjnych.** Do akceptacji przez właściciela. D1 = A nie jest przez PoC podważone: wybrany pakiet obsługuje strefy z całego świata, przesunięcia (w tym 30 i 45 minut) i DST, a luka i godzina niejednoznaczna są wykrywalne i wymagają jawnej reguły po stronie aplikacji.

**Potwierdzone (Z):** punkt 2 w całości.

**Nie potwierdzone (N):** punkt 4.

**Czy zostawić test w repozytorium jako regresyjny?** **Rekomendacja: tak**, do Etapu 2.

- Za: tani (czysty test bez plików i bez telefonu), dokumentuje wymagania D1 i D26 jako wykonywalną specyfikację, wymusza strefę niezależnie od CI, wykrywa zmianę danych stref po aktualizacji pakietu.
- Przeciw: dodaje `timezone` do `dev_dependencies` w gałęzi, która może trafić do `ritmo-develop`; test jest jednocześnie PoC (kod pomocniczy `resolveLocal` jest w teście, a nie w `lib/`); jeśli D1 zostanie zmienione, test trzeba usunąć.
- Alternatywa: usunąć PoC przed scaleniem PR #1 i przywrócić przy starcie Etapu 2 (wtedy `timezone` nie wchodzi do `ritmo-develop`).
- W Etapie 2 pomocnik `resolveLocal` powinien przejść do `lib/` jako czysta funkcja, a przypadki z PoC stać się testami produkcyjnymi.

**Czy `timezone` w `dev_dependencies` wystarcza dla obecnego PoC?** **Tak.**

- Test importuje pakiet, a `lib/` nie. `flutter build apk` nie dodaje `dev_dependencies` do aplikacji, a baza stref w wersji `latest_all` jest w pakiecie jako dane w kodzie Dart (nie wymaga plików ani zasobów), więc test działa bez dodatkowej konfiguracji Fluttera (**Z**: CI zielone).
- Nie wystarcza na nic więcej: jakiekolwiek użycie w `lib/` (Etap 2) wymaga przeniesienia do `dependencies`, inicjalizacji bazy stref przy starcie (i pomiaru rozmiaru oraz czasu startu), osobnej zgody i decyzji D24.
- Przy przenosinach warto **zacieśnić zakres wersji** (obecny `>=0.9.4 <1.0.0` jest szeroki, a rozwiązana wersja nie jest znana z logów).

## 7. Co jest potrzebne od właściciela

1. Ocena PoC i akceptacja statusu z punktu 6 (albo uwagi).
2. Decyzja: zostawić test w repozytorium (rekomendacja) czy usunąć przed scaleniem PR #1.
3. Decyzje D25 i D26 (warianty w `RITMO_D25_D26_Time_Options.md`).
4. Osobna, wyraźna zgoda na start Etapu 2.
