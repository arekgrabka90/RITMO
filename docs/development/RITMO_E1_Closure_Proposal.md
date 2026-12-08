# RITMO: propozycja formalnego zamknięcia Etapu 1

*Propozycja z 8.12.2026 · gałąź `m0-a1` · **status: do decyzji właściciela, niczego nie zamyka***

Dokument roboczy. Nie zmienia bazy v1.3 ani raportu `RITMO_E1_Audit_Report.md` (jego status pozostaje „NIE zamknięty”, aż do decyzji właściciela). Oznaczenia: **Z** = zweryfikowane w tej sesji w kodzie lub dokumentacji, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta.

## 1. Gdzie jest Etap 1 (stan 8.12.2026)

- Audyt E1 został wykonany i zapisany w `RITMO_E1_Audit_Report.md`, a jego propozycje pakietów bez schematu zostały zrealizowane w **M0 (ukończone 8.12.2026)**.
- Dokument „Etapy 1–3” podaje **warunki zakończenia Etapu 1** (cytat z dokumentu, sekcja Etapu 1): *raport bez pozycji „Niezweryfikowane” w obszarach, które blokują Etap 2 i 3 (godziny, parsowanie, termin wypłaty, zachowanie `shift_actions.dart`), oraz decyzja właściciela w sprawie D1–D15 w zakresie wymaganym przez dany etap.*
- Decyzje D1, D9, D13 zostały podjęte 8.12.2026, D14 30.11.2026 (`RITMO_Decisions_Register.md`). **D15 nie została podjęta** (patrz punkt 5).
- Plan Etapu 1 w „Etapy 1–3” ma krok 5: `applicationId` z artefaktu CI. Nadal otwarty (plan: `RITMO_Android_Manifest_Verification_Plan.md`).

## 2. Obszary blokujące Etap 2 i 3: ocena

| Obszar (z warunków zakończenia) | Ocena | Podstawa |
| --- | --- | --- |
| godziny | **Z** | audyt §1, M0-A1–A3 (kod, testy, test na urządzeniu) |
| parsowanie (`parseHours`, `parseMoney`, kopia JSON) | **Z** | audyt §2 („zachować walidacje”), walidacje bez zmian w M0, testy w CI |
| termin wypłaty | **Z** | M0-C: odczyt `period.dart`, `store.dart`, `dashboard.dart`, `settings.dart`, testy graniczne, test na urządzeniu |
| zachowanie `shift_actions.dart` | **Z wg audytu** (pliku nie ma na liście „Niezweryfikowane” w §6 audytu, a „Cofnij” jest opisane jako istniejące) | **nie ponawiano odczytu w tej sesji**, więc warto go przeczytać przy zamknięciu (krok 1 sekwencji) |

Wniosek (**Rekomendacja**): obszary blokujące nie mają pozycji „Niezweryfikowane” w §6 audytu. Stan opiera się jednak na tej liście, a nie na ponownym przeglądzie całego kodu.

## 3. Pozycje „Niezweryfikowane” z audytu (§6) i proponowane rozstrzygnięcie

Lista w §6 audytu: `bulk_plan.dart`, `buckets.dart`, `percent.dart`, `theme.dart`, `tool/`, 15 z 16 plików testów, wyniki testów i GitHub Actions, `applicationId`, manifest Androida, skasowane tłumaczenia README.

| Pozycja | Stan dziś | Proponowane rozstrzygnięcie |
| --- | --- | --- |
| `bulk_plan.dart` | czytany tylko fragmentami w M0-B (przepływ zapisu i `setLastRange`) | **przeczytać w całości** przed Etapem 2 (errata nr 5 dodaje go do plików dotkniętych Etapem 2) |
| `buckets.dart`, `percent.dart` | nieczytane | przeczytać (małe pliki, odczyt bez zmian) |
| `theme.dart` | poprawka `Panel` zaakceptowana przez właściciela (M0-A2), reszta nieczytana | przeczytać |
| `tool/` (`make_icon.py`) | uruchamiane w CI z `continue-on-error`, bez znaczenia dla danych | przeczytać albo oznaczyć jako poza zakresem (nie wpływa na Etap 2) |
| 15 z 16 plików testów z czasu audytu | zestaw wrósł o testy M0 (migracje, restore, zapisy ustawień, fikstury, `payOffset`), wyniki CI zielone | wyniki uruchomienia: **Z** (tylko pass/fail, logi nieczytane, liczba testów nieznana); treści starych plików: przejrzeć przy planowaniu testów Etapu 2 |
| wyniki GitHub Actions | zapisane w `RITMO_M0_Status.md` dla głównych pakietów, z numerami uruchomień | uznać za rozstrzygnięte z zastrzeżeniem o nieczytanych logach |
| `applicationId`, manifest Androida | niezweryfikowane (`android/` powstaje w CI) | osobny plan, nie blokuje Etapu 2 (ale jest krokiem 5 planu Etapu 1 w „Etapy 1–3”) |
| tłumaczenia README usunięte | nie wpływa na Etap 2 | decyzja D19, poza sekwencją |

## 4. Errata do v1.3

Baza v1.3 jest zamrożona. **Rekomendacja: zebrać erratę w osobnym dokumencie roboczym (`RITMO_v1.3_Errata.md`) bez edycji bazy**, a wprowadzenie jej do bazy zrobić dopiero po osobnej zgodzie właściciela (jak przy D14). Alternatywa: poprawić wskazane linie w bazie po wyraźnej zgodzie.

### Pięć propozycji z E1-AUDIT §4 (treść z audytu, ocena po M0)

| Nr | Treść w audycie | Stan po M0 | Rekomendacja |
| --- | --- | --- | --- |
| 1 | D15: „Cofnij” już istnieje (usunięcia zmian i wpisów, planowanie zbiorcze); D15 dotyczy tylko Etapów 2–3 | nadal prawdziwe; M0 nie zmieniało „Cofnij” | **przyjąć** |
| 2 | Spec §9 i Architecture: przypomnienie o kopii nie istnieje (Spec 7.3 to nowy zakres) | M0 nie dodawało przypomnień (`markBackupDone` tylko zapisuje znacznik czasu kopii) | **przyjąć**; treść wg audytu, nie sprawdzano ponownie w bazie w tej sesji |
| 3 | Architecture §2: dopisać duplikat, trzy „na godzinę”, nieużywany `payOffset`, nieużywany PIN | duplikat usunięty (M0-D), jedno źródło „na godzinę” (M0-A), `payOffset` używany (M0-C); **został tylko nieużywany PIN** | **zmienić**: opisać jako stan z `f39ac37` z odnośnikiem do M0, z aktualnym stanem: nieużywany jest tylko PIN |
| 4 | Architecture §6b i 6c: wpisy samodzielne obejmują wpisy osierocone po `deleteShift` | nadal prawdziwe (**Z**: test `usunięcie zmiany zostawia jej wpis napiwków jako wpis samodzielny`) | **przyjąć** |
| 5 | Etapy 2 i M0: dodać `schedule.dart` i `bulk_plan.dart` | M0 już zmieniało `schedule.dart` (M0-A2); `bulk_plan.dart` nie zmieniano | **przyjąć dla Etapu 2**, dla M0 bez znaczenia (zakończone) |

### Dodatkowe propozycje erraty wynikające z M0 i decyzji z 8.12.2026 (nowe, **Rekomendacja**)

| Nr | Miejsce w bazie | Stan po M0 i po decyzjach |
| --- | --- | --- |
| E6 | Product Specification (ustawienie wypłaty: tylko dzień miesiąca) | od M0-C jest też kontrolka „Dni po końcu okresu” dla okresów tygodniowych i dwutygodniowych, a Dashboard używa `Store.daysToPay` |
| E7 | Product Specification (Statystyki i wskaźnik „na godzinę” liczą z `Tip.hours`) | od M0-A wskaźnik liczony jedną funkcją w dwóch trybach (C1, C2) |
| E8 | Architecture §5a (`calc_version = 1`) | `calcVersion = 2` (decyzja 3.12.2026, reguła §5a bez zmiany) |
| E9 | Product Specification §9 i §11 (restore nieatomowy, D14 Recommended) | od M0-B restore wg D14, D14 Accepted (30.11.2026) |
| E10 | Product Specification §11 (D1, D9, D13 Recommended) | D1, D9, D13 Accepted (8.12.2026) |
| E11 | „Etapy 1–3” (opis pakietów M0, w tym `calc_version = 1` i „Cofnij” w M0) | zrealizowane pakiety M0-A (A1–A3), M0-B (restore i `await`), M0-C, M0-D, M0-E; `calcVersion = 2`; „Cofnij” nie było potrzebne w M0 |
| E12 | „Etapy 1–3”, Etap 2 („§2.1 Rekomendowany model”, `timezone_id` zmiany) | decyzja D1 dodaje **ustawienie strefy profilu** (wybór kraju i lokalizacji, propozycja strefy, ręczna zmiana) i globalne strefy; Etap 2 tego nie opisuje. Decyzje powiązane: D20–D26 |
| E13 | „Etapy 1–3”, Etap 2 (lista plików) | dodać `napiwnik/pubspec.yaml` (pakiet `timezone`) i `napiwnik/lib/screens/settings.dart` (ustawienie strefy) oraz `schedule.dart` i `bulk_plan.dart` (errata nr 5) |
| E14 | „Etapy 1–3”, Etap 2, plan implementacji pkt 1 | PoC strefy (pkt 1 planu) wykonano przed Etapem 2 (`RITMO_D1_Timezone_PoC.md`), bez zmiany schematu; E2-K2 zachowuje wymóg testu DST z wymuszoną strefą |

E6, E7, E9, E10, E11 sprawdzono z tekstem Product Specification i „Etapy 1–3” w tej sesji (E11 z „Etapy 1–3”, E12–E14 z „Etapy 1–3”). **E8 opiera się na dokumentacji rozwojowej, a nie na ponownym odczycie Architecture w tej sesji** (do sprawdzenia przed wpisaniem). Pozycje nr 2 i 4 z tabeli audytu też nie były ponownie porównywane z tekstem Architecture w tej sesji.

## 5. Decyzje wymagane od właściciela do zamknięcia

1. **Zakres odczytów** z punktu 3 (bulk_plan, buckets, percent, theme, tool, shift_actions): zgoda na odczyt bez zmian w kodzie (propozycja: tak, bez ograniczenia).
2. **Errata:** przyjąć / odrzucić / zmienić każdą z pięciu i z E6–E14, oraz tryb: osobny dokument bez edycji bazy (rekomendacja) czy edycja bazy.
3. **D15** („Cofnij”): „Etapy 1–3” mówi, że D15 jest potrzebne do domknięcia pakietów M0, a M0 jest już ukończone; wg audytu „Cofnij” już istnieje, a D15 dotyczy tylko Etapów 2–3 (anulowanie i usunięcie zmiany). **Rekomendacja:** podjąć decyzję D15 przy zamknięciu Etapu 1 (zalecany wariant z bazy).
4. Czy zamknięcie Etapu 1 ma obejmować weryfikację Androida (krok 5 planu Etapu 1), czy zostaje osobnym torem. **Rekomendacja:** osobny tor, bo nie blokuje Etapu 2, ale zapisać to jawnie jako otwartą pozycję zamknięcia.

## 6. Proponowana sekwencja zamknięcia

1. Odczyt (bez zmian w kodzie) plików z punktu 3 i `shift_actions.dart`, oraz uzupełnienie §6 audytu o statusy pozycji.
2. Dokument errat (`RITMO_v1.3_Errata.md`) z decyzjami właściciela dla każdej pozycji.
3. Decyzja D15.
4. Aktualizacja statusu raportu E1-AUDIT na „zamknięty” wraz z datą i listą otwartych pozycji (jawnie: Android, jeśli zostaje osobnym torem).
5. Zapis akceptacji właściciela. Proponowane brzmienie: „Etap 1: Accepted, <data>. Otwarte: <lista>.”
6. Dopiero po tym i po osobnej zgodzie: start Etapu 2 (wcześniej: PoC D1 oceniony przez właściciela, decyzje D25 i D26 z rejestru).

## 7. Czego ta propozycja nie robi

Nie zamyka Etapu 1, nie zmienia raportu audytu ani bazy v1.3, nie przyjmuje erraty, nie rozstrzyga D15 i nie rozpoczyna Etapu 2.
