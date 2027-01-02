# RITMO: status M0 (dokument żywy)

*Stan na 29.12.2026 · gałąź `m0-a1` (PR #1 otwarty, nie scalony) · kod aplikacji i testów M0 do commita `347b32b` · **M0 ukończone (8.12.2026)** · **Etap 1 zamknięty, Accepted (15.12.2026)** · **Faza D: Accepted (28.12.2026); Faza C: Accepted (19.12.2026); Faza A: Accepted (29.12.2026)** · po M0: PoC D1 (tylko test, `6c67db5`) i dokumentacja*

To dokument roboczy, który śledzi realizację pakietów M0. Nie zmienia zamrożonej bazy v1.3 (Product Specification, Architecture, Etapy 1–3). Statusy pakietów: **In code → Tests passed → Accepted**. „Tests passed” wymaga dowodu z uruchomienia GitHub Actions, a „Accepted” akceptacji właściciela na urządzeniu, nie samego zielonego CI.

## Statusy pakietów M0

| Pakiet | In code | Tests passed | Accepted |
| --- | --- | --- | --- |
| **M0-A1** logika wskaźnika „na godzinę” i testy | Accepted | Accepted | Accepted |
| **M0-A2** ustawienie trybu, UI, testy Store i widżetów | Accepted | Accepted | Accepted |
| **M0-A3** etykiety brutto i netto ([`RITMO_M0A3_Labels.md`](RITMO_M0A3_Labels.md)) | Accepted | Accepted | Accepted |
| **M0-D** usunięcie duplikatu `home.dart` / `shared.dart` | Accepted | Accepted | Accepted |
| **M0-E** testy bazy i migracji, fikstury `calc_version` | Accepted (wg właściciela, 5.12.2026) | Accepted (wg właściciela, 5.12.2026) | Accepted (właściciel, 5.12.2026, „APK OK”) |
| **M0-B, część restore** ([`RITMO_D14_Safe_Restore.md`](RITMO_D14_Safe_Restore.md), D14 = A) | Accepted (wg właściciela, 6.12.2026) | Accepted (wg właściciela, 6.12.2026; CI zielone dla `f770c15`) | Accepted (właściciel, 6.12.2026, test APK pozytywny) |
| **M0-B, część `await` w setterach ustawień** (11 setterów, patrz „M0-B `await` w setterach”) | Accepted (wg właściciela, 7.12.2026) | Accepted (wg właściciela, 7.12.2026; CI zielone dla `835eee8`) | Accepted (właściciel, 7.12.2026, test APK pozytywny) |
| **M0-C** `payOffset`: kontrolka „Dni po końcu okresu” i licznik do wypłaty na Dashboardzie dla okresu tygodniowego i dwutygodniowego (patrz „M0-C payOffset”) | Accepted (wg właściciela, 8.12.2026) | Accepted (wg właściciela, 8.12.2026; CI zielone dla `347b32b`) | Accepted (właściciel, 8.12.2026, test APK pozytywny) |

Podział A–E pochodzi z propozycji w raporcie E1-AUDIT. Zatwierdzono kolejność jako plan (patrz niżej) oraz zakres M0-A3, D14 i M0-C. **Wszystkie pakiety M0 są zaakceptowane, więc M0 jest ukończone (decyzja właściciela, 8.12.2026).** **Etap 1 został zamknięty decyzją właściciela 15.12.2026 (patrz „Zamknięcie Etapu 1 (15.12.2026)”).** Errata do v1.3 pozostają nierozstrzygnięte (decyzja właściciela).

## Zamknięcie M0 (8.12.2026)

**Zakres M0 wg raportu E1-AUDIT (§3, pakiety bez schematu) zrealizowany w całości:**

| Pozycja z audytu | Pakiet | Zaakceptowano |
| --- | --- | --- |
| trzy różne wskaźniki „na godzinę”, jedno źródło godzin, etykiety brutto i netto | M0-A1, M0-A2, M0-A3 | 29.11, 30.11, 1.12.2026 |
| duplikat `home.dart` / `shared.dart` | M0-D | 2.12.2026 |
| testy bazy i migracji, fikstury `calc_version` (`calcVersion = 2`) | M0-E | 5.12.2026 |
| nieatomowy restore (D14 = A) | M0-B (restore) | 6.12.2026 |
| `await` i kontrola wyniku zapisu ustawień | M0-B (`await`) | 7.12.2026 |
| nieużywany `payOffset` (kontrolka i licznik) | M0-C | 8.12.2026 |

- **Poza M0 wg audytu:** „Cofnij” już istnieje w aplikacji (errata nr 1 w E1-AUDIT: D15 dotyczy tylko Etapów 2–3), więc pakiet „Cofnij” z roadmapy nie był potrzebny w M0. Naprawa CI (D6) nie jest elementem M0.
- **Czego M0 nie zamyka (jawnie; stan z 8.12.2026):** zamknięcie Etapu 1 (raport E1-AUDIT miał wtedy status „NIE zamknięty”; **zamknięty 15.12.2026**, patrz niżej), errata do v1.3 (5 propozycji w E1-AUDIT §4, nie przyjęte), D1, D9, D13 (w chwili zamknięcia M0 jeszcze nie podjęte; **Accepted 8.12.2026 po zamknięciu M0**, patrz niżej), weryfikacja `allowBackup` (D14-K13, nadal niezweryfikowane), `applicationId` i manifest Androida (E1-AUDIT §6), nieużywany kod PIN (do decyzji), merge PR #1.
- **Statusy w tym dokumencie** opierają się na CI (logi nie były czytane, liczba testów nieznana), na testach na urządzeniu wykonanych przez właściciela (bez listy scenariuszy) i na jawnych ograniczeniach w sekcjach pakietów.

## Plan kolejności M0 (zatwierdzony jako plan 1.12.2026)

1. **M0-A3** (etykiety): zaakceptowane 1.12.2026.
2. **M0-D** (duplikat `TipTile` i pomocników): zaakceptowane 2.12.2026.
3. **M0-E** (testy bazy i migracji, `sqflite_common_ffi`, fikstury `calc_version`): zaimplementowane 2–3.12.2026, **zaakceptowane przez właściciela 5.12.2026** („APK OK”).
4. **M0-B** (restore wg D14 i `await` w setterach): **część restore zaakceptowana 6.12.2026, część `await` w setterach zaakceptowana 7.12.2026** (test APK pozytywny). Pakiet zamknięty.
5. **M0-C** (`payOffset`): **zaakceptowane przez właściciela 8.12.2026** (test APK pozytywny). Pakiet zamknięty, **M0 ukończone**.

**Zatwierdzenie kolejności nie było pozwoleniem na rozpoczęcie wszystkich pakietów.** Start każdego pakietu wymagał osobnej zgody właściciela. Zgoda na start M0-A3 została udzielona 1.12.2026, na M0-D 2.12.2026 („Kontynuuj zgodnie z planem”), na M0-E 2.12.2026 („Zacznij kolejny etap wg planu”), na M0-B (restore) 6.12.2026 („Okay, startuj z M0-B”, odczytane jako zgoda na część restore wg zaakceptowanego D14), na M0-B (`await` w setterach) 7.12.2026 („Start 1” po przedstawieniu zakresu i rekomendacji), a na M0-C 7.12.2026 (zatwierdzenie zakresu po potwierdzeniu, że właściciel używa okresów tygodniowych i dwutygodniowych). **Etap 2 nie jest rozpoczęty i wymaga osobnej zgody.**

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

## Decyzje właściciela z 6.12.2026

- **Zgoda na start M0-B** („Okay, startuj z M0-B”). Odczytana wężej: obejmuje **tylko część restore wg zaakceptowanego D14**. Zakres `await` w dziesięciu setterach ustawień nie był zatwierdzony, więc nie został rozpoczęty (zakres został przedstawiony i zatwierdzony 7.12.2026, patrz niżej).
- **M0-B (część restore): Accepted** we wszystkich trzech statusach (In code, Tests passed, Accepted), po teście APK na urządzeniu („APK przetestowane, działa poprawnie”). Zakres akceptacji bez zmian: restore wg D14. To rozstrzyga D14-K14 (test na urządzeniu).
- Bez osobnej zgody nie rozpoczyna się M0-C ani prac nad `await` w setterach.
- PR #1 pozostaje otwarty i nie jest scalany. Zamrożona baza v1.3 bez zmian.

## Decyzje właściciela z 7.12.2026

- Wolna ręka w wyborze kolejnego etapu wg korzyści dla aplikacji. Rekomendacja asystenta: `await` w setterach przed M0-C. Zgoda na start: „Start 1”.
- **M0-B (część `await` w setterach): Accepted** we wszystkich trzech statusach (In code, Tests passed, Accepted), po teście najnowszego APK na telefonie („wszystko działa poprawnie”). Zakres akceptacji bez zmian: patrz „M0-B `await` w setterach”. **M0-B jest tym samym zaakceptowane w całości.**
- W tym momencie M0-C nie było rozpoczęte i jego zakres się nie zmieniał (późniejsza zgoda z tego samego dnia: patrz niżej).
- **M0-C: zgoda na start i zatwierdzony zakres** (po potwierdzeniu przez właściciela, że będzie korzystał z rozliczeń tygodniowych i dwutygodniowych): kontrolka „Dni po końcu okresu” w Ustawieniach, zakres 0–14, brak ustawienia = -1, obsługa okresów tygodniowych i dwutygodniowych, weryfikacja wykorzystania `Store.daysToPay` na Dashboardzie, testy jednostkowe i przypadki graniczne. **Bez rozszerzania zakresu o inne funkcje i bez zmiany istniejących wzorów rozliczeniowych bez konsultacji.**
- **Poprawka dokumentacji D14:** nieaktualne zdania o `await` w setterach w `RITMO_D14_Safe_Restore.md` zostały poprawione (commit `d397ab5`, tylko dokumentacja).
- PR #1 pozostaje otwarty i nie jest scalany. Zamrożona baza v1.3 bez zmian.

## Decyzje właściciela z 8.12.2026

- **M0-C (`payOffset`): Accepted** we wszystkich trzech statusach (In code, Tests passed, Accepted), po teście najnowszego APK M0-C na telefonie („wszystko działa poprawnie”). Zakres akceptacji bez zmian: patrz „M0-C payOffset”.
- **M0 jest ukończone** (wszystkie pakiety M0 zaakceptowane). Patrz „Zamknięcie M0”.
- **Decyzje architektoniczne (po zamknięciu M0), wszystkie Accepted 8.12.2026** (szczegóły w `RITMO_Decisions_Register.md`):
  - **D1 = A:** identyfikatory stref IANA i pakiet `timezone`; strefy z całego świata, `Europe/Warsaw` tylko jako domyślna konfiguracja dla Polski; wybór kraju i lokalizacji w Ustawieniach z propozycją strefy i możliwością ręcznej zmiany; poprawna obsługa DST, w tym niejednoznacznej godziny jesieni; uwzględnienie przyszłej obsługi formatów daty, czasu, liczb, walut i pierwszego dnia tygodnia; PoC przed implementacją z przedstawieniem wyników.
  - **D13 = A:** jedna aktywna zmiana w całej aplikacji (bez równoległych aktywnych zmian w różnych miejscach pracy).
  - **D9 = A:** odrzucamy identyczny czas rozpoczęcia i zakończenia, dotychczasowa walidacja zostaje.
- **Polecenia z 8.12.2026 (wykonane, tylko dokumentacja i PoC):** rejestr decyzji i podział wymagań międzynarodowych (`RITMO_Decisions_Register.md`), PoC D1 (`RITMO_D1_Timezone_PoC.md`, `napiwnik/test/poc/`), propozycja zamknięcia Etapu 1 (`RITMO_E1_Closure_Proposal.md`), plan weryfikacji Androida (`RITMO_Android_Manifest_Verification_Plan.md`).
- **Ograniczenia z 8.12.2026:** bez rozpoczęcia Etapu 2, bez implementacji produkcyjnej, bez merge PR #1, bez zmiany gałęzi i ustawień repozytorium, bez rozszerzania zakresu. **Start Etapu 2 wymaga osobnej, wyraźnej zgody właściciela.**

## M0-C payOffset: zakres i dowody (7.12.2026, akceptacja 8.12.2026)

**Stan wyjściowy przed zmianą (Z, odczyt kodu):**

- `Store` miał już `payOffset` (-1 = nie ustawiono, 0–14), `setPayOffset`, `nextPay` i `daysToPay`, a `period.dart` funkcję `nextPaydayAfterPeriod` (zwraca najbliższą wypłatę nie wcześniejszą niż dzisiaj, liczoną od końca okresu względem punktu zaczepienia, null dla offsetu poza 0–14). Wzory nie wymagały zmiany.
- **Brakowało:** kontrolki w Ustawieniach (Wypłata pokazywała tylko dzień miesiąca) i użycia tego w Dashboardzie. **Dashboard liczył licznik tylko z dnia miesiąca** (`daysToPayday(today, payDay)` i `nextPayday`), także gdy rozliczenie było tygodniowe lub dwutygodniowe, więc `daysToPay` i `payOffset` nie były nigdzie używane.

**Zakres zmiany (bez zmiany wzorów, formatu kopii, CSV i schematu):**

- **`dashboard.dart`:** licznik bierze `store.daysToPay` i `store.nextPay` (jedno źródło). Okres miesięczny daje ten sam wynik co dotychczas (dzień miesiąca), a tygodniowy i dwutygodniowy działa według `payOffset`. Próg pokazania licznika bez zmiany (7 dni przed wypłatą).
- **`settings.dart`:** sekcja Wypłata zależy od rozliczenia: miesięczne pokazuje dotychczasowy „Dzień wypłaty”, tygodniowe i dwutygodniowe „Dni po końcu okresu” z oknem wpisywania (0–14, puste = brak wypłaty = -1, błąd dla innych wartości), z podglądem najbliższej wypłaty. Zapis przez `setPayOffset` (po M0-B z kontrolą wyniku i komunikatem o błędzie).
- `payDay` i `payOffset` zostają oba zapisane w danych i w kopii zapasowej (JSON v2 bez zmian). Zmiana rozliczenia nie kasuje żadnego z nich.

**Ryzyka i zmiany zachowania (przedstawione przed implementacją):**

1. **Zmiana zachowania dla okresu tygodniowego i dwutygodniowego:** dotychczas licznik na Dashboardzie działał z dnia miesiąca `payDay`, także przy takim rozliczeniu. Po zmianie dla tych okresów `payDay` jest ignorowany, a licznik pokazuje się tylko po ustawieniu `payOffset`. Osoba, która miała ustawiony dzień miesiąca i okres tygodniowy, przestaje widzieć licznik do czasu ustawienia dni po końcu okresu. To zgodne z komentarzem w `Store` (`payDay` dotyczy okresu miesięcznego).
2. **Punkt zaczepienia okresu (`periodAnchor`) wpływa na wypłatę:** zmiana „Początek okresu” przesuwa też datę wypłaty (w okresie dwutygodniowym o całe tygodnie).
3. **Okno 7 dni:** przy `payOffset` do 14 i okresie dwutygodniowym wypłata może być dalej niż 7 dni od okresu, a licznik i tak pokazuje się dopiero tydzień przed wypłatą.
4. Wypłata za poprzedni okres może wypaść dzisiaj lub jutro mimo trwającego nowego okresu. Funkcja liczy to poprawnie (testy), ale może zaskoczyć przy dużym offsecie.

**Commity na `m0-a1`:** `d15208d` (`dashboard.dart`), `91a456d` (`settings.dart`, `payoffset_test.dart`, `payoffset_screens_test.dart`), `347b32b` (poprawka testów ekranów), a także `d397ab5` (poprawka D14), `80b75ac` (dokumentacja: M0-C w kodzie) i `3b3b9af` (akceptacja).

**Testy:**

- `payoffset_test` (czysta logika): okres tygodniowy (offset 0, w ostatnim dniu okresu, dzień po końcu, offset 3 z wypłatą za poprzedni okres dzisiaj i dzień później, offset 14, data przed punktem zaczepienia, Nowy Rok, godzina w dacie), dwutygodniowy (offset 0, 5, 14, granica okresów), brak ustawienia i zakres (-1, -2, 15 dają null, 0 i 14 dozwolone), pętla po wszystkich dniach i offsetach (wynik nigdy przed dzisiejszym dniem i nie dalej niż offset plus długość okresu), `Store.nextPay` i `Store.daysToPay` (miesięczny ignoruje `payOffset`, tygodniowy i dwutygodniowy ignorują `payDay`, -1 daje null).
- `payoffset_screens_test` (widżety): Ustawienia (miesięczny pokazuje Dzień wypłaty, tygodniowy i dwutygodniowy Dni po końcu okresu z domyślnym „Nie ustawiono”, zapis 3, 0 i puste = -1, odrzucenie 15, -1, „abc” i „2,5” z zachowaniem okna) oraz Dashboard (licznik dla tygodniowego, dwutygodniowego zależnie od dnia, brak licznika przy -1 mimo ustawionego `payDay`, miesięczny działa jak dotychczas). Testy widżetów liczone od dzisiejszej daty.
- **CI dla `347b32b`:** `checks` [`47881437907`](https://github.com/arekgrabka90/RITMO/actions/runs/47881437907/job/146846932913) i [`47881425407`](https://github.com/arekgrabka90/RITMO/actions/runs/47881425407/job/146846889456) oraz `build` (analiza, testy, APK) [`47881425076`](https://github.com/arekgrabka90/RITMO/actions/runs/47881425076/job/146846889410), wszystkie `success`. Logi nie były czytane, więc liczba testów i ostrzeżeń analizy jest nieznana. **Pierwsze CI po `91a456d` nie jest tu opisane:** w tym przebiegu błędne były dwie moje asercje w teście ekranów, które poprawiłem w `347b32b` przed sprawdzeniem wyniku CI (znalezione przez przegląd, nie przez czerwone CI). Kod i testy były pisane bez uruchamiania kompilatora lokalnie.
- **Test na urządzeniu:** najnowsze APK M0-C z CI zainstalowane i sprawdzone przez właściciela, potwierdzenie 8.12.2026: wszystko działa poprawnie. Szczegółów sprawdzonych scenariuszy właściciel nie podał.

**Ograniczenia (nie przedstawiać jako przetestowanych):**

- Testy widżetów zależą od dzisiejszej daty, a test licznika dla okresu dwutygodniowego ma dwie ścieżki zależnie od dnia tygodnia. Nie ma testu z zamrożonym zegarem (aplikacja nie ma wstrzykiwanego zegara).
- Punkt zaczepienia nie jest walidowany względem dnia tygodnia (to obecne zachowanie).
- Poza zakresem (bez zmian): `Tip`, wzory rozliczeniowe, CSV, JSON v2, schemat, `setTipsPerHourMode`, kod PIN.

## M0-B `await` w setterach: zakres i dowody (7.12.2026, akceptacja 7.12.2026)

**Zakres (bez zmiany formatu kopii, CSV, schematu i wzorów):**

- **Jedenaście setterów `Store`**, które zapisywały do SharedPreferences bez sprawdzenia wyniku: `setGoal`, `setThemeMode`, `setWeekStartDay`, `setPeriodType`, `setPeriodAnchor`, `setPayDay`, `setPayOffset`, `setTemplates`, `setLastRange`, `markBackupDone`, `markOnboarded`. Audyt E1 mówi o dziesięciu i nie wymienia ich z nazwy, więc objęto wszystkie, które zapisywały bez sprawdzenia wyniku.
- **Nowe zachowanie:** zapis jest oczekiwany (`await`) i sprawdzany, setter zwraca `Future<bool>` (`true` = zapisano), a **stan w pamięci zmienia się dopiero po udanym zapisie**. Setter **nie rzuca wyjątku** (błąd albo wyjątek pamięci to `false`), więc wywołania ignorujące wynik działają jak dotychczas. Wartości spoza zakresu (`setWeekStartDay`, `setPayDay`, `setPayOffset`, niepoprawny `setLastRange`) dają `false`.
- **`setTemplates`:** lista zmienia się od razu (wymaga tego `Dismissible`), a po nieudanym zapisie wraca do poprzedniej.
- **Dlaczego bez wyjątków (Z, odczyt kodu):** `setLastRange` jest wołane w tym samym `try` co zapis zmiany (formularz zmiany i planowanie zbiorcze). Wyjątek z podpowiedzi godzin pokazałby „nie udało się zapisać zmiany” mimo zapisanej zmiany, a ponowny zapis zrobiłby duplikaty. `markBackupDone` jest wołane po udostępnieniu kopii (komunikat „Nie udało się” byłby mylacy).
- **Ekran Ustawienia:** komunikat „Nie udało się zapisać ustawienia. Spróbuj ponownie.”, gdy zapis zawiedzie (motyw, rozliczenie, początek okresu, cel, pierwszy dzień tygodnia, dzień wypłaty).
- **Szew testowy:** `Store.prefsProvider` (domyślnie `SharedPreferences.getInstance`), używany tylko przy zapisie ustawień i podmieniany w testach.
- **Poza zakresem (bez zmian):** `setTipsPerHourMode` (już oczekiwane, zaakceptowane w M0-A2) i kod PIN (nieużywany, już oczekiwany). Format kopii, CSV, schemat, wzory i `Store.load()` bez zmian.

**Commity na `m0-a1`:** `26dd992` (`store.dart`, `settings_save_test.dart`), `835eee8` (`settings.dart`), a także `25a870a` (akceptacja w dokumentacji).

**Testy:**

- `settings_save_test` (nowy): udany zapis (stan i wartości w SharedPreferences), `false` i brak zmiany stanu przy błędzie dla wszystkich setterów poza `setTemplates`, wyjątek przy dostępie do pamięci, brak powiadomień przy błędzie, wartości spoza zakresu, `setTemplates` zwraca `false` i wysyła dwa powiadomienia (zmiana i cofnięcie).
- **CI dla `835eee8`:** `checks` [`47795048145`](https://github.com/arekgrabka90/RITMO/actions/runs/47795048145/job/146546577308) i [`47795035065`](https://github.com/arekgrabka90/RITMO/actions/runs/47795035065) oraz `build` (analiza, testy, APK) [`47795035070`](https://github.com/arekgrabka90/RITMO/actions/runs/47795035070/job/146546532054), wszystkie `success`. Logi nie były czytane, więc liczba testów i ostrzeżeń analizy jest nieznana. Kod i testy były pisane bez uruchamiania kompilatora lokalnie, a pierwszy przebieg CI był zielony.
- **Test na urządzeniu:** najnowsze APK z CI zainstalowane i sprawdzone przez właściciela, potwierdzenie 7.12.2026: wszystko działa poprawnie. Szczegółów sprawdzonych scenariuszy właściciel nie podał.

**Ograniczenia (nie przedstawiać jako przetestowanych):**

- Komunikat o błędzie zapisu na ekranie Ustawienia nie ma testu widżetu, to tylko kod i test ręczny. Nieudanego zapisu SharedPreferences nie da się wywołać na zwykłym telefonie, więc ścieżka błędu jest sprawdzona tylko testami z atrapą (`settings_save_test`).
- Test cofania `setTemplates` używa pustej listy (konstruktor `ShiftTemplate` nie był czytany), więc cofnięcie niepustej listy nie jest sprawdzone.
- Ekrany Dashboard, Grafik, Statystyki i pozostałe nie były czytane pod kątem wywołań zmienionych setterów w M0-B. Kod się kompiluje i działa jak dotychczas, ale jeśli któryś z nich woła te settery, nie pokazuje komunikatu o błędzie zapisu. (Dashboard przeczytany w M0-C: nie woła setterów ustawień.)
- `setTemplates` nie ma wywołania w ekranach, które czytałem (Ustawienia, formularz zmiany, planowanie zbiorcze), więc nie wiadomo, gdzie jest używane (Niezweryfikowane).

## M0-B restore: zakres i dowody (6.12.2026, akceptacja 6.12.2026)

**Zakres (wg D14, bez zmiany formatu kopii, schematu, CSV i JSON v2):**

- **`lib/restore.dart` (nowy):** trzy minimalne porty (baza, ustawienia, pliki) z implementacjami produkcyjnymi (`AppDb`, `SharedPreferences`, katalog dokumentów aplikacji), orkiestracja `RestoreService` z krokami 1–8 z D14, wycofaniem i odzyskiwaniem przy starcie. Bez nowych zależności (`crypto` i `path_provider` już były).
- **`Store.restore`:** woła orkiestrację, potem `load()`. Zmienione tylko to (plus import).
- **`main.dart`:** znacznik `restore_in_progress` jest sprawdzany **przed** `Store.load()` i otwarciem bazy (`buildRootApp`). Gdy jest, pokazuje się ekran odzyskiwania zamiast aplikacji. Ponowienie z ekranu błędu startu idzie tą samą ścieżką.
- **`screens/recovery.dart` (nowy):** ekran z opcjami Dokończ i Wycofaj (bez „Odłóż”), przy jednej dostępnej opcji tylko ona i powód niedostępności drugiej, a w stanie awaryjnym sam komunikat bez akcji. Bez okien potwierdzenia.

**Szczegóły implementacji (Propozycja, przyjęte razem z akceptacją pakietu):**

- Wartość znacznika to JSON: id operacji i skróty SHA-256 trzech plików (potrzebne, by wykryć plik niezgodny). Specyfikacja mówi „= <id>”, to jest rozszerzenie.
- `pre-restore-<id>.json` to zwykły plik v2 z danymi i celem, **bez** sekcji ustawień. Ustawienia sprzed operacji są w `pre-restore-settings-<id>.json` (wartość albo „brak klucza” dla każdego z siedmiu kluczy: `goal`, `week_start`, `period_type`, `period_anchor`, `pay_day`, `pay_offset`, `templates`, nawet jeśli kopia ich nie zapisuje).
- Błąd w kroku 5 (ustawienia) wycofuje tylko ustawienia. Błąd w kroku 6 lub 7 odtwarza też bazę z `pre-restore` (zastępcza transakcja i weryfikacja), nawet gdy transakcja SQLite sama się wycofała.
- Przed jakimkolwiek zapisem wycofanie wczytuje i sprawdza wszystkie wymagane pliki (skrót, parsowanie).
- Gdy obecnych danych nie da się bezpiecznie wyeksportować (plik `pre-restore` nie przechodzi walidacji kopii albo odcisk się różni), restore jest przerywany bez zmian.
- Po błędzie z `recoveryNeeded` (nieudane wycofanie) aplikacja działa dalej do restartu, a komunikat mówi, że po ponownym uruchomieniu pojawi się ekran odzyskiwania.
- Treść komunikatu stanu awaryjnego to propozycja z D14. **Osobnego potwierdzenia treści komunikatu właściciel nie przekazał** (akceptacja pakietu obejmuje aplikację w obecnym kształcie, w tym ten komunikat).

**Commity na `m0-a1`:** `6681d38` (restore.dart, ekran odzyskiwania, main.dart), `6ae3d95` (Store, atrapy do testów), `ed61850` (testy restore i ekranu), `f770c15` (testy Store z plikami w pamięci, poprawka symulacji zabicia procesu w atrapach, reset znacznika zajętości ekranu), a także dokumentacja `bf6d359` i `1c30bbd` (akceptacja).

**Testy:**

- `restore_test` (atrapy portów, błąd wstrzykiwany w każdym kroku, zabicie procesu po każdej operacji dla Dokończ i Wycofaj, ponowione przerwanie w trakcie Dokończ i Wycofaj, stan awaryjny, częściowa dostępność), `recovery_screen_test` (widget), `store_db_test` (restore na prawdziwej bazie w pamięci z plikami w pamięci). Wspólne atrapy w `test/restore_fakes.dart`.
- **CI dla `f770c15`:** `checks` [`47641191742`](https://github.com/arekgrabka90/RITMO/actions/runs/47641191742/job/146055741582) i [`47641187847`](https://github.com/arekgrabka90/RITMO/actions/runs/47641187847/job/146055729084) oraz `build` (analiza, testy, APK) [`47641187830`](https://github.com/arekgrabka90/RITMO/actions/runs/47641187830/job/146055729123), wszystkie `success`. Logi nie były czytane, więc liczba testów i ostrzeżeń analizy jest nieznana. Kod i testy były pisane bez uruchamiania kompilatora lokalnie, a pierwszy przebieg CI był zielony.
- **Test na urządzeniu:** APK z CI zainstalowany i sprawdzony przez właściciela, potwierdzenie 6.12.2026: działa poprawnie. Szczegółów sprawdzonych scenariuszy właściciel nie podał.

**Kryteria D14 (stan):**

1. **K1–K5, K7–K11:** pokryte testami z atrapami (CI zielone). K4 i K5 przez atrapę bazy, nie przez prawdziwą transakcję SQLite.
2. **K6:** pokryte testem (nieudane wycofanie, znacznik i pliki zostają, błąd z `recoveryNeeded`).
3. **K12:** pokryte testem widgetu (dwie opcje, brak „Odłóż”, brak przycisków w stanie awaryjnym).
4. **K13:** prywatność udokumentowana w D14. **`allowBackup` nadal niezweryfikowane** (oznaczone jako niezweryfikowane, zgodnie z kryterium), bo `android/` powstaje w CI i manifest nie został sprawdzony.
5. **K14:** zielone `checks` i `build` oraz pozytywny test APK właściciela (6.12.2026). Ekranu odzyskiwania nie da się wywołać na urządzeniu bez przerwania procesu w trakcie restore, więc ten ekran jest sprawdzony tylko testami widgetu (nie ma dowodu, że właściciel go widział).
6. **K15–K17:** pokryte testami z atrapami (brak jakichkolwiek zapisów w stanie awaryjnym, jedna opcja dostępna). K16: komunikat mówi, że stan danych jest nieznany.

**Ograniczenia (nie przedstawiać jako przetestowanych):**

- Implementacje produkcyjne portów plików (`DocumentsRestoreFiles`) i prefs (`SharedPrefsRestorePrefs`) nie mają automatycznych testów na urządzeniu. Prefs jest pośrednio użyty w `store_db_test`, pliki tam są atrapą. Test ręczny właściciela jest ogólny.
- Ekran odzyskiwania i zmiana startu w `main.dart` (`buildRootApp`) nie były sprawdzone na urządzeniu w scenariuszu przerwanego restore.
- Zdublowane połączenie dwóch zmian z tym samym wpisem (obecnie niemożliwe z poziomu aplikacji) zostaje po wycofaniu tylko przy pierwszej zmianie, bo `parseBackup` usuwa drugie połączenie. Liczby wierszy i sumy się zgadzają.
- Odcisk weryfikacji to liczby wierszy i sumy gotówki, karty, odliczeń i godzin, a nie porównanie każdego pola.
- Pliki robocze są niezaszyfrowane i zostają na telefonie po udanym restore (retencja ostatniej operacji).
- W aplikacji nie ma wyjścia ze stanu awaryjnego (zaakceptowana konsekwencja D14).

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
- **Testy Store na prawdziwej bazie w pamięci (`store_db_test`):** `load`, miejsca pracy, wpisy, `addTipForShift` (transakcja i `StateError` przy drugim wpisie), usuwanie zmiany, wpisu i miejsca, `applyBulk` i `revertBulk`, kopia zapasowa i restore (przywrócenie z zachowaniem identyfikatorów, zastąpienie danych, uszkodzony plik bez zmian danych). Przy M0-E to był opis OBECNEGO zachowania, w tym nieatomowego restore (siatka bezpieczeństwa przed M0-B). **Od M0-B testy restore w tym pliku idą przez orkiestrację D14.**
- **CI:** w obu workflow krok instalacji `libsqlite3-dev` (testy bazy potrzebują biblioteki SQLite).

**Commity na `m0-a1`:** `8b1a740` (infrastruktura, `calc_version`, fikstury, CI), `6174220` (testy migracji), `861109d` (testy Store), `f187291` (poprawka jednego testu), `d771b50` i `968d716` (dokumentacja), `58398a9` (`calcVersion = 2` i fikstury wersji 1 i 2), a także tymczasowa diagnostyka CI `8a133a3` usunięta w `63ffae1`. Późniejsze: `7d80a4a` (tylko komentarz w `calc_version.dart`), `8377163` i `00963d5` (dokumentacja).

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
7. **E-K7:** `calcVersion = 2`, reguła §5a bez zmiany. Spełnione w kodzie.
8. **E-K8:** sprawdzenie APK na urządzeniu i decyzja właściciela (szew w `db.dart` dotyczy otwarcia bazy w aplikacji). **Spełnione: „APK OK”, właściciel, 5.12.2026.**

**Ograniczenia i uwagi:**

- DDL wersji 1–3 bazy jest odtworzony z kroków `onUpgrade`, bo oryginalnych instalacji nie mamy. Testy nie są dowodem na prawdziwe stare bazy z telefonów.
- Testy działają na SQLite z systemu komputera (biblioteka z CI), nie na SQLite z Androida.
- Testy opisują obecne zachowanie, w tym: `revertBulk` wstawiający zmianę pod nowym `id`, brak `UNIQUE` na `shifts.tip_id`. (Nieatomowy restore był opisany do M0-B.)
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
- **C2:** wpis połączony ze zmianą jeszcze niezacztą nie wchodzi do licznika.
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
- **DST:** CI działa w UTC, a `elapsedMin` w trakcie zmiany liczy z różnicy `DateTime` (czas rzeczywisty), więc zachowanie w noc zmiany czasu nie jest testowane. M0 go nie zmienia. (PoC D1 pokazuje, jak taki test można zrobić z wymuszoną strefą, patrz niżej.)
- **Karta „Dziś”:** zmiana pokazywana jest 4 godziny po końcu, więc jej tekstu nie da się stabilnie przetestować względem zegara. Wynik zmiany jest pokryty testami czystych funkcji, a sama karta tylko kodem i testem ręcznym. Gałąź zmiany w toku z wpisem nie ma testu widżetu. Dotyczy to też oznaczenia procentu utargu („brutto”) na tej karcie w A3.
- **A3, tylko kod i test ręczny (bez testu widżetu):** pasek celu („Cel netto”), tytuł „Napiwki według miejsca (netto)” i etykiety kwot netto w Statystykach (pokryte automatycznie tylko jako stałe w `labels_test`).
- `flutter analyze` uruchamia się z `--no-fatal-infos --no-fatal-warnings`: błędy blokują, ostrzeżenia nie.

## Różnice względem planu M0-A z roadmapy

- **Etykiety brutto i netto:** niezrealizowane dosłownie w M0-A1 i M0-A2, naprawione w M0-A3 (Accepted 1.12.2026).
- Pliki objęte zmianą wykraczają poza listę z roadmapy (`stats.dart`, `overview.dart`, testy): doszły `store.dart`, `settings.dart`, `dashboard.dart`, `period_details.dart`, `schedule.dart`, `theme.dart` (poprawka właściciela), `hourly.dart`, `hourly_view.dart`, a w A3 `labels.dart`, `home.dart`, `shared.dart`, `entry_form.dart`. W M0-D usunięto `home.dart`, w M0-E zmieniono `db.dart` (szew testowy) i dodano `calc_version.dart`, w M0-B (restore) dodano `restore.dart` i `screens/recovery.dart` oraz zmieniono `store.dart` (`restore`) i `main.dart`, w M0-B (`await` w setterach) zmieniono `store.dart` (settery, `prefsProvider`) i `settings.dart` (komunikat o błędzie zapisu), a w M0-C `dashboard.dart` (licznik wypłaty ze Store) i `settings.dart` (kontrolka „Dni po końcu okresu”).

## Po M0: PoC D1 i dokumentacja (8–9.12.2026, bez zmian produkcyjnych)

- **PoC D1:** `napiwnik/test/poc/d1_timezone_poc_test.dart` i pakiet `timezone` w `dev_dependencies` w `napiwnik/pubspec.yaml`. **Nic w `lib/` nie zostało zmienione.** Wyniki i granice: `RITMO_D1_Timezone_PoC.md`. CI zielone dla `6c67db5` (`checks`, `build` i tymczasowe zadania diagnostyczne, usunięte w `0adc868`). Pierwsze przebiegi PoC były czerwone (moje błędy w teście), opisane w dokumencie PoC.
- **Nowe dokumenty:** `RITMO_Decisions_Register.md` (D1, D9, D13 Accepted, D20–D27 Propozycja), `RITMO_D1_Timezone_PoC.md`, `RITMO_E1_Closure_Proposal.md`, `RITMO_Android_Manifest_Verification_Plan.md`.
- **Baza v1.3 nie była edytowana** (zasada zamrożenia). Rejestr decyzji i propozycja erraty zastępują edycję Product Specification do czasu decyzji właściciela.

## Zamknięcie Etapu 1 (15.12.2026)

**Decyzja właściciela:** O4 Accepted, 15.12.2026. **Etap 1: Accepted**, z udokumentowanymi ograniczeniami i otwartymi pozycjami. M0 pozostaje w całości Accepted i nie jest ponownie otwierane. Etap 2 nie jest rozpoczęty i wymaga osobnej, wyraźnej zgody. PR #1 nie jest scalony. Pełny zapis i lista otwartych pozycji: `RITMO_E1_Audit_Report.md` (§5, §7, §8) i `RITMO_Decisions_Register.md`.

**Dowody i warunki:**

1. Obszary blokujące zweryfikowane: godziny, parsowanie i termin wypłaty (M0-A, M0-C, testy) oraz `shift_actions.dart` (O2 zaakceptowane jako spełnione 15.12.2026; analiza statyczna, plik identyczny z wersją z `f39ac37`).
2. Żadna decyzja D1–D15 nie była wymagana przez Etap 1. Accepted są D1, D9, D13 i D14 (od 15.12.2026 także D19 w zakresie opisanym w rejestrze). **D15 pozostaje Recommended**, mimo że kod realizuje wariant A.
3. Formalna akceptacja właściciela (O4) wykonana.

**Dodatkowe odczyty tylko do odczytu (15.12.2026):** `bulk_plan.dart`, `planning.dart`, `buckets.dart`, `percent.dart`, `theme.dart`, `tool/make_icon.py`, `schedule.dart`, `entry_form.dart`, `shift_form.dart` i `db.dart`. Bez niezgodności blokujących zamknięcie Etapu 1.

**Ustalenia zapisane jako wymagania i ryzyka (bez implementacji):**

- **E2-W1 (wariant B):** w Etapie 2 ekran zmiany z podsumowaniem (§1.7). Dziś dotknięcie zmiany otwiera formularz, co jest częściową niezgodnością z §1.7.
- **E2-W2:** cofanie usunięcia zmiany zachowuje identyfikator oraz wszystkie obecne i przyszłe pola, w tym przerwy i czas rzeczywisty.
- **R-ZASTĄP:** „Zastąp” w planowaniu zbiorczym usuwa zmiany ze wszystkich miejsc pracy. Kierunek poprawki: wariant C. Pakiet naprawczy przed Etapem 2: `RITMO_Zastap_Fix_Proposal.md`. Nie zaimplementowany.

**Commity dokumentacji Etapu 1 (15.12.2026):** `3291b46`, `c1a1ad9`, `148aadd`. `checks` dla `148aadd`: `success` (uruchomienie 49512777635, bez zmian w kodzie).

## Decyzje właściciela z 15.12.2026 i korekta z 17.12.2026 (integracja gałęzi i identyfikacja aplikacji)

- **Model integracji (zatwierdzony):** strategia A: `m0-a1` → `ritmo-develop` → `main`, z merge commitami. PR #1 jest kontynuowany. `main` jest aktualizowany osobnym PR. `m0-a1` jest obecnym źródłem prawdy, `ritmo-develop` główną gałęzią rozwojową, `main` stabilną gałęzią zaakceptowanych wersji. Kolejność faz D → C → A → S → I → P → M → X, każda zatwierdzana osobno. Plan: `RITMO_Integration_Plan.md`.
- **D19:** właściciel nie chce zachować ośmiu istniejących wersji językowych README (dotyczą poprzedniej wersji RITMO). Nie są przenoszone do nowej struktury. Ich tekst zostaje w historii Git (`d58918c`). W przyszłości powstanie nowa dokumentacja i tłumaczenia dla aktualnej aplikacji.
- **CI i Android (kierunek zatwierdzony, wykonanie osobno):** workflow dla właściwych gałęzi i PR, testy rzeczywiście wymagane (bez `continue-on-error`), APK w odpowiednich sytuacjach, poprawne podpisywanie, weryfikacja certyfikatu i możliwości aktualizacji. Metoda weryfikacji Androida: B (przez workflow). Brak sekretów podpisu ma kończyć build błędem (bez cichego klucza debug). Analiza z ostrzeżeniami pozostaje nieblokująca na czas integracji. D6 (przypięcie Fluttera): nie przypinać, najpierw przedstawić wykrytą wersję i rekomendację.
- **Identyfikacja aplikacji (Application ID nierozstrzygnięty):** 15.12.2026 właściciel zatwierdził nazwę widoczną w Androidzie „RITMO” i zaproponował `com.ritmo.app`; **17.12.2026 `com.ritmo.app` został wycofany** jako docelowy identyfikator, bo jest już używany w Google Play przez inną aplikację (ustalenie asystenta, Z). **Nowy identyfikator nie jest zatwierdzony ani wprowadzony.** Preferowany kierunek właściciela (nie zatwierdzony bezwarunkowo): opcja A, czyli zachowanie dotychczasowego Application ID i zmiana nazwy wyświetlanej na „RITMO”; w Fazie A trzeba najpierw potwierdzić rzeczywisty `applicationId` dotychczasowego APK i zgodność certyfikatu podpisu. Jeśli identyfikator lub podpis nie będą zgodne, wracamy do opcji B (nowy identyfikator) i planujemy migrację JSON (plan: `RITMO_Integration_Plan.md`, §4). Nic nie zmieniono w kodzie ani w CI.
- **Dokumentacja v1.3:** zamrożona, ale **czeka na formalne zatwierdzenie właściciela** (zamrożenie nie jest równoznaczne z akceptacją).
- **Ograniczenia:** bez merge, pushów poza zatwierdzonym zakresem dokumentacji, zmian CI i ustawień repozytorium, bez usuwania gałęzi, bez R-ZASTĄP i Etapu 2, bez zmiany D27 i innych decyzji Open.

## Decyzje właściciela z 19–22.12.2026 (CI, Android, Application ID, kopie zapasowe)

- **Faza C: Accepted (19.12.2026).** PR #3 (commit `a413cfe`) scalony do `m0-a1` merge commitem `7f6c895`. Weryfikacja V1, V2, V3 i V3b zaliczona, z ograniczeniami opisanymi w `RITMO_Phase_A_Android_Report.md`.
- **Nowy klucz podpisu (20.12.2026):** właściciel zrezygnował z kontynuacji dotychczasowego klucza. Nowy keystore wygenerował lokalnie właściciel; SHA-256 certyfikatu `16:A7:95:D7:5B:B6:BC:99:D4:2B:F4:5F:8C:B5:0A:4B:E7:0A:D2:1E:85:22:66:D5:7D:22:6A:8E:4E:ED:52:45` to pierwszy produkcyjny certyfikat RITMO. Podpisywanie wymaga ręcznego zatwierdzenia przez właściciela w środowisku `release-signing` (dozwolona tylko gałąź `ci/android-verify`). Stare sekrety `NAPIWNIK_*` nie zostały usunięte.
- **A1: Accepted (20.12.2026)**, commit `081e862`, run #50. **A2: Accepted (22.12.2026)**, commity `711107f` (run #51: błąd Android Lint dla `path="./"`) i `dafb082`, run #52: 6 z 6 jobów success, podpis i certyfikat zgodne.
- **D7 (Application ID): `app.ritmo.mobile`, zatwierdzony 20.12.2026** (odstępstwo od rekomendacji D7-A; baza v1.3 bez zmian). Nowa, osobna aplikacja. Test na urządzeniu (22.12.2026): instalacja jako osobna aplikacja działa; **aktualizacja w miejscu nie była testowana**. Dostępność w Google Play i rejestracja nazwy pakietu nie zostały sprawdzone.
- **D27: Accepted (20.12.2026):** `allowBackup="false"`, `dataExtractionRules` (Android 12+), `fullBackupContent` (Android 6–11), dziewięć jawnych domen, `path="."`; jedyny oficjalny backup to ręczny eksport i import JSON; ryzyko szczątkowe: brak sekcji `cross-platform-transfer`.
- **Stan wdrożenia:** zmiany A1 i A2 istnieją tylko na niescalonej gałęzi `ci/android-verify`; workflow na `m0-a1` bez zmian (stary identyfikator, stare sekrety). PR #1 nie jest scalony, A2b i Etap 2 nie są rozpoczęte. Szczegóły: `RITMO_Phase_A_Android_Report.md`.
- **Aktualizacja 29.12.2026:** A2 jest na `m0-a1` (`193da53`, run #53), Faza A: Accepted. Punkt wyżej opisuje stan z 22.12.2026.

## Następny etap wg roadmapy

Kolejność: Etap 1 (audyt, **Accepted 15.12.2026**) → **M0 (ukończone 8.12.2026)** → przeniesienie pakietu A2 na `m0-a1` (**wykonane 29.12.2026**) → integracja PR #1 (plan: `RITMO_Integration_Plan.md`) → pakiet naprawczy „Zastąp” (propozycja, przed Etapem 2) → Etap 2 (czas) → M1b → Etap 3 (rozliczenie) → test terenowy.

**Przed startem Etapu 2 (wg „Etapy 1–3”, Product Specification §11 i decyzji z 8.12.2026 i 15.12.2026):**

1. **D1, D9, D13: Accepted (8.12.2026).** Wymaganie z „Etapy 1–3” spełnione. (Niespójność dokumentacji co do D9: „Etapy 1–3” wymieniają D9 w zależnościach Etapu 2, a tabela w Product Specification §11 oznacza D9 jako nieblokuącą; po decyzji bez znaczenia.)
2. **PoC D1:** wykonany (`RITMO_D1_Timezone_PoC.md`), czeka na ocenę właściciela.
3. **Etap 1 zamknięty: Accepted (15.12.2026)**, z otwartymi pozycjami w `RITMO_E1_Audit_Report.md` §7. Spełnione.
4. **Decyzje powiązane z D1 (Propozycja, Open):** co najmniej D25 (strefa odniesienia i dane sprzed D1) i D26 (godzina niejednoznaczna i nieistniejąca) przed implementacją stref; D20–D24 mogą być osobnymi pakietami.
5. **Pakiet naprawczy „Zastąp” (R-ZASTĄP):** wskazany przez właściciela do wykonania przed Etapem 2 (kierunek: wariant C). Propozycja: `RITMO_Zastap_Fix_Proposal.md`, bez zgody na start.
6. **Osobna, wyraźna zgoda właściciela na start Etapu 2.**
7. **Przeniesienie zatwierdzonego pakietu A2 na `m0-a1`: wykonane 29.12.2026** (`193da53`, run #53; `RITMO_Integration_Plan.md`, §3, Faza I).

**Nie blokują Etapu 2:** D2, D10, D11, D12 (przed Etapem 3), D3, D5 (M2), D4 (M3), D6, D8, D15 (Recommended; decyzja najpóźniej przed projektowaniem usuwania i anulowania w Etapie 2), D16, D17, D18 oraz zamknięte D7 (Application ID, 20.12.2026), D14 i D19. D14 jest Accepted wg właściciela (30.11.2026), choć zamrożona baza v1.3 nadal pokazuje go jako Recommended (zasada: nie edytujemy bazy).

**Zapis historyczny sprzed integracji PR #1:** w sekwencji oczekiwały wówczas osobnych decyzji właściciela: tag (Faza S) i merge PR #1 do `ritmo-develop` (zatwierdzony model integracji, każda faza osobno). Poza sekwencją: rejestracja nazwy pakietu `app.ritmo.mobile`, etykieta „RITMO” i ikona (weryfikacja `allowBackup`, `applicationId` i manifestu oraz decyzje D27 i Application ID rozstrzygnięte 20.12.2026, patrz „Decyzje właściciela z 19–22.12.2026”), zakres D6 (naprawa CI), kod PIN. Etap 2 nie startuje bez osobnej zgody.

## Stan po integracji PR #1 (1.01.2027)

- PR #1 został scalony do `ritmo-develop` merge commitem.
- Aktualny HEAD po integracji: `3f32d6b611b0e2da1fac3f21fe895f9d3a9f8511`.
- Gałąź źródłowa `m0-a1` została zachowana.
- Tag `pre-integration-e1-2026-12-15` pozostaje punktem zabezpieczającym.
- Kontrole CI po integracji zakończyły się powodzeniem.
- Build APK po integracji: run #55, `versionCode=55`.
- Etap 2 pozostaje nierozpoczęty. Nie udzielono zgody na jego implementację.
- A2b, import JSON do nowej aplikacji i test zachowania kopii systemowych na urządzeniu pozostają niezweryfikowane.
- Nie zmieniono zamrożonej bazy v1.3.

## Doprecyzowanie statusu Fazy I po integracji

- Integracja PR #1 do `ritmo-develop` została wykonana.
- Build po integracji #55 zakończył się powodzeniem.
- Zielone kontrole CI potwierdzają powodzenie opisanego procesu build i testów.
- Wykonanie integracji i powodzenie CI nie zastępują formalnej decyzji właściciela o odbiorze Fazy I.
- Formalny status odbioru Fazy I wymaga osobnego potwierdzenia właściciela.
- Nie oznacza to rozpoczęcia Etapu 2 ani zgody na A2b.
