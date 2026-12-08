# RITMO: plan weryfikacji `allowBackup`, `applicationId` i manifestu Androida

*Plan z 8.12.2026 · gałąź `m0-a1` · **tylko plan, nic nie zostało wdrożone ani zmienione w CI***

Dokument roboczy. Dotyczy D14-K13 (prywatność plików roboczych restore), D7 (nie zmieniać identyfikatorów) i pozycji „Niezweryfikowane” w audycie E1 (§6). Oznaczenia: **Z** = zweryfikowane w repozytorium, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta.

## 1. Co wiemy (Z)

Z pliku `.github/workflows/napiwnik-build.yml`:

- Folder `android/` **nie jest w repozytorium**. Powstaje w CI poleceniem `flutter create --org pl.napiwnik --project-name napiwnik --platforms=android .`, po czym kod aplikacji, testy i `pubspec.yaml` są przywracane.
- Flutter jest z kanału `stable` **bez przypiętej wersji**, więc szablon wygenerowanego manifestu może się zmieniać z wersją Fluttera.
- Jedyna znana zmiana manifestu w CI: `sed` ustawiający `android:label="Napiwnik"`. Wartości `allowBackup` workflow nie dotyka.
- Numer wersji: `--build-number=${{ github.run_number }}`. Podpis: własny klucz z sekretów (`apksigner`) albo klucz debug (z ostrzeżeniem w logu).
- Z argumentów `--org` i `--project-name` **wynika oczekiwany** `applicationId` `pl.napiwnik.napiwnik` (Rekomendacja: traktować jako hipotezę do potwierdzenia na artefakcie, nie jako fakt).

## 2. Czego nie wiemy (N)

1. Wartość `android:allowBackup` w manifeście w APK. Hipoteza: szablon nie ustawia atrybutu, więc obowiązuje domyślna wartość Androida (kopia włączona). **Niezweryfikowane.**
2. Rzeczywisty `applicationId`, `versionCode`, `minSdk` i `targetSdk` w APK.
3. Pełna lista uprawnień i elementów po scaleniu manifestów wtyczek (`file_picker`, `share_plus`, `path_provider`, `sqflite`), czyli czego naprawdę jest w APK.
4. Czy podpisanie jest własnym kluczem (a nie debug) na artefakcie z CI.
5. Zachowanie kopii systemowej Androida dla danych aplikacji (baza w katalogu baz, pliki robocze restore w katalogu dokumentów) i jak to zależy od wersji systemu (`dataExtractionRules`).

## 3. Ważna obserwacja dla decyzji (Z, odczyt kodu)

Pliki robocze restore (`restore-source`, `pre-restore`, `pre-restore-settings`) mają **tę samą wrażliwość co baza** (pełne dane, w tym notatki). Wyłączenie z kopii systemowej samych plików roboczych dawałoby mały zysk, jeśli baza jest w tej kopii. Prawdziwe pytanie jest produktowe: **czy aplikacja bez konta i chmury ma pozwalać systemowi Android na automatyczną kopię swoich danych?** Za: użytkownik odzyskuje dane na nowym telefonie. Przeciw: dane (niezaszyfrowane) trafiają poza telefon wbrew zapisowi „wszystkie dane są tylko na tym telefonie” w Ustawieniach. Taka decyzja jest osobna (Propozycja numeracji **D27**, Open) i **należy do właściciela**.

## 4. Plan weryfikacji (tylko odczyt, bez zmiany zachowania APK)

**Źródło prawdy:** scalony manifest wewnątrz zbudowanego APK, bo tylko on zawiera wpisy wtyczek. Wygenerowany manifest i pliki Gradle są tylko pomocnicze.

**Krok A: odczyt z APK** (narzędzia Android build-tools dostępne na runnerze: `aapt2`/`apkanalyzer`; ten sam katalog `build-tools` jest używany w workflow przez `apksigner`):

- `aapt2 dump badging <apk>`: `package`, `versionCode`, `versionName`, `sdkVersion`, `targetSdkVersion`, `uses-permission`, `application-label`;
- `aapt2 dump xmltree --file AndroidManifest.xml <apk>`: atrybuty elementu `application`, w tym obecność i wartość `android:allowBackup`, `android:fullBackupContent`, `android:dataExtractionRules`;
- `apksigner verify --print-certs <apk>`: podpis (własny klucz czy debug).

**Krok B: odczyt pomocniczy:** `android/app/src/main/AndroidManifest.xml` i `android/app/build.gradle(.kts)` po kroku `flutter create`, oraz wersja Fluttera (`flutter --version`), żeby zapisać, z jakiej wersji szablonu to pochodzi.

**Kryteria (propozycja):**

| Nr | Kryterium |
| --- | --- |
| V1 | `applicationId` w APK równy oczekiwanej wartości (D7: nie zmieniać, więc równy wartości dotychczasowej instalacji właściciela). |
| V2 | Znana i zapisana wartość `allowBackup` (obecna, nieobecna, true/false) z wersją Fluttera. |
| V3 | Lista uprawnień zapisana i zgodna z oczekiwaniem (aplikacja bez konta i chmury: brak `INTERNET` w wersji release; do potwierdzenia). |
| V4 | `minSdk` i `targetSdk` zapisane. |
| V5 | Podpis własnym kluczem na artefakcie z CI. |
| V6 | Wynik zapisany w dokumentacji (D14-K13 rozstrzygnięte: wartość znana, decyzja D27 podjęta lub odrzucona). |

## 5. Sposób wykonania (wymaga zgody właściciela na zmianę CI)

Asystent **nie czyta logów** GitHub Actions (znane ograniczenie), więc plan zakłada wyniki widoczne jako stan zadań:

- **Opcja A (Rekomendacja):** nowy workflow tylko ręcznie uruchamiany (`workflow_dispatch`), który pobiera APK z ostatniego udanego przebiegu `Napiwnik APK` i wykonuje krok A. Ma osobne zadania: `report` (zawsze zielone, wypisuje wyniki do podsumowania zadania, czytelnego dla właściciela w interfejsie GitHub) oraz zadania asercyjne, np. `assert-application-id`, `assert-allow-backup`, `assert-permissions`, `assert-signature`, z których każde kończy się czerwono, gdy wartość nie zgadza się z oczekiwaną. Dzięki temu stan każdego kryterium jest widoczny dla asystenta jako status zadania. Nie zmienia budowy ani podpisu APK.
- **Opcja B:** dodatkowy krok tylko-odczytowy w `napiwnik-build.yml` po `flutter build apk`. Prostsze, ale zmienia workflow budowy i wydłuża każdy build.

Wartości oczekiwane do zadań asercyjnych muszą być ustalone przed uruchomieniem (po decyzji właściciela): `applicationId` (V1) i polityka `allowBackup` (D27).

## 6. Jak można zmienić `allowBackup` (tylko jeśli D27 tego wymaga, osobny pakiet)

- **Wyłączyć kopię systemową:** krok `sed` w workflow, analogiczny do kroku z etykietą (atrybut `android:allowBackup="false"` w elemencie `application`). Skutek: dane aplikacji nie są kopiowane przez system, w tym przy przenoszeniu na nowy telefon (**dokładne zachowanie zależy od wersji Androida, Niezweryfikowane**).
- **Zostawić włączoną:** bez zmian, z jawnym zapisem w dokumentacji i w tekście Ustawień, że system może robić kopię.
- **Włączoną z wyłączeniami** (reguły `fullBackupContent`/`dataExtractionRules`): wymaga plików XML w `android/` generowanych w CI i ma sens tylko, gdy w kopii mają zostać wybrane elementy. Największy koszt utrzymania.

Każda zmiana APK po tej decyzji wymaga własnego pakietu, zgody i testu na urządzeniu. Zmiana `applicationId` jest niedozwolona (D7), bo uniemożliwiłaby aktualizację zainstalowanej aplikacji.

## 7. Ryzyka

- Flutter `stable` bez przypięcia: wynik weryfikacji dotyczy konkretnej wersji Fluttera i może się zmienić przy następnym buildzie (powiązane z D6). Dlatego wynik musi zapisywać wersję Fluttera.
- Odczyt APK nie dowodzi zachowania kopii systemowej na telefonie właściciela. Dowodzi tylko konfiguracji.
- Nowy workflow jest zmianą CI, więc wymaga Twojej zgody. Do czasu zgody nic nie jest dodane.

## 8. Decyzje wymagane od właściciela

1. Zgoda na dodanie tylko-odczytowego workflow (opcja A) albo kroku (opcja B), albo odroczenie.
2. Oczekiwany `applicationId` (potwierdzenie, że to identyfikator zainstalowanej u Ciebie aplikacji).
3. **D27:** polityka kopii systemowej (wyłączyć / zostawić / zostawić z wyłączeniami).
4. Czy przypiąć wersję Fluttera (D6) przed lub razem z weryfikacją.
