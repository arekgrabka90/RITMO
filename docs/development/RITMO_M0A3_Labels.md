# RITMO M0-A3: etykiety brutto i netto

*Specyfikacja zakresu · zatwierdzona decyzją właściciela 30.11.2026 · zaimplementowana 1.12.2026 na gałęzi `m0-a1` · **zaakceptowana przez właściciela 1.12.2026** (test APK na urządzeniu pomyślny)*

Dokument roboczy, nie zmienia zamrożonej bazy v1.3. Pakiet domyka roadmapowy punkt M0 „etykiety brutto i netto”, który w M0-A1 i M0-A2 nie został zrealizowany dosłownie (patrz `RITMO_M0_Status.md`). Oznaczenia: **Z** = zweryfikowane w kodzie, **Spec** = zapis z zamrożonej dokumentacji, **Propozycja** = propozycja techniczna.

## Akceptacja (1.12.2026)

- **Test APK na urządzeniu:** zakończony pomyślnie (potwierdzenie właściciela, 1.12.2026). Układ interfejsu jest prawidłowy: bez problemów z zawijaniem etykiet, wysokością `TipTile` i rozmieszczeniem elementów. Weryfikacja obejmuje zmiany opisane w raporcie A3. Zakres ręcznego testu nie jest rozpisany punkt po punkcie.
- **Statusy:** In code: **Accepted**. Tests passed: **Accepted**. Accepted: **Accepted** (właściciel, 1.12.2026).
- Kryterium A3-K9 (zielone CI i sprawdzenie APK na urządzeniu) jest spełnione. Pozostałe kryteria A3-K1…K8 i K10 uznane w zakresie raportu i testu APK.
- Akceptacja **nie zmienia** ograniczeń testów automatycznych (sekcja Ryzyka i ograniczenia): miejsca bez testu widżetu pozostają bez testu automatycznego.
- PR #1 pozostaje otwarty i nie jest scalany. Start M0-D i kolejnych pakietów wymaga osobnej zgody właściciela.

## Wymaganie (źródła)

- **Spec, Product Specification §10, M0:** „spójne godziny, etykiety brutto i netto, `calc_version = 1`”.
- **Spec, Etapy 1–3, pakiet M0:** „etykiety brutto i netto”. NEXT STEP wymaga też „testu etykiet brutto i netto”.
- **Spec, Product Specification §4.2:** „nigdy nie mieszamy brutto i netto w jednej liczbie”. Napiwki na zmianie: brutto i netto osobno, z etykietą. Napiwki na godzinę: netto. Napiwek jako % utargu: brutto.
- Dokumentacja nie wskazuje ekranów ani tekstów. Zakres poniżej jest odczytem właściciela.

## Decyzja właściciela (30.11.2026)

- Zatwierdzony kierunek: osobny pakiet **M0-A3** z punktami **L1, L2, L3, L5**.
- **L4 odrzucone na tym etapie:** bez dodatkowej prezentacji „brutto X · odliczenie Y · netto Z” w `TipTile` i formularzu wpisu.
- Bez zmian: CSV (nagłówek i wartości), JSON v2, schemat bazy, wzory obliczeń, semantyka `Tip.perHour`, zaokrąglanie `.round()`.
- Zmiana obejmuje **obie kopie `TipTile`** (`home.dart` i `shared.dart`). A3 **nie zależy** od wcześniejszego wykonania M0-D.
- Etykiety zatwierdzone wcześniej („Średnio na godzinę – okres”, „– zakres”, „– zmiany z wpisem”) zostają bez zmian. Dopisek „netto” dochodzi przy wartości, nie w etykiecie.
- 1.12.2026: zgoda na start M0-A3 i wolna ręka w realizacji zgodnie z dokumentacją.

## Zakres i miejsca zmian (Z, stan sprzed A3)

**L1: wartości godzinowe jako netto**

- `hourly_view.dart`: `hourlyValueText` (Dashboard, szczegóły okresu, Statystyki) i `shiftRateText` (karta „Dziś”, Grafik).
- `overview.dart`: linia „Napiwki na godzinę” w `periodReportText`.
- `TipTile` w `home.dart` i `shared.dart`: „X/h” z `Tip.perHour`.
- Bez zmian: podgląd w formularzu (jest w panelu „Netto”, kontekst wystarcza) i kolumna CSV `na_godzine`.

**L2: procent utargu jako liczony od brutto**

- `overview.dart`: `salesLine` (Dashboard, szczegóły okresu, raport).
- `TipTile` (obie kopie): „utarg X · P%”.
- `entry_form.dart`: podgląd „napiwek ok. P% utargu”.
- `dashboard.dart`: karta „Dziś” („P% utargu”).

**L3: pozostałe kwoty netto bez kontekstu**

- `stats.dart`: „Średnio na zmianę”, „Najlepsza zmiana”, „Wg miejsca pracy”, wykres „Średnio na zmianę wg dnia tygodnia”.
- `period_details.dart`: „Napiwki według miejsca”.
- `TipTile` (obie kopie): podpis „netto” przy kwocie po prawej.
- `dashboard.dart`: „Cel X” na pasku postępu (liczony od netto).
- Już oznaczone, bez zmian: „Napiwki netto”, „Suma netto”, „Netto …” w tytułach wykresów, „Netto X” w opcjach wpisu, panel „Netto” w formularzu, „Napiwki wpisane: netto X”, „Napiwki netto X” na karcie „Dziś”, „Kwota netto” w oknie celu.

**L5: testy** etykiet oraz aktualizacja testów, które sprawdzają zmienione teksty (patrz Testy).

## Brzmienie (zrealizowane, zamraża je test)

- Wartość godzinowa: „12,86 zł/h netto”, z dotychczasowymi oznaczeniami zmiany bieżącej po słowie „netto”. Raport: „Napiwki na godzinę (netto): …”.
- Procent utargu: „utarg X · P% napiwków brutto” w `salesLine`, „utarg X · P% brutto” w `TipTile`, „napiwek brutto ok. P% utargu” w formularzu, „P% utargu (brutto)” na karcie „Dziś”.
- Pozostałe kwoty: dopisek „(netto)” w etykiecie, „Cel netto X”, a w `TipTile` mały podpis „netto” pod kwotą.
- **Jedno źródło tekstów:** nowy moduł `napiwnik/lib/labels.dart`, używany przez wszystkie ekrany i obie kopie `TipTile`.

## Pliki zmienione w A3

`labels.dart` (nowy), `hourly_view.dart`, `overview.dart`, `stats.dart`, `period_details.dart`, `dashboard.dart`, `home.dart` i `shared.dart` (obie kopie `TipTile`), `entry_form.dart`. `schedule.dart` korzysta z `shiftRateText`, więc bez zmian w A3. **Nie zmieniono:** `export.dart`, `backup.dart`, `models.dart`, `store.dart`, `db.dart`.

## Zależności

- Wymaga M0-A1 i M0-A2 (wykonane).
- **Nie zależy** od M0-B, M0-C, M0-D ani M0-E. Przy późniejszym M0-D zmiana musi zachować etykiety w jedynej kopii `TipTile` (test `tiptile_labels_test` pokrywa obie kopie).
- `csv_test` i inne pliki testowe, których treści nie czytałem, przeszły w CI bez edycji (CSV bez zmian).

## Kryteria akceptacji

1. **A3-K1:** każda wartość godzinowa netto na ekranach z L1 ma dopisek „netto” (Dashboard, szczegóły okresu, Statystyki, karta „Dziś”, Grafik, `TipTile`, raport).
2. **A3-K2:** każdy procent utargu z L2 ma oznaczenie „brutto”.
3. **A3-K3:** kwoty netto z listy L3 mają oznaczenie „netto”.
4. **A3-K4:** żadna wartość liczbowa się nie zmienia. Wszystkie istniejące asercje liczbowe przechodzą bez edycji, a zmienione są tylko asercje tekstowe, wymienione w opisie commita.
5. **A3-K5:** obie kopie `TipTile` zachowują się identycznie (test dla każdej).
6. **A3-K6:** brak zmian w CSV, JSON v2, schemacie, modelach i wzorach (potwierdzone listą plików w PR: `export.dart`, `backup.dart`, `models.dart`, `store.dart`, `db.dart` bez zmian).
7. **A3-K7:** L4 nie jest wprowadzone: w `TipTile` i formularzu nie ma wiersza „brutto X · odliczenie Y · netto Z”.
8. **A3-K8:** test etykiet (czyste funkcje tekstowe i widżety) wymagany przez NEXT STEP.
9. **A3-K9:** zielone `checks` i `build` w GitHub Actions oraz sprawdzenie APK na urządzeniu przez właściciela (zawijanie dłuższych tekstów w kafelkach). **Spełnione 1.12.2026.**
10. Statusy: In code → Tests passed → Accepted, każdy osobno. **Wszystkie trzy Accepted 1.12.2026.**

## Testy

- **Nowe:** `labels_test` (czyste teksty, w tym brak mieszania brutto i netto w jednym tekście), `tiptile_labels_test` (obie kopie `TipTile`), `entry_form_labels_test` (podgląd procentu w formularzu).
- **Zaktualizowane (tylko asercje tekstowe):** `hourly_view_test`, `hourly_screens_test`, `overview_extras_test` (dwie asercje), `sales_test` (jedna asercja).

## Realizacja i dowody (1.12.2026)

- **Commity na `m0-a1`:** `a730c5c` (`labels.dart`, `hourly_view.dart`, `overview.dart`), `38960e6` (`TipTile` w obu kopiach, formularz), `3b4f111` (Dashboard, szczegóły okresu), `9e7d137` (Statystyki, testy tekstowe), `4d2143a` (nowe testy i asercje w `overview_extras_test` i `sales_test`).
- **CI dla `4d2143a`:** zadania `checks` [`46624240950`](https://github.com/arekgrabka90/RITMO/actions/runs/46624240950/job/142561640486) i [`46624229591`](https://github.com/arekgrabka90/RITMO/actions/runs/46624229591/job/142561599953) oraz `build` [`46624229555`](https://github.com/arekgrabka90/RITMO/actions/runs/46624229555/job/142561599716), wszystkie `success`. Logi nie były czytane, więc liczba testów i ostrzeżeń analizy jest nieznana.
- **Diff testów liczbowych:** w `overview_extras_test` i `sales_test` zmieniły się wyłącznie asercje tekstowe (3 i 2 linie wg diffu PR).
- **Test na urządzeniu i akceptacja:** patrz sekcja Akceptacja.

## Ryzyka i ograniczenia

- Dłuższe teksty w kafelkach i komórce Statystyk zawijają się, a podpis „netto” w `TipTile` zwiększa wysokość wiersza. Właściciel sprawdził to na urządzeniu 1.12.2026 (bez problemów).
- **Bez testu automatycznego widżetu (tylko kod i test ręczny właściciela):** karta „Dziś” (godzina i procent), pasek celu na Dashboardzie („Cel netto”), tytuł „Napiwki według miejsca (netto)” w szczegółach okresu (wymaga dwóch miejsc pracy) i etykiety kwot netto w Statystykach (pokryte automatycznie tylko jako stałe w `labels_test`).
- `periodReportText` (tekst raportu okresu) nie jest wywoływany w żadnym z przeczytanych plików aplikacji, w tym w `main.dart` i ekranach (Z), więc zmiana brzmienia dotyczy tylko testów i ewentualnego przyszłego użycia.
- Ograniczenia testów widżetów z M0-A2 (północ, DST, karta „Dziś”) pozostają w mocy i nie są tu przedstawiane jako przetestowane.

## Czego pakiet nie robi

Nie dodaje brutto jako liczby, nie zmienia CSV, nie wprowadza wskaźnika % utargu od netto (to zakres Etapu 3 i M3), nie zmienia zamrożonej bazy v1.3.
