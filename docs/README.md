# RITMO: indeks dokumentacji

**RITMO v1.3 Documentation Baseline: Frozen** · 27.11.2026 · baza v1.3 z gałęzi `ritmo-develop`, HEAD `f39ac37` · indeks zaktualizowany 28.12.2026 (gałąź `m0-a1`)

GitHub jest jedynym źródłem prawdy. Dokumentacja v1.3 (Product Specification, Architecture, Etapy 1–3) jest zamrożona i nie jest edytowana. **Dokumentacja v1.3 czeka na formalne zatwierdzenie użytkownika; zamrożenie nie jest równoznaczne z jej formalną akceptacją.** Statusy decyzji w Product Specification §11 pochodzą z bazy i są nieaktualne dla decyzji podjętych później: aktualne statusy zapisuje [`development/RITMO_Decisions_Register.md`](development/RITMO_Decisions_Register.md). Na 28.12.2026 **Accepted** są D1, D7 (wyłącznie Application ID), D9, D13, D14, D19 (w zakresie opisanym w rejestrze) i D27; pozostałe z D1–D19 nie mają decyzji właściciela (Open albo Recommended, w tym D15). **M0 ma status Accepted (8.12.2026), Etap 1 ma status Accepted (15.12.2026).** Faza D (28.12.2026) i Faza C są Accepted; w Fazie A zaakceptowane są punkty kontrolne A1 i A2 (na `ci/android-verify`), a cała Faza A nie jest zamknięta. Etap 2 nie jest rozpoczęty.

## Które dokumenty obowiązują

| Rola | Dokument | Ścieżka |
| --- | --- | --- |
| **Kanoniczny** (jedyne źródło wymagań produktowych) | RITMO v1.3: Product Specification | [`product/RITMO_Product_Specification.md`](product/RITMO_Product_Specification.md) |
| **Techniczny** (stan zweryfikowany, rekomendacje, decyzje techniczne) | RITMO v1.3: Architecture & Technical Decisions | [`architecture/RITMO_Architecture_Technical_Decisions.md`](architecture/RITMO_Architecture_Technical_Decisions.md) |
| **Wykonawczy** (Etapy 1–3: plan, testy, kryteria `E1-K`, `E2-K`, `E3-K`, NEXT STEP) | RITMO v1.3: Etapy 1–3, specyfikacja szczegółowa | [`development/RITMO_Stages_1-3.md`](development/RITMO_Stages_1-3.md) |
| **Status** (dokument żywy: statusy pakietów M0, zamknięcie Etapu 1, dowody, ograniczenia, decyzje właściciela) | RITMO: status M0 | [`development/RITMO_M0_Status.md`](development/RITMO_M0_Status.md) |
| **Decyzje** (dokument żywy: statusy D1–D27, wymagania Etapu 2, model integracji) | RITMO: rejestr decyzji | [`development/RITMO_Decisions_Register.md`](development/RITMO_Decisions_Register.md) |
| **Audyt** (Etap 1: stan zastany, erraty, zamknięcie 15.12.2026, ryzyko „Zastąp”) | RITMO: raport audytu Etapu 1 (E1-AUDIT) | [`development/RITMO_E1_Audit_Report.md`](development/RITMO_E1_Audit_Report.md) |
| **Plan integracji** (model gałęzi, fazy D, C, A, S, I, P, M, X, każda zatwierdzana osobno) | RITMO: plan integracji | [`development/RITMO_Integration_Plan.md`](development/RITMO_Integration_Plan.md) |
| **Raport** (dokument żywy: Fazy C i A, podpis, Application ID, kopie zapasowe) | RITMO: raport Faz C i A | [`development/RITMO_Phase_A_Android_Report.md`](development/RITMO_Phase_A_Android_Report.md) |
| **Pakiet M0 (zrealizowany)** (zakres i kryteria, Accepted 1.12.2026) | RITMO M0-A3: etykiety brutto i netto | [`development/RITMO_M0A3_Labels.md`](development/RITMO_M0A3_Labels.md) |
| **Decyzja i pakiet M0 (zrealizowany)** (D14 = A Accepted 30.11.2026, wdrożone w M0-B) | RITMO D14: bezpieczne przywracanie kopii | [`development/RITMO_D14_Safe_Restore.md`](development/RITMO_D14_Safe_Restore.md) |
| **PoC** (D1 = A: strefy IANA i DST, tylko test) | RITMO D1: PoC stref czasowych | [`development/RITMO_D1_Timezone_PoC.md`](development/RITMO_D1_Timezone_PoC.md) |
| **Propozycja** (języki i region, decyzje Open) | RITMO D21: język i ustawienia regionalne | [`development/RITMO_D21_I18n_Regional_Proposal.md`](development/RITMO_D21_I18n_Regional_Proposal.md) |
| **Propozycja** (strefa odniesienia, godziny przy zmianie czasu, decyzje Open) | RITMO D25 i D26: opcje czasu | [`development/RITMO_D25_D26_Time_Options.md`](development/RITMO_D25_D26_Time_Options.md) |
| **Propozycja** (pakiet naprawczy „Zastąp”, kierunek: wariant C, bez implementacji) | RITMO: pakiet naprawczy „Zastąp” | [`development/RITMO_Zastap_Fix_Proposal.md`](development/RITMO_Zastap_Fix_Proposal.md) |
| **Plan, częściowo wykonany** (weryfikacja Androida: `applicationId`, manifest, `allowBackup`, D27 i D6) | RITMO: plan weryfikacji manifestu Androida | [`development/RITMO_Android_Manifest_Verification_Plan.md`](development/RITMO_Android_Manifest_Verification_Plan.md) |
| **Historyczny** (propozycja zamknięcia Etapu 1, zrealizowana 15.12.2026) | RITMO: zamknięcie Etapu 1 (propozycja, wersja 2) | [`development/RITMO_E1_Closure_Proposal.md`](development/RITMO_E1_Closure_Proposal.md) |
| **Historyczny** (zmiany v1.2 → v1.3, funkcje odłożone) | RITMO v1.3: Changelog v1.2 → v1.3 | [`history/RITMO_Changelog_v1.2-v1.3.md`](history/RITMO_Changelog_v1.2-v1.3.md) |
| **Historyczny** (referencja dla funkcji świadomie odłożonych, nie obowiązuje) | RITMO Professional: koncepcja produktu v1.2 | [`history/RITMO_v1.2_Original_Concept.md`](history/RITMO_v1.2_Original_Concept.md) |
| **Historyczny** (poprzedni opis koncepcji 0.0.1: Kotlin, Compose, Room) | README sprzed v1.3 | [`history/RITMO_README_0.0.1_Kotlin_concept.md`](history/RITMO_README_0.0.1_Kotlin_concept.md) |
| **Kontrola** | RITMO v1.3: Documentation Review Report | [`reviews/RITMO_Documentation_Review_Report.md`](reviews/RITMO_Documentation_Review_Report.md) |

## Hierarchia

- v1.3 jest aktualną specyfikacją i podstawą rozwoju.
- v1.2 jest dokumentem historycznym i referencją dla funkcji świadomie odłożonych. Nie przenosimy z niego funkcji automatycznie.
- Nowe wymaganie wchodzi do zakresu implementacji dopiero po jawnej akceptacji użytkownika.
- Zakres v1.3 jest zamrożony: nowe pomysły trafiają do backlogu przyszłych wersji, a dokumentację zmieniamy w trakcie implementacji tylko wtedy, gdy implementacja ujawni błąd albo konieczną decyzję.
- Dokumenty w `development/` poza „Etapami 1–3” (status, rejestr decyzji, specyfikacje pakietów, audyt, plany i propozycje) są żywe i nie zmieniają zamrożonej bazy. Decyzje zaakceptowane w czasie rozwoju (np. D14) są tam rejestrowane, a tabela decyzji w Product Specification §11 zostaje bez zmian.

## Kod i dokumentacja

Aplikacja znajduje się w katalogu `napiwnik/` (Flutter, sqflite). Jej nazwa wyświetlana, nazwa bazy (`napiwnik.db`), marker kopii i klucze ustawień pozostają bez zmian (patrz Architecture §10 i §12).

Zatwierdzony 20.12.2026 Application ID `app.ritmo.mobile` (D7) jest odstępstwem od rekomendacji w Architecture §10; zamrożona baza pozostaje bez zmian. Identyfikator jest na razie ustawiony tylko na gałęzi `ci/android-verify`.

Wersje językowe README z pierwotnego stanu `main` (commit `d58918c`) nie są przenoszone do nowej struktury (decyzja właściciela D19, 15.12.2026). Ich tekst pozostaje w historii Git. Nową dokumentację i tłumaczenia dla aktualnej aplikacji przygotujemy osobno.

## Następny krok

Bieżący stan implementacji, zamknięcie Etapu 1 i następny krok opisuje [`development/RITMO_M0_Status.md`](development/RITMO_M0_Status.md), a statusy decyzji [`development/RITMO_Decisions_Register.md`](development/RITMO_Decisions_Register.md). Integrację gałęzi (PR #1, `ritmo-develop`, `main`) opisuje [`development/RITMO_Integration_Plan.md`](development/RITMO_Integration_Plan.md). Przed scaleniem PR #1 i przed implementacją zatwierdzony pakiet A2 musi trafić na `m0-a1`. Sekcja „NEXT STEP: START DEVELOPMENT” w dokumencie Etapy 1–3 opisuje start rozwoju i pozostaje bez zmian (zamrożona baza). Etap 2 wymaga osobnej, wyraźnej zgody właściciela.
