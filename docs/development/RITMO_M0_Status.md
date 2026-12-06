# RITMO: status M0 (dokument żywy)

*Stan na 5.12.2026 · gałąź `m0-a1` (PR #1 otwarty, nie scalony) · kod aplikacji i testów do commita `58398a9`*

To dokument roboczy, który śledzi realizację pakietów M0. Nie zmienia zamrożonej bazy v1.3 (Product Specification, Architecture, Etapy 1–3). Statusy pakietów: **In code → Tests passed → Accepted**. „Tests passed” wymaga dowodu z uruchomienia GitHub Actions, a „Accepted” akceptacji właściciela na urządzeniu, nie samego zielonego CI.

## Statusy pakietów M0

| Pakiet | In code | Tests passed | Accepted |
| --- | --- | --- | --- |
| **M0-A1** logika wskaźnika „na godzinę” i testy | Accepted | Accepted | Accepted |
| **M0-A2** ustawienie trybu, UI, testy Store i widżetów | Accepted | Accepted | Accepted |
| **M0-A3** etykiety brutto i netto ([`RITMO_M0A3_Labels.md`](RITMO_M0A3_Labels.md)) | Accepted | Accepted | Accepted |
| **M0-D** usunięcie duplikatu `home.dart` / `shared.dart` | Accepted | Accepted | Accepted |
| **M0-E** testy bazy i migracji, fikstury `calc_version` (patrz „M0-E: zakres i dowody”) | Accepted (wg właściciela, 5.12.2026) | Accepted (wg właściciela, 5.12.2026; patrz „M0-E: zakres i dowody”) | Accepted (właściciel, 5.12.2026, „APK OK”) |
| M0-B, część restore ([`RITMO_D14_Safe_Restore.md`](RITMO_D14_Safe_Restore.md)): **D14 = A Accepted** (ze stanem awaryjnym), w planie jako 4., czeka na zgodę na start | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-B, część `await` w setterach ustawień: zakres nie zatwierdzony | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |
| M0-C obsługa `payOffset` (kontrolka, `Store.daysToPay` w Dashboardzie): w planie jako 5., zakres nie zatwierdzony | nie rozpoczęto | nie rozpoczęto | nie rozpoczęto |

Podział B–E pochodzi z propozycji w raporcie E1-AUDIT. Zatwierdzono kolejność jako plan (patrz niżej) oraz zakres M0-A3 i D14. Zakres pozostałych pakietów (`await` w setterach, C), zamknięcie Etapu 1 i errata do v1.3 pozostają nierozstrzygnięte (decyzja właściciela).

## Plan kolejności M0 (zatwierdzony jako plan 1.12.2026)

1. **M0-A3** (etykiety): zaakceptowane 1.12.2026.
2. **M0-D** (duplikat `TipTile` i pomocników): zaakceptowane 2.12.2026.
3. **M0-E** (testy bazy i migracji, `sqflite_common_ffi`, fikstury `calc_version`): zaimplementowane 2–3.12.2026, **zaakceptowane przez właściciela 5.12.2026** („APK OK”).
4. **M0-B** (restore wg D14 i pozostałe zmiany setterów).
5. **M0-C** (`payOffset`): osobny pakiet funkcjonalny.

**Zatwierdzenie kolejności nie jest pozwoleniem na rozpoczęcie wszystkich pakietów.** Start każdego pakietu wymaga osobnej zgody właściciela. Zgoda na start M0-A3 została udzielona 1.12.2026, na M0-D 2.12.2026 („Kontynuuj zgodnie z planem”), a na M0-E 2.12.2026 („Zacznij kolejny etap wg planu”). M0-B i M0-C nie są rozpoczęte.

## Decyzje właściciela z 30.11.2026 (po zamknięciu M0-A2)

- M0-A1 i M0-A2: Accepted. Commity `b401b74` (poprawka `Panel`) i `c2372b8` (workflow APK) zostają w PR #1, bez revertów. Dokumentacja M0-A2 (`abdc1c4`) zaakceptowana. PR #1 pozostaje otwarty i nie jest scalany.
- Roadmapowy M0-A nie był zamknięty jako w pełni zgodny ze specyfikacją do czasu zaakceptowania M0-A3 (etykiety brutto i netto). M0-A3 zostało zaakceptowane 1.12.2026.
- **M0-A3:** zatwierdzony zakres L1, L2, L3, L5. L4 (brutto, odliczenie i netto w `TipTile` i formularzu) odrzucone na tym etapie. CSV, JSON, schemat i wzory bez zmian.
- **D14 = A: Accepted**, zgodnie z Architecture §6a, z warunkami: wycofanie także po zatwierdzeniu transakcji SQLite, brak usuwania flagi i plików przy nieudanym wycofaniu, Dokończ i Wycofaj odporne na ponowne uruchomienie, dokładny wcześniejszy stan prefs (także brak klucza), jawnie udokumentowana prywatność i niezweryfikowane `allowBackup`, minimalne porty. Retencja plików tylko ostatniej operacji, bez opcji „Odłóż”.

## Decyzje właściciela z 1.12.2026

- Dokumentacja zapisana w `113a59a` przyjęta.
- **D14, stan awaryjny:** gdy `restore_in_progress` istnieje, a wszystkie wymagane pliki odzyskiwania są niedostępne, aplikacja nie wykonuje Dokończ ani Wycofaj, nie usuwa flagi, nie usuwa ani nie nadpisuje pozostałych danych, blokuje normalne korzystanie i pokazuje komunikat o braku możliwości bezpiecznego odzyskania. Brak opcji „Odłóż”. Stan bazy jest opisywany jako **nieznany**. Szczegóły i kryteria D14-K15, K16, K17 w `RITMO_D14_Safe_Restore.md`.
- **Kolejność M0 zatwierdzona jako plan:** M0-A3, M0-D, M0-E, M0-B, M0-C (bez zgody na start pakietów poza M0-A3).
- **Zgoda na start M0-A3** i wolna ręka w realizacji zgodnie z dokumentacją i ustaleniami.
- **M0-A3: Accepted** (In code, Tests passed, Accepted). Test APK na urządzeniu zakończony pomyślnie, układ interfejsu prawidłowy.
- PR #1 pozostaje otwarty i nie jest scalany.
- Zamrożona baza v1.3 bez zmian.

## Decyzje właściciela z 2.12.2026

- Polecenie „**Kontynuuj zgodnie z planem**” zostało odczytane jako zgoda na start **M0-D**. Zakres M0-D (najwęższy, z raportu E1-AUDIT) był odwracalny.
- **M0-D: Accepted** (In code, Tests passed, Accepted). APK sprawdzone na urządzeniu („APK ok”).
- Polecenie „**Zacznij kolejny etap wg planu**”: zgoda na start **M0-E**. Zakres M0-E nie był wcześniej formalnie zatwierdzony, więc przyjęto zakres z roadmapy (Etapy 1–3, pakiet M0: testy bazy z `sqflite_common_ffi`, fikstury `calc_version`) i Architecture §5a i §6 (patrz niżej).
- M0-B i M0-C nie są rozpoczęte.

## Decyzje właściciela z 3.12.2026

- **Niezależna ocena M0-E** (kod, testy, migracje, dokumentacja, GitHub Actions): ocena techniczna pozytywna, nie ma potrzeby cofania zmian aplikacji.
- **`calcVersion = 2`.** Architecture §5a definiuje wersję 1 jako logikę z `f39ac37`, a C1 i C2 zmieniają wyniki dla tych samych wejść, więc według przyjętej reguły to zmiana algorytmu. **Reguła §5a nie jest zmieniana.** Zachowane historyczne fikstury wersji 1 (C1 = 2500, C2 = 2250) oraz fikstury wersji 2 (C1 = 1500, C2 = 1500).
- Statusy M0-E wg właściciela na 3.12.2026: In code pozytywna ocena, Tests passed pozytywna ocena dotychczasowych przebiegów (wymagane ponowne CI po zmianie wersji), Accepted czeka na test APK. **Zaktualizowane 5.12.2026, patrz niżej.** M0-B i M0-C nie są rozpoczęte. PR #1 pozostaje otwarty i nie jest scalany.

## Decyzje właściciela z 5.12.2026

- **M0-E: Accepted** we wszystkich trzech statusach (In code, Tests passed, Accepted), po teście APK na urządzeniu („APK OK”). To rozstrzyga E-K8.
- M0-B i M0-C nie są rozpoczęte, start każdego wymaga osobnej zgody. PR #1 pozostaje otwarty i nie jest scalany. Zamrożona baza v1.3 bez zmian.

## M0-D: dowody (2.12.2026)

- **Zakres:** usunięcie duplikatu pomocników UI (`home.dart` usunięty, zostaje `shared.dart`). Bez zmian zachowania.
- **Commity:** `fe7cb25` (trzy ekrany importują `shared.dart`, +1/−1 w każdym; test `TipTile` na jednej kopii) i `08f6c7d` (usunięcie `home.dart`).
- **CI dla `08f6c7d`:** `checks` [`46877510856`](https://github.com/arekgrabka90/RITMO/actions/runs/46877510856/job/143447479727) i [`46877502590`](https://github.com/arekgrabka90/RITMO/actions/runs/46877502590/job/143447447879) oraz `build` [`46877502717`](https://github.com/arekgrabka90/RITMO/actions/runs/46877502717/job/143447448161), wszystkie `success`.
- **Akceptacja:** właściciel, 2.12.2026, po teście APK.

## M0-E: zakres i dowody (2–3.12.2026, akceptacja 5.12.2026)

**Zakres (przyjęty, bez zmiany zachowania aplikacji):**

- **Zależność tylko do testów:** `sqflite_common_ffi` w `dev_dependencies` (nie trafia do aplikacji).
- **Minimalny szew w `db.dart`:** `AppDb.openAt(path, {singleInstance})` z tą samą konfiguracją co dotąd (wersja 4, `onConfigure`, `onCreate`, `onUpgrade`), wołane przez `_open()` ze ścieżką `napiwnik.db`, oraz `AppDb.testInstance` (`@visibleForTesting`). Schemat i migracje bez zmian (Z, odczyt kodu).
- **`calc_version.dart`:** stała `calcVersion = 2` (od 3.12.2026, wcześniej tymczasowo 1) i `calc_fixtures_test` z fiksturami wersji 1 i 2.
- **Fikstury kalkulatora (`calc_fixtures_test`):**
  - **wersja 2 (obecna logika):** A (okres 16–22.11, 136 zł/h i prognoza 47044), B (prognoza 28000), C (kwoty, godziny, zaokrąglanie), C1 = 1500, C2 = 1500;
  - **wersja 1 (historyczna, logika z `f39ac37`):** A i B dają ten sam wynik co wersja 2, C1 = 2500, C2 = 2250. Aplikacja wersji 1 już nie liczy, więc wzorem jest odtworzona w teście formuła stawki godzinowej v1 (licznik: napiwki netto wszystkich wpisów okresu, mianownik: odpracowane minuty, `.round()`), zastosowana do sum zwracanych przez obecny kod (napiwki netto, minuty i liczba wpisów nie różnią się między wersjami).
- **Testy schematu i migracji (`db_migration_test`):** migracje z wersji 1, 2 i 3 do 4 (dane wiersz po wierszu, wartości domyślne, sumy, `user_version` 4, klucze obce), schemat po migracji taki sam jak w bazie od zera, ponowne otwarcie bez zmian, `ON DELETE SET NULL`, odrzucanie wpisu z nieistniejącym miejscem oraz obecne zachowanie: brak `UNIQUE` na `shifts.tip_id`.
- **Testy Store na prawdziwej bazie w pamięci (`store_db_test`):** `load`, miejsca pracy, wpisy, `addTipForShift` (transakcja i `StateError` przy drugim wpisie), usuwanie zmiany, wpisu i miejsca, `applyBulk` i `revertBulk`, kopia zapasowa i restore (przywrócenie z zachowaniem identyfikatorów, zastąpienie danych, uszkodzony plik bez zmian danych). To opis OBECNEGO zachowania, w tym nieatomowego restore (siatka bezpieczeństwa przed M0-B).
- **CI:** w obu workflow krok instalacji `libsqlite3-dev` (testy bazy potrzebują biblioteki SQLite).

**Commity na `m0-a1`:** `8b1a740` (infrastruktura, `calc_version`, fikstury, CI), `6174220` (testy migracji), `861109d` (testy Store), `f187291` (poprawka jednego testu), `d771b50` i `968d716` (dokumentacja), `58398a9` (`calcVersion = 2` i fikstury wersji 1 i 2), a także tymczasowa diagnostyka CI `8a133a3` usunięta w `63ffae1`. Późniejsze: `7d80a4a` (tylko komentarz w `calc_version.dart`) i `8377163` (dokumentacja).

**Przebieg CI (jawnie):** `861109d` był **czerwony**. Logi nie są dla mnie dostępne, więc dodano tymczasowy workflow z osobnym zadaniem na test. Wskazał jedyny czerwony test: asercja, że `revertBulk` przywraca zastąpioną zmianę pod starym `id`. Kod aplikacji wstawia ją bez `id` (nowy rekord), co zgadza się z audytem E1. Poprawiono test (`f187291`), a nie aplikację, więc to **obecne zachowanie, nie błąd wprowadzony przez M0-E**. Diagnostykę usunięto.

**CI zielone przed zmianą `calcVersion` (głowa `d771b50`, analiza, wszystkie testy i APK):** `checks` [`47061993836`](https://github.com/arekgrabka90/RITMO/actions/runs/47061993836/job/144099501134) i [`47061984609`](https://github.com/arekgrabka90/RITMO/actions/runs/47061984609/job/144099469488) oraz `build` [`47061984488`](https://github.com/arekgrabka90/RITMO/actions/runs/47061984488/job/144099469538), wszystkie `success`.

**CI po zmianie `calcVersion = 2`:** `checks` (analiza i wszystkie testy) dla `8377163` zakończone `success`: [`47308976720`](https://github.com/arekgrabka90/RITMO/actions/runs/47308976720/job/144959141141). Zadanie `build` z APK dla `58398a9` i `7d80a4a` nie było widoczne dla asystenta; APK z gałęzi został sprawdzony na urządzeniu przez właściciela („APK OK”, 5.12.2026).

**Kryteria akceptacji M0-E:**

1. **E-K1:** migracje z v1, v2 i v3 do v4 zachowują dane i prowadzą do schematu bazy od zera. Spełnione (CI), ale na odtworzonym DDL (patrz ograniczenia).
2. **E-K2:** klucze obce i `ON DELETE SET NULL` zweryfikowane na prawdziwej bazie. Spełnione.
3. **E-K3:** Store (zapisy, transakcja wpisu ze zmianą, usuwanie, bulk, kopia i restore) opisany testami na prawdziwej bazie. Spełnione.
4. **E-K4:** fikstury kalkulatora: historyczne wersji 1 (z `f39ac37`, w tym C1 = 2500 i C2 = 2250) oraz obecne wersji 2 (C1 = 1500, C2 = 1500). Spełnione.
5. **E-K5:** zero zmian zachowania aplikacji, schematu, JSON v2, CSV i wzorów. Spełnione wg diffu (poza dodanym szwem `openAt` i `testInstance`, bez wpływu na działanie).
6. **E-K6:** zielone `checks` (analyze i wszystkie testy) i `build` (APK) na głowie `m0-a1`. Spełnione dla `d771b50`. Po zmianie `calcVersion`: `checks` zielone dla `8377163`, `build` niewidoczny dla asystenta (patrz „CI po zmianie `calcVersion = 2`”).
7. **E-K7:** `calcVersion = 2`, reguła §5a bez zmian. Spełnione w kodzie.
8. **E-K8:** sprawdzenie APK na urządzeniu i decyzja właściciela (szew w `db.dart` dotyczy otwarcia bazy w aplikacji). **Spełnione: „APK OK”, właściciel, 5.12.2026.**

**Ograniczenia i uwagi:**

- DDL wersji 1–3 bazy jest odtworzony z kroków `onUpgrade`, bo oryginalnych instalacji nie mamy. Testy nie są dowodem na prawdziwe stare bazy z telefonów.
- Testy działają na SQLite z systemu komputera (biblioteka z CI), nie na SQLite z Androida.
- Testy opisują obecne zachowanie, w tym: nieatomowy restore, `revertBulk` wstawiający zmianę pod nowym `id`, brak `UNIQUE` na `shifts.tip_id`.
- `Store.load()` pokryte tylko dla pustej bazy i jako część restore. Nie testowano: `Store.load()` po przerwanym restore, przeniesienia ustawień z SharedPreferences po restore (poza celem) ani migracji na urządzeniu.
- Fikstury wersji 1 dla C1 i C2 opierają się na odtworzonym w teście wzorze, a nie na uruchomieniu starego kodu (kodu `f39ac37` w aplikacji już nie ma). Zgodność wzoru z `f39ac37` wynika z odczytu poprzedniej wersji `PeriodStats.tipsPerHour` (Z), a nie z automatycznego porównania.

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
- `flutter analyze` uruchamia się z `--no-fatal-infos --no-fatal-warnings`: błędy blokują, ostrzeżenia nie.

## Różnice względem planu M0-A z roadmapy

- **Etykiety brutto i netto:** niezrealizowane dosłownie w M0-A1 i M0-A2, naprawione w M0-A3 (Accepted 1.12.2026).
- Pliki objęte zmianą wykraczają poza listę z roadmapy (`stats.dart`, `overview.dart`, testy): doszły `store.dart`, `settings.dart`, `dashboard.dart`, `period_details.dart`, `schedule.dart`, `theme.dart` (poprawka właściciela), `hourly.dart`, `hourly_view.dart`, a w A3 `labels.dart`, `home.dart`, `shared.dart`, `entry_form.dart`. W M0-D usunięto `home.dart`, a w M0-E zmieniono `db.dart` (szew testowy) i dodano `calc_version.dart`.

## Następny etap wg roadmapy

Kolejność: Etap 1 (audyt) → **M0** → Etap 2 (czas) → M1b → Etap 3 (rozliczenie) → test terenowy. M0 nie jest ukończone. Etap 2 nie startuje przed zakończeniem M0 i rozstrzygnięciem D1, D9, D13. Merge PR #1 do `ritmo-develop` czeka na osobną decyzję. M0-E zaakceptowane 5.12.2026. Najbliższy krok: zgoda właściciela na start następnego pakietu wg planu (M0-B, potem M0-C). Start M0-B i M0-C wymaga osobnej zgody.
