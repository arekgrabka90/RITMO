# RITMO: rejestr decyzji (dokument żywy)

*Stan na 9.12.2026 · gałąź `m0-a1`*

Rejestr zapisuje decyzje właściciela podjęte po zamrożeniu bazy v1.3. **Baza v1.3 (Product Specification, Architecture, Etapy 1–3) nie jest edytowana** (zasada zamrożenia, ta sama co przy D14). Kolumna Status w §11 Product Specification jest więc nieaktualna dla pozycji niżej oznaczonych jako Accepted, aż do ewentualnej erraty (patrz `RITMO_E1_Closure_Proposal.md`, część erraty). Pliki `DECISIONS` ani `ROADMAP` nie istnieją w repozytorium: rolę decyzji pełni ten rejestr, a rolę roadmapy sekcja „Następny etap wg roadmapy” w `RITMO_M0_Status.md`.

Oznaczenia: **Accepted** = decyzja właściciela z datą, **Recommended** = rekomendacja z bazy bez decyzji, **Propozycja** = nowa pozycja zaproponowana przez asystenta, **Z** = zweryfikowane, **N** = niezweryfikowane.

## Decyzje zatwierdzone (Accepted)

| ID | Decyzja | Data | Dokument |
| --- | --- | --- | --- |
| **D1** | **A: identyfikatory stref IANA i pakiet `timezone`**, strefy z całego świata, domyślnie Europe/Warsaw, wybór kraju i lokalizacji w Ustawieniach z propozycją strefy i ręczną zmianą, poprawne DST (w tym niejednoznaczna godzina jesieni), PoC przed implementacją | **8.12.2026** | ten rejestr, `RITMO_D1_Timezone_PoC.md` |
| **D9** | **A: odrzucamy identyczny czas rozpoczęcia i zakończenia** (zmiana 24-godzinna), dotychczasowa walidacja zostaje | **8.12.2026** | ten rejestr |
| **D13** | **A: jedna aktywna zmiana w całej aplikacji**, bez równoległych aktywnych zmian w różnych miejscach pracy | **8.12.2026** | ten rejestr |
| **D14** | **A: bezpieczny restore wg Architecture §6a** z warunkami właściciela i stanem awaryjnym (1.12.2026) | 30.11.2026 | `RITMO_D14_Safe_Restore.md` |

### Decyzje M0 spoza numeracji D (dla kompletności)

- **L4 odrzucone**, etykiety L1, L2, L3, L5 przyjęte (30.11.2026). Wskaźnik „na godzinę”: dwa tryby, C1 i C2 (29–30.11.2026). `calcVersion = 2` bez zmiany reguły §5a (3.12.2026). Szczegóły w `RITMO_M0_Status.md`.

## D1: zakres decyzji i podział wymagań międzynarodowych

Właściciel wskazał osiem wymagań. Poniżej podział na te, które należą do D1 (czas i strefy), i te, które wymagają osobnych decyzji architektonicznych. Podział jest **Propozycją** do zatwierdzenia przez właściciela.

### Należą do D1 (zatwierdzone 8.12.2026)

| Nr | Wymaganie | Uwaga |
| --- | --- | --- |
| D1-1 | identyfikatory stref IANA (np. `Europe/Warsaw`) zapisywane jako tekst | zgodnie z Etapem 2 (`timezone_id` zmiany i profilu); PoC: nieznany identyfikator jest odrzucany (**Z**) |
| D1-2 | pakiet `timezone` jako biblioteka stref | w `dev_dependencies` tylko na czas PoC |
| D1-3 | obsługa stref z całego świata, nie tylko `Europe/Warsaw` | PoC: przesunięcia dla 13 zróżnicowanych stref zgodne (**Z**) |
| D1-4 | `Europe/Warsaw` jako domyślna konfiguracja dla Polski, a nie jedyna strefa | domyślna strefa profilu do ustalenia przy implementacji |
| D1-5 | ręczna zmiana strefy przez użytkownika | nawet gdy aplikacja zaproponuje inną |
| D1-6 | poprawne DST, w tym niejednoznaczna godzina jesieni (i nieistniejąca wiosną) | PoC: luka, dwie chwile jesienią i czasy zmian 7 h, 9 h i 8 h (**Z**); wybór godziny wymaga własnej reguły (D26) |
| D1-7 | PoC przed implementacją z przedstawieniem wyników | `RITMO_D1_Timezone_PoC.md` (wyniki: asercje przechodzą w CI) |

D1 obejmuje też wartości wynikające z Etapu 2 (chwila UTC i `timezone_id` na zmianie), zgodnie z „Etapy 1–3”.

### Wymagają osobnych decyzji (Propozycja numeracji D20–D27, spoza bazy v1.3, status **Open**)

| ID | Temat | Dlaczego osobno | Opcje i rekomendacja |
| --- | --- | --- | --- |
| **D20** | Wybór strefy z kraju i lokalizacji (wymaganie D1: „wybierz kraj i lokalizację, aplikacja proponuje strefy”) | pakiet `timezone` służy do bazy stref i ich reguł i prawdopodobnie **nie zawiera** powiązania kraj→strefy (**N**: z pamięci o pakiecie, nie sprawdzano dokumentacji), więc potrzebne jest źródło danych i ewentualnie nowa zależność | A: własna tabela kraj→strefy z IANA `zone1970.tab` i `iso3166.tab` jako plik w aplikacji (offline, bez zależności, aktualizacje po stronie projektu); B: pakiet z danymi kraj→strefa (zależność, jakość do oceny); C: wykrywanie strefy telefonu przez plugin (platform channel, dodatkowa zależność). **Rekomendacja: A**, z propozycją z kraju i listą stref kraju do ręcznego wyboru; wykrywanie przez plugin tylko jako osobny dodatek |
| **D21** | Język interfejsu i formaty (data, czas, liczby) | obecnie aplikacja jest tylko po polsku (`supportedLocales: pl`, teksty w kodzie), a formaty dat idą przez `intl` z lokalizacją `pl`; tłumaczenia i lokalizacja całego UI to duży zakres niezależny od stref (sonda `intl` w PoC potwierdza formatowanie liczb i dat dla pl, de, en_US) | A: najpierw tylko formaty (data, czas, liczby) z lokalizacji profilu, UI po polsku; B: pełna lokalizacja UI (pliki ARB, tłumaczenia). **Rekomendacja: A najpierw**, B jako osobny pakiet po ustaleniu języków |
| **D22** | Waluta i model pieniędzy | pieniądze są całkowitymi groszami, a „zł” jest wpisane w tekstach i formatowaniu (`fmtMoney`); waluty o innej liczbie miejsc po przecinku (np. 0 lub 3) i mieszanie walut w statystykach psują obecny model; dotyka formatu kopii i `calc_version` | A: jedna waluta profilu (kod waluty w profilu, wszystkie kwoty w jej najmniejszej jednostce, bez mieszania w jednej bazie); B: waluta per miejsce pracy; C: tylko zł. **Rekomendacja: A**, wymaga decyzji o migracji danych istniejących (zł) i polu w kopii JSON (razem z D18) |
| **D23** | Pierwszy dzień tygodnia z lokalizacji | `weekStartDay` jest już ustawieniem użytkownika (domyślnie poniedziałek, zapisywane w kopii); skąd wziąć domyślną wartość dla lokalizacji (np. z `intl`) **nie zostało sprawdzone** (**N**: próba odczytu w PoC została usunięta po błędzie, bo nie byłem pewien API) | A: domyślna wartość z lokalizacji profilu tylko przy pierwszym wyborze kraju, ustawienie ręczne zawsze wygrywa; B: bez zmian. **Rekomendacja: A** (mała zmiana, zależy od D20 i D21, wymaga sprawdzenia źródła danych) |
| **D24** | Aktualność bazy stref (tzdata) i rozmiar | baza stref jest w pakiecie `timezone`, więc zmiany prawa o czasie trafiają do aplikacji dopiero z nową wersją pakietu i aplikacji; wersja „pełna” (`latest_all`) vs mniejsza wpływa na rozmiar APK i historię stref (**rozmiaru nie zmierzono**, N) | A: `latest_all` (pełna historia, użyta w PoC); B: mniejsza baza (ostatnie lata). Do rozstrzygnięcia po pomiarze rozmiaru w CI |
| **D25** | Strefa odniesienia dla „dzisiaj”, okresów rozliczeniowych i wypłat oraz dane sprzed D1 | aplikacja liczy „dziś”, okresy i termin wypłaty z zegara telefonu (`DateTime.now()`) na datach bez godziny; strefa użytkownika musi określić, która data jest „dzisiaj”, a zmiany bez `timezone_id` (zł dotychczasowe) potrzebują reguły migracji | A: strefa profilu jest strefą odniesienia dla „dziś” i okresów, a stare zmiany dostają strefę profilu z momentu migracji (domyślnie Europe/Warsaw); B: zegar telefonu. **Rekomendacja: A**, zapis wymaga kopii pliku bazy przed migracją (zgodnie z audytem E1) |
| **D26** | Zasady wyboru przy niejednoznacznej lub nieistniejącej godzinie | PoC (**Z**) pokazuje, że wybór pierwszej albo drugiej godziny z czasu lokalnego zmienia czas zmiany o 60 minut, a godzina z luki wiosennej w ogóle nie istnieje; zachowanie konstruktora `TZDateTime(...)` w tych przypadkach nie było sprawdzane (N) | A: przy wpisie czasu rzeczywistego (start i koniec „teraź”) chwila jest znana, a przy planowaniu niejednoznacznej godziny pytamy użytkownika albo przyjmujemy pierwszą (letnią), godzinę z luki wiosennej odrzucamy z komunikatem; B: zawsze pierwsza (bez pytania). **Rekomendacja: A**; szczegóły do dopisania w specyfikacji Etapu 2 przed implementacją |
| **D27** | Polityka kopii systemowej Androida (`allowBackup`) | pliki robocze restore mają tę samą wrażliwość co baza, więc pytanie jest produktowe: czy system może kopiować dane aplikacji poza telefon (patrz plan weryfikacji Androida) | A: wyłączyć; B: zostawić z jawnym zapisem; C: włączyć z wyłączeniami. Decyzja po weryfikacji wartości w APK; brak rekomendacji przed pomiarem |

Wymaganie D1-8 „uwzględnij przyszłą obsługę lokalnych formatów daty, czasu, liczb, walut i pierwszego dnia tygodnia” jest wymaganiem projektowym: D1 nie może tego zablokować (strefa i lokalizacja są osobnymi polami profilu), a wdrożenie to D21–D23 i D22. Z tego powodu profil użytkownika powinien w Etapie 2 mieć osobne pola strefy i (później) lokalizacji, a nie jedno pole.

## Pozostałe decyzje D2–D19 (bez zmian względem bazy v1.3)

Statusy w tabeli §11 Product Specification są aktualne dla pozycji niewymienionych wyżej: **D2, D3, D4, D5, D6, D7, D8, D10, D11, D12, D15, D16, D17, D18, D19 — Recommended lub Open wg bazy**, bez decyzji właściciela w tym rejestrze. D6 (naprawa CI) w czasie M0 dostało zmiany workflow na prośbę właściciela, co nie zamyka D6. Według „Etapy 1–3” i §11 przed Etapem 3 są potrzebne D2, D10, D11, D12.

## Co jest wymagane przed Etapem 2 (stan 9.12.2026)

- **D1, D9, D13:** Accepted (8.12.2026).
- **PoC D1:** wykonany, asercje przechodzą w CI (`RITMO_D1_Timezone_PoC.md`), wyniki do oceny przez właściciela. Implementacja wymaga osobnej zgody.
- **Zamknięcie Etapu 1:** propozycja w `RITMO_E1_Closure_Proposal.md`, czeka na decyzję właściciela (w tym D15).
- **Decyzje D20–D27:** nie wszystkie blokują start Etapu 2. Do rozstrzygnięcia przed implementacją stref są co najmniej D25 i D26 (dotyczą danych i reguł czasu w Etapie 2), a D20, D21, D22 i D23 mogą być osobnymi pakietami po Etapie 2 (D1 nie wymaga ich do działania, bo strefa może być na początku wybierana z listy). To Rekomendacja, decyzja należy do właściciela.
- Weryfikacja Androida (`allowBackup`, `applicationId`, manifest): plan w `RITMO_Android_Manifest_Verification_Plan.md`, niezależna od Etapu 2.
- **Etap 2 nie jest rozpoczęty** i wymaga osobnej, wyraźnej zgody właściciela.
