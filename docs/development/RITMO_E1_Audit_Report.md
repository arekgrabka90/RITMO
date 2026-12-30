# RITMO – Raport audytu Etapu 1 (E1-AUDIT)

> **Status: Etap 1 ZAMKNIĘTY (Accepted), 15.12.2026, decyzją właściciela (O4).** Patrz §5 i §7. M0 pozostaje w całości Accepted.
>
> Dokumentacja stanu zastanego (kod f39ac37, HEAD 50dcc2a). Treść §1–§4 jest stanem z czasu audytu i nie była przepisywana; aktualny stan opisują §5–§8.
>
> **Dopisek 27.12.2026:** wpisy o Application ID i torze Android w §6 i §7 (pkt 2 i 5) to stan z 15–17.12.2026. Później zaakceptowano D7 (Application ID `app.ritmo.mobile`, 20.12.2026) i D27 (20.12.2026). Pakiet A2 istnieje na razie tylko na `ci/android-verify`. Aktualne statusy: `RITMO_Decisions_Register.md` i `RITMO_Phase_A_Android_Report.md`.
>
> **Dopisek 29.12.2026:** A2 przeniesiono na `m0-a1` (`193da53`, run #53), a Faza A ma status Accepted. A2b i testu aktualizacji in-place nie wykonano.
>
> Rekomendacje NIE są zatwierdzeniem implementacji.
> Zapis raportu NIE oznacza: zatwierdzenia M0-A ani innych pakietów M0, zgody na zmiany schematu bazy, akceptacji elementów Niezweryfikowanych ani rozpoczęcia Etapu 2.
> Oznaczenia: Zweryfikowane / Niezweryfikowane / Rekomendacja.

## 1. Odpowiedzi na pytania audytu
- Pieniądze: int w groszach, brak typu Money. (Zweryfikowane)
- tipOut: ręczna kwota, max cash+card; net = cash+card−tipOut; brak procentu i kanału. (Zweryfikowane)
- sales: opcjonalny, informacyjny, 0 → null; tipPercent od brutto. (Zweryfikowane)
- hours: godziny ze zmian, Tip.hours tylko dla wpisów bez zmiany; zaokrąglenie do 2 miejsc. (Zweryfikowane)
- durationMin: start=end daje 1440; UI i import to blokują; DST ignorowany. (Zweryfikowane)
- Obliczenia: wynagrodzenie = bieżąca stawka × minuty planu; zmiana stawki przelicza przeszłość; brak statusu zmiany i calc_version. (Zweryfikowane)
- Migracje: DB v4, addytywne, FK włączone, brak CHECK i UNIQUE(shifts.tip_id), brak kopii pliku przed migracją. (Zweryfikowane)
- Testy: 16 plików, przeczytany 1; brak testów Store, bazy, migracji, restore, ekranów; wyniki nieznane. (Zweryfikowane / Niezweryfikowane)
- Wersjonowanie kalkulatora: brak; fikstura z overview_test (stawka 3000, 660 min, wages 33000, total 34500, 136/h) nadaje się na calc_version=1. (Rekomendacja)

## 2. Zachować / poprawić / wycofać / zabezpieczyć
- Zachować: grosze jako int, czysta computePeriodStats, walidacje (parseHours, parseMoney, csvCell), Cofnij przy usuwaniu, walidację całego pliku kopii.
- Poprawić: trzy różne „na godzinę”, await w 10 setterach, nieatomowy restore, brak obsługi payOffset, duplikat home.dart/shared.dart.
- Wycofać (do decyzji): nieużywany kod PIN; błędne opisy (README o testach, komentarz w export.dart o przypomnieniu).
- Zabezpieczyć dane: kopia pliku bazy przed migracją, bezpieczny restore (D14), testy migracji.

## 3. Zmiany
Bez schematu (pakiety M0, propozycje):
- M0-A: jedno źródło godzin i etykiety brutto/netto.
- M0-B: await w setterach + bezpieczny restore.
- M0-C: obsługa payOffset.
- M0-D: usunięcie duplikatu home.dart/shared.dart.
- M0-E: testy bazy i migracji + fikstury calc_version=1.

Ze schematem (osobno, po M0; wymagają decyzji D1–D19, żadna nie jest Accepted):
- created_at/updated_at, UNIQUE(shifts.tip_id), CHECK, status zmiany, historia stawek, calc_version.

(Stan z czasu audytu. Po M0 Accepted są D1, D9, D13 i D14; patrz `RITMO_Decisions_Register.md`.)

## 4. Errata do dokumentacji v1.3 (propozycje)
1. D15: Cofnij już istnieje (usunięcia zmian i wpisów, planowanie zbiorcze); D15 dotyczy tylko Etapów 2–3.
2. Spec §9 i Architecture: przypomnienie o kopii nie istnieje (Spec 7.3 to nowy zakres).
3. Architecture §2: dopisać duplikat, trzy „na godzinę”, nieużywany payOffset, nieużywany PIN.
4. Architecture §6b i 6c: wpisy samodzielne obejmują wpisy osierocone po deleteShift.
5. Etapy 2 i M0: dodać schedule.dart i bulk_plan.dart.

(Erraty nie zostały wprowadzone do bazy v1.3, która pozostaje zamrożona. Ocena po M0: `RITMO_E1_Closure_Proposal.md`, punkt 4; tryb erraty czeka na decyzję właściciela.)

## 5. Status E1-K1…K5
- K1 etykiety, K2 semantyka pól: spełnione.
- K3, K4: spełnione na poziomie dokumentów.
- K5: spełnione (brak kopii i testów udokumentowany).
- **Etap 1: Accepted, 15.12.2026** (decyzja właściciela O4). Zamknięty z udokumentowanymi ograniczeniami i otwartymi pozycjami (§7).

## 6. Niezweryfikowane: stan z czasu audytu i rozstrzygnięcie (15.12.2026)

| Pozycja | Rozstrzygnięcie |
| --- | --- |
| bulk_plan.dart | przeczytany w całości 15.12.2026 (Z); znaleziono ryzyko „Zastąp” (§8) |
| buckets.dart, percent.dart, theme.dart | przeczytane 15.12.2026 (Z); bez niezgodności |
| tool/ (make_icon.py) | przeczytany 15.12.2026 (Z); generuje ikonę, nie dotyka danych |
| shift_actions.dart (O2) | przeczytany 15.12.2026 (Z), identyczny z wersją z f39ac37; patrz §7 |
| 15 z 16 plików testów | wyniki CI zielone (pass/fail), treści starych testów do przeglądu przy planowaniu testów Etapu 2 (otwarte) |
| wyniki GitHub Actions | zapisane w RITMO_M0_Status.md; na głowie m0-a1 (afbd9ca) `checks` zielone (Z, 15.12.2026); logów nie czytano |
| applicationId, manifest Androida | otwarte (osobny tor Android, §7) |
| skasowane tłumaczenia README | D19: rozstrzygnięte 15.12.2026 (decyzja właściciela: tłumaczenia nie są zachowywane ani przenoszone; tekst w historii Git, `d58918c`) |

W tym raporcie nie potwierdzono odczytu pozostałych plików z listy Etapu 1 (m.in. dates.dart, export.dart, widgets.dart, period_details.dart, tiles.dart). Nie leżą w obszarach blokujących; pozostają Niezweryfikowane (N).

## 7. Zamknięcie Etapu 1 (15.12.2026)

**Decyzja właściciela:** O4 Accepted, 15.12.2026. Etap 1 ma status Accepted. M0 pozostaje w całości Accepted i nie jest ponownie otwierane. Etap 2 nie jest rozpoczęty i wymaga osobnej, wyraźnej zgody. PR #1 nie jest scalony.

**Warunki formalne („Etapy 1–3”):**
1. Obszary blokujące bez „Niezweryfikowane”: godziny, parsowanie, termin wypłaty (M0-A, M0-C, testy; Z) oraz zachowanie shift_actions.dart (O2, Z, odczyt statyczny).
2. Decyzje D1–D15 wymagane przez Etap 1: żadna (Product Specification §11). Status decyzji: Accepted są D1, D9, D13, D14 oraz (od 15.12.2026) D19 w zakresie opisanym w rejestrze decyzji. **D15 pozostaje Recommended i nie jest zaakceptowana**, mimo że kod realizuje wariant A. Pozostałe z D1–D19 bez decyzji właściciela (Recommended lub Open).
3. Formalna akceptacja właściciela (O4): wykonana.

**O2, shift_actions.dart (Z, analiza statyczna, bez uruchamiania aplikacji):** usuwanie z „Cofnij”, tap, przytrzymanie i przesunięcie zgodne z Product Specification §1.7 i §13, z jednym wyjątkiem (tap, patrz niżej). Ustalenia:
- „Cofnij” dotyczy tylko ostatniego usunięcia (kolejny komunikat kasuje poprzedni).
- Cofnięcie nie uda się, jeśli w międzyczasie usunięto powiązany wpis napiwków albo miejsce pracy (FK włączone); zmiana nie wraca, pojawia się komunikat.
- Zmiana wraca z nowym identyfikatorem i tylko z polami kopiowanymi obecnie (asNew); przerwy i czas rzeczywisty z Etapu 2 nie byłyby przywrócone.
- Czas widoczności „Cofnij” zależy od wersji Fluttera, która nie jest przypięta (N).
- Tap na zmianie otwiera formularz (edycja zmiany albo wpis napiwków), a nie podsumowanie. §1.7 i §13 opisują podsumowanie; żaden zapis nie dopuszcza formularza wprost. Formularz napiwków zawiera podsumowanie, formularz zmiany nie. Częściowa niezgodność z §1.7, niewymagająca zmiany w Etapie 1; rozwiązanie w Etapie 2 (wymaganie E2-W1).

**Wymagania zapisane dla Etapu 2 (decyzje właściciela, 15.12.2026; bez implementacji):**
- **E2-W1 (wariant B):** ekran zmiany z podsumowaniem, zgodnie z filozofią §1.7.
- **E2-W2:** cofanie usunięcia zmiany musi bezpiecznie zachowywać identyfikator zmiany oraz wszystkie obecne i przyszłe pola, w tym przerwy i czas rzeczywisty. Strategia (to samo id czy jawne mapowanie) do ustalenia w Etapie 2; dziś zmiana wraca z nowym id.

**Otwarte pozycje (nie blokują zamknięcia):**
1. **R-ZASTĄP:** ryzyko utraty danych w planowaniu zbiorczym (§8). Kierunek poprawki: wariant C. Osobny pakiet naprawczy do wykonania przed Etapem 2, propozycja: `RITMO_Zastap_Fix_Proposal.md`. Nie zaimplementowane.
2. E2-W1 i E2-W2 (wyżej).
3. **D15** (cofanie usunięć): Recommended, decyzja właściciela najpóźniej przed projektowaniem usuwania i anulowania w Etapie 2.
4. Errata do v1.3: nr 1–5 z §4 (nr 3 do zmiany: został tylko nieużywany PIN) i E6–E15 (E8 niezweryfikowana); tryb erraty do decyzji (`RITMO_E1_Closure_Proposal.md`, punkt 4).
5. Tor Android (osobny): applicationId, manifest, `allowBackup` (D27), przypięcie Fluttera (D6); plan: `RITMO_Android_Manifest_Verification_Plan.md`. **Identyfikacja aplikacji (stan 17.12.2026): Application ID nierozstrzygnięty.** `com.ritmo.app` (propozycja z 15.12.2026) został wycofany, bo jest używany w Google Play przez inną aplikację; żaden nowy identyfikator nie jest zatwierdzony. Preferowany kierunek właściciela (nie zatwierdzony bezwarunkowo): opcja A, czyli zachowanie dotychczasowego Application ID i zmiana nazwy wyświetlanej na „RITMO”, pod warunkiem potwierdzenia w Fazie A rzeczywistego `applicationId` starego APK i zgodności certyfikatu podpisu; w razie niezgodności opcja B (nowy identyfikator) z migracją JSON. Nazwa „RITMO” (decyzja z 15.12.2026) nie jest wycofana. Zmiana wstrzymana.
6. Treści 15 z 16 starych plików testów do przeglądu przy planowaniu testów Etapu 2; testów ekranów dla shift_actions nie sprawdzano.
7. Pliki niepotwierdzone w tym raporcie (m.in. dates.dart, export.dart, widgets.dart, period_details.dart, tiles.dart): N.
8. Decyzje przed implementacją Etapu 2 (Rekomendacja): D25 i D26 przed strefami, D22 przed zmianą schematu pieniędzy, D21; D20, D23, D24 jako osobne pakiety.
9. Test PoC D1: ocena końcowa czeka na akceptację właściciela.
10. Opcjonalne: nieużywany PIN, scalenie PR #1 (nie scalony; model integracji zatwierdzony kierunkowo, plan: `RITMO_Integration_Plan.md`).

## 8. Ryzyko „Zastąp” w planowaniu zbiorczym (Z, 15.12.2026)

- Przy konflikcie „Zastąp” usuwa zmiany bez wpisanych napiwków z **wszystkich miejsc pracy** w wybranych dniach, także gdy użytkownik planuje tylko w jednym (bulk_plan.dart, planning.dart; sprawdzone w kodzie).
- Komunikat informuje o liczbie zajętych dni i o tym, że zmiany z napiwkami zostają. Nie podaje liczby usuwanych zmian ani ich miejsc pracy; brak osobnego potwierdzenia.
- Product Specification, Architecture, „Etapy 1–3” ani README nie wymagają ani nie zakazują takiego zakresu. Test `planning_test.dart` sprawdza tylko, że zmiany z napiwkami zostają; zakresu miejsc pracy nie testuje.
- Cofanie istnieje (komunikat „Cofnij” po operacji, `revertBulk` w transakcji, przywraca zastąpione zmiany z nowymi id). Znika po kolejnym komunikacie lub restarcie aplikacji i nie uda się po usunięciu miejsca pracy zastąpionej zmiany.
- Ocena: nie blokuje zamknięcia Etapu 1 i nie otwiera M0, ale jest realnym ryzykiem w obecnej aplikacji.
- **Kierunek poprawki wybrany przez właściciela (15.12.2026): wariant C**: ograniczenie operacji do wybranego miejsca pracy, informacja o liczbie usuwanych zmian i ostrzeżenie o nakładaniu się zmian. Pakiet: `RITMO_Zastap_Fix_Proposal.md`, status: propozycja, bez implementacji.
