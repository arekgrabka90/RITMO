# RITMO: plan integracji gałęzi (dokument żywy)

*Stan na 29.12.2026 · gałąź `m0-a1` · **status: plan zatwierdzony kierunkowo; Faza D Accepted (28.12.2026); Faza C Accepted (19.12.2026); Faza A Accepted (29.12.2026); każda faza wymaga osobnej zgody właściciela***

Dokument roboczy. Nie zmienia zamrożonej bazy v1.3. Oznaczenia: **Z** = zweryfikowane, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta, **Open** = decyzja właściciela. Podstawa: audyt gałęzi z 15.12.2026 (tylko odczyt).

## 1. Stan wyjściowy (Z, 15.12.2026)

- `main` (`d58918c`, 18.11.2026): 1 commit, same pliki README (8 wersji językowych), bez kodu, dokumentacji i CI. Domyślna gałąź repozytorium (publicznego).
- `ritmo-develop` (`ae3fe9b`, 28.11.2026): +26 względem `main`; baza v1.3, kod sprzed M0, raport audytu E1 ze starym statusem. Jej workflow budowania startuje tylko po pushu na nieistniejącą gałąź `napiwnik-flutter`, testy ma z `continue-on-error`, a podpis bez `--ks-type PKCS12`. Nie ma workflow `checks`.
- `m0-a1`: +68 względem `ritmo-develop` (zawiera całą jej historię), komplet prac M0, PoC D1, Etap 1 zamknięty, dokumenty żywe. PR #2 (podpis PKCS12) scalony do `m0-a1` 5.12.2026 merge commitem.
- PR #1 (`m0-a1` → `ritmo-develop`): otwarty, `mergeable_state: clean`. Brak tagów i brak ochrony gałęzi.
- Schemat bazy v4 identyczny na `m0-a1` i `ritmo-develop`; baza v1.3 (Product Specification, Architecture, „Etapy 1–3”) ma identyczne skróty na obu gałęziach.

## 2. Zatwierdzony model (15.12.2026)

- Strategia A: `m0-a1` → `ritmo-develop` → `main`, **merge commity** (bez squash i rebase, bo dokumenty cytują SHA commitów). PR #1 kontynuowany. `main` aktualizowany osobnym PR.
- `m0-a1` = obecne źródło prawdy, `ritmo-develop` = główna gałąź rozwojowa (jedyna), `main` = stabilna gałąź zaakceptowanych wersji.
- Model pracy po integracji (Rekomendacja): krótkie gałęzie robocze od `ritmo-develop`, jeden PR na pakiet, `checks` wymagane, tag po każdym zaakceptowanym etapie, bez bezpośrednich commitów na `main`.
- D19: tłumaczenia README nie są zachowywane ani przenoszone (decyzja właściciela).

## 3. Fazy

Kolejność: D → C → A → S → I → P → M → X. Każda faza zaczyna się dopiero po zgodzie właściciela.

### Faza D: dokumentacja (na `m0-a1`)
- **Zakres:** wpis o zamknięciu Etapu 1 w `RITMO_M0_Status.md`; indeks `docs/README.md`; korekta statusów decyzji; wpis w rejestrze (D19, model integracji, identyfikacja aplikacji); ten dokument.
- **Uprawnienia:** commity asystenta na `m0-a1`.
- **Ryzyko:** pomyłka przy przepisywaniu dużego pliku. Zabezpieczenie: diff pokazuje tylko zamierzone linie.
- **Akceptacja:** diff i lista commitów zatwierdzone przez właściciela; baza v1.3 bez zmian. Stan: warunkowo zaakceptowana 17.12.2026; po korektach (README: v1.3 czeka na formalne zatwierdzenie; Application ID wówczas nierozstrzygnięty) czekała na ostateczną decyzję.
- **Status: Accepted (właściciel, 28.12.2026).** Nie jest to zgoda na merge PR #1.

### Faza C: CI (na `m0-a1`)
- `checks` bez filtra ścieżek, dla PR do `ritmo-develop` i `main` oraz pushów na te gałęzie.
- Usunięcie wyzwalacza `napiwnik-flutter`. APK po odpowiednich pushach na `ritmo-develop` i `main` (zmiany w `napiwnik/**` lub workflow), bez APK dla zwykłych PR.
- Testy bez `continue-on-error` (wyjątek tylko krok ikony). Analiza z ostrzeżeniami nieblokująca na czas integracji.
- Build podpisanego APK kończy się błędem, gdy brakuje sekretów podpisu (bez cichego klucza debug).
- Przed wykonaniem: dokładny zakres zmian workflow do zatwierdzenia.
- **Ryzyka:** błąd wyzwalaczy lub składni; wymagany check bez workflow na gałęzi blokuje scalanie (stąd ochrona gałęzi dopiero po scaleniu).
- **Akceptacja:** zielone `checks` i poprawny `build` po zmianach.
- **Status: Accepted (właściciel, 19.12.2026).** PR #3 (commit `a413cfe`) scalony do `m0-a1` merge commitem `7f6c895`; weryfikacja V1–V3b i ograniczenia: `RITMO_Phase_A_Android_Report.md`.

### Faza A: Android i podpis (metoda B, weryfikacja przez workflow)
- **Status: Accepted (właściciel, 29.12.2026).** A2 przeniesione na `m0-a1` (`193da53`), build kontrolny #53 udany i podpisany. A2b i test aktualizacji in-place nie zostały wykonane. Dwa następne punkty to stan z 27.12.2026.
- **Stan (27.12.2026):** A1 (`081e862`, run #50) i A2 (`dafb082`, run #52) zaakceptowane jako punkty kontrolne; Faza A jako całość nie jest zamknięta. Metoda B zrealizowana jako jednorazowa, niescalona gałąź `ci/android-verify` (nie jako zmiana workflow na `m0-a1`). Do zrobienia przed Fazą I (przed scaleniem PR #1 i przed implementacją): pakiet przeniesienia na `m0-a1` (podział na joby, `environment: release-signing`, sekrety `RITMO_*`, identyfikator i konfiguracja kopii zapasowych) oraz rozszerzenie reguł gałęzi Environment.
- **Różnica stanów:** na `ci/android-verify` (`dafb082`): `app.ritmo.mobile`, `allowBackup=false` z regułami XML, osobne joby, `release-signing`, sekrety `RITMO_*`. Na `m0-a1`: `pl.napiwnik.napiwnik`, jeden job, bez konfiguracji kopii zapasowych, sekrety `NAPIWNIK_*`.
- Weryfikacja read-only w workflow budowy: `applicationId`, `allowBackup` i uprawnienia, wersje SDK, odcisk SHA-256 certyfikatu, wersja Fluttera. Zadania asercyjne osobno, żeby wynik był widoczny dla asystenta.
- **Wynik (Z):** stary `applicationId` to `pl.napiwnik.napiwnik` (artefakt runu `47881425076`); certyfikat nowego APK jest inny (nowy klucz, 20.12.2026; wśród 10 historycznych buildów 3 różne certyfikaty). Opcja A nie ma zastosowania; właściciel zatwierdził nowy identyfikator `app.ritmo.mobile` (20.12.2026). Historia warunku (17.12.2026): najpierw potwierdzić `applicationId` starego APK i zgodność certyfikatu; zgodne → opcja A, niezgodne → opcja B z migracją JSON.
- Test na urządzeniu: wykonany 22.12.2026 jako instalacja nowej, osobnej aplikacji `app.ritmo.mobile` (uruchamia się i działa); **aktualizacja w miejscu nie była testowana** (zmienił się identyfikator), a **import kopii JSON do nowej aplikacji nie był testowany (N)**. Procedura kopii JSON pozostaje obowiązująca przy przenoszeniu danych.
- D6: wersja Fluttera tylko zraportowana, bez przypinania. Wersji nie zapisano w dokumentacji (N).
- **Uprawnienia:** zmiana workflow (asystent), podgląd podsumowań przebiegów i instalacja APK (właściciel), sekrety (właściciel, same nazwy).
- **Akceptacja:** zadania asercyjne zielone, certyfikat potwierdzony dowodem, test na urządzeniu zatwierdzony.

### Faza S: zabezpieczenie (właściciel, interfejs GitHub)
- Tag zabezpieczający (nazwa z decyzji właściciela): `pre-integration-e1-2026-12-15`, na dokładnym HEAD `m0-a1` po fazach D, C i A, przed scaleniem PR #1.
- Ustawienia ochrony gałęzi: wyłącznie po zatwierdzeniu instrukcji; zmian w ustawieniach repozytorium teraz nie ma.

### Faza I: scalenie PR #1
- Warunki: fazy D, C, A zaakceptowane, `checks` zielone na finalnym HEAD, tag, wyraźna zgoda.
- **Warunek blokujący (pakiet A2):** zatwierdzony pakiet A2 (stan `dafb082`, obejmujący A1) musi być przeniesiony na `m0-a1` **przed scaleniem PR #1 i przed rozpoczęciem implementacji** (w tym R-ZASTĄP i Etapu 2). Akceptacja A1 i A2 jako punktów kontrolnych na `ci/android-verify` sama nie spełnia tego warunku. Zakres przeniesienia wymaga osobnego zatwierdzenia. Nie jest to kopia pliku: workflow z `dafb082` ma inne wyzwalacze niż zaakceptowane w Fazie C. Potrzebne jest też rozszerzenie reguł gałęzi Environment `release-signing`.
- **Stan 29.12.2026:** warunek przeniesienia A2 spełniony (`193da53`, run #53). Do zrobienia przed scaleniem: tag (Faza S), `ritmo-develop` w regułach Environment, osobna zgoda.
- Merge commit, gałęzi nie usuwamy. Cofnięcie: PR z revertem (nie force-push).
- **Akceptacja:** `ritmo-develop` zawiera wszystkie commity PR #1, zielone `checks` i `build` na nowym HEAD.

### Faza P: weryfikacja po scaleniu
- `checks` i `build` na `ritmo-develop`, podpis i test APK, potem ochrona `ritmo-develop` (wymagany PR i `checks`, bez force-push i usuwania, bez wymaganych zatwierdzeń).

### Faza M: `ritmo-develop` → `main`
- Osobny PR z merge commitem. Konflikty: brak (`main` bez zmian od bazy); zniknie 7 tłumaczeń README (D19). Po scaleniu przebiegi na `main`, ochrona `main`, tag. Akceptacja: Twoja zgoda na stan stabilny.

### Faza X: sprzątanie (później)
- **Wykonane (Faza C, `a413cfe`):** usunięcie wyzwalaczy `m0-*` i `napiwnik-flutter` z workflow na `m0-a1` (na `ritmo-develop` zmiana trafi w Fazie I).
- **Do zrobienia:** usunięcie gałęzi `chore/ritmo-pkcs12-signing` i `m0-a1` (właściciel). Nic nie jest usuwane bez osobnej zgody.
- **Do zrobienia:** usunięcie tymczasowego wyzwalacza `m0-a1` z `napiwnik-build.yml` i reguły `m0-a1` w Environment.
- **Open:** los gałęzi `ci/android-verify` i `ci/phase-c-workflows` (przeniesienie A2 wykonane 29.12.2026).

## 4. Identyfikacja aplikacji: Application ID **zatwierdzony 20.12.2026** (`app.ritmo.mobile`)

**Decyzja i stan (27.12.2026):** właściciel zatwierdził docelowy Application ID `app.ritmo.mobile` (20.12.2026), odrzucając `io.github.arekgrabka90.ritmo` (dane osobowe w identyfikatorze). Stary identyfikator `pl.napiwnik.napiwnik` potwierdzony odczytem artefaktu, a certyfikat nowego APK jest inny, więc opcja A nie ma zastosowania; obowiązuje migracja kopią JSON (procedura niżej). Test na urządzeniu (22.12.2026): instalacja jako osobna aplikacja działa; aktualizacja w miejscu nie była testowana, a import kopii JSON do nowej aplikacji nie był testowany (N). **Nie sprawdzono (N):** dostępność w Google Play i rejestracja nazwy pakietu. Identyfikator jest ustawiony tylko na gałęzi `ci/android-verify`; workflow na `m0-a1` buduje nadal `pl.napiwnik.napiwnik` ze starymi sekretami (przeniesienie przed Fazą I). **Poniższa treść do końca tego rozdziału to stan z 17.12.2026 (opcje A–C), zachowany jako uzasadnienie i procedura migracji; w razie sprzeczności obowiązują ta decyzja i `RITMO_Decisions_Register.md`.**

**Aktualizacja 29.12.2026:** workflow na `m0-a1` buduje już `app.ritmo.mobile` z sekretami `RITMO_*` (`193da53`). Powyższy akapit opisuje stan z 27.12.2026.

**Historia decyzji:** 15.12.2026 właściciel zaproponował `com.ritmo.app` i nazwę widoczną w Androidzie „RITMO”. **17.12.2026 `com.ritmo.app` został wycofany** jako docelowy identyfikator, ponieważ jest już używany w Google Play przez inną aplikację (ustalenie asystenta, Z). **Żaden nowy identyfikator nie jest zatwierdzony ani wprowadzony.** Nazwa „RITMO” (decyzja z 15.12.2026) nie została wycofana; wykonanie wstrzymane. Nic nie zostało zmienione w kodzie, CI ani ustawieniach.

**Opcje (wszystkie nierozstrzygnięte):**

| Opcja | Identyfikator | Uwagi |
| --- | --- | --- |
| **A** (preferowany kierunek właściciela, nie zatwierdzony bezwarunkowo) | dotychczasowy (spodziewany `pl.napiwnik.napiwnik`, N), nazwa wyświetlana „RITMO” | zgodne z rekomendacją D7 A; bez migracji, aktualizacja w miejscu; wymaga potwierdzenia w Fazie A identyfikatora starego APK i zgodności certyfikatu |
| **B** | np. `io.github.arekgrabka90.ritmo` | nowa aplikacja, pełna migracja kopią JSON; przestrzeń wynika z konta GitHub właściciela |
| **C** | identyfikator z domeny własnej właściciela | wymaga domeny (N, nie wiadomo, czy właściciel ją ma) |

Dostępności identyfikatorów alternatywnych nie sprawdzono jednoznacznie (**N**): wyszukiwarka nie znalazła aplikacji pod A ani B, ale to nie dowód. Jednoznacznie: strona `https://play.google.com/store/apps/details?id=<identyfikator>` w przeglądarce, a ostatecznie Google Play Console. Identyfikator nie może się zmienić po pierwszej publikacji w Google Play, a przed publikacją zmiana nic nie kosztuje.

**Miejsca wymagające zmiany (przy wykonaniu):**
- **Opcja A (bez zmiany identyfikatora):** tylko nazwa wyświetlana: krok `sed` ustawiający etykietę „Napiwnik” w `.github/workflows/napiwnik-build.yml`, tytuł `MaterialApp` w `napiwnik/lib/main.dart`, teksty udostępniania i komunikat błędu kopii (`export.dart`, `backup.dart`), ikona `napiwnik/tool/make_icon.py` (litera „N”, do decyzji), dokumentacja. `--org` i `--project-name` w `flutter create` bez zmian.
- **Opcje B i C (nowy identyfikator):** dodatkowo `flutter create --org … --project-name …` (wyznacza `applicationId` i pakiet Kotlin) albo podmiana po wygenerowaniu; sposób ustawienia sprawdza zadanie asercyjne.
- Testy mogą zawierać zmieniane teksty (N). Dokumentacja: `napiwnik/README.md`, README główne, plan Androida, errata do Architecture §10 (baza zamrożona, więc przez errata).
- **Bez zmian (potrzebne do migracji danych):** nazwa bazy `napiwnik.db`, klucze `SharedPreferences`, marker kopii `app = napiwnik`, import JSON v1 i v2, nazwa pakietu Dart `napiwnik`.

**Firebase i inne integracje (Z, `pubspec.yaml` na `m0-a1`):** brak Firebase, `google-services`, kluczy API, logowania, push i deep-linków. Zależności: `sqflite`, `path_provider`, `shared_preferences`, `fl_chart`, `share_plus`, `file_picker`, `crypto`. `share_plus` używa FileProvider z identyfikatorem pochodzącym od `applicationId`; zmienia się sam przy budowie (N: dokładna nazwa authority zależy od wersji wtyczki). Nie ma więc rejestracji do przeniesienia. Przy dodaniu usług w przyszłości trzeba rejestrować identyfikator i odcisk certyfikatu.

**Konsekwencje Android (opcje B i C, a także A, jeśli Faza A wykaże niezgodność):**
- Nowy identyfikator to **inna aplikacja**: osobny katalog danych, osobne uprawnienia i osobna ikona. Instalacja nie zastępuje starej (spodziewany `pl.napiwnik.napiwnik`, N do czasu odczytu z artefaktu).
- Dane starej aplikacji (baza i ustawienia) leżą w jej prywatnym katalogu i są niedostępne dla nowej. Kopia systemowa Androida (`allowBackup`) nie przenosi danych między różnymi identyfikatorami. Jedyna droga to kopia JSON (Architecture §10).
- Podpis: klucz musi być stały od pierwszego wydania danego identyfikatora; utrata klucza oznacza brak możliwości aktualizacji. Kopia klucza i haseł poza GitHub (właściciel).
- Weryfikacja certyfikatów (wymóg właściciela): (1) SHA-256 certyfikatu obecnie zainstalowanej aplikacji, (2) SHA-256 certyfikatu nowego APK, (3) zgodność sekretów z certyfikatem nowego APK. Pkt 1 ustala się z APK, który właściciel zainstalował (plik z uruchomienia CI, które wskaże właściciel) albo narzędziem (np. `adb pull` pliku APK zainstalowanej aplikacji i `apksigner verify --print-certs`; **N**, zależy od urządzenia). Dla opcji A to warunek aktualizacji w miejscu; dla B i C ma znaczenie informacyjne.

**Co przenosi kopia JSON (Z, `backup.dart`):** miejsca pracy, wpisy napiwków, zmiany z powiązaniami, cel i ustawienia: początek tygodnia, rodzaj okresu, początek okresu, dzień wypłaty, dni po końcu okresu, szablony zmian. **Nie przenosi (trzeba ustawić ręcznie):** motyw, tryb „Napiwki na godzinę”, ostatnio używany zakres godzin, flaga wstępnej konfiguracji i znacznik ostatniej kopii; PIN nie jest używany.

**Procedura bezpiecznego przeniesienia (plan zachowany; dotyczy opcji B i C, a przy A tylko jeśli Faza A wykaże niezgodność; do zatwierdzenia przed wykonaniem):**
1. Przygotowanie w starej aplikacji: zrzuty ekranu Ustawień (motyw, „Napiwki na godzinę”, okres, wypłata, cel) oraz Dashboardu i Statystyk (sumy netto, brutto i godzin dla okresu i dla całego zakresu), liczba miejsc pracy, wpisów i zmian.
2. Kopia JSON: Ustawienia → „Zrób kopię zapasową”, zapis pliku `napiwnik-kopia-RRRRMMDD.json` w dwóch miejscach (telefon i dysk w chmurze lub komputer). Od tej chwili nowych wpisów nie dodajemy do starej aplikacji (albo kopię i import powtarzamy tuż przed przełączeniem).
3. Instalacja nowej aplikacji obok starej, **bez odinstalowywania starej**. Nowa startuje pusta.
4. W nowej: Ustawienia → „Przywróć z kopii” → plik. Restore wg D14 (zabezpiecza dane i ma odzyskiwanie).
5. Weryfikacja: te same liczby, te same sumy i godziny, te same zmiany w Grafiku i powiązania ze wpisami, miejsca pracy i stawki, ustawienia z kopii; ręcznie ustawić motyw i tryb „Napiwki na godzinę”.
6. Okres równoległy (rekomendacja: co najmniej tydzień używania nowej), stara aplikacja nietknięta jako plan awaryjny.
7. Dopiero po weryfikacji i okresie równoległym odinstalowanie starej aplikacji (usuwa jej dane). Plik JSON zostaje poza telefonem.
- **Ryzyka:** przedwczesne odinstalowanie starej aplikacji (utrata danych), dwie aplikacje z podobną nazwą i tą samą ikoną, rozjazd danych między aplikacjami, brak ustawień spoza kopii, rozmiar i miejsce zapisu pliku JSON.
- **Warunki akceptacji:** zgodność liczb i sum z punktu 1, zdana weryfikacja restore, pozytywny test na urządzeniu, potwierdzony stały klucz podpisu.

**Przy opcji A:** przed aktualizacją aplikacji w miejscu wykonaj mimo to kopię JSON (zabezpieczenie), a po instalacji sprawdź, że dane zostały i że nie pojawiła się druga ikona.

**Proponowana kolejność wykonania (po zatwierdzeniu):** weryfikacja w Fazie A (identyfikator i certyfikat) → decyzja A albo B (lub C) → zmiana w workflow z zadaniami asercyjnymi (osobna faza CI/A) → osobny, zatwierdzony pakiet zmian tekstów i ikony w aplikacji → APK → test na urządzeniu (A: aktualizacja w miejscu; B i C: obok starej aplikacji i restore) → dokumentacja i errata → dopiero potem integracja `ritmo-develop` → `main`. **Rekomendacja:** identyfikator ustalić przed scaleniem PR #1 do `ritmo-develop`, żeby `main` nigdy nie zawierał dwóch identyfikatorów.

## 5. Decyzje otwarte

1. **Application ID:** rozstrzygnięte 20.12.2026: `app.ritmo.mobile`.
2. Sposób ustawiania identyfikatora w CI: rozstrzygnięte (`flutter create --org app.ritmo --project-name mobile`), na `m0-a1` od 29.12.2026.
3. Ikona aplikacji (litera „R”?) i nazwa pliku APK.
4. Zakres pakietu zmian tekstów w kodzie (tytuł, udostępnianie, nazwa pliku kopii).
5. Rozstrzygnięte: SHA-256 nowego certyfikatu `16:A7:95:D7:5B:B6:BC:99:D4:2B:F4:5F:8C:B5:0A:4B:E7:0A:D2:1E:85:22:66:D5:7D:22:6A:8E:4E:ED:52:45`, zgodność potwierdzona w runach #50 i #52 (`RITMO_Phase_A_Android_Report.md`).
6. Tag i ustawienia ochrony gałęzi (instrukcja zostanie przedstawiona w Fazie S).
7. Przypięcie Fluttera (D6) po zraportowaniu wersji.
8. Moment pakietu R-ZASTĄP względem integracji (Rekomendacja: po scaleniu PR #1).
9. Formalne zatwierdzenie dokumentacji v1.3 przez właściciela (czeka; zamrożenie nie jest akceptacją).
10. Pakiet przeniesienia na `m0-a1`: wykonany 29.12.2026 (`193da53`).
11. Reguły gałęzi Environment `release-signing` (dziś `ci/android-verify` i `m0-a1`; potrzebne `ritmo-develop`, potem `main`) i los starych sekretów `NAPIWNIK_*` (nie usunięte).
12. Rejestracja nazwy pakietu `app.ritmo.mobile` i sprawdzenie dostępności w Google Play.
13. Etykieta „RITMO” i ikona (wykonanie wstrzymane).
14. Czy test PoC D1 i zależność `timezone` w `dev_dependencies` zostają przed scaleniem PR #1 (`RITMO_D1_Timezone_PoC.md`).

## 6. Ograniczenia

Do czasu zgody na daną fazę: bez merge, bez pushów poza zatwierdzonym zakresem dokumentacji, bez zmian CI i ustawień repozytorium, bez usuwania gałęzi, bez aktualizacji `main`, bez R-ZASTĄP, bez Etapu 2, bez zmiany przyjętych decyzji (w tym D27, Accepted) i bez rozstrzygania decyzji Open.

## Aktualizacja po scaleniu PR #1 (1.01.2027)

- PR #1: scalony do `ritmo-develop` merge commitem.
- Nowy HEAD: `3f32d6b611b0e2da1fac3f21fe895f9d3a9f8511`.
- Gałąź `m0-a1` zachowana.
- Tag zabezpieczający `pre-integration-e1-2026-12-15` zachowany.
- Po integracji przeprowadzono build APK #55.
- Build #55 zakończył się powodzeniem, a kontrole CI po integracji były zielone.
- Formalny odbiór Fazy I pozostaje osobną decyzją właściciela.
- Test urządzenia, A2b i testy importu/odtworzenia JSON pozostają poza potwierdzonym zakresem.
- Faza P pozostaje osobnym krokiem: weryfikacja na urządzeniu i propozycja ochrony gałęzi.
- Faza M (integracja do `main`) i Faza X (sprzątanie) nie są wykonywane w tym pakiecie.
