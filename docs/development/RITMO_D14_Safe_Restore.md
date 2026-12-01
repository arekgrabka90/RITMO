# RITMO D14: bezpieczne przywracanie kopii

*Decyzja i specyfikacja pakietu · **D14 = A: Accepted** (właściciel, 30.11.2026) · implementacja nie rozpoczęta · gałąź `m0-a1`*

Dokument roboczy, nie zmienia zamrożonej bazy v1.3. Product Specification §11 w bazie nadal pokazuje D14 jako Recommended. **Ten dokument rejestruje akceptację** na czas rozwoju i nie edytuje bazy. Oznaczenia: **Z** = zweryfikowane w kodzie, **Spec** = zapis z zamrożonej dokumentacji (Architecture §6a, Product Specification §9 i §11), **Warunek** = warunek właściciela, **Propozycja** = propozycja techniczna.

## Decyzja

- **D14 = A**, zgodnie z Architecture §6a: klucz `restore_in_progress` oraz trwałe pliki źródła i stanu poprzedniego. Wariant B (marker w pliku) odrzucony.
- Zatwierdzone dodatki: retencja plików tylko ostatniej operacji, **brak** trzeciej opcji „Odłóż”, minimalna orkiestracja z portami.
- Zakres: pakiet restore w M0-B (D14 blokuje wyłącznie ten pakiet). Reszta M0-B (`await` w setterach) i podział B–E nie są zatwierdzone.

## Warunki właściciela

1. Wycofanie musi być możliwe **także po zatwierdzeniu transakcji SQLite**. Przy błędzie w późniejszej weryfikacji poprzednia baza jest odtwarzana z pliku `pre-restore`.
2. Jeśli wycofanie się nie powiedzie, **nie usuwamy** `restore_in_progress` ani plików odzyskiwania.
3. **Dokńcz** i **Wycofaj** są odporne na ponowne uruchomienie po przerwaniu procesu.
4. Przywracamy **dokładny wcześniejszy stan** SharedPreferences, także brak klucza, a nie wartość domyślną.
5. Pliki robocze pozostają niezaszyfrowane, a ograniczenie prywatności i niezweryfikowane `allowBackup` są jawnie udokumentowane (sekcja Prywatność).
6. Porty mają być minimalne, bez zbędnych zależności.

## Stan obecny (Z)

- Błędny plik: `parseBackup` waliduje całość przed zapisem, nic się nie zmienia.
- Błąd transakcji bazy: rollback, a ustawienia są jeszcze nietknięte.
- Po zatwierdzeniu bazy: cel i sześć ustawień zapisują się osobno, bez `await` zapisu i bez obsługi błędów. Wyjątek albo zabity proces daje nowe dane ze starymi ustawieniami, bez śladu i drogi powrotu.
- Stare dane giną bezpowrotnie po udanym restore, także gdy wybrano zły plik. Całość nie jest atomowa (dwa magazyny).

## Co wynika ze specyfikacji (Spec)

- Pliki w katalogu dokumentów aplikacji, wspólny identyfikator operacji `<id>`: `restore-source-<id>.json` (kopia bajt w bajt), `pre-restore-<id>.json` (eksport biezących danych w formacie v2), `pre-restore-settings-<id>.json` (dotychczasowe wartości dokładnie tych kluczy, które restore zapisze).
- Kroki: walidacja; zapis i odczyt kontrolny źródła; zapis i odczyt kontrolny stanu poprzedniego; flaga; ustawienia z kontrolą wyniku każdego zapisu; transakcja bazy; weryfikacja (liczby rekordów i sumy kwot); usunięcie flagi.
- Ustawienia przed bazą (wycofanie ustawień jest tanie), po zatwierdzeniu transakcji bazy nie zostaje krok, który mógłby się nie udać. **Warunek 1 uzupełnia to o wycofanie bazy, gdy zawiedzie sama weryfikacja.**
- Przy starcie flaga oznacza przerwaną operację: ekran odzyskiwania z wyborem **Dokńcz** (z `restore-source`) albo **Wycofaj** (z `pre-restore` i `pre-restore-settings`), bez działania automatycznego. Brak pliku potrzebnego dla opcji czyni tę opcję niedostępną, z widocznym powodem.
- Format kopii bez zmian: `napiwnik.db`, istniejące klucze, marker `napiwnik`, import JSON v1 i v2, zapis v2. Nie deklarujemy atomowości całości.

## Procedura po decyzji (Spec + Warunki + Propozycja)

1. **Walidacja** całego pliku. Błąd kończy operację bez zmian.
2. **Zapis `restore-source-<id>.json`** i odczyt kontrolny (rozmiar i SHA-256). Błąd kończy operację.
3. **Zapis `pre-restore-<id>.json` i `pre-restore-settings-<id>.json`** z odczytem kontrolnym. Plik ustawień zapisuje dla każdego klucza (cel, `week_start`, `period_type`, `period_anchor`, `pay_day`, `pay_offset`, `templates`) albo wartość, albo jawny znacznik „brak klucza” (Warunek 4). Błąd kończy operację.
4. **Flaga `restore_in_progress = <id>`** zapisana z `await` i sprawdzeniem wyniku (`Future<bool>`).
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

- Ekran z dwiema opcjami, **Dokńcz** i **Wycofaj** (bez „Odłóż”).
- Dokńcz wykonuje kroki 5–8 z `restore-source`. Wycofaj odtwarza bazę i ustawienia z plików `pre-restore`, po czym weryfikuje stan.
- **Odporność (Warunek 3):** obie operacje są zastępujące (usunięcie i wstawienie w jednej transakcji, ustawienia ustawiane lub usuwane dokładnie według pliku), więc ponowienie po przerwaniu daje ten sam stan końcowy. Flaga zostaje do udanej weryfikacji.
- Opcja bez wymaganego pliku (albo z niezgodnym skrótem) jest niedostępna, z widocznym powodem.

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
- **Niezweryfikowane (N):** ustawienie `allowBackup` i reguły kopii systemowej Androida. Katalog `android/` powstaje w CI (`flutter create`), więc nie ma go w repozytorium. Plików nie można więc uznać za wyłączone z kopii systemowej i transferu urządzenia, dopóki manifest z CI nie zostanie sprawdzony. Kontrola manifestu jest częścią kryteriów poniżej.

## Zależności

- Pakiet restore dotyczy `store.dart` (`restore`), `main.dart` (ekran odzyskiwania przy starcie) i nowych plików orkiestracji. Nie zależy od M0-A3, M0-C ani M0-D.
- Testy z atrapami nie wymagają M0-E. **Test integracyjny na prawdziwej bazie wymaga `sqflite_common_ffi`** (zakres M0-E).
- Reszta M0-B (`await` w dziesięciu setterach) jest niezależna od restore i nie jest zatwierdzona.
- Przypadek brzegowy do rozstrzygnięcia przed implementacją: flaga jest, ale brak wszystkich plików (usunięte z zewnątrz). Obie opcje są niedostępne, a „Odłóż” odrzucono. Do decyzji właściciela, co robi aplikacja (np. komunikat i ponowna próba, z zachowaniem flagi).

## Kryteria akceptacji

1. **D14-K1:** niepoprawny plik: brak zmian w danych i ustawieniach, brak plików roboczych.
2. **D14-K2:** błąd w kroku 2, 3 lub 4: brak zmian, pliki tej operacji sprzątnięte (atrapy).
3. **D14-K3:** błąd w kroku 5: dokładny wcześniejszy stan prefs, w tym brak klucza (nie wartość domyślna), flaga usunięta dopiero po udanym wycofaniu.
4. **D14-K4:** błąd w kroku 6: baza bez zmian i ustawienia wycofane.
5. **D14-K5:** błąd w kroku 7 (po zatwierdzeniu transakcji): baza odtworzona z `pre-restore` (liczby i sumy równe stanowi sprzed) i ustawienia wycofane.
6. **D14-K6:** nieudane wycofanie: flaga i pliki odzyskiwania zostają, błąd widoczny dla użytkownika.
7. **D14-K7:** Dokńcz i Wycofaj po przerwaniu procesu w każdym kroku (symulacja zabicia po każdym kroku w atrapach): po ponowieniu ten sam stan końcowy.
8. **D14-K8:** dokładność prefs: test rozróżnia „brak klucza” i „wartość domyślna” dla każdego klucza z kopii.
9. **D14-K9:** retencja: po udanym restore zostają pliki tylko ostatniej operacji.
10. **D14-K10:** zgodność: import v1 i v2 bez zmian, `pre-restore` wczytywalny normalną ścieżką, brak zmian formatu, nazwy bazy i kluczy.
11. **D14-K11:** klucze spoza kopii nietknięte (`tips_per_hour_mode`, motyw, PIN, `onboarded`, `last_backup`).
12. **D14-K12:** brak trzeciej opcji na ekranie odzyskiwania (tylko Dokńcz i Wycofaj).
13. **D14-K13:** prywatność udokumentowana (ten dokument), a `allowBackup` sprawdzone w manifeście z CI albo wyraźnie oznaczone jako niezweryfikowane.
14. **D14-K14:** zielone `checks` i `build` w GitHub Actions oraz test na urządzeniu: restore poprawnego i uszkodzonego pliku.
15. Statusy: In code → Tests passed → Accepted, każdy osobno. Zamrożona baza v1.3 bez zmian.

## Czego pakiet nie robi

Nie zmienia formatu kopii, nie szyfruje plików, nie dodaje trybu scalania (restore zastępuje dane), nie dotyka dziesięciu setterów ustawień i nie zmienia `Store.load()`.
