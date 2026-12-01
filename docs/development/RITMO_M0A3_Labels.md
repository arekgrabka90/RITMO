# RITMO M0-A3: etykiety brutto i netto

*Specyfikacja zakresu · zatwierdzona decyzją właściciela 30.11.2026 · implementacja nie rozpoczęta · gałąź `m0-a1`*

Dokument roboczy, nie zmienia zamrożonej bazy v1.3. Pakiet domyka roadmapowy punkt M0 „etykiety brutto i netto”, który w M0-A1 i M0-A2 nie został zrealizowany dosłownie (patrz `RITMO_M0_Status.md`). Oznaczenia: **Z** = zweryfikowane w kodzie, **Spec** = zapis z zamrożonej dokumentacji, **Propozycja** = propozycja techniczna.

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

## Zakres i miejsca zmian (Z, stan na `m0-a1`)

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

## Brzmienie (Propozycja, finalne teksty zamraża test)

- Wartość godzinowa: „12,86 zl/h netto”, z dotychczasowymi oznaczeniami zmiany bieżącej po słowie „netto”. Raport: „Napiwki na godzinę (netto): …”.
- Procent utargu: sufiks „brutto” (np. „utarg X · P% napiwków brutto” w `salesLine`, „utarg X · P% brutto” w `TipTile`, „napiwek brutto ok. P% utargu” w formularzu).
- Pozostałe kwoty: dopisek „(netto)” w etykiecie, a w `TipTile` mały podpis „netto” pod kwotą.
- **Jedno źródło tekstów (Propozycja):** teksty etykiet w jednym module (rozszerzenie `hourly_view.dart` albo mały `labels.dart`), używane przez wszystkie ekrany i obie kopie `TipTile`, żeby nie dublować łańcuchów.

## Pliki do zmiany

`hourly_view.dart` (albo nowy `labels.dart`), `overview.dart`, `stats.dart`, `period_details.dart`, `dashboard.dart`, `schedule.dart` (przez `shiftRateText`), `home.dart` i `shared.dart` (obie kopie `TipTile`), `entry_form.dart`. Testy: `hourly_view_test.dart`, `hourly_screens_test.dart`, `overview_extras_test.dart` (teksty raportu), nowy test etykiet. **Nie zmieniamy:** `export.dart`, `backup.dart`, `models.dart`, `store.dart`, `db.dart`.

## Zależności

- Wymaga M0-A1 i M0-A2 (wykonane).
- **Nie zależy** od M0-B, M0-C, M0-D ani M0-E. Przy późniejszym M0-D zmiana musi zachować etykiety w jedynej kopii `TipTile`.
- Testy tekstowe w `sales_test`, `csv_test` i innych nieprzeczytanych plikach testowych trzeba sprawdzić przed implementacją (Niezweryfikowane, czy sprawdzają zmieniane teksty).

## Kryteria akceptacji

1. **A3-K1:** każda wartość godzinowa netto na ekranach z L1 ma dopisek „netto” (Dashboard, szczegóły okresu, Statystyki, karta „Dziś”, Grafik, `TipTile`, raport).
2. **A3-K2:** każdy procent utargu z L2 ma oznaczenie „brutto”.
3. **A3-K3:** kwoty netto z listy L3 mają oznaczenie „netto”.
4. **A3-K4:** żadna wartość liczbowa się nie zmienia. Wszystkie istniejące asercje liczbowe przechodzą bez edycji, a zmienione są tylko asercje tekstowe, wymienione w opisie commita.
5. **A3-K5:** obie kopie `TipTile` zachowują się identycznie (test dla każdej).
6. **A3-K6:** brak zmian w CSV, JSON v2, schemacie, modelach i wzorach (potwierdzone listą plików w PR: `export.dart`, `backup.dart`, `models.dart`, `store.dart`, `db.dart` bez zmian).
7. **A3-K7:** L4 nie jest wprowadzone: w `TipTile` i formularzu nie ma wiersza „brutto X · odliczenie Y · netto Z”.
8. **A3-K8:** test etykiet (czyste funkcje tekstowe i widżety) wymagany przez NEXT STEP.
9. **A3-K9:** zielone `checks` i `build` w GitHub Actions oraz sprawdzenie APK na urządzeniu przez właściciela (zawijanie dłuższych tekstów w kafelkach).
10. Statusy: In code → Tests passed → Accepted, każdy osobno.

## Testy

- Czyste funkcje: etykiety i wartości godzinowe, `salesLine`, `periodReportText`, teksty wspólnego modułu (zamrażają finalne brzmienie).
- Widżety: `TipTile` w obu kopiach (godziny, utarg, podpis netto), Dashboard, szczegóły okresu, Statystyki, Grafik.
- Aktualizacja istniejących testów tekstowych (`hourly_view_test`, `hourly_screens_test`, `overview_extras_test`) bez zmiany asercji liczbowych.

## Ryzyka i ograniczenia

- Dłuższe teksty w kafelkach i komórce Statystyk zawijają się (sprawdzenie na urządzeniu). Podpis „netto” w `TipTile` zwiększa wysokość wiersza.
- `periodReportText` jest udostępniany jako tekst. Zmiana brzmienia jest widoczna dla odbiorców raportu. Jego wywołań nie znalazłem w przeczytanych ekranach (Niezweryfikowane: `main.dart`).
- Ograniczenia testów widgetów z M0-A2 (północ, DST, karta „Dziś”) pozostają w mocy i nie są tu przedstawiane jako przetestowane.

## Czego pakiet nie robi

Nie dodaje brutto jako liczby, nie zmienia CSV, nie wprowadza wskaźnika % utargu od netto (to zakres Etapu 3 i M3), nie zmienia zamrożonej bazy v1.3.
