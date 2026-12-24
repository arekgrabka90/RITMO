# RITMO: plan weryfikacji `allowBackup`, `applicationId` i manifestu Androida (wersja 2)

*Plan z 10.12.2026 (zastępuje wersję z 8.12.2026) · gałąź `m0-a1` · **plan wykonany częściowo w Fazie A (A1 i A2, 20–22.12.2026): wyniki w §10***

Dokument roboczy. Dotyczy D14-K13 (prywatność plików roboczych restore), D7 (nie zmieniać identyfikatorów), D6 (CI i Flutter) i pozycji „Niezweryfikowane” w audycie E1. Oznaczenia: **Z** = zweryfikowane w repozytorium, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta.

**Aktualizacja 22.12.2026:** treść §1–§9 to plan z 10.12.2026 (stan sprzed Fazy A); m.in. zdanie o niedozwolonej zmianie `applicationId` (§5) i hipotezy w §1 i §4 są nieaktualne. W razie sprzeczności obowiązują §10 i `RITMO_Decisions_Register.md`.

## 1. Co wiemy (Z, plik `.github/workflows/napiwnik-build.yml`)

- Folder `android/` **nie jest w repozytorium**. Powstaje w CI poleceniem `flutter create --org pl.napiwnik --project-name napiwnik --platforms=android .`, po czym `lib`, `test` i `pubspec.yaml` są przywracane.
- Flutter z kanału `stable` **bez przypiętej wersji**, więc szablon projektu i manifestu zależy od wersji z dnia budowy.
- Jedyna znana zmiana manifestu w CI: `sed` ustawiający etykietę `Napiwnik`. Workflow nie dotyka `allowBackup`.
- Numer wersji z `--build-number=${{ github.run_number }}`. Podpis APK przez `apksigner`.
- **PR #2** (scalony do `m0-a1` 5.12.2026, wg listy PR, nie przeze mnie) dotyczy stałego klucza wydania („permanent RITMO release signing”), z kluczem w sekretach. Bieżąca treść workflow nie była ponownie czytana w tej sesji pod kątem szczegółów podpisu (**N**).
- Z argumentów `--org` i `--project-name` wynika **oczekiwany** `applicationId` `pl.napiwnik.napiwnik` (hipoteza do potwierdzenia na artefakcie).

## 2. Zakres weryfikacji (tylko odczyt, bez zmiany APK)

| Nr | Co sprawdzamy | Gdzie jest prawda | Czego NIE zmieniamy |
| --- | --- | --- | --- |
| V1 | `applicationId` | scalony manifest w APK (`package`) | identyfikatora (D7) |
| V2 | `allowBackup`, `fullBackupContent`, `dataExtractionRules` | element `application` scalonego manifestu w APK | niczego w manifeście |
| V3 | lista uprawnień i elementów wtyczek | scalony manifest w APK | zależności |
| V4 | `minSdk`, `targetSdk`, `versionCode`, `versionName` | APK | — |
| V5 | podpis (certyfikat, skrót) | APK | klucza ani sekretów |
| V6 | wersja Fluttera i szablonu | wynik `flutter --version` w tym samym przebiegu | przypięcia (D6, osobna decyzja) |

Źródłem prawdy jest **scalony manifest w zbudowanym APK**, bo tylko on zawiera wpisy dodane przez wtyczki (`file_picker`, `share_plus`, `path_provider`, `sqflite`). Wygenerowany manifest i pliki Gradle w projekcie są tylko pomocnicze.

## 3. Metody wykonania (do wyboru, żaden wariant nie jest uruchomiony)

| Opcja | Opis | Zmiana CI? | Widoczność wyniku dla asystenta | Uwagi |
| --- | --- | --- | --- | --- |
| **A** | nowy workflow wyłącznie ręczny (`workflow_dispatch`), pobiera APK z ostatniego udanego przebiegu i wykonuje V1–V5; osobne zadania asercyjne (np. `assert-application-id`) | **tak** (nowy plik, zgoda właściciela) | status zadań (czerwone gdy wartość inna niż oczekiwana), podsumowanie czytelne dla właściciela | nie zmienia budowy; wymaga ustalenia oczekiwanych wartości przed uruchomieniem |
| **B** | dodatkowy krok tylko-odczytowy w `napiwnik-build.yml` po budowie | **tak** (zmiana workflow budowy) | jw. | prostsze, ale wydłuża każdy build i dotyka workflow budowy |
| **C** | odczyt lokalny przez właściciela (APK pobrany z artefaktu, narzędzia Android lokalnie, np. w Termux) | **nie** | wyniki przekazuje właściciel | brak zmian w repo; zależy od dostępności narzędzi na telefonie (**N**) |

Asystent **nie czyta logów** GitHub Actions, więc w A i B wartości do porównania muszą być ustalone z góry, a pełne wyniki widzi właściciel w interfejsie GitHub.

## 4. Oczekiwane wyniki i ich znaczenie

| Pozycja | Oczekiwanie (hipoteza, **N**) | Jeśli inny wynik |
| --- | --- | --- |
| `applicationId` | `pl.napiwnik.napiwnik` | niezgodność z zainstalowaną aplikacją oznacza, że nowe APK nie zastąpi starej (D7: nie zmieniać identyfikatora, więc różnicę należy wyjaśnić i nie „naprawiać” bez Twojej zgody) |
| `allowBackup` | atrybut nieobecny (domyślnie kopia systemowa włączona), brak `dataExtractionRules` | `false` wcześniej ustawione przez szablon albo wtyczkę zmienia ocenę ryzyka (nie wymaga łatania); `true` jawnie: jak nieobecny |
| uprawnienia | brak `INTERNET` w wersji wydania (aplikacja bez konta i chmury); możliwe wpisy wtyczek (np. dostęp do plików, dostawca plików do udostępniania) | `INTERNET` albo szerokie uprawnienia do plików to znalezisko do osobnej oceny |
| `minSdk`, `targetSdk` | wg szablonu Fluttera z dnia budowy | zmiana między buildami potwierdza ryzyko braku przypięcia (D6) |
| podpis | klucz stały z PR #2, nie debug | podpis debug na artefakcie wydania oznacza, że sekrety nie działają; zmiana klucza między buildami uniemożliwia aktualizację zainstalowanej aplikacji bez odinstalowania |
| wersja Fluttera | zapisana w wyniku | sama informacja do D6 |

## 5. Warianty po weryfikacji i ich konsekwencje (decyzja D27, Open)

Pliki robocze restore mają **tę samą wrażliwość co baza** (pełne dane, w tym notatki), więc pytanie jest produktowe: czy system Android może kopiować dane aplikacji poza telefon.

| Wariant | Co zmienia | Konsekwencje |
| --- | --- | --- |
| **W1: zostawić (kopia systemowa włączona)** | niczego w APK | **Za:** dane wracają na nowym telefonie bez kopii ręcznej. **Przeciw:** dane (niezaszyfrowane) trafiają poza telefon, a tekst w Ustawieniach „wszystkie dane są tylko na tym telefonie” przestaje być prawdziwy i trzeba go zmienić (dokumentacja i UI). Zachowanie zależy od wersji Androida (**N**). |
| **W2: wyłączyć kopię systemową** (`allowBackup=false`, krok w workflow jak przy etykiecie) | zmiana manifestu w CI | **Za:** zgodne z tekstem w Ustawieniach, mniejsze ryzyko wycieku. **Przeciw:** brak automatycznego przywrócenia danych na nowym telefonie, więc kopie JSON stają się jedyną drogą (wymaga przypominania o kopii, patrz errata nr 2). Dokładne zachowanie przy przenoszeniu między telefonami zależy od wersji Androida (**N**). Wymaga zgody na zmianę CI i testu na urządzeniu. |
| **W3: włączona z wyłączeniami** (reguły XML wskazujące, co kopiować) | nowe pliki XML generowane w CI | **Za:** można kopiować np. bazę, pomijając pliki robocze. **Przeciw:** największy koszt utrzymania; ma mały sens, bo baza jest tak samo wrażliwa jak pliki robocze. |

Każda zmiana APK po decyzji to osobny pakiet, osobna zgoda i test na urządzeniu. **Zmiana `applicationId` jest niedozwolona** (D7).

## 6. Przypięcie Fluttera (D6): warianty

| Wariant | Opis | Konsekwencje |
| --- | --- | --- |
| **F0: bez zmian** | `stable` ruchomy | brak kosztu; wyniki weryfikacji i generowanie kodu (np. przyszłe `gen-l10n`) mogą się zmienić bez zmian w repo |
| **F1: przypięta dokładna wersja** w kroku konfiguracji Fluttera | powtarzalne budowy | wymaga zmiany workflow i okresowej, ręcznej aktualizacji |
| **F2: przypięcie plus zaplanowane aktualizacje** | j.w. z regularnym sprawdzaniem nowych wersji | więcej pracy utrzymaniowej |

Wszystkie warianty F1 i F2 zmieniają CI (wymagają zgody). Obecnie wersja używana w CI jest **nieznana** (logi nieczytelne dla asystenta, N). Jeśli zdecydujesz się na weryfikację (A lub B), zapisanie wyniku `flutter --version` (V6) rozwiąże to bez przypinania.

## 7. Ryzyka

- Wynik dotyczy konkretnej wersji Fluttera i może się zmienić przy następnym buildzie (bez F1).
- Odczyt APK dowodzi konfiguracji, a nie zachowania kopii systemowej na telefonie.
- Opcje A i B są zmianami CI i wymagają Twojej zgody. Do czasu zgody nic nie jest dodane. Opcja C nie zmienia repozytorium.
- Rozbieżność podpisu między buildami (PR #2) może uniemożliwić aktualizację zainstalowanej aplikacji; przed instalacją buildów z innym kluczem warto mieć kopię JSON.

## 8. Decyzje wymagane od właściciela

1. Metoda: A, B, C albo odroczenie.
2. Oczekiwany `applicationId` (potwierdzenie, że to identyfikator zainstalowanej aplikacji) i oczekiwany certyfikat podpisu.
3. **D27:** W1, W2 albo W3 (po poznaniu wyniku V2).
4. D6: F0, F1 albo F2.

## 9. Czego ten dokument nie robi

Nie uruchamia workflow, nie zmienia CI, manifestu ani APK, nie wybiera wariantu i nie rozpoczyna Etapu 2.

## 10. Wyniki wykonania (A1 i A2, 20–22.12.2026)

Wykonano wariant metody B w postaci jednorazowej, niescalonej gałęzi `ci/android-verify` (workflow na `m0-a1` nie został zmieniony); szczegóły i dowody: `RITMO_Phase_A_Android_Report.md`. Wyniki przebiegów odczytał właściciel w GitHub Actions (asystent nie czyta logów).

| Nr | Wynik | Status |
| --- | --- | --- |
| V1 `applicationId` | stary APK (run `47881425076`): `pl.napiwnik.napiwnik`; nowy APK (run #52): `app.ritmo.mobile` | Z |
| V2 `allowBackup` i reguły | A1 (run #50): `allowBackup` nieustawiony; A2 (run #52): `allowBackup=false`, `dataExtractionRules` (`cloud-backup`, `device-transfer`) i `fullBackupContent` z 9 domenami i `path="."`, sprawdzone w skompilowanym APK | Z (konfiguracja); zachowanie na urządzeniu N |
| V3 uprawnienia | wynik w podsumowaniu joba `verify`, nie przekazany asystentowi | N |
| V4 wersje | `versionCode` 50 (run #50) i 52 (run #52); `minSdk` i `targetSdk` nie przekazane asystentowi | Z (`versionCode`); N (`minSdk`, `targetSdk`) |
| V5 podpis | SHA-256 nowego certyfikatu `16:A7:95:D7:5B:B6:BC:99:D4:2B:F4:5F:8C:B5:0A:4B:E7:0A:D2:1E:85:22:66:D5:7D:22:6A:8E:4E:ED:52:45`; zgodny w runach #50 i #52; inny niż w runie `47881425076` | Z |
| V6 wersja Fluttera | nie zapisana w A1 i A2; D6 bez zmian | N |

- **D27 (Accepted 20.12.2026):** wariant W2 rozszerzony: `allowBackup="false"`, `dataExtractionRules`, `fullBackupContent`, dziewięć jawnych domen, `path="."`. Sekcja `device-transfer` jest potrzebna, bo według dokumentacji Androida 12 `allowBackup="false"` nie wyłącza przenoszenia między urządzeniami na urządzeniach niektórych producentów. Bez sekcji `cross-platform-transfer` (brak wersji iOS): ryzyko szczątkowe.
- **D7 (Application ID):** `app.ritmo.mobile` zatwierdzony 20.12.2026 (odstępstwo od rekomendacji D7-A; baza v1.3 bez zmian).
- `path="./"` odrzucił Android Lint (`lintVitalRelease`, run #51, domeny `database` i `sharedpref`); obowiązuje `path="."`.
- **Ograniczenia:** konfiguracja zweryfikowana w APK z CI, a nie na urządzeniu (kopia w chmurze i transfer między telefonami nie były testowane); aktualizacja w miejscu nie była testowana; dostępność `app.ritmo.mobile` w Google Play i rejestracja nazwy pakietu nie zostały sprawdzone.
