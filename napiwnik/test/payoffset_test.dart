import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/dates.dart';
import 'package:napiwnik/period.dart';
import 'package:napiwnik/store.dart';

// M0-C: wypłata po końcu okresu tygodniowego i dwutygodniowego (payOffset). Testy istniejącej logiki
// `nextPaydayAfterPeriod` (przypadki graniczne) oraz jej użycia w `Store.nextPay` i `Store.daysToPay`.
// Wzory rozliczeniowe nie są zmieniane przez M0-C.

// 16.11.2026 to poniedziałek. Okresy tygodniowe: 16–22.11, 23–29.11, ...
final _anchor = DateTime(2026, 11, 16);

DateTime? _pay(DateTime today, PeriodType type, int offset, [DateTime? anchor]) =>
    nextPaydayAfterPeriod(today, type, anchor ?? _anchor, offset);

void main() {
  group('nextPaydayAfterPeriod: okres tygodniowy', () {
    test('offset 0: wypłata w ostatnim dniu okresu', () {
      expect(_pay(DateTime(2026, 11, 18), PeriodType.weekly, 0), DateTime(2026, 11, 22));
    });

    test('offset 0: w ostatni dzień okresu wypłata jest dzisiaj', () {
      expect(_pay(DateTime(2026, 11, 22), PeriodType.weekly, 0), DateTime(2026, 11, 22));
    });

    test('offset 0: dzień po końcu okresu liczy już następny okres', () {
      expect(_pay(DateTime(2026, 11, 23), PeriodType.weekly, 0), DateTime(2026, 11, 29));
    });

    test('offset 3: wypłata za poprzedni okres może przypaść dzisiaj', () {
      // okres 9–15.11 + 3 dni = 18.11
      expect(_pay(DateTime(2026, 11, 18), PeriodType.weekly, 3), DateTime(2026, 11, 18));
    });

    test('offset 3: dzień później wypłata jest już za bieżący okres', () {
      // okres 16–22.11 + 3 dni = 25.11
      expect(_pay(DateTime(2026, 11, 19), PeriodType.weekly, 3), DateTime(2026, 11, 25));
    });

    test('offset 14: wypłata za okres sprzed dwóch tygodni nadal jest brana pod uwagę', () {
      // okres 2–8.11 + 14 dni = 22.11
      expect(_pay(DateTime(2026, 11, 18), PeriodType.weekly, 14), DateTime(2026, 11, 22));
    });

    test('data przed dniem początkowym (anchor) też działa', () {
      // okres 2–8.11 (przed 16.11) + 0 dni = 8.11
      expect(_pay(DateTime(2026, 11, 4), PeriodType.weekly, 0), DateTime(2026, 11, 8));
    });

    test('przejście przez Nowy Rok', () {
      final anchor = DateTime(2026, 12, 28); // poniedziałek, okres 28.12–3.01
      expect(_pay(DateTime(2027, 1, 1), PeriodType.weekly, 2, anchor), DateTime(2027, 1, 5));
      expect(_pay(DateTime(2027, 1, 1), PeriodType.weekly, 0, anchor), DateTime(2027, 1, 3));
    });

    test('godzina w dacie nie ma znaczenia', () {
      expect(_pay(DateTime(2026, 11, 22, 23, 59), PeriodType.weekly, 0), DateTime(2026, 11, 22));
    });
  });

  group('nextPaydayAfterPeriod: okres dwutygodniowy', () {
    test('offset 0: koniec okresu 16–29.11', () {
      expect(_pay(DateTime(2026, 11, 18), PeriodType.biweekly, 0), DateTime(2026, 11, 29));
    });

    test('offset 5: wypłata za poprzedni okres (2–15.11 + 5 = 20.11) jest jeszcze przed nami', () {
      expect(_pay(DateTime(2026, 11, 18), PeriodType.biweekly, 5), DateTime(2026, 11, 20));
    });

    test('offset 5: po tej wypłacie następna jest za bieżący okres (29.11 + 5 = 4.12)', () {
      expect(_pay(DateTime(2026, 11, 21), PeriodType.biweekly, 5), DateTime(2026, 12, 4));
    });

    test('granica okresów: 30.11 to już nowy okres, wypłata 13.12', () {
      expect(_pay(DateTime(2026, 11, 30), PeriodType.biweekly, 0), DateTime(2026, 12, 13));
    });

    test('offset 14: dwa tygodnie po końcu okresu', () {
      // okres 2–15.11 + 14 = 29.11
      expect(_pay(DateTime(2026, 11, 18), PeriodType.biweekly, 14), DateTime(2026, 11, 29));
    });
  });

  group('nextPaydayAfterPeriod: brak ustawienia i zakres', () {
    test('-1 (brak ustawienia) i wartości spoza 0–14 dają null', () {
      for (final type in [PeriodType.weekly, PeriodType.biweekly]) {
        expect(_pay(DateTime(2026, 11, 18), type, -1), isNull);
        expect(_pay(DateTime(2026, 11, 18), type, 15), isNull);
        expect(_pay(DateTime(2026, 11, 18), type, -2), isNull);
      }
    });

    test('granice zakresu 0 i 14 są dozwolone', () {
      expect(_pay(DateTime(2026, 11, 18), PeriodType.weekly, 0), isNotNull);
      expect(_pay(DateTime(2026, 11, 18), PeriodType.weekly, 14), isNotNull);
    });

    test('wynik nigdy nie jest przed dzisiejszym dniem, dla każdego dnia i offsetu', () {
      for (final type in [PeriodType.weekly, PeriodType.biweekly]) {
        for (var offset = 0; offset <= 14; offset++) {
          for (var d = 0; d < 60; d++) {
            final today = addDays(DateTime(2026, 11, 1), d);
            final pay = _pay(today, type, offset)!;
            expect(pay.isBefore(today), isFalse, reason: '$type offset=$offset today=$today');
            expect(daysBetween(today, pay) <= offset + (type == PeriodType.weekly ? 7 : 14), isTrue,
                reason: '$type offset=$offset today=$today pay=$pay');
          }
        }
      }
    });
  });

  group('Store.nextPay i Store.daysToPay', () {
    test('okres miesięczny używa dnia miesiąca i ignoruje payOffset', () {
      final s = Store()
        ..periodType = PeriodType.monthly
        ..payDay = 0
        ..payOffset = 3;
      expect(s.nextPay, isNull);
      expect(s.daysToPay, isNull);

      s.payDay = 10;
      final today = dateOnly(DateTime.now());
      expect(s.nextPay, nextPayday(today, 10));
      expect(s.daysToPay, daysBetween(today, nextPayday(today, 10)!));
    });

    test('okres tygodniowy i dwutygodniowy używają payOffset i ignorują payDay', () {
      final today = dateOnly(DateTime.now());
      for (final type in [PeriodType.weekly, PeriodType.biweekly]) {
        final s = Store()
          ..periodType = type
          ..periodAnchor = _anchor
          ..payDay = today.day
          ..payOffset = 3;
        final expected = nextPaydayAfterPeriod(today, type, _anchor, 3);
        expect(s.nextPay, expected);
        expect(s.daysToPay, daysBetween(today, expected!));
      }
    });

    test('brak ustawienia (-1) daje null, nawet gdy payDay jest ustawiony', () {
      final s = Store()
        ..periodType = PeriodType.weekly
        ..periodAnchor = _anchor
        ..payDay = 15
        ..payOffset = -1;
      expect(s.nextPay, isNull);
      expect(s.daysToPay, isNull);
    });
  });
}
