# RITMO: status M0 (dokument żywy)

*Stan na 30.11.2026 · gałąź `m0-a1` (PR #1 otwarty, nie scalony) · kod aplikacji do commita `c2372b8`*

To dokument roboczy, który śledzi realizację pakietów M0. Nie zmienia zamrożonej bazy v1.3 (Product Specification, Architecture, Etapy 1–3). Statusy pakietów: **In code → Tests passed → Accepted**. „Tests passed” wymaga dowodu z uruchomienia GitHub Actions, a „Accepted” akceptacji właściciela na urządzeniu, nie samego zielonego CI.

## Statusy pakietów M0

| Pakiet | In code | Tests passed | Accepted |
| --- | --- | --- | --- |
| **M0-A1** logika wskaźnika „na godzinę” i testy | Accepted | Accepted | Accepted |
| **M0-A2** ustawienie trybu, UI, testy Store i widżetów | Accepted | Accepted | Accepted |
| M0-B `await` w setterach ustawień + bezpieczny restore (D14) | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-C obsługa `payOffset` (kontrolka, `Store.daysToPay` w Dashboardzie) | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-D usunięcie duplikatu `home.dart` / `shared.dart` | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-E testy bazy i migracji (`sqflite_common_ffi`), fikstury `calc_version = 1` | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |

Podział B–E pochodzi z propozycji w raporcie E1-AUDIT. Zakres B–E, zamknięcie Etapu 1 i errata do v1.3 pozostają nierozstrzygnięte (decyzja właściciela).

## M0-A1: dowody

- **Kod:** commity `9bc53d9` (logika i testy), `32e34bb` (testy granicy okresu).
- **Testy:** GitHub Actions, zadanie `checks` zakończone `success`: [`46309753396`](https://github.com/arekgrabka90/RITMO/actions/runs/46309753396/job/141493228393), [`46311397791`](https://github.com/arekgrabka90/RITMO/actions/runs/46311397791/job/141498380511), [`46311392665`](https://github.com/arekgrabka90/RITMO/actions/runs/46311392665/job/141498363123).
- **Akceptacja:** właściciel, 29.11.2026.

## M0-A2: dowody

- **Kod:** commity `c56d7fe` (Store, `hourly_view.dart`), `564ddb2` (Ustawienia, Dashboard), `346b271` (szczegóły okresu, Statystyki), `bfd2870` (Grafik), `46b9919` (testy widżetów).
- **Zmiany zaakceptowane przez właściciela:** `b401b74` (poprawka `Panel` w `theme.dart`: `Material` zamiast `Container`, żeby ListTile miał widoczny efekt dotknięcia) oraz `c2372b8` (workflow APK uruchamia się także na `ritmo-develop` i `m0-*`). Nie są cofane.
- **Testy:** GitHub Actions dla `c2372b8`: `checks` (analyze + wszystkie testy) [`46315182002`](https://github.com/arekgrabka90/RITMO/actions/runs/46315182002/job/141510357966) i `build` (analyze, testy, APK) [`46315176659`](https://github.com/arekgrabka90/RITMO/actions/runs/46315176659/job/141510341140), oba `success`. Logi nie były czytane, więc liczba testów i ostrzeżeń analizy jest nieznana.
- **Test na urządzeniu:** APK z CI zainstalowany i sprawdzony przez właściciela, potwierdzenie 30.11.2026.
- **Akceptacja:** właściciel, 30.11.2026.

## Dostarczony zakres M0-A (decyzje przyjęte)

- Dwa tryby wskaźnika „napiwki na godzinę”: **Na okres rozliczeniowy** (domyślnie) i **Na zmianę** (średnia ważona czasem, tylko zmiany z wpisem). Ustawienie w SharedPreferences (`tips_per_hour_mode`), poza kopią JSON v2.
- **C1:** wpisy samodzielne bez godzin nie wchodzą do licznika wskaźnika (zostają w sumie netto). Dotyczy też prognozy i raportu okresu.
- **C2:** wpis połączony ze zmianą jeszcze niezaczętą nie wchodzi do licznika.
- Prognoza zawsze liczy się wskaźnikiem okresowym, niezależnie od ustawienia.
- Wpis z dodatnimi godzinami i netto 0 to potwierdzone 0 zł/h, a brak kwalifikującego się wpisu to „—”.
- Statystyki: etykieta „okres” dla zakresu Okres, „zakres” dla 7 dni, roku i całości. Widoczna liczba „Średnio na godzinę” się zmieniła (wspólna funkcja zamiast Σnetto/ΣTip.hours).
- Karta „Dziś” i Grafik pokazują indywidualny wynik zmiany (z czasu zmiany), z oznaczeniem „(bieżąca)”, niezależnie od trybu.
- Zaokrąglanie `.round()` (połówki od zera), bez `roundDiv`. Czas liczony przez istniejące `elapsedMin` i `phaseOf`, DST bez zmian.
- Rozbieżności daty i miejsca pracy między zmianą a wpisem pozostają poza zakresem (obecne zachowanie, utrwalone testami `hourly_dates_test`).
- Bez zmian: `Tip.perHour`, CSV, JSON v2, schemat bazy, modele.
- Zmiany w CI (na prośbę właściciela): workflow `napiwnik-checks.yml` (analyze + test, bez `continue-on-error`), w `napiwnik-build.yml` test nie jest już opcjonalny. Nie oznacza to zamknięcia D6.

## Ograniczenia testów (nie blokują A2, nie są przedstawiane jako przetestowane)

- **Północ:** testy widżetów używają zmian dzisiaj o 00:00 i 00:10 i pomijają się do 00:12. W tym oknie nie dają dowodu.
- **DST:** CI działa w UTC, a `elapsedMin` w trakcie zmiany liczy z różnicy `DateTime` (czas rzeczywisty), więc zachowanie w noc zmiany czasu nie jest testowane. M0 go nie zmienia.
- **Karta „Dziś”:** zmiana pokazywana jest 4 godziny po końcu, więc jej tekstu nie da się stabilnie przetestować względem zegara. Wynik zmiany jest pokryty testami czystych funkcji, a sama karta tylko kodem i testem ręcznym. Gałąź zmiany w toku z wpisem nie ma testu widżetu.
- `Store.load()` i `restore()` wymagają bazy, więc nie są testowane (M0-E).
- `flutter analyze` uruchamia się z `--no-fatal-infos --no-fatal-warnings`: błędy blokują, ostrzeżenia nie.

## Różnice względem planu M0-A z roadmapy

- **Etykiety brutto i netto:** niezrealizowane dosłownie. Wskaźnik godzinowy jest netto z definicji, ale podpis „netto/h” nie został dodany, a etykiety brutto/netto przy procencie utargu i `Tip.perHour` zostały bez zmian. Czy to warunek zamknięcia roadmapowego M0-A, rozstrzyga właściciel.
- Pliki objęte zmianą wykraczają poza listę z roadmapy (`stats.dart`, `overview.dart`, testy): doszły `store.dart`, `settings.dart`, `dashboard.dart`, `period_details.dart`, `schedule.dart`, `theme.dart` (poprawka właściciela), `hourly.dart`, `hourly_view.dart`.

## Następny etap wg roadmapy

Kolejność: Etap 1 (audyt) → **M0** → Etap 2 (czas) → M1b → Etap 3 (rozliczenie) → test terenowy. M0 nie jest ukończone (pakiety B–E). Następny krok to decyzja właściciela o zakresie M0 po M0-A i o zamknięciu Etapu 1. Pierwszym kandydatem jest M0-B (restore i `await` w setterach), który wymaga decyzji D14. Etap 2 nie startuje przed zakończeniem M0 i rozstrzygnięciem D1, D9, D13. Merge PR #1 do `ritmo-develop` czeka na osobną decyzję.
