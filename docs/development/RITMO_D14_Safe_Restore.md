# RITMO D14: bezpieczne przywracanie kopii

*Decyzja i specyfikacja pakietu · **D14 = A: Accepted** (właściciel, 30.11.2026) · uzupełnienie o stan awaryjny: 1.12.2026 · **implementacja (M0-B, część restore): Accepted, właściciel, 6.12.2026, po teście APK** · gałąź `m0-a1`*

Dokument roboczy, nie zmienia zamrożonej bazy v1.3. Product Specification §11 w bazie nadal pokazuje D14 jako Recommended. **Ten dokument rejestruje akceptację** na czas rozwoju i nie edytuje bazy. Oznaczenia: **Z** = zweryfikowane w kodzie, **Spec** = zapis z zamrożonej dokumentacji (Architecture §6a, Product Specification §9 i §11), **Warunek** = warunek właściciela, **Propozycja** = propozycja techniczna.

## Status implementacji (6.12.2026)

- **M0-B, część restore wg D14: Accepted** (In code, Tests passed, Accepted), właściciel, 6.12.2026, po teście APK na urządzeniu („działa poprawnie”). Zakres akceptacji: restore wg tego dokumentu. Druga część M0-B, `await` w setterach ustawień, jest osobnym zakresem, niezależnym od tej specyfikacji: została zaakceptowana 7.12.2026 i jest opisana w `RITMO_M0_Status.md` (ten dokument jej nie zmienia).
- **Kod:** `lib/restore.dart` (porty, orkiestracja, odzyskiwanie), `lib/screens/recovery.dart`, `lib/main.dart` (sprawdzenie znacznika przed `Store.load()`), `Store.restore`. Commity `6681d38`, `6ae3d95`, `ed61850`, `f770c15`. Szczegóły i dowody w `RITMO_M0_Status.md`.
- **Testy:** `restore_test` (atrapy, błąd w każdym kroku, zabicie procesu po każdej operacji), `recovery_screen_test`, `store_db_test`. GitHub Actions dla `f770c15`: `checks` i `build` `success`.
- **Kryteria:** K1–K12 i K15–K17 pokryte testami z atrapami (K4 i K5 przez atrapę bazy); K14 spełnione (CI zielone i pozytywny test APK właściciela); **K13: prywatność udokumentowana, a `allowBackup` nadal niezweryfikowane** (kryterium dopuszcza oznaczenie jako niezweryfikowane).
- **Czego nie sprawdzono na urządzeniu:** ekran odzyskiwania i stan awaryjny (wymagają przerwania procesu w trakcie restore) są pokryte tylko testami widgetu i atrap. Właściciel nie podał listy sprawdzonych scenariuszy.
- **Odstępstwa od procedury poniżej (Propozycja, przyjęte z akceptacją pakietu):** wartość znacznika to JSON (id i skróty SHA-256 trzech plików), a nie sam `<id>`; `pre-restore-<id>.json` zawiera dane i cel, a ustawienia sprzed operacji są w osobnym pliku `pre-restore-settings-<id>.json` (wszystkie siedem kluczy, nie tylko te zapisywane); błąd w kroku 6 lub 7 zawsze odtwarza bazę z `pre-restore`; gdy obecnych danych nie da się wyeksportować do poprawnego pliku `pre-restore`, restore jest przerywany bez zmian. Treść komunikatu stanu awaryjnego jest z propozycji poniżej.

## Decyzja

- **D14 = A**, zgodnie z Architecture §6a: klucz `restore_in_progress` oraz trwałe pliki źródła i stanu poprzedniego. Wariant B (marker w pliku) odrzucony.
- Zatwierdzone dodatki: retencja plików tylko ostatniej operacji, **brak** trzeciej opcji „Odłóż”, minimalna orkiestracja z portami.
- **Decyzja z 1.12.2026:** brak wszystkich wymaganych plików odzyskiwania to osobny **stan awaryjny** (sekcja niżej), a nie dodatkowa opcja użytkownika.
- Zakres: pakiet restore w M0-B (D14 blokował wyłącznie ten pakiet). Druga część M0-B (`await` w setterach) była osobną decyzją właściciela i została zrealizowana 7.12.2026, poza zakresem tego dokumentu.

## Warunki właściciela

1. Wycofanie musi być możliwe **także po zatwierdzeniu transakcji SQLite**. Przy błędzie w późniejszej weryfikacji poprzednia baza jest odtwarzana z pliku `pre-restore`.
2. Jeśli wycofanie się nie powiedzie, **nie usuwamy** `restore_in_progress` ani plików odzyskiwania.
3. **Dokończ** i **Wycofaj** są odporne na ponowne uruchomienie po przerwaniu procesu.
4. Przywracamy **dokładny wcześniejszy stan** SharedPreferences, także brak klucza, a nie wartość domyślną.
5. Pliki robocze pozostają niezaszyfrowane, a ograniczenie prywatności i niezweryfikowane `allowBackup` są jawnie udokumentowane (sekcja Prywatność).
6. Porty mają być minimalne, bez zbędnych zależności.
7. (1.12.2026) Brak wszystkich wymaganych plików odzyskiwania przy fladze `restore_in_progress` jest stanem awaryjnym: aplikacja niczego nie odzyskuje, nie usuwa flagi ani danych, blokuje normalne korzystanie i opisuje stan bazy jako nieznany.

## Stan obecny (Z)

*Opis stanu sprzed M0-B (zachowany jako uzasadnienie decyzji). Od 6.12.2026 `Store.restore` działa wg tego dokumentu.*

- Błędny plik: `parseBackup` waliduje całość przed zapisem, nic się nie zmienia.
- Błąd transakcji bazy: rollback, a ustawienia są jeszcze nietknięte.
- Po zatwierdzeniu bazy: cel i sześć ustawień zapisują się osobno, bez `await` zapisu i bez obsługi błędów. Wyjątek albo zabity proces daje nowe dane ze starymi ustawieniami, bez śladu i drogi powrotu.
- Stare dane giną bezpowrotnie po udanym restore, także gdy wybrano zły plik. Całość nie jest atomowa (dwa magazyny).

## Co wynika ze specyfikacji (Spec)

- Pliki w katalogu dokumentów aplikacji, wspólny identyfikator operacji `<id>`: `restore-source-<id>.json` (kopia bajt w bajt), `pre-restore-<id>.json` (eksport bieżących danych w formacie v2), `pre-restore-settings-<id>.json` (dotychczasowe wartości dokładnie tych kluczy, które restore zapisze).
- Kroki: walidacja; zapis i odczyt kontrolny źródła; zapis i odczyt kontrolny stanu poprzedniego; flaga; ustawienia z kontrolą wyniku każdego zapisu; transakcja bazy; weryfikacja (liczby rekordów i sumy kwot); usunięcie flagi.
- Ustawienia przed bazą (wycofanie ustawień jest tanie), po zatwierdzeniu transakcji bazy nie zostaje krok, który mógłby się nie udać. **Warunek 1 uzupełnia to o wycofanie bazy, gdy zawiedzie sama weryfikacja.**
- Przy starcie flaga oznacza przerwaną operację: ekran odzyskiwania z wyborem **Dokończ** (z `restore-source`) albo **Wycofaj** (z `pre-restore` i `pre-restore-settings`), bez działania automatycznego. Brak pliku potrzebnego dla opcji czyni tę opcję niedostępną, z widocznym powodem.
- Format kopii bez zmian: `napiwnik.db`, istniejące klucze, marker `napiwnik`, import JSON v1 i v2, zapis v2. Nie deklarujemy atomowości całości.

## Procedura po decyzji (Spec + Warunki + Propozycja)

1. **Walidacja** całego pliku. Błąd kończy operację bez zmian.
2. **Zapis `restore-source-<id>.json`** i odczyt kontrolny (rozmiar i SHA-256). Błąd kończy operację.
3. **Zapis `pre-restore-<id>.json` i `pre-restore-settings-<id>.json`** z odczytem kontrolnym. Plik ustawień zapisuje dla każdego klucza (cel, `week_start`, `period_type`, `period_anchor`, `pay_day`, `pay_offset`, `templates`) albo wartość, albo jawny znacznik „brak klucza” (Warunek 4). Błąd kończy operację.
4. **Flaga `restore_in_progress = <id>`** zapisana z `await` i sprawdzeniem wyniku (`Future<bool>`). *(W implementacji wartość to JSON z id i skrótami plików, patrz „Status implementacji”.)*
5. **Ustawienia z kopii**, każdy zapis ze sprawdzeniem wyniku (bez użycia dotychczasowych setterów, Propozycja).
6. **Transakcja bazy** (wyczyszczenie i wstawienie z kopii, z identyfikatorami).
7. **Weryfikacja:** liczby wierszy w `workplaces`, `tips`, `shifts` oraz sumy gotówki, karty, odliczeń i godzin zgodne ze sparsowaną kopią (Propozycja).
8. **Sukces:** usunięcie flagi, usunięcie plików poprzedniej operacji (retencja: zostają pliki tylko ostatniej), odświeżenie stanu.

**Obsługa błędów:**

- Błąd w krokach 1–4: nic się nie zmienia, pliki tej operacji są sprzątane, komunikat.
- Błąd w kroku 5: przywrócenie dokładnego stanu z `pre-restore-settings` (brakujące klucze usuwane). Flaga znika dopiero po udanym wycofaniu.
- Błąd w kroku 6: rollback SQLite oraz wycofanie ustawień; flaga znika dopiero po obu.
- Błąd w kroku 7 (po zatwierdzeniu): odtworzenie bazy z `pre-restore-<id>.json` zwykłą transakcją zastępowania, wycofanie ustawień i weryfikacja przywróconego stanu (liczby i sumy równe stanowi sprzed operacji).
- **Jeśli wycofanie się nie powiedzie:** flaga i wszystkie pliki odzyskiwania zostają, użytkownik widzi błąd, a przy następnym starcie działa ekran odzyskiwania (Warunek 2).

**Odzyskiwanie przy starcie (flaga obecna):**

- Ekran z dwiema opcjami, **Dokończ** i **Wycofaj** (bez „Odłóż”).
- Dokończ wykonuje kroki 5–8 z `restore-source`. Wycofaj odtwarza bazę i ustawienia z plików `pre-restore`, po czym weryfikuje stan.
- **Odporność (Warunek 3):** obie operacje są zastępujące (usunięcie i wstawienie w jednej transakcji, ustawienia ustawiane lub usuwane dokładnie według pliku), więc ponowienie po przerwaniu daje ten sam stan końcowy. Flaga zostaje do udanej weryfikacji.
- Opcja bez wymaganego pliku (albo z niezgodnym skrótem) jest niedostępna, z widocznym powodem. Gdy dostępna jest tylko jedna opcja, ekran pokazuje tylko ją. Gdy **żadna** nie jest dostępna, obowiązuje stan awaryjny poniżej.

## Stan awaryjny: brak plików odzyskiwania (decyzja 1.12.2026)

Gdy `restore_in_progress` istnieje, a **żadna** z opcji nie jest dostępna (brakuje albo jest niezgodny `restore-source` oraz brakuje albo jest niezgodny `pre-restore` lub `pre-restore-settings`):

- aplikacja **nie wykonuje** Dokończ ani Wycofaj;
- **nie usuwa flagi**;
- **nie usuwa ani nie nadpisuje** pozostałych danych (baza, ustawienia, pozostałe pliki);
- **blokuje normalne korzystanie z aplikacji** (żadnej zakładki, żadnego zapisu);
- wyświetla komunikat, że **nie ma możliwości bezpiecznego odzyskania danych**;
- **nie ma** trzeciej opcji „Odłóż”: to osobny stan awaryjny, a nie decyzja użytkownika.

**Stan bazy jest opisywany jako nieznany.** Nie zakładamy, że baza została w stanie sprzed restore, bo transakcja SQLite mogła już zostać zatwierdzona (a ustawienia mogły być zmienione). Komunikat i dokumentacja nie mogą twierdzić, że dane są „bez zmian”.

**Ograniczenia implementacji (Propozycja):**

- Flagę trzeba sprawdzić **przed** `Store.load()` i przed otwarciem bazy. `load()` zapisuje klucz `period_anchor`, gdy go brak, a otwarcie bazy może uruchomić migrację, więc w stanie awaryjnym nie wolno wykonać żadnego z tych zapisów.
- Komunikat nie zaleca czyszczenia danych aplikacji ani odinstalowania (zniszczyłoby to dane). Proponowana treść do potwierdzenia: „Nie można bezpiecznie odzyskać danych po przerwanym przywracaniu kopii: brakuje plików odzyskiwania. Stan danych w aplikacji jest nieznany. Nie usuwaj danych aplikacji ani jej nie odinstalowuj. Zachowaj plik kopii, z której przywracano dane.”
- Ekran nie ma akcji zmieniających dane. Zamknięcie aplikacji nie zmienia stanu: przy każdym starcie ten sam ekran, dopóki pliki nie wrócą albo stan nie zostanie rozwiązany poza aplikacją.
- Test z atrapami: flaga bez żadnego pliku oraz kombinacje, w których dostępna jest tylko jedna opcja.

**Konsekwencja zatwierdzonej decyzji (do wiadomości):** w aplikacji nie ma ścieżki wyjścia ze stanu awaryjnego. Użytkownik w tym stanie jest zablokowany do czasu przywrócenia plików albo poprawki poza aplikacją. Zaakceptowano to jako cenę za brak ryzyka nadpisania danych o nieznanym stanie.

## Porty (Propozycja zatwierdzona jako minimalna orkiestracja)

Trzy małe interfejsy, bez nowych zależności (`crypto` i `path_provider` już są w projekcie):

- **baza:** zrób zrzut danych, zastąp dane w transakcji, policz wiersze i sumy;
- **ustawienia:** odczytaj dokładny stan kluczy (wartość albo brak), zapisz z wynikiem, usuń klucz, odczytaj i ustaw flagę;
- **pliki:** zapisz, odczytaj, usuń, wylistuj, skrót SHA-256 w katalogu operacji.

Implementacje produkcyjne opierają się na `AppDb`, `SharedPreferences` i `dart:io`. Testy używają atrap z wstrzykiwaniem błędu w każdym kroku (bez `sqflite_common_ffi`).

## Kompatybilność backupów

- Format kopii bez zmian: import v1 i v2, zapis v2, marker `napiwnik`, `napiwnik.db`, istniejące klucze.
- `pre-restore-<id>.json` jest zwykłym plikiem v2 i da się go wczytać normalną ścieżką.
- Restore i wycofanie nie dotykają kluczy spoza kopii: `tips_per_hour_mode`, motyw, PIN, `onboarded`, `last_backup`.

## Prywatność i ograniczenia (Warunek 5)

- Pliki robocze (`restore-source`, `pre-restore`, `pre-restore-settings`) to **niezaszyfrowany JSON** z pełnymi danymi (w tym notatkami) w katalogu dokumentów aplikacji. Chroni je piaskownica aplikacji, tak jak bazę, ale nie szyfrowanie.
- Retencja: pliki ostatniej operacji zostają do kolejnego udanego restore albo do ręcznego usunięcia, czyli **dane mogą leżeć na telefonie dłużej niż sama operacja**.
- **Niezweryfikowane (N):** ustawienie `allowBackup` i reguły kopii systemowej Androida. Katalog `android/` powstaje w CI (`flutter create`), więc nie ma go w repozytorium. Plików nie można więc uznać za wyłączone z kopii systemowej i transferu urządzenia, dopóki manifest z CI nie zostanie sprawdzony. Kontrola manifestu jest częścią kryteriów poniżej. **Stan na 6.12.2026: nadal niezweryfikowane.**
- **Dopisek 27.12.2026:** A1 (`081e862`, run #50) wykazał, że `allowBackup` nie był ustawiony. Workflow na `m0-a1` nadal go nie ustawia, więc plików roboczych w buildach z tej linii nie należy uznawać za wyłączone z kopii systemowej. A2 (`dafb082`, tylko `ci/android-verify`) ma `allowBackup=false` i reguły wykluczające, zweryfikowane w APK z CI; zachowania na urządzeniu nie testowano (N).
- **Dopisek 29.12.2026:** konfigurację z A2 przeniesiono na `m0-a1` (`193da53`); run #53 potwierdził `allowBackup=false` i reguły XML w APK. Zachowania na urządzeniu nie testowano (N).

## Zależności

- Pakiet restore dotyczy `store.dart` (`restore`), `main.dart` (ekran odzyskiwania i stan awaryjny przy starcie, przed `Store.load()`) i nowych plików orkiestracji. Nie zależy od M0-A3, M0-C ani M0-D.
- Plan kolejności M0 (zatwierdzony 1.12.2026 jako plan, bez zgody na start): M0-A3, M0-D, M0-E, M0-B, M0-C. M0-E przygotowuje testy bazy i migracji przed restore.
- Testy z atrapami nie wymagają M0-E. **Test integracyjny na prawdziwej bazie wymaga `sqflite_common_ffi`** (zakres M0-E).
- Druga część M0-B (`await` w setterach ustawień) jest niezależna od restore. Została zrealizowana osobno (7.12.2026) i nie zmienia tej specyfikacji: restore zapisuje ustawienia przez własny port z kontrolą wyniku, a nie przez te settery.

## Kryteria akceptacji

1. **D14-K1:** niepoprawny plik: brak zmian w danych i ustawieniach, brak plików roboczych.
2. **D14-K2:** błąd w kroku 2, 3 lub 4: brak zmian, pliki tej operacji sprzątnięte (atrapy).
3. **D14-K3:** błąd w kroku 5: dokładny wcześniejszy stan prefs, w tym brak klucza (nie wartość domyślna), flaga usunięta dopiero po udanym wycofaniu.
4. **D14-K4:** błąd w kroku 6: baza bez zmian i ustawienia wycofane.
5. **D14-K5:** błąd w kroku 7 (po zatwierdzeniu transakcji): baza odtworzona z `pre-restore` (liczby i sumy równe stanowi sprzed) i ustawienia wycofane.
6. **D14-K6:** nieudane wycofanie: flaga i pliki odzyskiwania zostają, błąd widoczny dla użytkownika.
7. **D14-K7:** Dokończ i Wycofaj po przerwaniu procesu w każdym kroku (symulacja zabicia po każdym kroku w atrapach): po ponowieniu ten sam stan końcowy.
8. **D14-K8:** dokładność prefs: test rozróżnia „brak klucza” i „wartość domyślną” dla każdego klucza z kopii.
9. **D14-K9:** retencja: po udanym restore zostają pliki tylko ostatniej operacji.
10. **D14-K10:** zgodność: import v1 i v2 bez zmian, `pre-restore` wczytywalny normalną ścieżką, brak zmian formatu, nazwy bazy i kluczy.
11. **D14-K11:** klucze spoza kopii nietknięte (`tips_per_hour_mode`, motyw, PIN, `onboarded`, `last_backup`).
12. **D14-K12:** brak trzeciej opcji na ekranie odzyskiwania (tylko Dokończ i Wycofaj) oraz brak opcji „Odłóż” w stanie awaryjnym.
13. **D14-K13:** prywatność udokumentowana (ten dokument), a `allowBackup` sprawdzone w manifeście z CI albo wyraźnie oznaczone jako niezweryfikowane.
14. **D14-K14:** zielone `checks` i `build` w GitHub Actions oraz test na urządzeniu: restore poprawnego i uszkodzonego pliku.
15. **D14-K15 (stan awaryjny):** flaga obecna i żaden wymagany plik niedostępny: aplikacja nie wykonuje Dokończ ani Wycofaj, nie usuwa flagi, nie usuwa ani nie nadpisuje danych, ustawień i pozostałych plików, nie wykonuje żadnego zapisu do bazy ani prefs (w tym `period_anchor` z `load()`), blokuje normalne korzystanie i pokazuje komunikat o braku możliwości bezpiecznego odzyskania. Test z atrapami weryfikuje brak zapisów po stronie wszystkich trzech portów.
16. **D14-K16 (opis stanu):** komunikat i dokumentacja opisują stan bazy jako nieznany. Brak sformułowań sugerujących, że dane są bez zmian albo że odzyskanie jest możliwe.
17. **D14-K17 (częściowa dostępność):** gdy dostępna jest tylko jedna opcja, ekran pokazuje tylko ją i powód niedostępności drugiej (test z atrapami: tylko `restore-source`, tylko `pre-restore` bez `pre-restore-settings`, niezgodny skrót).
18. Statusy: In code → Tests passed → Accepted, każdy osobno. Zamrożona baza v1.3 bez zmian. **Stan na 6.12.2026: wszystkie trzy statusy Accepted dla części restore (K13 z `allowBackup` oznaczonym jako niezweryfikowany).**

## Czego pakiet nie robi

Nie zmienia formatu kopii, nie szyfruje plików, nie dodaje trybu scalania (restore zastępuje dane), nie zmienia setterów ustawień (to osobna część M0-B, zaakceptowana 7.12.2026), nie zmienia `Store.load()` poza kolejnością (sprawdzenie flagi przed nim) i **nie oferuje wyjścia ze stanu awaryjnego w aplikacji**.
