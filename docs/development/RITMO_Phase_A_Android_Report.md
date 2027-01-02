# RITMO: raport Faz C i A (CI, podpis, Application ID, kopie zapasowe)

*Stan na 29.12.2026 · gałąź `m0-a1` · dokument żywy · nie zmienia zamrożonej bazy v1.3*

Oznaczenia: **Z** = zweryfikowane (dowód w GitHub Actions lub w repozytorium), **N** = niezweryfikowane. Statusy: In code → Tests passed → Accepted. Wyniki przebiegów GitHub Actions podał właściciel (asystent nie czyta logów).

## 1. Stan

- Faza C: **Accepted** (właściciel, 19.12.2026). **Faza A: Accepted (właściciel, 29.12.2026).** Wcześniej A1 i A2 były punktami kontrolnymi (20.12.2026 i 22.12.2026).
- **A2 przeniesiono na `m0-a1` 29.12.2026** (commit `193da53`). `ritmo-develop` i `main` nie mają jeszcze tego workflow.
- **Nie wykonano A2b ani testu aktualizacji in-place.**

## 2. Faza C (Accepted 19.12.2026)

- Commit `a413cfe` (PR #3, scalony do `m0-a1` merge commitem `7f6c895`): wyzwalacze `checks` i `build`, błąd builda przy braku sekretów podpisu.
- Weryfikacja: V1 i V2 PASS (sandbox); V3 PASS (PR #4 do `ritmo-develop`, run `50382132629`, zamknięty bez scalenia); V3b PASS (log checkout `refs/remotes/pull/4/merge`, weryfikacja właściciela). Po scaleniu `checks` na PR #1: success (run `50481136387`).
- Ograniczenie: build wyzwalany pushem na `ritmo-develop` i `main` nie był jeszcze uruchomiony na tych gałęziach (N).

## 3. Klucz podpisu i GitHub Environment

- Nowy keystore RITMO (PKCS12, RSA 4096, ważność 10950 dni, `CN=RITMO`) wygenerował lokalnie właściciel. Wartości sekretów nie były przekazywane w rozmowie, a kopie klucza i haseł właściciel przechowuje poza repozytorium. Poprzedni klucz nie jest kontynuowany.
- **SHA-256 certyfikatu (pierwszy produkcyjny certyfikat RITMO):** `16:A7:95:D7:5B:B6:BC:99:D4:2B:F4:5F:8C:B5:0A:4B:E7:0A:D2:1E:85:22:66:D5:7D:22:6A:8E:4E:ED:52:45`
- Environment `release-signing` (potwierdzenie właściciela, 29.12.2026): „Required reviewers” włączone, recenzent `arekgrabka90`; „Prevent self-review” wyłączone; obejście przez administratora wyłączone; dozwolone gałęzie `ci/android-verify` i `m0-a1`; sekrety `RITMO_KEYSTORE_B64`, `RITMO_KEYSTORE_PASSWORD`, `RITMO_KEY_ALIAS`, `RITMO_KEY_PASSWORD`. Stare sekrety repozytorium `NAPIWNIK_*` nie zostały usunięte.
- Joby (A1): `build` (kod projektu, bez sekretów), `sign` (tylko podpis, sekrety, bez kodu projektu), `verify` i `compare-history` (bez sekretów); `permissions: {}` na poziomie pliku. Każdy `sign` zatwierdza ręcznie właściciel po sprawdzeniu SHA commita.

## 4. A1 (Accepted 20.12.2026)

Commit `081e8620808883be43d8991a3779a802e5c1c618`, run #50 (`50546832036`): 6 z 6 jobów success; `apksigner=true`; certyfikat zgodny; `applicationId` `pl.napiwnik.napiwnik`; `versionCode` 50; `allowBackup` nieustawiony (`not-set`).

## 5. A2 (Accepted 22.12.2026)

- Commity: `711107f144690b86e89d3b465d900478fdecc253` (run #51: `lintVitalRelease` odrzucił `path="./"` dla domen `database` i `sharedpref`, 6 błędów), `dafb082df408128701e61409f103a8af4a38da23` (`path="."`).
- Run #52 (`50901113745`): 6 z 6 jobów success; brama przed podpisem przeszła na prawdziwym APK; `applicationId` `app.ritmo.mobile`, `versionCode` 52, `allowBackup=false`, reguły XML poprawne (9 domen), `debuggable=false`, certyfikat zgodny.
- Historia (`compare-history`; zakres: udane przebiegi od 5.12.2026, najwyżej 30): 10 buildów z artefaktem, 3 różne certyfikaty, 1 zgodny z nowym (run #50). Run `47881425076` (8.12.2026): `pl.napiwnik.napiwnik`, skrót certyfikatu `b626b0c101680417`. Wniosek (Z): starsze buildy nie miały jednego klucza; run #50 i #52 mają ten sam klucz, inny niż w runie `47881425076`.

## 5a. Przeniesienie A2 i build kontrolny (29.12.2026)

- Workflow na `m0-a1` (commit `193da53`) odpowiada `dafb082` z trzema zmianami: wyzwalacze Fazy C (`ritmo-develop`, `main`, `workflow_dispatch`) i tymczasowo `m0-a1`; bez `compare-history` i `report-history`; `versionCode` w `verify` równy numerowi runu. Zmienił się też komentarz nagłówkowy.
- Run #53 (`52489988305`): `build`, `sign`, `verify` i `report-new` success; `applicationId` `app.ritmo.mobile`, `versionCode` 53, certyfikat zgodny, `allowBackup=false`, reguły XML poprawne, `debuggable=false`. `checks` dla `193da53`: success.
- Kto i kiedy zatwierdził job `sign` w runie #53: **niezweryfikowane przez asystenta (N)**.
- APK z runu #53 **nie był testowany na urządzeniu**.

### Kryteria odbioru Fazy A

- Zadania asercyjne zielone: run #53.
- Certyfikat potwierdzony dowodem: run #53.
- Test na urządzeniu zatwierdzony: 22.12.2026, APK z `ci/android-verify` (instalacja nowej aplikacji).
- Warunek właściciela (przeniesienie A2 i udany podpisany build kontrolny): `193da53`, run #53.
- Nie zapisano `minSdk`, `targetSdk`, uprawnień ani wersji Fluttera (N); sprawa zostaje przy D6.

## 6. Application ID (D7, część Application ID: Accepted 20.12.2026)

- Docelowy: **`app.ritmo.mobile`**. Odrzucono `io.github.arekgrabka90.ritmo` (dane osobowe w identyfikatorze). Stary identyfikator `pl.napiwnik.napiwnik` potwierdzony odczytem artefaktu (Z).
- Konsekwencje: nowa, osobna aplikacja (inny identyfikator i inny certyfikat); dane przenosi wyłącznie kopia JSON (`RITMO_Integration_Plan.md`, §4); aktualizacji starej aplikacji w miejscu nie ma.
- **Test na urządzeniu (właściciel, 22.12.2026):** APK z `ci/android-verify` zainstalował się jako nowa, osobna aplikacja `app.ritmo.mobile`, uruchamia się i działa prawidłowo (numer runu nie został podany). **Aktualizacja w miejscu nie była testowana** (zmienił się identyfikator).
- **Import kopii JSON do nowej aplikacji nie był testowany (N).** Pozytywny test instalacji nie potwierdza przeniesienia danych.
- **Nie sprawdzono (N):** dostępność `app.ritmo.mobile` w Google Play ani rejestracja nazwy pakietu (weryfikacja deweloperów Google).
- Nazwa widoczna „RITMO” (15.12.2026) bez zmian; wykonanie wstrzymane (etykieta w workflow nadal „Napiwnik”).

## 7. Kopie zapasowe Androida (D27, Accepted 20.12.2026)

- RITMO działa lokalnie: bez kopii systemowych Androida i bez automatycznego transferu danych między urządzeniami. Jedynym oficjalnym mechanizmem kopii i przywracania jest ręczny eksport i import JSON.
- Konfiguracja (wariant W2 rozszerzony): `android:allowBackup="false"`; `android:dataExtractionRules` (Android 12+) z sekcjami `cloud-backup` i `device-transfer`; `android:fullBackupContent` (Android 6–11). W każdej sekcji jawnie wykluczone domeny: `root`, `file`, `database`, `sharedpref`, `external`, `device_root`, `device_file`, `device_database`, `device_sharedpref`, z `path="."` (27 wpisów `exclude`). Reguły i atrybuty generuje krok CI, a kontrolę (`aapt2`) wykonują brama przed podpisem i job `verify`.
- Sekcja `device-transfer` jest potrzebna, bo według dokumentacji Androida 12 `allowBackup="false"` nie wyłącza przenoszenia danych między urządzeniami na urządzeniach niektórych producentów. Wartość `path="./"` odrzuca Android Lint.
- Bez sekcji `cross-platform-transfer` (Android 16 QPR2): RITMO nie ma wersji iOS, bez atrap `bundleId` i `teamId`. **Ryzyko szczątkowe** do ponownej weryfikacji, gdy powstanie wersja iOS (N).
- Konfigurację zweryfikowano w APK z CI (Z). **Zachowanie na urządzeniu (kopia w chmurze, transfer między telefonami) nie było testowane (N).**

## 8. Niezweryfikowane i otwarte

- Aktualizacja w miejscu kolejnymi buildami tym samym kluczem nie była testowana; wymaga drugiego builda z `app.ritmo.mobile` (A2b, poza obecnym zakresem).
- `minSdk`, `targetSdk`, lista uprawnień i wersja Fluttera nie są tu zapisane (D6 bez zmian) (N).
- Import kopii JSON do `app.ritmo.mobile` nie był testowany (N).
- Przeniesienie A2 na `m0-a1` wykonane 29.12.2026 (§5a).
- Przed scaleniem PR #1: dopuszczenie `ritmo-develop` w Environment, tag z Fazy S i osobna zgoda. Przed Fazą M: dopuszczenie `main`.
- Open: los starych sekretów `NAPIWNIK_*`; usunięcie tymczasowego wyzwalacza `m0-a1` (Faza X).
- Rejestracja nazwy pakietu, etykieta „RITMO” i ikona (wykonanie wstrzymane).

## 5b. Build po integracji PR #1 — run #55 (1.01.2027)

- Run GitHub Actions: #55.
- Run ID: `53179835804`.
- Build po integracji na `ritmo-develop`.
- `applicationId`: `app.ritmo.mobile`.
- `versionCode`: 55.
- Flutter użyty przez CI: `3.50.4`.
- Testy jednostkowe: 300 passed.
- Build i weryfikacja APK zakończone powodzeniem.
- Weryfikacja podpisu: certyfikat zgodny z ustalonym SHA-256.
- Konfiguracja kopii: `allowBackup=false`, reguły XML poprawne.
- `debuggable=false`.

### Uwagi z logów

- Analiza statyczna zgłosiła trzy ostrzeżenia: jedno w `dashboard.dart` i dwa nieużywane importy w `settings_save_test.dart`.
- Workflow zgłosił ostrzeżenie o przyszłej zgodności wtyczki `share_plus` z Kotlin Gradle Plugin.
- Nie jest to dowód testu aktualizacji in-place.
- APK z runu #55 nie jest uznawany za przetestowany na urządzeniu, dopóki właściciel nie potwierdzi takiego testu.
- Nie potwierdzono importu kopii JSON do nowej aplikacji ani zachowania kopii systemowych Androida na urządzeniu.

### Zakres potwierdzenia po run #55

Potwierdzono powodzenie builda i kontroli CI w run #55.

Nie należy utożsamiać tego wyniku z:
- testem aktualizacji istniejącej instalacji (update-in-place),
- testem importu i odtworzenia ręcznego backupu JSON,
- testem zachowania kopii systemowych Androida na urządzeniu,
- testem instalacji APK #55 na urządzeniu.

Powyższe scenariusze pozostają niezweryfikowane.
