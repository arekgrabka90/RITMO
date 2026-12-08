# RITMO: propozycja formalnego zamknięcia Etapu 1

*Propozycja z 8.12.2026 · gałąź `m0-a1` · **status: do decyzji właściciela, niczego nie zamyka***

Dokument roboczy. Nie zmienia bazy v1.3 ani raportu `RITMO_E1_Audit_Report.md` (jego status pozostaje „NIE zamknięty”, aż do decyzji właściciela). Oznaczenia: **Z** = zweryfikowane w kodzie lub dokumentacji w tej sesji, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta.

## 1. Gdzie jest Etap 1 (stan 8.12.2026)

- Audyt E1 (kod i dokumentacja) został wykonany i zapisany w `RITMO_E1_Audit_Report.md`, a jego propozycje pakietów zostały zrealizowane w **M0 (ukończone 8.12.2026)**.
- „Etapy 1–3” wymieniają „Etap 1 zakończony” w zależnościach Etapu 2. Warunek zakończenia wg audytu: **raport bez pozycji „Niezweryfikowane” w obszarach blokujących Etap 2 i 3** oraz decyzje właściciela w zakresie wymaganym przez etap.
- Decyzje D1, D9, D13 zostały podjęte 8.12.2026 (`RITMO_Decisions_Register.md`).

## 2. Obszary blokujące Etap 2 i 3: ocena

| Obszar | Ocena | Podstawa |
| --- | --- | --- |
| godziny (jedno źródło, `durationMin`, `elapsedMin`, wskaźnik „na godzinę”) | **Z** | audyt §1–2, M0-A1–A3 (kod, testy, test na urządzeniu) |
| parsowanie (`parseHours`, `parseMoney`, kopia JSON) | **Z** (kod i testy), walidacje zachowane w M0 | audyt §2, testy w CI |
| termin wypłaty | **Z** | M0-C: odczyt `period.dart`, `store.dart`, `dashboard.dart`, `settings.dart`, testy graniczne, test na urządzeniu |
| `shift_actions.dart` i „Cofnij” | **Z wg audytu** (errata nr 1: „Cofnij” już istnieje) | audyt §4; **nie ponawiano odczytu w tej sesji** |
| zapis i odtwarzanie danych (restore, ustawienia) | **Z** | M0-B, D14 |

Wniosek (**Rekomendacja**): obszary blokujące nie mają już pozycji „Niezweryfikowane”, z jednym zastrzeżeniem: `shift_actions.dart` opiera się na odczycie z audytu, więc warto go przeczytać ponownie przy zamknięciu (krok 1 niżej).

## 3. Pozycje „Niezweryfikowane” z audytu (§6) i proponowane rozstrzygnięcie

| Pozycja | Stan dziś | Proponowane rozstrzygnięcie |
| --- | --- | --- |
| `bulk_plan.dart` | czytany tylko fragmentami w M0-B (przepływ zapisu i `setLastRange`) | **przeczytać w całości** przed Etapem 2 (errata nr 5 dodaje go do plików dotkniętych Etapem 2) |
| `buckets.dart`, `percent.dart` | nieczytane | przeczytać (małe pliki, odczyt bez zmian) |
| `theme.dart` | poprawka `Panel` zaakceptowana przez właściciela (M0-A2), reszta nieczytana | przeczytać |
| `tool/` (`make_icon.py`) | uruchamiane w CI z `continue-on-error`, bez znaczenia dla danych | przeczytać albo oznaczyć jako poza zakresem (nie wpływa na Etap 2) |
| 15 z 16 plików testów z czasu audytu | zestaw wzrósł o testy M0 (migracje, restore, zapisy ustawień, fikstury, `payOffset`), wyniki CI zielone | wyniki uruchomienia: **Z** (pass/fail, logi nieczytane, liczba testów nieznana); treści starych plików: do przejrzenia razem z następnym punktem planu testów Etapu 2 |
| wyniki GitHub Actions | udokumentowane w `RITMO_M0_Status.md` dla głów pakietów | uznać za rozstrzygnięte z zastrzeżeniem o nieczytanych logach |
| `applicationId`, manifest Androida | niezweryfikowane (`android/` powstaje w CI) | osobny plan: `RITMO_Android_Manifest_Verification_Plan.md` (nie blokuje Etapu 2) |
| tłumaczenia README usunięte | nie wpływa na Etap 2 | decyzja D19, poza sekwencją |

## 4. Errata do v1.3

Baza v1.3 jest zamrożona. **Rekomendacja: zebrać erratę w osobnym dokumencie roboczym (`RITMO_v1.3_Errata.md`) bez edycji bazy**, a wprowadzenie jej do bazy zrobić dopiero po osobnej zgodzie właściciela (tak samo jak przy D14). Alternatywa: poprawić wskazane linie w bazie po wyraźnej zgodzie.

### Pięć propozycji z E1-AUDIT §4

Brzmienie pozycji należy wziąć z audytu (sekcja §4 `RITMO_E1_Audit_Report.md`). W tej propozycji nie powielam ich treści ani nie przepisuję z pamięci. Dla każdej z pięciu potrzebna jest decyzja: **przyjąć / odrzucić / zmienić**. Wymienione tam pozycje: nr 1 „Cofnij” już istnieje, nr 5 dodanie `schedule.dart` i `bulk_plan.dart` do plików dotkniętych Etapem 2 i M0 (pozostałe trzy wg audytu).

### Dodatkowe propozycje erraty wynikające z M0 (nowe, **Rekomendacja**)

| Nr | Miejsce w bazie | Stan po M0 |
| --- | --- | --- |
| E6 | Product Specification (opis ustawienia wypłaty: tylko dzień miesiąca) | od M0-C jest też kontrolka dla okresów tygodniowych i dwutygodniowych („Dni po końcu okresu”), a Dashboard używa `Store.daysToPay` |
| E7 | Product Specification (Statystyki i wskaźnik „na godzinę” liczą z `Tip.hours`) | od M0-A wskaźnik liczony jedną funkcją w dwóch trybach (C1, C2) |
| E8 | Architecture §5a (`calc_version = 1`) | `calcVersion = 2` (decyzja 3.12.2026, reguła §5a bez zmian) |
| E9 | Product Specification §9 i §11 (restore nieatomowy, D14 Recommended) | od M0-B restore wg D14, D14 Accepted (30.11.2026) |
| E10 | Product Specification §11 (D1, D9, D13 Recommended) | D1, D9, D13 Accepted (8.12.2026), rejestr decyzji |
| E11 | „Etapy 1–3” (opis pakietów M0) | zrealizowane pakiety M0-A (A1–A3), M0-B (restore i `await`), M0-C, M0-D, M0-E |

E6, E7, E9, E10, E11 sprawdzono z tekstem Product Specification i „Etapy 1–3” w tej sesji. **E8 opiera się na dokumentacji rozwojowej, a nie na ponownym odczycie Architecture w tej sesji** (do sprawdzenia przed wpisaniem).

## 5. Decyzje wymagane od właściciela do zamknięcia

1. **Zakres odczytów** z punktu 3 (bulk_plan, buckets, percent, theme, tool, shift_actions): zgoda na odczyt bez zmian w kodzie (propozycja: tak, bez ograniczenia).
2. **Errata:** przyjąć / odrzucić / zmienić każdą z pięciu i z E6–E11, oraz tryb: osobny dokument bez edycji bazy (rekomendacja) czy edycja bazy.
3. **D15** („Cofnij”): wg audytu „Cofnij” już istnieje, a D15 dotyczy tylko Etapów 2–3 (anulowanie i usunięcie zmiany). Czy zatwierdzać D15 razem z zamknięciem Etapu 1?
4. Czy zamknięcie Etapu 1 ma obejmować weryfikację Androida, czy zostaje osobnym torem (rekomendacja: osobny tor, bo nie blokuje Etapu 2).

## 6. Proponowana sekwencja zamknięcia

1. Odczyt (bez zmian w kodzie) plików z punktu 3 i uzupełnienie §6 audytu o statusy pozycji.
2. Dokument errat (`RITMO_v1.3_Errata.md`) z decyzjami właściciela dla każdej pozycji.
3. Aktualizacja statusu raportu E1-AUDIT na „zamknięty” wraz z datą i listą otwartych pozycji (jawnie: Android).
4. Zapis akceptacji właściciela. Proponowane brzmienie: „Etap 1: Accepted, <data>. Otwarte: <lista>.”
5. Dopiero po tym i po osobnej zgodzie: start Etapu 2 (wcześniej: PoC D1 oceniony przez właściciela, decyzje D25 i D26).

## 7. Czego ta propozycja nie robi

Nie zamyka Etapu 1, nie zmienia raportu audytu ani bazy v1.3, nie przyjmuje erraty, nie rozstrzyga D15 i nie rozpoczyna Etapu 2.
