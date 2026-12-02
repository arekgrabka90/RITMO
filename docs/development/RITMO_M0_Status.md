# RITMO: status M0 (dokument żywy)

*Stan na 2.12.2026 · gałąź `m0-a1` (PR #1 otwarty, nie scalony) · kod aplikacji do commita `08f6c7d`*

To dokument roboczy, który śledzi realizację pakietów M0. Nie zmienia zamrożonej bazy v1.3 (Product Specification, Architecture, Etapy 1–3). Statusy pakietów: **In code → Tests passed → Accepted**. „Tests passed” wymaga dowodu z uruchomienia GitHub Actions, a „Accepted” akceptacji właściciela na urządzeniu, nie samego zielonego CI.

## Statusy pakietów M0

| Pakiet | In code | Tests passed | Accepted |
| --- | --- | --- | --- |
| **M0-A1** logika wskaźnika „na godzinę” i testy | Accepted | Accepted | Accepted |
| **M0-A2** ustawienie trybu, UI, testy Store i widżetów | Accepted | Accepted | Accepted |
| **M0-A3** etykiety brutto i netto ([`RITMO_M0A3_Labels.md`](RITMO_M0A3_Labels.md)) | Accepted | Accepted | Accepted |
| **M0-D** usunięcie duplikatu `home.dart` / `shared.dart` (patrz „M0-D: zakres i dowody”) | zaimplementowane, czeka na akceptację | CI zielone (dowody niżej), czeka na akceptację | czeka na test na urządzeniu i decyzję właściciela |
| M0-E testy bazy i migracji (`sqflite_common_ffi`), fikstury `calc_version = 1`: w planie jako 3., zakres nie zatwierdzony | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-B, część restore ([`RITMO_D14_Safe_Restore.md`](RITMO_D14_Safe_Restore.md)): **D14 = A Accepted** (ze stanem awaryjnym), w planie jako 4., czeka na zgodę na start | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-B, część `await` w setterach ustawień: zakres nie zatwierdzony | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-C obsługa `payOffset` (kontrolka, `Store.daysToPay` w Dashboardzie): w planie jako 5., zakres nie zatwierdzony | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |

Podział B–E pochodzi z propozycji w raporcie E1-AUDIT. Zatwierdzono kolejność jako plan (patrz niżej) oraz zakres M0-A3 i D14. Zakres pozostałych pakietów (E, `await` w setterach, C), zamknięcie Etapu 1 i errata do v1.3 pozostają nierozstrzygnięte (decyzja właściciela).

## Plan kolejności M0 (zatwierdzony jako plan 1.12.2026)

1. **M0-A3** (etykiety): zaimplementowane i zaakceptowane 1.12.2026.
2. **M0-D** (duplikat `TipTile` i pomocników): zaimplementowane 2.12.2026, czeka na akceptację.
3. **M0-E** (testy bazy i migracji, `sqflite_common_ffi`, fikstury `calc_version = 1`): przygotowuje testy przed restore.
4. **M0-B** (restore wg D14 i pozostałe zmiany setterów).
5. **M0-C** (`payOffset`): osobny pakiet funkcjonalny.

**Zatwierdzenie kolejności nie jest pozwoleniem na rozpoczęcie wszystkich pakietów.** Start każdego pakietu wymaga osobnej zgody właściciela. Zgoda na start M0-A3 została udzielona 1.12.2026, a na M0-D 2.12.2026 (polecenie „Kontynuuj zgodnie z planem”, patrz niżej). Pozostałe pakiety nie są rozpoczęte.

## Decyzje właściciela z 30.11.2026 (po zamknięciu M0-A2)

- M0-A1 i M0-A2: Accepted. Commity `b401b74` (poprawka `Panel`) i `c2372b8` (workflow APK) zostają w PR #1, bez revertów. Dokumentacja M0-A2 (`abdc1c4`) zaakceptowana. PR #1 pozostaje otwarty i nie jest scalany.
- Roadmapowy M0-A nie był zamknięty jako w pełni zgodny ze specyfikacją do czasu zaakceptowania M0-A3 (etykiety brutto i netto). M0-A3 zostało zaakceptowane 1.12.2026.
- **M0-A3:** zatwierdzony zakres L1, L2, L3, L5. L4 (brutto, odliczenie i netto w `TipTile` i formularzu) odrzucone na tym etapie. CSV, JSON, schemat i wzory bez zmian. Obie kopie `TipTile`, bez zależności od M0-D.
- **D14 = A: Accepted**, zgodnie z Architecture §6a, z warunkami: wycofanie także po zatwierdzeniu transakcji SQLite, brak usuwania flagi i plików przy nieudanym wycofaniu, Dokończ i Wycofaj odporne na ponowne uruchomienie, dokładny wcześniejszy stan prefs (także brak klucza), jawnie udokumentowana prywatność i niezweryfikowane `allowBackup`, minimalne porty. Retencja plików tylko ostatniej operacji, bez opcji „Odłóż”.

## Decyzje właściciela z 1.12.2026

- Dokumentacja zapisana w `113a59a` przyjęta.
- **D14, stan awaryjny:** gdy `restore_in_progress` istnieje, a wszystkie wymagane pliki odzyskiwania są niedostępne, aplikacja nie wykonuje Dokończ ani Wycofaj, nie usuwa flagi, nie usuwa ani nie nadpisuje pozostałych danych, blokuje normalne korzystanie i pokazuje komunikat o braku możliwości bezpiecznego odzyskania. Brak opcji „Odłóż”. Stan bazy jest opisywany jako **nieznany**. Szczegóły i kryteria D14-K15, K16, K17 w `RITMO_D14_Safe_Restore.md`.
- **Kolejność M0 zatwierdzona jako plan:** M0-A3, M0-D, M0-E, M0-B, M0-C (bez zgody na start pakietów poza M0-A3).
- **Zgoda na start M0-A3** i wolna ręka w realizacji zgodnie z dokumentacją i ustaleniami.
- **M0-A3: Accepted** (In code, Tests passed, Accepted). Test APK na urządzeniu zakończony pomyślnie, układ interfejsu prawidłowy (bez problemów z zawijaniem etykiet, wysokością `TipTile` i rozmieszczeniem elementów). Weryfikacja obejmuje zmiany opisane w raporcie A3.
- PR #1 pozostaje otwarty i nie jest scalany. Start M0-D i każdego kolejnego pakietu wymaga osobnej zgody.
- Zamrożona baza v1.3 bez zmian.

## Decyzje właściciela z 2.12.2026

- Polecenie „**Kontynuuj zgodnie z planem**”. Zostało odczytane jako zgoda na start następnego pakietu z planu, czyli **M0-D**. Zakres M0-D nie był wcześniej formalnie zatwierdzony, więc przyjęto najwęższy zakres wynikający z raportu E1-AUDIT i planu (patrz „M0-D: zakres i dowody”). Jeśli zakres lub odczyt polecenia jest inny, zmiana jest odwracalna (dwa małe commity).
- M0-E, M0-B i M0-C nie są rozpoczęte.

## M0-D: zakres i dowody (2.12.2026)

**Zakres (przyjęty, minimalny):** usunięcie duplikatu pomocników UI (`openForm`, `WorkplaceChips`, `deleteTipWithUndo`, `showTipOptions`, `TipTile`), które były w dwóch identycznych plikach (`home.dart`, `shared.dart`). Zostaje `shared.dart`, a `home.dart` jest usunięty. **Bez zmiany zachowania:** żadnych zmian etykiet, formatów, obliczeń, CSV, JSON v2, schematu, modeli ani `store.dart`.

**Sprawdzone importy (Z, odczyt kodu na `m0-a1`):** `home.dart` importowały `dashboard.dart`, `period_details.dart` i `stats.dart`. `shared.dart` importowały `schedule.dart` i `shift_actions.dart`. Żadnego z plików nie importowały `main.dart`, `shift_form.dart`, `bulk_plan.dart`, `entry_form.dart` ani `settings.dart`. Żaden plik nie importował obu naraz.

**Commity na `m0-a1`:**

- `fe7cb25`: `dashboard.dart`, `period_details.dart` i `stats.dart` importują `shared.dart` (w każdym po jednej linii importu, +1/−1 wg statystyk commita), a `tiptile_labels_test.dart` testuje jednę kopię `TipTile`.
- `08f6c7d`: usunięcie `napiwnik/lib/screens/home.dart`.

**CI dla `08f6c7d`:** `checks` [`46877510856`](https://github.com/arekgrabka90/RITMO/actions/runs/46877510856/job/143447479727) i [`46877502590`](https://github.com/arekgrabka90/RITMO/actions/runs/46877502590/job/143447447879) oraz `build` (analyze, testy, APK) [`46877502717`](https://github.com/arekgrabka90/RITMO/actions/runs/46877502717/job/143447448161), wszystkie `success`. Logi nie były czytane, więc liczba testów i ostrzeżeń analizy jest nieznana.

**Kryteria akceptacji M0-D:**

1. **D-K1:** w kodzie jest jedna kopia pomocników (`shared.dart`), a wszystkie importy wskazują na nią. Spełnione (lista importów wyżej, CI kompiluje).
2. **D-K2:** zero zmian zachowania. Spełnione wg diffu: trzy ekrany zmieniły tylko po jednej linii importu, a symbole w usuniętym pliku były identyczne z `shared.dart` (obie kopie edytowane identycznie w A3).
3. **D-K3:** zielone `checks` i `build`. Spełnione.
4. **D-K4:** brak zmian etykiet, formatów, CSV, JSON v2, schematu, modeli i `store.dart`. Spełnione (lista plików w commitach).
5. **D-K5:** test `TipTile` działa na jednej kopii. Spełnione.
6. **D-K6:** sprawdzenie APK na urządzeniu i decyzja właściciela. **Czeka.**

**Ograniczenie:** nie porównywałem kodu `home.dart` z `shared.dart` w momencie usunięcia (Niezweryfikowane): zakładam tożsamość na podstawie ostatnich commitów (A3 zmienił obie kopie identycznie, żadne późniejsze zmiany nie dotyczyły `home.dart`). Zielone CI potwierdza, że po usunięciu aplikacja się kompiluje i testy przechodzą.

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

## M0-A3: dowody (1.12.2026)

- **Kod:** commity `a730c5c` (`labels.dart`, `hourly_view.dart`, `overview.dart`), `38960e6` (`TipTile` w obu kopiach, formularz wpisu), `3b4f111` (Dashboard, szczegóły okresu), `9e7d137` (Statystyki, testy tekstowe), `4d2143a` (nowe testy, asercje w `overview_extras_test` i `sales_test`).
- **Testy:** GitHub Actions dla `4d2143a`: `checks` [`46624240950`](https://github.com/arekgrabka90/RITMO/actions/runs/46624240950/job/142561640486) i [`46624229591`](https://github.com/arekgrabka90/RITMO/actions/runs/46624229591/job/142561599953) oraz `build` (analyze, testy, APK) [`46624229555`](https://github.com/arekgrabka90/RITMO/actions/runs/46624229555/job/142561599716), wszystkie `success`. Logi nie były czytane, więc liczba testów i ostrzeżeń analizy jest nieznana.
- **Zakres:** nie zmieniono `export.dart`, `backup.dart`, `models.dart`, `store.dart`, `db.dart` (CSV, JSON v2, schemat i wzory bez zmian). L4 nie wprowadzone. W testach liczbowych zmieniły się tylko asercje tekstowe.
- **Test na urządzeniu:** APK z CI zainstalowany i sprawdzony przez właściciela, potwierdzenie 1.12.2026: układ interfejsu prawidłowy, bez problemów z zawijaniem etykiet, wysokością `TipTile` i rozmieszczeniem elementów. Weryfikacja obejmuje zmiany opisane w raporcie A3.
- **Akceptacja:** właściciel, 1.12.2026. Szczegóły kryteriów A3-K1…K10 w `RITMO_M0A3_Labels.md`.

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

## Ograniczenia testów (nie blokują A2 ani A3, nie są przedstawiane jako przetestowane automatycznie)

- **Północ:** testy widżetów używają zmian dzisiaj o 00:00 i 00:10 i pomijają się do 00:12. W tym oknie nie dają dowodu.
- **DST:** CI działa w UTC, a `elapsedMin` w trakcie zmiany liczy z różnicy `DateTime` (czas rzeczywisty), więc zachowanie w noc zmiany czasu nie jest testowane. M0 go nie zmienia.
- **Karta „Dziś”:** zmiana pokazywana jest 4 godziny po końcu, więc jej tekstu nie da się stabilnie przetestować względem zegara. Wynik zmiany jest pokryty testami czystych funkcji, a sama karta tylko kodem i testem ręcznym. Gałąź zmiany w toku z wpisem nie ma testu widżetu. Dotyczy to też oznaczenia procentu utargu („brutto”) na tej karcie w A3.
- **A3, tylko kod i test ręczny (bez testu widżetu):** pasek celu („Cel netto”), tytuł „Napiwki według miejsca (netto)” i etykiety kwot netto w Statystykach (pokryte automatycznie tylko jako stałe w `labels_test`).
- `Store.load()` i `restore()` wymagają bazy, więc nie są testowane (M0-E; dla restore plan w `RITMO_D14_Safe_Restore.md`).
- `flutter analyze` uruchamia się z `--no-fatal-infos --no-fatal-warnings`: błędy blokują, ostrzeżenia nie.

## Różnice względem planu M0-A z roadmapy

- **Etykiety brutto i netto:** niezrealizowane dosłownie w M0-A1 i M0-A2, naprawione w M0-A3 (Accepted 1.12.2026).
- Pliki objęte zmianą wykraczają poza listę z roadmapy (`stats.dart`, `overview.dart`, testy): doszły `store.dart`, `settings.dart`, `dashboard.dart`, `period_details.dart`, `schedule.dart`, `theme.dart` (poprawka właściciela), `hourly.dart`, `hourly_view.dart`, a w A3 `labels.dart`, `home.dart`, `shared.dart`, `entry_form.dart`. W M0-D usunięto `home.dart`.

## Następny etap wg roadmapy

Kolejność: Etap 1 (audyt) → **M0** → Etap 2 (czas) → M1b → Etap 3 (rozliczenie) → test terenowy. M0 nie jest ukończone. Etap 2 nie startuje przed zakończeniem M0 i rozstrzygnięciem D1, D9, D13. Merge PR #1 do `ritmo-develop` czeka na osobną decyzję. Najbliższy krok: ocena i akceptacja M0-D (test APK) przez właściciela. Start M0-E i kolejnych pakietów wymaga osobnej zgody.
