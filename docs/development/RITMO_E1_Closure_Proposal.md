# RITMO: zamknięcie Etapu 1 (propozycja, wersja 2)

*Propozycja z 10.12.2026 (zastępuje wersję z 8.12.2026) · gałąź `m0-a1` · **status: ZREALIZOWANA 15.12.2026. Właściciel zaakceptował O4, Etap 1 ma status Accepted (patrz `RITMO_E1_Audit_Report.md`, §5, §7 i `RITMO_Decisions_Register.md`). Dokument zachowany jako zapis historyczny; pozostałe pozycje otwarte są w raporcie audytu §7.***

Dokument roboczy. **M0 pozostaje w całości Accepted i nie jest ponownie otwierane.** Nie zmienia bazy v1.3. W chwili powstania nie zamykał Etapu 1 (status raportu `RITMO_E1_Audit_Report.md` był wtedy „NIE zamknięty”); od 15.12.2026 raport ma status zamknięty decyzją właściciela. Oznaczenia: **Z** = zweryfikowane w tej sesji, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta, **techniczna** = dotyczy kodu, testów lub CI, **produktowa** = decyzja właściciela o zachowaniu, zakresie albo dokumentach.

## 1. D15: wyjaśnienie rozbieżności

**Czego dotyczy D15.** To decyzja o cofaniu usunięć. Opcja A: „Cofnij” w pamięci przez kilka sekund po usunięciu albo anulowaniu (bez zmiany schematu). Opcja B: miękkie usuwanie z koszem (zmiana schematu). Rekomendacja w bazie: A. Status: Recommended (**nie podjęta**).

**Gdzie jest wymieniona (Z, odczyt dokumentów w tej sesji):**

- **Product Specification §11, tabela decyzji, wiersz D15:** w kolumnie „Blokuje” podany jest pakiet „Cofnij” w M0. Tam też napisano, że kod cofania był niezweryfikowany (README deklaruje „Cofnij” przy przesunięciu).
- **Product Specification §11, akapit o blokowaniu:** *żadna decyzja nie blokuje Etapu 1 ani startu M0*, a do **domknięcia pakietów M0** potrzebne są D14 (pakiet restore) i D15 (pakiet „Cofnij”).
- **„Etapy 1–3”, pakiety M0:** w zakresie M0 jest pakiet „Cofnij po usunięciu (D15)”, a w sekcji następnych kroków D14 i D15 są opisane jako potrzebne dopiero do domknięcia pakietów M0 (restore i „Cofnij”).
- **„Etapy 1–3”, warunki zakończenia Etapu 1:** raport bez „Niezweryfikowane” w obszarach blokujących oraz „decyzja właściciela w sprawie D1–D15 **w zakresie wymaganym przez dany etap**”.
- **Raport E1-AUDIT, errata nr 1:** „Cofnij” **już istnieje** w aplikacji (usunięcia zmian i wpisów, planowanie zbiorcze), a D15 dotyczy tylko Etapów 2–3.

**Dlaczego była traktowana jako warunek M0.** Bo w bazie v1.3 pakiet „Cofnij” był w zakresie M0, a D15 była jego warunkiem. Audyt E1 wykazał, że „Cofnij” już jest w aplikacji, więc ten pakiet nie był potrzebny, a w M0 realizowano pakiety A–E. Właściciel zaakceptował M0 bez D15. **Ta decyzja jest wiążąca i nie zmieniam statusu M0.**

**Czy D15 blokuje zamknięcie Etapu 1?** **Nie.** Zgodnie z §11 żaden z punktów D1–D15 nie jest wymagany do zamknięcia Etapu 1 (D15 dotyczy domknięcia pakietów M0 i Etapów 2–3). Fraza „w zakresie wymaganym przez dany etap” oznacza dla Etapu 1 pusty zbiór.

**Korekta mojego wcześniejszego raportu.** Napisałem (8.12.2026), że D15 „jest potrzebna do domknięcia M0” i zarekomendowałem podjęcie jej „przy zamknięciu Etapu 1”. To było nieprecyzyjne: połączyłem cytat o M0 z frazą o warunkach Etapu 1 i potraktowałem D15 jak otwartą przeszkodę. Poprawny stan:

- D15 **nie blokuje** zamknięcia Etapu 1 ani nie otwiera na nowo M0.
- D15 pozostaje formalnie **Recommended**. Ma znaczenie dopiero dla **Etapu 2** („Etapy 1–3” opisują usuwanie zmiany jako akcję z „Cofnij”, N: nie ponawiano odczytu szczegółów §2.3), czyli decyzja potrzebna **najpóźniej przed projektowaniem usuwania i anulowania w Etapie 2**, a nie przed zamknięciem Etapu 1.
- Zmiana w tym dokumencie i w rejestrze decyzji: D15 usunięta z listy warunków zamknięcia Etapu 1.

## 2. Warunki formalne zamknięcia Etapu 1 („Etapy 1–3”)

1. Raport audytu bez pozycji „Niezweryfikowane” w obszarach blokujących Etap 2 i 3: godziny, parsowanie, termin wypłaty, zachowanie `shift_actions.dart`.
2. Decyzja właściciela w sprawie D1–D15 w zakresie wymaganym przez Etap 1 (wg §11: nic nie jest wymagane).
3. Formalna akceptacja właściciela (zapis statusu raportu E1-AUDIT jako zamkniętego).

Plan Etapu 1 w „Etapy 1–3” ma też krok 5: `applicationId` z artefaktu CI (nadal otwarty, plan: `RITMO_Android_Manifest_Verification_Plan.md`). To krok planu, a nie wymieniony powyżej warunek zakończenia.

## 3. Lista kwestii do decyzji przed formalnym zamknięciem Etapu 1

### A. OBOWIĄZKOWE (wymagane przez warunki z punktu 2)

| Nr | Kwestia | Rodzaj | Stan i co jest potrzebne |
| --- | --- | --- | --- |
| O1 | Obszary blokujące bez „Niezweryfikowane”: godziny, parsowanie, termin wypłaty | techniczna | **Z** (M0-A, M0-C, testy, testy na urządzeniu). Nic więcej do zrobienia poza wpisem w raporcie. |
| O2 | `shift_actions.dart` | techniczna | Brak na liście „Niezweryfikowane” (§6 audytu), **Z wg audytu**; w tej sesji pliku nie czytano. **Rekomendacja:** odczyt potwierdzający (bez zmian w kodzie), żeby wpis w raporcie nie opierał się tylko na liście. |
| O3 | Brak decyzji D1–D15 wymaganych przez Etap 1 | produktowa | Wg §11 pusty zbiór. D1, D9, D13 (potrzebne do Etapu 2) podjęte 8.12.2026. D15: patrz punkt 1, **nie wymagana**. |
| O4 | Formalna akceptacja właściciela i zmiana statusu raportu E1-AUDIT | produktowa | Brzmienie proponowane: „Etap 1: Accepted, <data>. Otwarte: <lista>.” |

*(Stan z 15.12.2026: O1, O2, O3 spełnione, O4 Accepted. Patrz `RITMO_E1_Audit_Report.md` §7.)*

### B. ZALECANE (nie wymagane przez warunki, rekomendowane przed Etapem 2)

| Nr | Kwestia | Rodzaj | Stan i co jest potrzebne |
| --- | --- | --- | --- |
| Z1 | Odczyt (bez zmian w kodzie) `bulk_plan.dart` w całości, `buckets.dart`, `percent.dart`, `theme.dart`, `tool/` i uzupełnienie §6 audytu | techniczna | `bulk_plan.dart` jest w zakresie Etapu 2 (errata nr 5), reszta małe pliki. Nie są w obszarach blokujących, więc to **nie** warunek zamknięcia. *(Wykonane 15.12.2026.)* |
| Z2 | Weryfikacja Androida: `applicationId`, manifest, `allowBackup` | techniczna | krok 5 planu Etapu 1, plan w `RITMO_Android_Manifest_Verification_Plan.md`, wymaga zgody na odczyt i ewentualnie CI |
| Z3 | D27: polityka kopii systemowej Androida | **produktowa** | zależy od wyniku Z2 |
| Z4 | Errata: tryb (osobny dokument bez edycji bazy czy edycja bazy) | produktowa | patrz punkt 4 |
| Z5 | 15 z 16 staryćh plików testów i logi Actions | techniczna | wyniki: pass/fail **Z**, treści starych testów do przejrzenia przy planowaniu testów Etapu 2 |

### C. OPCJONALNE

| Nr | Kwestia | Rodzaj | Stan |
| --- | --- | --- | --- |
| P1 | **Nieużywany kod PIN** (`setPin`, `checkPin`, `clearPin`, pola i klucze `pin_hash`, `pin_salt` w `Store`; audyt: „wycofać do decyzji”) | produktowa i techniczna | Opcje: usunąć (mniej martwego kodu, zmiana produkcyjna i testów), zostawić (przyszła funkcja), zostawić z opisem w dokumentacji. **Rekomendacja:** zostawić do decyzji o zakresie Etapu 2 i opisać w errata (nr 3), usunięcie jako osobny pakiet po zamknięciu. |
| P2 | **PR #1** (`m0-a1` do `ritmo-develop`) | produktowa (stan repozytorium) | **Otwarty, nie scalany.** Nie jest warunkiem zamknięcia Etapu 1. Zawiera M0, dokumentację, PoC D1 (pakiet `timezone` w `dev_dependencies`) i zmiany z PR #2. Opcje: scalić po zamknięciu Etapu 1, scalić wcześniej, albo wydać PoC do osobnej gałęzi przed scaleniem. Brak mojej rekomendacji poza tym, że scalenie jest Twoją decyzją. |
| P3 | **PR #2** („ci: configure permanent RITMO release signing”) | produktowa i techniczna | Wg listy PR **już scalony** do `m0-a1` (5.12.2026, nie przeze mnie), więc nie ma czego scalać osobno, a jego zmiany wejdą do `ritmo-develop` razem z PR #1. Dotyczy podpisu APK (stały klucz wydania z sekretów). Powiązane z Z2 (weryfikacja podpisu) i z D6. |
| P4 | D19 (usunięte tłumaczenia README) | produktowa | poza sekwencją |
| P5 | D6 (przypięcie Fluttera i naprawa CI) | techniczna i produktowa | patrz plan Androida |
| P6 | D15 | produktowa | **nie wymagana** do zamknięcia Etapu 1; do decyzji przed Etapem 2 (punkt 1) |

**Nie dotyczą zamknięcia Etapu 1:** D20–D27 (nowe, propozycje), D2, D10, D11, D12 (przed Etapem 3), D3, D4, D5, D7, D8.

## 4. Errata do v1.3

Baza v1.3 jest zamrożona i **nie jest edytowana**. **Rekomendacja:** zebrać erratę w osobnym dokumencie roboczym (`RITMO_v1.3_Errata.md`) po decyzjach, a wprowadzenie jej do bazy zrobić tylko po wyraźnej zgodzie właściciela.

### Pięć propozycji z E1-AUDIT §4 (treść z audytu, ocena po M0)

| Nr | Treść w audycie | Stan po M0 | Rekomendacja |
| --- | --- | --- | --- |
| 1 | D15: „Cofnij” już istnieje (usunięcia zmian i wpisów, planowanie zbiorcze); D15 dotyczy tylko Etapów 2–3 | nadal prawdziwe; M0 nie zmieniało „Cofnij”; **potwierdzone punktem 1 tego dokumentu** | **przyjąć** |
| 2 | Spec §9 i Architecture: przypomnienie o kopii nie istnieje (Spec 7.3 to nowy zakres) | M0 nie dodawało przypomnień (`markBackupDone` tylko zapisuje znacznik czasu) | **przyjąć**; treść wg audytu, nie porównywano ponownie z bazą w tej sesji |
| 3 | Architecture §2: dopisać duplikat, trzy „na godzinę”, nieużywany `payOffset`, nieużywany PIN | duplikat usunięty (M0-D), jedno źródło „na godzinę” (M0-A), `payOffset` używany (M0-C); **został tylko nieużywany PIN** | **zmienić**: opisać jako stan z `f39ac37` z odnośnikiem do M0 i z aktualnym stanem |
| 4 | Architecture §6b i 6c: wpisy samodzielne obejmują wpisy osierocone po `deleteShift` | nadal prawdziwe (**Z**: test `usunięcie zmiany zostawia jej wpis napiwków jako wpis samodzielny`) | **przyjąć** |
| 5 | Etapy 2 i M0: dodać `schedule.dart` i `bulk_plan.dart` | `schedule.dart` zmieniono w M0-A2; `bulk_plan.dart` nie | **przyjąć dla Etapu 2** |

### Dodatkowe propozycje E6–E14 (nowe, **Rekomendacja**)

| Nr | Miejsce w bazie | Stan po M0 i po decyzjach |
| --- | --- | --- |
| E6 | Product Specification (ustawienie wypłaty: tylko dzień miesiąca) | od M0-C jest też kontrolka „Dni po końcu okresu”, a Dashboard używa `Store.daysToPay` |
| E7 | Product Specification (Statystyki i wskaźnik „na godzinę” z `Tip.hours`) | od M0-A jedna funkcja w dwóch trybach (C1, C2) |
| E8 | Architecture §5a (`calc_version = 1`) | `calcVersion = 2` (decyzja 3.12.2026, reguła §5a bez zmiany) |
| E9 | Product Specification §9 i §11 (restore nieatomowy, D14 Recommended) | od M0-B restore wg D14, D14 Accepted (30.11.2026) |
| E10 | Product Specification §11 (D1, D9, D13 Recommended) | D1, D9, D13 Accepted (8.12.2026) |
| E11 | „Etapy 1–3” (opis pakietów M0, w tym `calc_version = 1` i „Cofnij” w M0) | zrealizowane pakiety M0-A, M0-B, M0-C, M0-D, M0-E; `calcVersion = 2`; „Cofnij” nie było potrzebne w M0 |
| E12 | „Etapy 1–3”, Etap 2 (model, `timezone_id` zmiany) | D1 dodaje **ustawienie strefy profilu** i globalne strefy; D21 dodaje osobne pola regionu i języka interfejsu |
| E13 | „Etapy 1–3”, Etap 2 (lista plików) | dodać `pubspec.yaml` (pakiet `timezone`), `settings.dart` (strefa i region), `schedule.dart`, `bulk_plan.dart` |
| E14 | „Etapy 1–3”, Etap 2, plan implementacji pkt 1 | PoC strefy wykonano przed Etapem 2 (`RITMO_D1_Timezone_PoC.md`); E2-K2 zachowuje wymóg testu DST z wymuszoną strefą |
| E15 (nowa) | Product Specification §11 i „Etapy 1–3” | wyjaśnienie D15: nie blokuje Etapu 1 ani M0 po akceptacji; dotyczy Etapów 2–3 (patrz punkt 1) |

E6, E7, E9, E10, E11 sprawdzono z tekstem Product Specification i „Etapy 1–3” w tej sesji (E12–E15 z „Etapy 1–3” i z decyzji). **E8 opiera się na dokumentacji rozwojowej, a nie na ponownym odczycie Architecture w tej sesji.** Pozycje 2 i 4 z audytu też nie były ponownie porównywane z tekstem Architecture.

## 5. Pozycje „Niezweryfikowane” z audytu (§6) i proponowane rozstrzygnięcie

| Pozycja | Stan dziś | Proponowane rozstrzygnięcie |
| --- | --- | --- |
| `bulk_plan.dart` | czytany tylko fragmentami w M0-B | przeczytać w całości (Z1) |
| `buckets.dart`, `percent.dart` | nieczytane | przeczytać (Z1) |
| `theme.dart` | poprawka `Panel` zaakceptowana (M0-A2), reszta nieczytana | przeczytać (Z1) |
| `tool/` (`make_icon.py`) | uruchamiane w CI z `continue-on-error`, bez znaczenia dla danych | przeczytać albo uznać za poza zakresem (Z1) |
| 15 z 16 plików testów z czasu audytu | zestaw wzrósł, wyniki CI zielone | wyniki **Z** (tylko pass/fail), treści do przejrzenia (Z5) |
| wyniki GitHub Actions | zapisane w `RITMO_M0_Status.md` z numerami uruchomień | uznać za rozstrzygnięte z zastrzeżeniem o nieczytanych logach |
| `applicationId`, manifest Androida | niezweryfikowane | Z2 (plan Androida) |
| tłumaczenia README usunięte | nie wpływa na Etap 2 | D19 (P4) |

## 6. Decyzje, które nadal wymagają Twojego zatwierdzenia (w sprawie zamknięcia Etapu 1)

**Obowiązkowe:** O4 (akceptacja i zapis statusu) oraz zgoda na odczyt potwierdzający O2, jeśli chcesz go wykonać przed akceptacją.

**Zalecane (produktowe):** tryb erraty (Z4), zakres Z1 (zgoda na odczyt bez zmian), czy Android (Z2 i Z3) jest częścią zamknięcia czy osobnym torem (**Rekomendacja:** osobny tor, zapisany jako otwarta pozycja).

**Opcjonalne:** P1 (PIN), P2 (PR #1), P3 (PR #2: tylko przyjęcie do wiadomości), P4 (D19), P5 (D6).

*(Stan z 15.12.2026: O4 i zgoda na O2 udzielone; Android jako osobny tor; tryb erraty nadal do decyzji.)*

## 7. Czego ta propozycja nie robi

Nie zmienia statusu M0, bazy v1.3, nie przyjmuje erraty, nie podejmuje decyzji oznaczonych jako Open, nie scala PR #1 i nie rozpoczyna Etapu 2. Zamknięcie Etapu 1 nastąpiło decyzją właściciela 15.12.2026 i jest zapisane w `RITMO_E1_Audit_Report.md`.
