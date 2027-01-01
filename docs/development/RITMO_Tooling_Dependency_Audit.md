# RITMO — przegląd wersjonowania Fluttera i zależności

*Raport diagnostyczny, przygotowany lokalnie: 2027-01-01.*

## 1. Flutter w środowisku lokalnym

```text
Flutter nie jest dostepny w Termuxie.
```

Wynik lokalny może różnić się od środowiska GitHub Actions.

## 2. Flutter w CI

Ostatni potwierdzony build #55 używał Fluttera 3.50.4.
Workflow korzysta z kanału `stable`, bez jawnego przypięcia wersji.

**Rekomendacja:** rozważyć przypięcie wersji Fluttera w osobnym, zatwierdzonym pakiecie D6.
Nie zmieniać wersji automatycznie w ramach tego raportu.

## 3. pubspec.yaml

```yaml
name: napiwnik
description: Lokalny dziennik napiwków (bez konta, bez chmury).
publish_to: "none"
version: 0.1.0+1

environment:
  sdk: ">=3.3.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: any
  sqflite: ^2.3.3
  path: ^1.9.0
  path_provider: ^2.1.3
  shared_preferences: ^2.2.3
  fl_chart: ^0.68.0
  share_plus: ^9.0.0
  file_picker: ^8.0.0
  crypto: ^3.0.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  # Tylko testy: prawdziwa baza SQLite na komputerze (testy migracji i Store), bez wpływu na aplikację.
  sqflite_common_ffi: ^2.3.3
  # Tylko PoC D1 (test/poc/), bez wpływu na aplikację: strefy IANA i DST. Do `dependencies` trafi
  # dopiero w Etapie 2, po osobnej zgodzie.
  timezone: ">=0.9.4 <1.0.0"

flutter:
  uses-material-design: true

dependency_overrides:
  flutter_plugin_android_lifecycle: 2.0.24
```

## 4. pubspec.lock

Status: brak w repozytorium.

Brak lockfile w aplikacji może powodować różnice w rozwiązaniu zależności
pomiędzy kolejnymi buildami. Przed decyzją należy sprawdzić, czy plik jest
celowo ignorowany oraz ustalić politykę wersjonowania zależności.

## 5. Wynik flutter pub outdated

```text
Nie wykonano flutter pub outdated.
```

## 6. Zalecenia do osobnej decyzji

1. Ustalić konkretną wersję Flutter SDK dla CI.
2. Zweryfikować politykę `pubspec.lock`.
3. Przejrzeć pakiety z dostępnymi aktualizacjami.
4. Aktualizować zależności pojedynczymi, testowalnymi zmianami.
5. Nie wykonywać `flutter pub upgrade` bez przeglądu diffu i testów.
6. Zweryfikować kompatybilność `share_plus` z przyszłymi wersjami Fluttera
   i Kotlin Gradle Plugin.

**Ten raport nie aktualizuje żadnej zależności ani wersji SDK.**

## Status audytu

**Status: NIEUKOŃCZONY — raport diagnostyczny.**

Ograniczenia:
- Flutter nie był dostępny lokalnie w Termuxie.
- `flutter pub outdated` nie został wykonany.
- Nie uzyskano lokalnej listy dostępnych aktualizacji zależności.
- Brak `pubspec.lock` został zaobserwowany, ale nie rozstrzygnięto,
  czy jest to zamierzona polityka repozytorium.

Nie należy na podstawie tego raportu twierdzić, że przeprowadzono
pełny audyt aktualności lub kompatybilności pakietów.

Do zamknięcia audytu potrzebne jest środowisko z odpowiednią wersją
Flutter SDK i wykonanie kontroli zależności bez ich automatycznej aktualizacji.
