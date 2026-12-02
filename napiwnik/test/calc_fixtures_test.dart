import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/calc_version.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/overview.dart';
import 'package:napiwnik/period.dart';

// Fikstury calc_version = 1 (Architecture §5a): wejście i oczekiwany wynik `computePeriodStats`.
// Fikstury A i B pochodzą z istniejących testów (`overview_test`, `overview_extras_test`) i dają
// takie same wyniki jak logika z `f39ac37`. Grupa ostatnia opisuje dwa wejścia, dla których wynik
// zmienił się względem `f39ac37` w M0-A (C1 i C2, zaakceptowane przez właściciela).
void main() {
  test('calc_version = 1', () {
    expect(calcVersion, 1);
  });

  group('fikstury calc_version 1, wyniki jak na f39ac37', () {
    test('A: okres 16–22.11.2026, stawka 30,00 zł/h (overview_test)', () {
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
      final st = computePeriodStats(
        period: period,
        shifts: shifts,
        tips: tips,
        rates: {1: 3000},
        now: now,
      );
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
      final period = BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 30));
      final shifts = [
        Shift(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), startMin: 600, endMin: 840, tipId: 1),
        Shift(id: 2, workplaceId: 1, date: DateTime(2026, 11, 25), startMin: 600, endMin: 840),
      ];
      final tips = [Tip(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), cash: 2000)];
      final st = computePeriodStats(
        period: period,
        shifts: shifts,
        tips: tips,
        rates: {1: 3000},
        now: DateTime(2026, 11, 21, 12, 0),
      );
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
  });

  group('zmiany wyniku względem f39ac37 (M0-A, zaakceptowane)', () {
    final period = BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 22));
    final now = DateTime(2026, 11, 21, 12, 0);
    final z1 = Shift(id: 1, date: DateTime(2026, 11, 18), startMin: 1080, endMin: 1320, tipId: 1);
    final t1 = Tip(id: 1, date: DateTime(2026, 11, 18), cash: 6000, hours: 4);

    test('C1: wpis samodzielny bez godzin nie wchodzi do licznika stawki godzinowej', () {
      final standalone = Tip(id: 5, date: DateTime(2026, 11, 19), cash: 4000);
      final st = computePeriodStats(
        period: period,
        shifts: [z1],
        tips: [t1, standalone],
        rates: const {},
        now: now,
      );
      expect(st.tipsNet, 10000); // suma netto bez zmian
      expect(st.workedMin, 240);
      expect(st.tipsPerHour, 1500); // na f39ac37: 2500 (10000 * 60 / 240)
    });

    test('C2: wpis ze zmianą jeszcze niezaczętą nie wchodzi do licznika stawki godzinowej', () {
      final future = Shift(id: 7, date: DateTime(2026, 11, 22), startMin: 600, endMin: 840, tipId: 7);
      final tf = Tip(id: 7, date: DateTime(2026, 11, 21), cash: 3000);
      final st = computePeriodStats(
        period: period,
        shifts: [z1, future],
        tips: [t1, tf],
        rates: const {},
        now: now,
      );
      expect(st.tipsNet, 9000); // suma netto bez zmian
      expect(st.workedMin, 240);
      expect(st.tipsPerHour, 1500); // na f39ac37: 2250 (9000 * 60 / 240)
    });
  });
}
