# RITMO D21: język aplikacji i ustawienia regionalne (propozycja techniczna)

*Propozycja z 10.12.2026 · gałąź `m0-a1` · **status: Open, bez decyzji, bez implementacji, bez zmian kodu***

Dokument roboczy rozszerzający D21 (wcześniej „język interfejsu i formaty”) na pełne przygotowanie RITMO do rynku międzynarodowego, wg poleceń właściciela z 10.12.2026. Nie zmienia bazy v1.3. Oznaczenia: **Z** = zweryfikowane w kodzie w tej sesji, **N** = niezweryfikowane (z wiedzy ogólnej o Flutterze, do sprawdzenia przed wdrożeniem), **Rekomendacja** = propozycja asystenta, a nie decyzja.

## 1. Wymagania właściciela (krótko)

- Dwa **niezależne** obszary: **język interfejsu** i **region użytkownika** (kraj, lokalizacja, waluta, formaty daty, czasu i liczb, pierwszy dzień tygodnia, strefa czasowa).
- Język wybiera użytkownik. Pierwszy: polski; planowane: angielski i hiszpański; architektura bez ograniczeń do trzech języków.
- **Język nie wymusza kraju ani waluty.** Przykład: interfejs po angielsku, mieszkanie w Polsce, rozliczenie w PLN.
- Aplikacja może **proponować** ustawienia regionalne z lokalizacji, ale użytkownik może je zmienić ręcznie.
- Bez założeń: PLN, polski format daty, poniedziałek jako pierwszy dzień tygodnia.

## 2. Stan obecny (Z, odczyt kodu)

- Aplikacja jest **tylko po polsku**: `supportedLocales: [Locale('pl')]`, `locale: Locale('pl')`, `initializeDateFormatting('pl')`, daty przez `DateFormat(..., 'pl')`.
- Teksty użytkownika są **wpisane w kodzie** w wielu plikach (ekrany, `labels.dart`, formularze, komunikaty). Liczby tekstów nie ustalono (N).
- **Ręczna polska odmiana** liczb: `fmtDays`, `fmtShiftCount`, `_offsetLabel` („1 dzień”, „3 dni”), nazwy dni tygodnia jako stałe (`weekdayNames`, `weekdayShort`). Te miejsca nie działają w innych językach.
- Pieniądze: całkowite **grosze**, „zł” w tekstach i formatowaniu (`fmtMoney`, sufiksy „zł” i „zł/h” w oknach).
- Pierwszy dzień tygodnia: już ustawienie użytkownika `weekStartDay` (domyślnie poniedziałek), zapisywane w kopii.
- Ustawienia typu motyw, cel czy dzień wypłaty leżą w SharedPreferences.

## 3. Dwa obszary: pola i miejsce przechowywania

| Pole | Obszar | Magazyn | W kopii JSON? | Domyślna wartość / propozycja |
| --- | --- | --- | --- | --- |
| `ui_language` (tag BCP 47, np. `pl`, `en`, `es`) | język | SharedPreferences (ustawienie urządzenia) | **nie** | „Systemowy”: najbliższy obsługiwany język telefonu, inaczej język zapasowy |
| `country` (ISO 3166-1 alpha-2) | region | profil | tak (format v3, D18) | propozycja z lokalizacji, potwierdzana przez użytkownika |
| `currency` (ISO 4217) | region | profil | tak | propozycja z kraju, zmienialna |
| `timezone_id` (IANA, D1) | region | profil | tak | propozycja z kraju, `Europe/Warsaw` tylko jako domyślna dla Polski |
| `format_locale` (tag BCP 47, formaty daty, czasu i liczb) | region | profil | tak | z kraju, **niezależny od języka interfejsu** |
| `week_start` (istniejące `weekStartDay`) | region | jak dotychczas | tak (już jest) | z regionu (N: źródło danych, D23), zawsze zmienialny |
| `time_format` (24 h / 12 h) | region | profil | tak | z `format_locale`, zmienialny |

Zasady (**Rekomendacja**):

1. **Żadne pole języka nie zmienia pól regionu** i odwrotnie. Zmiana języka nie dotyka waluty, kraju, strefy ani formatów.
2. Każde pole regionu można zmienić osobno, z przyciskiem „użyj propozycji”. Propozycja nigdy nie zapisuje się po cichu: użytkownik ją potwierdza przy pierwszym uruchomieniu albo w Ustawieniach.
3. `format_locale` jest osobnym polem, bo użytkownik z angielskim interfejsem w Polsce może chcieć polskich formatów (`1 234,50`, `dd.MM.yyyy`).
4. Język interfejsu **nie** jest w kopii zapasowej (to ustawienie urządzenia); przywrócenie kopii z innego regionu zmienia region, a nie język. Region **jest** w kopii, co wymaga rozszerzenia formatu (D18, nowa wersja formatu).
5. Wykrywanie lokalizacji do propozycji: sama lokalizacja językowa telefonu (kraj w ustawieniach systemu) nie wymaga pluginu (N: kraj może być pusty). Strefa telefonu wymaga pluginu albo tabeli kraj→strefy (D20). Brak zgody na lokalizację GPS nie jest wymagany: wystarczy wybór z listy.

## 4. Propozycja techniczna wielojęzyczności dla Fluttera

### 4.1 Stos

| Opcja | Opis | Za | Przeciw |
| --- | --- | --- | --- |
| **A (Rekomendacja)** | oficjalne `flutter_localizations` + `intl` + pliki **ARB** + `flutter gen-l10n` | oficjalne, typowane klucze, ICU (liczba mnoga, `select`), parametry typowane, brak nowej zależności poza już używanymi | generowanie kodu zależy od wersji Fluttera (D6, patrz niżej) |
| B | `easy_localization` (JSON w assetach, ładowanie w czasie działania) | proste dodawanie plików | nowa zależność, mniej typowane klucze |
| C | `slang` (typowany generator) | typowane, wygodne API | nowa zależność, mniej standardowe |

### 4.2 Przechowywanie tłumaczeń

- Pliki `lib/l10n/app_<jezyk>.arb`, szablon `app_pl.arb` (polski jest pierwszym językiem), kolejne `app_en.arb`, `app_es.arb`. Dodanie języka = nowy plik ARB bez zmian w kodzie ekranów (po wygenerowaniu klas). Kod języka może mieć wariant (`pt_BR`, `zh_Hant`).
- Tłumaczenia **w aplikacji** (kompilowane), bez pobierania w czasie działania. Aplikacja działa offline i bez konta.
- `l10n.yaml` w katalogu projektu i `flutter: generate: true` w `pubspec.yaml`. Uwaga: workflow CI generuje projekt (`flutter create`) i przywraca `lib`, `test`, `pubspec.yaml`, więc `l10n.yaml` musi leżeć w `napiwnik/` obok `pubspec.yaml` (**N**: do sprawdzenia, że `flutter create` go nie nadpisuje) i **wersja Fluttera nie jest przypięta (D6)**, a miejsce wygenerowanych plików zależy od wersji. Przed wdrożeniem trzeba zdecydować, czy wygenerowane klasy są w repozytorium (stabilnie, więcej plików) czy generowane w CI.
- Nazwy języków w selektorze podane w **ich własnym języku** (Polski, English, Español) z tabeli niezależnej od języka interfejsu.

### 4.3 Wybór języka i język zapasowy

- `MaterialApp.locale` bierze `ui_language` ze `Store` (`null` = systemowy). Aplikacja już odświeża `MaterialApp` przy zmianie `themeMode` (`ListenableBuilder`), więc zmiana języka działa bez restartu tym samym mechanizmem (Z, odczyt `main.dart`).
- `supportedLocales` z wygenerowanej listy; `localeResolutionCallback` z łańcuchem: dokładny wariant → sam język → **język zapasowy**.
- **Język zapasowy (do decyzji):** A: angielski (po ukończeniu tłumaczenia), do tego czasu polski; B: zawsze polski (język szablonu). Brakujące klucze w języku nieszablonowym: oczekiwane wstawienie tekstu z szablonu (**N**, do sprawdzenia w wersji Fluttera używanej w CI).
- Selektor w Ustawieniach: „Systemowy” plus lista **tylko ukończonych** języków (100% kluczy). Nieukończone można ukryć albo oznaczyć jako beta.

### 4.4 Teksty dynamiczne i liczba mnoga

- **Żadnego sklejania tekstów** („” + liczba + „ dni”): kolejność słów i odmiana różnią się między językami. Każde zdanie to jeden komunikat z parametrami typowanymi (`int`, `double`, `DateTime`, tekst).
- Liczba mnoga przez ICU `plural` w ARB. Polski wymaga kategorii `one`, `few`, `many`, `other` (np. 1 dzień, 2–4 dni, 5 dni, ułamki), angielski `one`, `other`, hiszpański `one`, `many`, `other` (N: dokładne kategorie hiszpańskiego do sprawdzenia w `intl`). Obecne ręczne `fmtDays`, `fmtShiftCount`, `_offsetLabel` zastąpią komunikaty `plural`.
- `select` dla wariantów (np. rodzaj). Nazwy dni tygodnia i miesiący: `DateFormat` z `format_locale`, a nie stałe tablice.
- Teksty z danych użytkownika (nazwy miejsc pracy, notatki) **nie są tłumaczone**. Teksty domyślne zapisane w bazie (np. „Bez miejsca”) trzeba traktować jako tłumaczone w warstwie wyświetlania, a nie zapisywać w języku z chwili zapisu.
- Terminy dziedzinowe (np. „brutto”, „netto”, „odliczenia”, „okres rozliczeniowy”) wymagają **przeglądu merytorycznego** przy tłumaczeniu, bo odpowiedniki nie zawsze są 1:1 (**N**).

### 4.5 Formaty, waluta, strefa (obszar regionu)

- Liczby i daty: `NumberFormat` i `DateFormat` z `format_locale` (PoC D1, sonda `intl`: formatowanie liczb, walut i dat dla pl, de, en_US działa, Z). Źródło **pierwszego dnia tygodnia z lokalizacji** nie zostało zweryfikowane (N, D23).
- Waluta: kod ISO 4217 w profilu i liczba miejsc po przecinku z tabeli waluty (np. 2, 0, 3), a nie stałe 2 miejsca (D22). Model „całkowite grosze” zamienia się na „całkowite najmniejsze jednostki waluty”.
- Strefa: D1 (IANA, `timezone`), wybór w Ustawieniach (D20).
- Jedna warstwa formatowania (np. `Formats(profile)`) zamiast rozproszonych `fmtMoney` i ręcznych formatów.

### 4.6 Testy i jakość

- Większość testów widżetów szuka dziś polskich tekstów (Z: np. `find.text('Do wypłaty')`). Po wdrożeniu potrzebny jest pomocnik, który uruchamia ekran z zadaną lokalizacją, i testy odporne na zmianę tekstu (klucze albo jawna lokalizacja `pl`).
- Test spójności ARB: każdy język ma wszystkie klucze i te same parametry, kategorie `plural` pasują do języka.
- Test wykrywający teksty wpisane w kodzie (np. test na pseudolokalizacji) i test układu dla dłuższych języków (hiszpańskie teksty bywają dłuższe, ryzyko przepełnienia ekranu telefonu).
- Kolejność języków pisanych od prawej (arabski, hebrajski) nie jest w zakresie, ale nowy kod powinien używać odstępów niezależnych od kierunku (`EdgeInsetsDirectional`), żeby późniejsze dodanie RTL nie wymagało przepisywania (obecny kod używa `EdgeInsets.fromLTRB`, Z).

## 5. Co w architekturze od razu, a co później

| Element | Kiedy | Uzasadnienie |
| --- | --- | --- |
| Rozdzielone pola profilu: język (prefs), kraj, waluta, strefa, format, pierwszy dzień tygodnia, format czasu | **od razu** (Etap 2, jedna migracja schematu) | dodawanie pola „waluta” i „strefa” później to kolejne migracje i kolejne zmiany formatu kopii |
| Kod waluty i liczba miejsc po przecinku w modelu pieniędzy (D22) | **od razu** (decyzja przed Etapem 2) | zmiana modelu kwot to zmiana wyniku obliczeń i `calc_version` |
| `timezone_id` i chwile UTC (D1) | od razu | już zatwierdzone |
| Format kopii zapasowej v3 z polami regionu (D18) | od razu przy pierwszej zmianie formatu | jedna wersja formatu zamiast kilku |
| Centralny zegar (`Clock`) zamiast `DateTime.now()` rozsypanego po kodzie | od razu | potrzebny do stref (D25) i testów północy |
| Zasada „nowe teksty tylko przez ARB” | od razu, **jeśli** infrastruktura i18n powstanie przed Etapem 2 | inaczej Etap 2 doda kolejne teksty wpisane w kodzie do późniejszej migracji |
| Infrastruktura i18n (gen-l10n, ARB `pl`, wybór języka w `Store`) | do decyzji (przed Etapem 2 albo po nim) | patrz punkt 6 |
| Migracja istniejących tekstów z kodu do ARB | później, osobny pakiet | duży mechaniczny zakres, wymaga testów |
| Tłumaczenia angielski i hiszpański | później | po infrastrukturze i migracji |
| Selektor języka w Ustawieniach | później (razem z pierwszym drugim językiem) | bez drugiego języka nie ma co wybierać |
| Dane domyślne (kraj→waluta, kraj→strefa, pierwszy dzień tygodnia) | później, po D20 i D23 | źródło danych jeszcze nie wybrane |
| Obsługa RTL i dodatkowych czcionek | później | poza obecnym zakresem |
| Lokalizacja opisu aplikacji i grafik sklepu | później | poza kodem |

## 6. Warianty do wyboru (bez decyzji)

**D21-1. Stos:** A: `gen-l10n` i ARB (**Rekomendacja**), B: `easy_localization`, C: `slang`.

**D21-2. Moment wdrożenia infrastruktury:**

- **P1:** infrastruktura i teksty `pl` w ARB **przed** Etapem 2, nowe teksty od razu w ARB, stare migrowane w osobnym pakiecie. Koszt: dodatkowy pakiet przed Etapem 2, większe zmiany w każdym ekranie. Korzyść: Etap 2 nie dokłada długu.
- **P2:** infrastruktura **po** Etapie 2. Koszt: Etap 2 dodałby kolejne teksty do późniejszej migracji. Korzyść: szybszy start Etapu 2.
- **P3:** infrastruktura równolegle z Etapem 2 (pierwszy ekran Etapu 2 już na ARB). Koszt: rozmycie zakresu Etapu 2.

**D21-3. Język zapasowy:** A: angielski (po ukończeniu), B: polski.

**D21-4. Osobny `format_locale`:** A: tak, niezależny od języka (**Rekomendacja**, wymaganie właściciela), B: formaty wynikają z języka (**sprzeczne z wymaganiem**, podane tylko dla kompletności).

**D21-5. Gdzie region:** A: SharedPreferences jak obecne ustawienia, B: tabela profilu w bazie. Zależy od D18 i zakresu migracji w Etapie 2.

**D21-6. Kolejność języków:** polski → angielski → hiszpański (zgodnie z Twoją kolejnością), architektura dla dowolnej liczby.

## 7. Ryzyka i niewiadome (N)

- Liczba i zasięg tekstów wpisanych w kodzie (brak inwentaryzacji). Proponowany pierwszy krok: odczyt bez zmian i spis tekstów oraz ręcznych odmian.
- Zachowanie generatora w wersji Fluttera używanej w CI (D6) i miejsce wygenerowanego kodu.
- Wpływ dluższych tekstów na układ ekranów telefonu.
- źródło danych kraj→waluta, kraj→strefa i pierwszy dzień tygodnia (D20, D22, D23).
- Jakość i koszt tłumaczeń (właściciel albo tłumacz), przegląd terminów dziedzinowych.
- Rozdzielenie języka od regionów zmienia ekran Ustawień i pierwsze uruchomienie (kreator).

## 8. Czego ten dokument nie robi

Nie implementuje tłumaczeń, nie zmienia kodu, `pubspec.yaml` ani CI, nie wybiera stosu ani terminów, nie rozpoczyna Etapu 2.
