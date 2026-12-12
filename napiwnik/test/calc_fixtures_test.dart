import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/calc_version.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/overview.dart';
import 'package:napiwnik/period.dart';

// Fikstury kalkulatora (Architecture §5a): wejście i oczekiwany wynik `computePeriodStats`.
//
// - calc_version 1 = logika z `f39ac37`. Aplikacja jej już nie liczy, więc fikstury historyczne
//   opierają się na odtworzonym w tekście wzorze stawki godzinowej wersji 1 (`_tipsPerHourV1`),
//   zastosowanym do tych samych sum, które zwraca obecny kod (napiwki netto, odpracowane minuty,
//   liczba wpisów nie zmieniły się między wersjami).
// - calc_version 2 = obecna logika (po M0-A). Wersje różnią się wyłącznie wynikiem stawki
//   godzinowej (i zależnej od niej prognozy) dla dwóch klas wejść: C1 i C2.
//
// Fikstury A i B pochodzą z istniejących testów (`overview_test`, `overview_extras_test`).

/// Stawka godzinowa w wersji 1 (f39ac37): licznik to napiwki netto WSZYSTKICH wpisów okresu,
/// mianownik to odpracowane minuty, wynik zaokrąglony `.round()`.
int? _tipsPerHourV1(PeriodStats st) =>
    (st.workedMin > 0 && st.tipCount > 0) ? (st.tipsNet * 60 / st.workedMin).round() : null;

PeriodStats _fixtureA() {
  final period = BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 22));
  final now = DateTime(2026, 11, 21, 18, 0);
  final shifts = [
    Shift(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), startMin: 600, endMin: 840, tipId: 1),
    Shift(id: 2, workplaceId: 1, date: DateTime(2026, 11, 18), startMin: 600, endMin: 720),
    Shift(id: 3, workplaceId: 1, date: DateTime(2026, 11, 21), startMin: 960, endMin: 1320),
    Shift(id: 4, workplaceId: 1, date: DateTime(2026, 11, 10), startMin: 600, endMin: 840),
  ];
  final tips = [
    Tip(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), cash: 1000, hours: 4),
    Tip(id: 2, workplaceId: 1, date: DateTime(2026, 11, 19), card: 500, hours: 3),
    Tip(id: 3, workplaceId: 1, date: DateTime(2026, 11, 10), cash: 9999),
  ];
  return computePeriodStats(
    period: period,
    shifts: shifts,
    tips: tips,
    rates: {1: 3000},
    now: now,
  );
}

PeriodStats _fixtureB() {
  final period = BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 30));
  final shifts = [
    Shift(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), startMin: 600, endMin: 840, tipId: 1),
    Shift(id: 2, workplaceId: 1, date: DateTime(2026, 11, 25), startMin: 600, endMin: 840),
  ];
  final tips = [Tip(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), cash: 2000)];
  return computePeriodStats(
    period: period,
    shifts: shifts,
    tips: tips,
    rates: {1: 3000},
    now: DateTime(2026, 11, 21, 12, 0),
  );
}

// C1 i C2: okres 16–22.11.2026, teraz 21.11 12:00, zmiana Z1 18.11 18:00–22:00 z wpisem T1 (60,00 zł).
final _periodC = BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 22));
final _nowC = DateTime(2026, 11, 21, 12, 0);
final _z1 = Shift(id: 1, date: DateTime(2026, 11, 18), startMin: 1080, endMin: 1320, tipId: 1);
final _t1 = Tip(id: 1, date: DateTime(2026, 11, 18), cash: 6000, hours: 4);

/// C1: wpis samodzielny (bez zmiany) bez godzin, 40,00 zł.
PeriodStats _fixtureC1() => computePeriodStats(
      period: _periodC,
      shifts: [_z1],
      tips: [_t1, Tip(id: 5, date: DateTime(2026, 11, 19), cash: 4000)],
      rates: const {},
      now: _nowC,
    );

/// C2: wpis połączony ze zmianą jeszcze niezaczętą (zmiana 22.11, wpis z 21.11, 30,00 zł).
PeriodStats _fixtureC2() => computePeriodStats(
      period: _periodC,
      shifts: [
        _z1,
        Shift(id: 7, date: DateTime(2026, 11, 22), startMin: 600, endMin: 840, tipId: 7),
      ],
      tips: [_t1, Tip(id: 7, date: DateTime(2026, 11, 21), cash: 3000)],
      rates: const {},
      now: _nowC,
    );

void main() {
  test('calc_version = 2', () {
    expect(calcVersion, 2);
  });

  group('calc_version 2 (obecna logika, po M0-A)', () {
    test('A: okres 16–22.11.2026, stawka 30,00 zł/h (overview_test)', () {
      final st = _fixtureA();
      expect(st.shiftCount, 3);
      expect(st.tipCount, 2);
      expect(st.tipsNet, 1500);
      expect(st.tipsGross, 1500);
      expect(st.workedMin, 660); // 240 + 120 + 120 (trwająca) + 180 (wpis bez zmiany)
      expect(st.remainingMin, 240);
      expect(st.wages, 33000);
      expect(st.total, 34500);
      expect(st.tipsPerHour, 136);
      expect(st.remainingWages, 12000);
      expect(st.forecastTotal, 47044); // 34500 + 12000 + 136 * 4 h
    });

    test('B: prognoza okresu (overview_extras_test)', () {
      final st = _fixtureB();
      expect(st.workedMin, 240);
      expect(st.remainingMin, 240);
      expect(st.wages, 12000);
      expect(st.remainingWages, 12000);
      expect(st.tipsPerHour, 500);
      expect(st.forecastTotal, 28000);
    });

    test('C: kwoty, godziny i zaokrąglanie (models_test, overview_extras_test)', () {
      final t = Tip(date: DateTime(2026, 11, 20), cash: 1000, card: 500, tipOut: 200, hours: 2);
      expect(t.gross, 1500);
      expect(t.net, 1300);
      expect(t.perHour, 650.0);
      expect(Shift(date: DateTime(2026, 11, 20), startMin: 1320, endMin: 360).durationMin, 480);
      expect(Shift(date: DateTime(2026, 11, 20), startMin: 600, endMin: 840).durationMin, 240);
      expect(Shift(date: DateTime(2026, 11, 20), startMin: 600, endMin: 1040).hours, 7.33);
      const st = PeriodStats(
        tipsNet: 14800,
        tipsGross: 14800,
        tipCount: 5,
        shiftCount: 0,
        workedMin: 2550,
        remainingMin: 0,
        wages: 0,
        hasRates: false,
      );
      expect(st.tipsPerHour, 348); // 14800 * 60 / 2550 = 348,2
    });

    test('C1: wpis samodzielny bez godzin nie wchodzi do licznika stawki godzinowej', () {
      final st = _fixtureC1();
      expect(st.tipsNet, 10000); // suma netto bez zmian
      expect(st.tipCount, 2);
      expect(st.workedMin, 240);
      expect(st.tipsPerHour, 1500);
    });

    test('C2: wpis ze zmianą jeszcze niezaczętą nie wchodzi do licznika stawki godzinowej', () {
      final st = _fixtureC2();
      expect(st.tipsNet, 9000); // suma netto bez zmian
      expect(st.tipCount, 2);
      expect(st.workedMin, 240);
      expect(st.tipsPerHour, 1500);
    });
  });

  group('calc_version 1 (historyczna, logika z f39ac37)', () {
    test('A: wynik taki sam jak w wersji 2', () {
      final st = _fixtureA();
      expect(_tipsPerHourV1(st), 136);
      expect(_tipsPerHourV1(st), st.tipsPerHour);
    });

    test('B: wynik taki sam jak w wersji 2', () {
      final st = _fixtureB();
      expect(_tipsPerHourV1(st), 500);
      expect(_tipsPerHourV1(st), st.tipsPerHour);
    });

    test('PeriodStats bez pól wersji 2 liczy tak jak wersja 1', () {
      const st = PeriodStats(
        tipsNet: 14800,
        tipsGross: 14800,
        tipCount: 5,
        shiftCount: 0,
        workedMin: 2550,
        remainingMin: 0,
        wages: 0,
        hasRates: false,
      );
      expect(_tipsPerHourV1(st), 348);
      expect(st.tipsPerHour, 348);
    });

    test('C1: wersja 1 = 2500 (10000 * 60 / 240), wersja 2 = 1500', () {
      final st = _fixtureC1();
      expect(_tipsPerHourV1(st), 2500);
      expect(st.tipsPerHour, 1500);
      expect(_tipsPerHourV1(st), isNot(st.tipsPerHour)); // to samo wejście, inny wynik: nowa wersja
    });

    test('C2: wersja 1 = 2250 (9000 * 60 / 240), wersja 2 = 1500', () {
      final st = _fixtureC2();
      expect(_tipsPerHourV1(st), 2250);
      expect(st.tipsPerHour, 1500);
      expect(_tipsPerHourV1(st), isNot(st.tipsPerHour)); // to samo wejście, inny wynik: nowa wersja
    });
  });
}
