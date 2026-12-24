# RITMO D25 i D26: strefa odniesienia, dane historyczne i godziny przy zmianie czasu (warianty)

*Opracowanie z 10.12.2026 · gałąź `m0-a1` · **status: Open, warianty bez decyzji, bez zmian kodu***

Dokument roboczy do wyboru przez właściciela. Nie podejmuje decyzji. Podstawy: D1 = A (Accepted 8.12.2026), PoC D1 (`RITMO_D1_Timezone_PoC.md`), odczyt kodu. Oznaczenia: **Z** = zweryfikowane (kod lub test PoC), **N** = niezweryfikowane.

## 1. Stan obecny (Z, odczyt kodu)

- Zmiana ma **datę** (tekst `yyyy-MM-dd`) i **minuty od północy** początku i końca (`startMin`, `endMin`). To czas „z ściany” bez strefy i bez chwili UTC.
- „Dzisiaj”, bieżący okres rozliczeniowy, termin wypłaty i licznik na Dashboardzie liczone są z **zegara telefonu** (`DateTime.now()`) na datach bez godziny.
- Czas zmiany to czas nominalny (np. 22:00–06:00 = 8 h zawsze, start równy końcowi = 24 h). Zmiana czasu nie jest uwzględniana (PoC: błąd ±60 min w dwie noce w roku w Polsce).
- Wypłata za zmianę i stawka na godzinę wynikają z czasu nominalnego; wskaźnik „na godzinę” używa minut z tego samego źródła.
- Zmiana należy do okresu i dnia według **daty rozpoczęcia** (zmiana przez północ zostaje przy dniu startu).
- Kopia JSON v2 zawiera daty tekstowe i minuty, **bez strefy i bez chwil UTC**.

## 2. D25: strefa odniesienia dla „dzisiaj” i dane historyczne

### 2.1 Dwa niezależne pytania

- **D25-a:** według jakiej strefy określa się „dzisiaj”, bieżący okres i datę wypłaty.
- **D25-b:** do której strefy należą zmiany zapisane przed D1 i jak wchodzą w nowy model.

### 2.2 D25-a: warianty

| Wariant | Opis | Skutki |
| --- | --- | --- |
| **A: strefa profilu** | „dzisiaj”, okres, termin wypłaty liczone w strefie z ustawień profilu (D1), niezależnie od zegara telefonu | **Rozliczenia:** okres stały, nie zmienia się w podróży. **Raporty:** spójne między urządzeniami. **Historia:** bez zmian przy zmianie strefy telefonu. **Kopie:** strefa profilu musi być w kopii (nowy format), przywrócenie na telefonie w innej strefie nic nie zmienia. **Koszt:** wszystkie wywołania `DateTime.now()` przechodzą przez jeden zegar strefowy; w podróży „dzisiaj” w aplikacji może różnić się od daty na telefonie (np. po północy w domu, przed północą na miejscu). |
| **B: zegar telefonu** | jak dziś: „dzisiaj” to data lokalna telefonu | **Rozliczenia:** przy zmianie strefy telefonu zmienia się bieżący okres i licznik wypłaty w tym samym dniu. **Raporty:** różne wyniki na dwóch telefonach w różnych strefach. **Historia:** zmiany ze strefami innymi niż telefon wymagają przeliczenia na datę w strefie telefonu albo wyjątku. **Kopie:** bez nowych pól. **Koszt:** najmniejszy, ale ustawienie strefy użytkownika z D1 służyłoby tylko jako domyślna strefa nowych zmian. |
| **C: mieszany** | „dzisiaj” w interfejsie (karta Dziś, aktywna zmiana) wg zegara telefonu, a **przynależność zmiany do dnia i okresu wg daty rozpoczęcia w strefie samej zmiany**, termin wypłaty wg strefy profilu | **Rozliczenia:** zmiana nigdy nie przeskakuje do innego dnia z powodu zmiany telefonu. **Raporty:** spójne, bo opierają się na zapisanych strefach zmian. **Koszt:** najbardziej złożony model pokazywany użytkownikowi (dwie „dzisiaj”), więcej testów. |

Wspólne dla wszystkich wariantów: wymagany jest **centralny zegar** (jedno miejsce zamiast wielu `DateTime.now()`), bo bez niego nie da się testować północy ani stref (dziś testy widgetów pomijają okno do 00:12, Z).

### 2.3 D25-b: dane sprzed D1

| Wariant | Opis | Skutki |
| --- | --- | --- |
| **H1: migracja ze strefą profilu** | przy migracji wszystkim istniejącym zmianom przypisujemy strefę (domyślnie `Europe/Warsaw`, zmienialna w kreatorze po aktualizacji) i **wyliczamy chwile UTC** wg reguł D26; znacznik „strefa założona” na wierszu | **Rozliczenia i historia:** czasy zmian w dwie noce w roku mogą zmienić się o 60 min (zmiany z nocy 29.03 i 25.10 liczone rzeczywiście); **zmieni się wynik historycznych okresów** zawierających takie noce (zarobki i wskaźnik na godzinę), więc wymaga to nowej `calcVersion` i decyzji, czy przeliczać przeszłość. **Ryzyko:** błędne założenie strefy u użytkownika z innego kraju; możliwość hurtowej zmiany strefy w kreatorze. **Kopie:** stare kopie v1 i v2 przy imporcie dostają tę samą regułę (strefa profilu w momencie importu albo pytanie). |
| **H2: zmiany bez strefy zostają „pływające”** | stare wiersze mają `timezone_id` pusty i są liczone nominalnie jak dziś; nowe wiersze mają strefę i chwile UTC | **Rozliczenia i historia:** dokładnie takie jak dotychczas, bez zmian wyników historycznych. **Koszt:** dwa tryby obliczania na stałe (więcej kodu i testów), raporty mieszane (nominalne i rzeczywiste). **Kopie:** wiersze bez strefy muszą być reprezentowane w nowym formacie. Brak wymyślonych danych. |
| **H3: strefa zapisana, chwile liczone na żądanie** | wiersze dostają tylko `timezone_id` (profil w momencie migracji), a chwile UTC nie są zapisywane, tylko wyliczane przy odczycie wg reguł D26 | **Rozliczenia:** jak H1 po stronie wyniku, ale bez zapisanych wyliczeń (zmiana reguły nie wymaga ponownej migracji). **Koszt:** niejednoznaczne godziny wymagają zapisanego rozstrzygnięcia (znacznik), inaczej wynik może się zmienić wraz z regułami. |

Wspólne wymagania migracji (zgodnie z audytem E1): **kopia pliku bazy przed migracją**, test migracji na odtworzonych starych bazach, nowa `calcVersion` jeśli zmienia się wynik historyczny (reguła §5a, bez zmian).

## 3. D26: nieistniejące i niejednoznaczne godziny

Przypadki powstają tylko tam, gdzie z „czasu ze ściany” trzeba wyliczyć chwilę: ręczne planowanie i edycja zmiany (data plus godziny), planowanie zbiorcze i szablony, import starej kopii (H1), ręczne wpisanie końca aktywnej zmiany. **Start i stop „teraz” znają chwilę i nie mają problemu.** Dla Polski dotyczy to 1 godziny wiosną (02:00–03:00 nie istnieje) i 1 godziny jesienią (02:00–03:00 występuje dwa razy). PoC (**Z**) potwierdza: godzina z luki ma 0 chwil, niejednoznaczna 2 chwile co 60 min, a wybór zmienia czas zmiany o 60 min.

### 3.1 Luka wiosenna (godzina nie istnieje)

| Wariant | Opis | Skutki |
| --- | --- | --- |
| **G1: odrzuć** | formularz nie przyjmuje takiej godziny, komunikat „ta godzina nie istnieje” | najuczciwsze, zero ukrytych zmian; **import starych danych** z takimi godzinami wymaga osobnej reguły (G2 jako zapas) |
| **G2: przesuń do przodu** | 02:30 staje się 03:30 (różnica tyle, ile trwa luka) | zgodne z typową praktyką bibliotek; zmiana ma inny końcowy czas niż wpisany, więc UI powinien to pokazać; wpływ na czas zmiany i wypłatę |
| **G3: przesuń do tyłu** | 02:30 staje się 01:30 | rzadziej stosowane, daje dłuższy czas zmiany |
| **G4: zapytaj** | użytkownik wybiera 01:30 albo 03:30 | najwięcej tarcia przy rzadkim zdarzeniu |

### 3.2 Godzina niejednoznaczna jesienna

| Wariant | Opis | Skutki |
| --- | --- | --- |
| **A1: pierwsza (letnia)** | wybór wcześniejszej chwili | czas zmiany dla zmiany kończącej się o 02:30 jest krótszy o godzinę niż przy A2 |
| **A2: druga (zimowa)** | wybór późniejszej chwili | jak wyżej odwrotnie |
| **A3: zapytaj** (z domyślną A1) | użytkownik wybiera przy wpisie | dokładne, ale pyta tylko 1 noc w roku w strefie z DST |
| **A4: zapisz rozstrzygnięcie** | dodatkowe pole (znacznik pierwszej albo drugiej godziny) zapisywane z wierszem i w kopii | wymagane przy każdym z wariantów, jeśli wynik ma być stabilny po zmianie reguł |

### 3.3 Sposób zapisu (powiązany z D26)

Dwa podejścia (**Rekomendacja**: rozważyć, bez decyzji):

- **Zmiany zakończone i aktywne:** prawdą jest **chwila UTC** i identyfikator strefy.
- **Zmiany planowane (przyszłe):** prawdą jest **czas ze ściany plus strefa (plus znacznik rozstrzygnięcia)**, bo zmiana prawa o czasie (np. zniesienie zmian czasu) przesunęłaby chwile UTC zapisane z wyprzedzeniem. Chwila UTC liczona w momencie rozpoczęcia.

### 3.4 Pakiety (przykładowe kombinacje, bez rekomendacji właściwej)

| Pakiet | Luka | Niejednoznaczna | Import starych danych | Cechy |
| --- | --- | --- | --- | --- |
| **P1 restrykcyjny** | G1 | A3 z domyślnym A1 i A4 | G2 i A1 z oznaczeniem do przeglądu | dokładny, więcej pytań i pól |
| **P2 automatyczny** | G2 | A1 i A4 bez pytań | te same | bez pytań, wyniki nietypowe nocami zmiany |
| **P3 mieszany** | G1 przy wpisie, G2 przy imporcie | A3 przy wpisie, A1 przy imporcie | j.w. | kompromis, dwie ścieżki do testów |

## 4. Wpływ przekrojowy

| Obszar | D25 | D26 |
| --- | --- | --- |
| **Rozliczenia zmian** | który dzień i okres obejmuje zmianę w podróży i po zmianie strefy telefonu | czas zmiany i wypłata za zmianę w noc zmiany czasu (±60 min × stawka) |
| **Raporty** | zakresy „7 dni”, „okres”, „rok” i licznik wypłaty liczone w jednej strefie albo w różnych | godziny i wskaźnik „na godzinę” w okresach z nocą zmiany czasu |
| **Historia** | patrz H1, H2, H3: czy zmieniają się wyniki przeszłych okresów | reguła dla starych godzin z luki i godzin niejednoznacznych |
| **Kopie zapasowe** | nowe pola strefy w kopii (nowy format, D18), import v1 i v2 z założoną strefą, brak zgodności wstecznej starszych wersji aplikacji z nowym formatem | pole rozstrzygnięcia (A4) w kopii oraz chwile UTC i strefa zmian zakończonych |

## 5. Co jest potrzebne do decyzji

1. D25-a: A, B albo C.
2. D25-b: H1, H2 albo H3 (i czy przeliczać wyniki historyczne).
3. D26: luka (G1–G4), niejednoznaczna (A1–A3 plus A4) albo pakiet P1–P3.
4. Sposób zapisu zmian planowanych i zakończonych (punkt 3.3).
5. Czy ma być centralny zegar od razu (bez niego D25 nie da się przetestować).

Dokument nie rozpoczyna Etapu 2 i nie zmienia kodu.
