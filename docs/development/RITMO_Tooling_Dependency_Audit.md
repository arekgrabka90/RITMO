# RITMO — audyt zależności i narzędzi

*Aktualizacja: 2027-01-02, pakiet P1 (gałąź `tooling/p1`, niescalona).*

## 1. Stan przed P1 (`ritmo-develop`, 6d49fe6)

- Flutter z ruchomego kanału `stable` (build #55: 3.50.4 wg raportu Fazy A).
- Brak `pubspec.lock`, `intl: any`.
- Na PR tylko analiza i testy; build Androida dopiero po scaleniu.
- Folder `android/` generowany w CI przez `flutter create`.

## 2. Zmiany P1

| Obszar | Zmiana | Stan |
|---|---|---|
| Flutter | `environment.flutter: "3.50.4"` w `pubspec.yaml` | `checks`: wdrożone; `napiwnik-build.yml`: do zrobienia |
| intl | `0.20.3` | wdrożone |
| Lockfile | `napiwnik/pubspec.lock` w repo | `checks` wymusza `--enforce-lockfile`; build: do zrobienia |
| Build na PR | `flutter build apk --release` w `checks` | wdrożone |

Lockfile wygenerował tymczasowy workflow na Flutterze 3.50.4; workflow usunięto.

Próbny build w `checks` używa klucza debug i szablonu Androida bez konfiguracji kopii,
etykiety i ikony. Nie zastępuje kontroli APK w `napiwnik-build.yml`.

## 3. Pakiety bezpośrednie (z lockfile)

| Pakiet | W repo | Najnowsza znaleziona (2.01.2027) |
|---|---|---|
| share_plus | 9.0.0 | 13.x |
| file_picker | 8.0.7 | 13.6.1 |
| fl_chart | 0.68.0 | 1.3.2 |
| sqflite | 2.4.8 | nie sprawdzono |
| path_provider | 2.1.7 | nie sprawdzono |
| shared_preferences | 2.5.6 | nie sprawdzono |
| path | 1.9.1 | nie sprawdzono |
| crypto | 3.0.8 | nie sprawdzono |

- `crypto` jest używany w `restore.dart`, `fl_chart` w `stats.dart`, `share_plus` w `export.dart`,
  `file_picker` w `settings.dart`.
- `dependency_overrides: flutter_plugin_android_lifecycle 2.0.24` dodano w 074522a zamiast kroku
  z `compileSdk`. Hipoteza: po aktualizacji `file_picker` da się go usunąć.
- Build #55 ostrzegał, że `share_plus` stosuje Kotlin Gradle Plugin.

## 4. Dalsze kroki (każdy za osobną zgodą)

1. P2: skrypt kontroli APK w jednym pliku, przypięcie akcji do SHA, `permissions`,
   usunięcie wyzwalacza `m0-a1`, ostrzeżenia analizy jako błędy, Dependabot.
2. P3: `share_plus`, `file_picker`, `fl_chart` — osobne PR i test na telefonie.
3. Później: folder `android/` w repozytorium.

## Status

**Nieukończony.** Nie wykonano `flutter pub outdated`; wersje „nie sprawdzono” wymagają weryfikacji.
Wynik CI dla P1 jest widoczny w PR, a nie w tym dokumencie.
