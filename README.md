# RITMO

Osobisty planer pracy i zarobków dla pracownika zmianowego (pierwszy profil: gastronomia). Aplikacja działa lokalnie, bez konta i bez chmury.

**Gałąź rozwoju:** `ritmo-develop`. PR #1 został scalony 1.01.2027. Gałąź `m0-a1` zachowano jako historyczną gałąź źródłową.

## Aplikacja

Kod znajduje się w katalogu [`napiwnik/`](napiwnik/): aplikacja na Androida napisana we Flutterze (Dart, SQLite przez `sqflite`). Nazwa wyświetlana to „Napiwnik”.

Obecny zakres funkcji (stan z `f39ac37`, zweryfikowany w kodzie):

- grafik zmian z szablonami, planowaniem zbiorczym i kopiowaniem tygodnia,
- wpisy napiwków: gotówka, karta, odliczenie, godziny, opcjonalny utarg (tylko informacyjnie),
- okres rozliczeniowy (tydzień, dwa tygodnie, miesiąc), dzień wypłaty, cel napiwków,
- statystyki i eksport CSV,
- kopia zapasowa JSON (wczytuje formaty v1 i v2).

Opis ekranów i sposobu użycia: [`napiwnik/README.md`](napiwnik/README.md).

## Budowanie

APK buduje workflow GitHub Actions [`napiwnik-build.yml`](.github/workflows/napiwnik-build.yml) po pushu na `ritmo-develop`, `main` lub (tymczasowo) `m0-a1`, przy zmianach w `napiwnik/` albo w samym pliku workflow. Workflow udostępnia również ręczne uruchomienie przez `workflow_dispatch`. Run #55 potwierdził udany build po integracji na `ritmo-develop`; nie stanowi to potwierdzenia wszystkich możliwych scenariuszy uruchomienia. Podpis APK jest realizowany w środowisku GitHub Actions `release-signing`, korzystającym z chronionych sekretów. Szczegóły konfiguracji zatwierdzania deploymentu nie są w tym dokumencie traktowane jako niezależnie zweryfikowane. Analizę i testy uruchamia [`napiwnik-checks.yml`](.github/workflows/napiwnik-checks.yml). Aktualny stan CI i podpisu: [`docs/development/RITMO_Phase_A_Android_Report.md`](docs/development/RITMO_Phase_A_Android_Report.md).

## Dokumentacja

Indeks dokumentacji: [`docs/README.md`](docs/README.md).

- Aktualna specyfikacja produktu: [`docs/product/RITMO_Product_Specification.md`](docs/product/RITMO_Product_Specification.md) (RITMO v1.3 Documentation Baseline, zakres zamrożony, czeka na formalne zatwierdzenie).
- Architektura i decyzje techniczne: [`docs/architecture/RITMO_Architecture_Technical_Decisions.md`](docs/architecture/RITMO_Architecture_Technical_Decisions.md).
- Plan prac (Etapy 1–3, kryteria akceptacji, pierwszy pakiet): [`docs/development/RITMO_Stages_1-3.md`](docs/development/RITMO_Stages_1-3.md).
- Historia: [`docs/history/`](docs/history/) (koncepcja v1.2, poprzednia treść README, changelog).

Poprzedni opis projektu (koncepcja 0.0.1: Kotlin, Jetpack Compose, Room, bez obliczeń) nie odpowiada obecnemu kodowi. Zachowano go w [`docs/history/RITMO_README_0.0.1_Kotlin_concept.md`](docs/history/RITMO_README_0.0.1_Kotlin_concept.md).

## Następny krok

M0, Etap 1 oraz fazy D, C i A zostały zaakceptowane. PR #1 scalono do `ritmo-develop` 1.01.2027. Integracja została wykonana; formalny odbiór Fazy I pozostaje osobną decyzją właściciela. Etap 2 nie jest rozpoczęty.
