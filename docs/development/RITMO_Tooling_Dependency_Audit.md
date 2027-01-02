# RITMO — audyt zależności i narzędzi

*Aktualizacja: 2027-01-02, pakiet P1 (PR #5, gałąź `tooling/p1`, niescalony).*

## 1. Stan przed P1 (`ritmo-develop`, 6d49fe6)

- Flutter z ruchomego kanału `stable` (build #55: 3.50.4 wg raportu Fazy A).
- Brak `pubspec.lock`, `intl: any`.
- Na PR tylko analiza i testy; build Androida dopiero po scaleniu.
- Folder `android/` generowany w CI przez `flutter create`.

## 2. Zmiany P1

| Obszar | Zmiana | Stan w PR #5 |
|---|---|---|
| Flutter | `environment.flutter: "3.50.4"`, czytany przez oba workflow | wdrożone |
| intl | `0.20.3` | wdrożone |
| Lockfile | `napiwnik/pubspec.lock`, `--enforce-lockfile` w obu workflow | wdrożone |
| `flutter create` | `--no-pub`, lockfile zapisywany i przywracany | wdrożone |
| Build na PR | `flutter build apk --release` w `checks` | wdrożone |

`napiwnik-build.yml` nie uruchamia się na PR: jego zmiany zweryfikuje dopiero build po scaleniu.

Próbny build w `checks` używa klucza debug i szablonu Androida bez konfiguracji kopii,
etykiety i ikony. Nie zastępuje kontroli APK w `napiwnik-build.yml`.

## 3. Diagnoza błędu lockfile (CI #127)

- Objaw: `flutter pub get --enforce-lockfile` kończył się kodem 65 („Would change 86 dependencies”).
- Przyczyna: `flutter create`, mimo `--no-pub`, nadpisywał `pubspec.lock` krótkim plikiem
  z kilkoma pakietami SDK (format JSON); hash przed i po był różny.
- Test: bez przywrócenia pliku kod 65; po przywróceniu lockfile z repo kod 0, hash bez zmian.
- Poprawka: kopia `pubspec.lock` przed `flutter create` i przywrócenie po nim.

Lockfile wygenerował tymczasowy workflow na Flutterze 3.50.4. Tymczasowe workflow
i raport diagnozy usunięto z gałęzi.

## 4. Pakiety bezpośrednie

Wersje nowsze wg komunikatów `pub get` z diagnozy (2.01.2027).

| Pakiet | W lockfile | Nowsza dostępna |
|---|---|---|
| share_plus | 9.0.0 | 13.3.1 |
| file_picker | 8.0.7 | 13.6.3 |
| fl_chart | 0.68.0 | 1.3.2 |
| flutter_lints (dev) | 4.0.0 | 6.0.0 |
| sqflite_common_ffi (dev) | 2.3.5 | 2.4.8 |
| flutter_plugin_android_lifecycle (override) | 2.0.24 | 2.0.35 |

Dla `sqflite`, `path`, `path_provider`, `shared_preferences`, `crypto`, `intl`
i `timezone` pub nie zgłosił nowszej wersji.

- `dependency_overrides` dla `flutter_plugin_android_lifecycle` dodano w 074522a zamiast kroku
  z `compileSdk`. Hipoteza: po aktualizacji `file_picker` da się go usunąć.
- Build #55 ostrzegał, że `share_plus` stosuje Kotlin Gradle Plugin.

## 5. Dalsze kroki (każdy za osobną zgodą)

1. P2: skrypt kontroli APK w jednym pliku, przypięcie akcji do SHA, `permissions`,
   usunięcie wyzwalacza `m0-a1`, ostrzeżenia analizy jako błędy, Dependabot.
2. P3: `share_plus`, `file_picker`, `fl_chart` — osobne PR i test na telefonie.
3. Później: folder `android/` w repozytorium.

## Status

**P1 gotowy do przeglądu, niescalony.** Cały audyt pozostaje otwarty: nie sprawdzono
zgodności nowszych wersji ani znanych luk bezpieczeństwa. Wyniki CI są widoczne w PR.

## P2 (gałąź `tooling/p2`, do przeglądu)

- Kontrola APK w jednym pliku `napiwnik/tool/check_apk.py`; job `verify` ma `contents: read`.
- Akcje przypięte do SHA; wersje z Node.js 24. `upload-artifact` i `download-artifact`
  zweryfikuje dopiero build po scaleniu.
- Usunięty wyzwalacz `m0-a1`; ostrzeżenia analizy blokują, informacje nie.
- Dependabot zacznie działać po przeniesieniu konfiguracji na `main`.
- Poza P2: przestarzałe API (`material.dart`, lokalizacje, `value`, `withOpacity`)
  oraz ostrzeżenie Kotlin Gradle Plugin w `share_plus` (P3).
