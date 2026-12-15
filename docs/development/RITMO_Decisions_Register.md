# RITMO: rejestr decyzji (dokument żywy)

*Stan na 15.12.2026 · gałąź `m0-a1`*

Rejestr zapisuje decyzje właściciela podjęte po zamrożeniu bazy v1.3. **Baza v1.3 (Product Specification, Architecture, Etapy 1–3) nie jest edytowana** (zasada zamrożenia, potwierdzona przez właściciela 10.12.2026). Kolumna Status w §11 Product Specification jest więc nieaktualna dla pozycji oznaczonych niżej jako Accepted, aż do ewentualnej erraty (`RITMO_E1_Closure_Proposal.md`). Pliki `DECISIONS` ani `ROADMAP` nie istnieją w repozytorium: rolę decyzji pełni ten rejestr, a rolę roadmapy sekcja „Następny etap wg roadmapy” w `RITMO_M0_Status.md`.

Oznaczenia: **Accepted** = decyzja właściciela z datą, **Recommended** = rekomendacja z bazy bez decyzji, **Propozycja** = nowa pozycja zaproponowana przez asystenta (Open), **Z** = zweryfikowane, **N** = niezweryfikowane.

## Decyzje zatwierdzone (Accepted)

| ID | Decyzja | Data | Dokument |
| --- | --- | --- | --- |
| **D1** | **A: identyfikatory stref IANA i pakiet `timezone`**, strefy z całego świata, domyślnie Europe/Warsaw, wybór kraju i lokalizacji w Ustawieniach z propozycją strefy i ręczną zmianą, poprawne DST (w tym niejednoznaczna godzina jesieni), PoC przed implementacją | **8.12.2026** | ten rejestr, `RITMO_D1_Timezone_PoC.md` |
| **D9** | **A: odrzucamy identyczny czas rozpoczęcia i zakończenia** (zmiana 24-godzinna), dotychczasowa walidacja zostaje | **8.12.2026** | ten rejestr |
| **D13** | **A: jedna aktywna zmiana w całej aplikacji**, bez równoległych aktywnych zmian w różnych miejscach pracy | **8.12.2026** | ten rejestr |
| **D14** | **A: bezpieczny restore wg Architecture §6a** z warunkami właściciela i stanem awaryjnym (1.12.2026) | 30.11.2026 | `RITMO_D14_Safe_Restore.md` |

### Decyzje M0 spoza numeracji D (dla kompletności)

- **L4 odrzucone**, etykiety L1, L2, L3, L5 przyjęte (30.11.2026). Wskaźnik „na godzinę”: dwa tryby, C1 i C2 (29–30.11.2026). `calcVersion = 2` bez zmiany reguły §5a (3.12.2026). Szczegóły w `RITMO_M0_Status.md`. **M0 jest w całości Accepted (8.12.2026) i nie jest ponownie otwierane.**

## Zamknięcie Etapu 1 (15.12.2026)

**Etap 1: Accepted, 15.12.2026** (decyzja właściciela O4). Zamknięty z udokumentowanymi ograniczeniami i otwartymi pozycjami; szczegóły i lista pozycji: `RITMO_E1_Audit_Report.md`, §5, §7 i §8. M0 pozostaje w całości Accepted. Etap 2 **nie jest rozpoczęty** i wymaga osobnej, wyraźnej zgody. PR #1 nie jest scalony.

**Uwaga o statusach:** Accepted są tylko D1, D9, D13 i D14. Zamknięcie Etapu 1 nie oznacza zaakceptowania pozostałych z D1–D19. **D15 pozostaje Recommended**; to, że kod realizuje wariant A, nie jest jej akceptacją.

### Wymagania i kierunki zapisane 15.12.2026 (bez implementacji)

| Nr | Treść | Status |
| --- | --- | --- |
| E2-W1 | **Wariant B:** w Etapie 2 ekran zmiany z podsumowaniem, zgodnie z filozofią Product Specification §1.7 (obecnie tap otwiera formularz) | wymaganie właściciela dla Etapu 2 |
| E2-W2 | Cofanie usunięcia zmiany bezpiecznie zachowuje identyfikator zmiany oraz wszystkie obecne i przyszłe pola, w tym przerwy i czas rzeczywisty (dziś zmiana wraca z nowym id) | wymaganie właściciela dla Etapu 2 |
| R-ZASTĄP | „Zastąp” w planowaniu zbiorczym usuwa zmiany ze wszystkich miejsc pracy w wybranych dniach. **Kierunek poprawki: wariant C** (zakres do wybranego miejsca pracy, liczba usuwanych zmian, ostrzeżenie o nakładaniu). Osobny pakiet naprawczy przed Etapem 2: `RITMO_Zastap_Fix_Proposal.md` | kierunek wybrany przez właściciela; pakiet w propozycji, **nie zaimplementowany i bez zgody na start** |

## D15: wyjaśnienie (10.12.2026, potwierdzone 15.12.2026)

D15 (cofanie usunięć: A „Cofnij” w pamięci, B miękkie usuwanie z koszem) ma status **Recommended, nie podjęta**. Wg Product Specification §11 nie blokuje Etapu 1 ani startu M0, a była warunkiem pakietu „Cofnij” w M0, który audyt E1 uznał za niepotrzebny („Cofnij” już istnieje, errata nr 1). **Nie blokuje zamknięcia Etapu 1** (zamkniętego 15.12.2026). Ma znaczenie dla Etapu 2 (usuwanie i anulowanie zmiany). Szczegóły i korekta wcześniejszego raportu: `RITMO_E1_Closure_Proposal.md`, punkt 1.

## D1: zakres decyzji i podział wymagań międzynarodowych

### Należą do D1 (zatwierdzone 8.12.2026)

| Nr | Wymaganie | Uwaga |
| --- | --- | --- |
| D1-1 | identyfikatory stref IANA zapisywane jako tekst | PoC: nieznany identyfikator odrzucany (**Z**) |
| D1-2 | pakiet `timezone` | w `dev_dependencies` tylko na czas PoC |
| D1-3 | obsługa stref z całego świata | PoC: 13 stref zgodnych (**Z**) |
| D1-4 | `Europe/Warsaw` jako domyślna dla Polski, a nie jedyna | domyślna strefa profilu ustalana przy implementacji |
| D1-5 | ręczna zmiana strefy przez użytkownika | nawet gdy aplikacja zaproponuje inną |
| D1-6 | poprawne DST, w tym niejednoznaczna godzina jesieni | PoC (**Z**); wybór godziny wymaga reguły (D26) |
| D1-7 | PoC przed implementacją | `RITMO_D1_Timezone_PoC.md` |

Wymaganie D1-8 „uwzględnij przyszłą obsługę lokalnych formatów daty, czasu, liczb, walut i pierwszego dnia tygodnia” jest wymaganiem projektowym: D1 nie może go zablokować (strefa, region i język są osobnymi polami profilu), a wdrożenie to D21–D23.

### Wymagają osobnych decyzji (Propozycja D20–D27, spoza bazy v1.3, status **Open**)

| ID | Temat | Dokument i stan |
| --- | --- | --- |
| **D20** | Wybór strefy z kraju i lokalizacji | opcje A (własna tabela kraj→strefy), B (pakiet), C (plugin); pakiet `timezone` prawdopodobnie nie zawiera mapowania kraj→strefa (**N**); rekomendacja A |
| **D21** | **Język aplikacji i ustawienia regionalne (rozszerzone 10.12.2026)** | **`RITMO_D21_I18n_Regional_Proposal.md`**: dwa niezależne obszary (język interfejsu i region: kraj, waluta, strefa, format dat, czasu i liczb, pierwszy dzień tygodnia, format czasu), język nie wymusza kraju ani waluty, propozycja techniczna (`gen-l10n`, ARB, fallback, plural, dodawanie języków), podział „od razu” i „później”, warianty D21-1 do D21-6 |
| **D22** | Waluta i model pieniędzy | całkowite grosze i „zł” w tekstach; rekomendacja A (jedna waluta profilu, kod ISO 4217 i liczba miejsc po przecinku z tabeli); do rozstrzygnięcia przed zmianą schematu Etapu 2 |
| **D23** | Pierwszy dzień tygodnia z lokalizacji | istnieje już `weekStartDay`; źródło domyślnej wartości z lokalizacji **niezweryfikowane** (**N**) |
| **D24** | Aktualność bazy stref i rozmiar | `latest_all` vs mniejsza baza; rozmiaru nie zmierzono (**N**) |
| **D25** | Strefa odniesienia dla „dzisiaj” i dane sprzed D1 | **`RITMO_D25_D26_Time_Options.md`**: warianty D25-a (A strefa profilu, B zegar telefonu, C mieszany) i D25-b (H1 migracja, H2 pływające, H3 strefa zapisana); bez rekomendacji właściwej |
| **D26** | Nieistniejące i niejednoznaczne godziny przy zmianie czasu | **`RITMO_D25_D26_Time_Options.md`**: luka G1–G4, niejednoznaczna A1–A4, pakiety P1–P3, sposób zapisu planowanych i zakończonych zmian |
| **D27** | Polityka kopii systemowej Androida (`allowBackup`) | **`RITMO_Android_Manifest_Verification_Plan.md`**: warianty W1–W3 po weryfikacji V2 |

## Pozostałe decyzje D2–D19 (bez zmian względem bazy v1.3)

Statusy w §11 Product Specification są aktualne dla pozycji niewymienionych wyżej: **D2, D3, D4, D5, D6, D7, D8, D10, D11, D12, D15, D16, D17, D18, D19 — Recommended lub Open wg bazy**, bez decyzji właściciela w tym rejestrze. D6 (naprawa CI): w czasie M0 zmieniono workflow na prośbę właściciela, co nie zamyka D6; warianty przypięcia Fluttera w planie Androida. Według „Etapy 1–3” i §11 przed Etapem 3 są potrzebne D2, D10, D11, D12.

## Co jest wymagane przed Etapem 2 (stan 15.12.2026)

- **D1, D9, D13:** Accepted (8.12.2026).
- **Etap 1:** Accepted (15.12.2026), z otwartymi pozycjami w `RITMO_E1_Audit_Report.md` §7.
- **Pakiet naprawczy „Zastąp” (R-ZASTĄP):** wskazany przez właściciela do wykonania **przed Etapem 2**; propozycja w `RITMO_Zastap_Fix_Proposal.md`, czeka na zgodę właściciela na start.
- **PoC D1:** wykonany, asercje przechodzą w CI, ocena końcowa w `RITMO_D1_Timezone_PoC.md` (punkt 6), czeka na Twoją akceptację.
- **Decyzje D20–D27:** nie wszystkie blokują start Etapu 2. Do rozstrzygnięcia przed implementacją stref są co najmniej D25 i D26; D22 przed zmianą schematu pieniędzy; D20, D21, D23, D24 mogą być osobnymi pakietami. To Rekomendacja, decyzja należy do właściciela.
- **D15:** decyzja najpóźniej przed projektowaniem usuwania i anulowania w Etapie 2 (Rekomendacja).
- Weryfikacja Androida: plan v2, niezależna od Etapu 2.
- **Etap 2 nie jest rozpoczęty** i wymaga osobnej, wyraźnej zgody właściciela.
