# RITMO – Raport audytu Etapu 1 (E1-AUDIT)

> Dokumentacja stanu zastanego (kod f39ac37, HEAD 50dcc2a).
> Rekomendacje NIE są zatwierdzeniem implementacji.
> Zapis raportu NIE oznacza: zamknięcia Etapu 1, zatwierdzenia M0-A ani innych pakietów M0, zgody na zmiany schematu bazy, akceptacji elementów Niezweryfikowanych.
> Oznaczenia: Zweryfikowane / Niezweryfikowane / Rekomendacja.

## 1. Odpowiedzi na pytania audytu
- Pieniądze: int w groszach, brak typu Money. (Zweryfikowane)
- tipOut: ręczna kwota, max cash+card; net = cash+card−tipOut; brak procentu i kanału. (Zweryfikowane)
- sales: opcjonalny, informacyjny, 0 → null; tipPercent od brutto. (Zweryfikowane)
- hours: godziny ze zmian, Tip.hours tylko dla wpisów bez zmiany; zaokrąglenie do 2 miejsc. (Zweryfikowane)
- durationMin: start=end daje 1440; UI i import to blokują; DST ignorowany. (Zweryfikowane)
- Obliczenia: wynagrodzenie = bieżąca stawka × minuty planu; zmiana stawki przelicza przeszłość; brak statusu zmiany i calc_version. (Zweryfikowane)
- Migracje: DB v4, addytywne, FK włączone, brak CHECK i UNIQUE(shifts.tip_id), brak kopii pliku przed migracją. (Zweryfikowane)
- Testy: 16 plików, przeczytany 1; brak testów Store, bazy, migracji, restore, ekranów; wyniki nieznane. (Zweryfikowane / Niezweryfikowane)
- Wersjonowanie kalkulatora: brak; fikstura z overview_test (stawka 3000, 660 min, wages 33000, total 34500, 136/h) nadaje się na calc_version=1. (Rekomendacja)

## 2. Zachować / poprawić / wycofać / zabezpieczyć
- Zachować: grosze jako int, czysta computePeriodStats, walidacje (parseHours, parseMoney, csvCell), Cofnij przy usuwaniu, walidację całego pliku kopii.
- Poprawić: trzy różne „na godzinę”, await w 10 setterach, nieatomowy restore, brak obsługi payOffset, duplikat home.dart/shared.dart.
- Wycofać (do decyzji): nieużywany kod PIN; błędne opisy (README o testach, komentarz w export.dart o przypomnieniu).
- Zabezpieczyć dane: kopia pliku bazy przed migracją, bezpieczny restore (D14), testy migracji.

## 3. Zmiany
Bez schematu (pakiety M0, propozycje):
- M0-A: jedno źródło godzin i etykiety brutto/netto.
- M0-B: await w setterach + bezpieczny restore.
- M0-C: obsługa payOffset.
- M0-D: usunięcie duplikatu home.dart/shared.dart.
- M0-E: testy bazy i migracji + fikstury calc_version=1.

Ze schematem (osobno, po M0; wymagają decyzji D1–D19, żadna nie jest Accepted):
- created_at/updated_at, UNIQUE(shifts.tip_id), CHECK, status zmiany, historia stawek, calc_version.

## 4. Errata do dokumentacji v1.3 (propozycje)
1. D15: Cofnij już istnieje (usunięcia zmian i wpisów, planowanie zbiorcze); D15 dotyczy tylko Etapów 2–3.
2. Spec §9 i Architecture: przypomnienie o kopii nie istnieje (Spec 7.3 to nowy zakres).
3. Architecture §2: dopisać duplikat, trzy „na godzinę”, nieużywany payOffset, nieużywany PIN.
4. Architecture §6b i 6c: wpisy samodzielne obejmują wpisy osierocone po deleteShift.
5. Etapy 2 i M0: dodać schedule.dart i bulk_plan.dart.

## 5. Status E1-K1…K5 (stan przed decyzją właściciela)
- K1 etykiety, K2 semantyka pól: spełnione.
- K3, K4: spełnione na poziomie dokumentów.
- K5: spełnione (brak kopii i testów udokumentowany).
- Zamknięcie Etapu 1 wymaga osobnej akceptacji właściciela. Status: NIE zamknięty.

## 6. Niezweryfikowane
bulk_plan.dart, buckets.dart, percent.dart, theme.dart, tool/, 15 z 16 plików testów, wyniki testów i GitHub Actions, applicationId, manifest Androida, skasowane tłumaczenia README.
