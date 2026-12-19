# RITMO: pakiet naprawczy „Zastąp” (propozycja)

*15.12.2026 · gałąź `m0-a1` (stan kodu: `afbd9ca`) · **status: PROPOZYCJA. Nic nie jest zaimplementowane, start pakietu wymaga osobnej, wyraźnej zgody właściciela.***

Dokument roboczy. Nie zmienia bazy v1.3, nie otwiera ponownie M0 (M0 pozostaje w całości Accepted) i nie rozpoczyna Etapu 2. Wynika z ryzyka R-ZASTĄP (`RITMO_E1_Audit_Report.md`, §8) i z kierunku wybranego przez właściciela 15.12.2026: **wariant C**. Oznaczenia: **Z** = zweryfikowane w kodzie lub dokumentach, **N** = niezweryfikowane, **Rekomendacja** = propozycja asystenta, **Open** = decyzja właściciela.

## 1. Problem (Z)

W planowaniu zbiorczym (tydzień lub miesiąc), przy konflikcie „Zastąp”:

- usuwane są zmiany **bez wpisanych napiwków ze wszystkich miejsc pracy** w wybranych dniach, także gdy planujesz tylko w jednym miejscu (`bulk_plan.dart` przekazuje wszystkie zmiany ze `Store`, `buildBulkPlan` w `planning.dart` nie filtruje po miejscu);
- komunikat podaje liczbę zajętych dni i to, że zmiany z napiwkami zostają; **nie podaje liczby usuwanych zmian ani ich miejsc pracy**; osobnego potwierdzenia nie ma;
- cofanie jest (`Cofnij` po operacji, `revertBulk` w transakcji, przywraca zastąpione zmiany z nowymi `id`), ale znika po kolejnym komunikacie lub restarcie aplikacji i nie uda się po usunięciu miejsca pracy zastąpionej zmiany;
- Product Specification, Architecture, „Etapy 1–3” ani README nie wymagają takiego zakresu; test `planning_test.dart` sprawdza tylko, że zmiany z napiwkami zostają.

## 2. Kierunek (decyzja właściciela, 15.12.2026): wariant C

1. **Zakres operacji ograniczony do wybranego miejsca pracy.**
2. **Informacja o liczbie usuwanych zmian** przed zapisem.
3. **Ostrzeżenie o nakładaniu się zmian** (nowe zmiany a zmiany z innych miejsc, które zostają).

Szczegóły zachowania poniżej to **propozycja**; punkty oznaczone Open wymagają Twojej decyzji.

## 3. Proponowane zachowanie

- **Zastąp** usuwa tylko zmiany: bez wpisanych napiwków, z wybranego miejsca pracy, w wybranych dniach. Zmiany z napiwkami i zmiany innych miejsc zostają.
- Po wybraniu „Zastąp” ekran pokazuje (przed zapisem): liczbę zmian do zastąpienia (w wybranym miejscu), liczbę zmian, które zostają w innych miejscach, i liczbę nowych zmian nakładających się na te pozostałe (do wykrywania nakładania istnieje `shiftsOverlap`, **Z**, z testami w `planning_extras_test.dart`, w tym zmiany przez północ).
- Komunikat po operacji zawiera liczbę dodanych i zastąpionych zmian; „Cofnij” działa jak dziś.
- „Pomiń” i „Dodaj obok” zachowują obecne działanie (patrz S2).

## 4. Zakres techniczny (Rekomendacja, część **N** do sprawdzenia przy implementacji)

| Plik | Zmiana |
| --- | --- |
| `napiwnik/lib/planning.dart` | `buildBulkPlan`: lista `replace` ograniczona do wybranego miejsca pracy; funkcja podglądu (liczby: zastępowane, pozostające, nakładające się) |
| `napiwnik/lib/screens/bulk_plan.dart` | wyświetlenie informacji o liczbach i ostrzeżenia dla „Zastąp” |
| `napiwnik/lib/screens/schedule.dart` | tekst komunikatu po operacji (jeśli S4 = tak) |
| `napiwnik/test/planning_test.dart`, `planning_extras_test.dart` | nowe testy (punkt 5) i zmiana jednego istniejącego (punkt 5) |

Bez zmian: schemat bazy, `Store.applyBulk` i `revertBulk` (N: do potwierdzenia przy implementacji), kopiowanie tygodnia, kalkulatory, Etap 2.

## 5. Testy (Rekomendacja)

Nowe testy jednostkowe:

- „Zastąp” dla miejsca A nie usuwa zmian miejsca B w tym samym dniu;
- „Zastąp” bez wybranego miejsca (S1) działa zgodnie z decyzją;
- zmiany z napiwkami zostają niezależnie od miejsca;
- liczby w podglądzie zgadzają się z `replace` i `add`;
- wykrywanie nakładania z zachowaniem przypadku przez północ.

**Uwaga (Z, odczyt testu):** istniejący test „konflikt: zastąp nie rusza zmian z wpisanymi napiwkami” planuje dla miejsca `3` i oczekuje zastąpienia zmiany **bez miejsca** (`workplaceId` null). Przy wariancie C to oczekiwanie przestaje być prawdziwe (w zależności od S1). Zmiana tego testu będzie więc konieczna i **wymaga Twojej zgody** jako zmiana zaakceptowanego testu.

## 6. Statusy i kryteria

Statusy pakietu: In code → Tests passed → Accepted. Zielone CI (`checks`) nie jest akceptacją. Kryteria akceptacji do zatwierdzenia przy starcie pakietu:

1. „Zastąp” nie usuwa zmian innych miejsc pracy (test).
2. Przed zapisem widać liczbę usuwanych zmian.
3. Ostrzeżenie o nakładaniu pojawia się, gdy nowe zmiany nakładają się na pozostające.
4. Zmiany z napiwkami nadal zostają.
5. „Cofnij” po operacji nadal przywraca stan sprzed operacji (istniejące testy `revertBulk` bez zmian, **N**: wskazać przy implementacji).
6. Brak zmian schematu i w pakietach M0.

Raport końcowy pakietu: pliki, commity, wyniki CI, status kryteriów.

## 7. Decyzje do podjęcia przed startem (Open)

| Nr | Pytanie | Opcje | Rekomendacja |
| --- | --- | --- | --- |
| S1 | Co oznacza „wybrane miejsce”, gdy użytkownik nie wybrał miejsca (zmiany bez miejsca)? | (a) zastępować tylko zmiany bez miejsca; (b) wymagać wyboru miejsca przy „Zastąp” | (a), spójne z regułą „to samo miejsce” |
| S2 | Czy wykrywanie konfliktu dla „Pomiń” i „Dodaj obok” zostaje po wszystkich miejscach? | (a) zostaje bez zmian; (b) też tylko wybrane miejsce | (a) (mniejsza zmiana; (b) mogłoby dodawać nakładające się zmiany bez ostrzeżenia) |
| S3 | Forma informacji przed zapisem | (a) stały tekst na ekranie, bez dodatkowego kroku; (b) okno potwierdzenia | (a), zgodne z zasadą „mało przycisków, Cofnij zamiast potwierdzeń” (§1.7) |
| S4 | Czy komunikat po operacji ma podawać liczbę zastąpionych zmian | tak / nie | tak |
| S5 | Zgoda na zmianę istniejącego testu z punktu 5 | tak / nie | tak, tylko w zakresie wynikającym z S1 |

Zasada na Etap 2 (**Propozycja asystenta, nie przyjęta**): „Zastąp” nie może usuwać zmian z czasem rzeczywistym, przerwami ani w toku. Pola jeszcze nie istnieją, więc w tym pakiecie nie ma czego implementować; do rozważenia przy projektowaniu Etapu 2.

## 8. Poza zakresem pakietu

- Wymagania Etapu 2: E2-W1 (ekran zmiany z podsumowaniem) i E2-W2 (cofanie usunięcia zachowuje `id` i wszystkie pola, w tym przerwy i czas rzeczywisty).
- D15 (pozostaje Recommended), kopiowanie tygodnia, schemat bazy, strefy i region (D1, D20–D26), Android.

## 9. Kolejność i organizacja (Rekomendacja)

- Pakiet wykonać **przed Etapem 2**, na osobnej gałęzi odchodzącej od `m0-a1` (nazwa do ustalenia), po Twojej zgodzie na start. **Nie zmieniam teraz gałęzi.**
- PR #1 pozostaje nie scalony (decyzja właściciela).
- Ryzyko zmiany: użytkownik przyzwyczajony do usuwania w wielu miejscach naraz zobaczy, że zmiany innych miejsc zostają i mogą się nakładać (stąd ostrzeżenie).

## 10. Czego ten dokument nie robi

Nie implementuje poprawki, nie zmienia kodu ani testów, nie startuje pakietu, nie rozpoczyna Etapu 2 i nie scala PR #1.
