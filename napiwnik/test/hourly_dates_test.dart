import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/hourly.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/overview.dart';
import 'package:napiwnik/period.dart';

// Przypadki graniczne: data zmiany i data powiązanego wpisu leżą po różnych stronach granicy
// okresu. Testy utrwalają przyjętą semantykę dat (poza zakresem M0-A nic się nie zmienia):
// - tryb okresowy: wpis należy do okresu swoją datą, zmiana swoją datą startu,
// - tryb „Na zmianę”: para zmiana + wpis należy do okresu datą zmiany.
void main() {
  final period = BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 22));
  final now = DateTime(2026, 11, 21, 12, 0);

  // Z1 w okresie: 18.11 18:00–22:00 (240 min) z wpisem T1 (6000)
  final z1 = Shift(id: 1, date: DateTime(2026, 11, 18), startMin: 1080, endMin: 1320, tipId: 1);
  final t1 = Tip(id: 1, date: DateTime(2026, 11, 18), cash: 6000, hours: 4);

  PeriodStats stats(List<Shift> shifts, List<Tip> tips) => computePeriodStats(
        period: period,
        shifts: shifts,
        tips: tips,
        rates: const {},
        now: now,
      );

  HourlyResult hourly(TipsPerHourMode mode, List<Shift> shifts, List<Tip> tips) => hourlyResult(
        mode: mode,
        period: period,
        shifts: shifts,
        tips: tips,
        now: now,
      );

  group('computePeriodStats: zbiór started a granica okresu', () {
    test('wpis z okresu połączony z rozpoczętą zmianą spoza okresu liczy się w liczniku', () {
      // zmiana 10.11 (poza okresem, już zakończona), wpis 18.11 (w okresie)
      final outside = Shift(id: 11, date: DateTime(2026, 11, 10), startMin: 600, endMin: 840, tipId: 11);
      final tipIn = Tip(id: 11, date: DateTime(2026, 11, 18), cash: 3000);
      final st = stats([z1, outside], [t1, tipIn]);
      expect(st.tipsNet, 9000);
      expect(st.tipCount, 2);
      expect(st.workedMin, 240); // godziny tylko ze zmiany z okresu
      expect(st.remainingMin, 0);
      expect(st.tipsPerHour, 2250); // jak przed M0-A1: wpis należy do okresu swoją datą
    });

    test('wpis z okresu połączony ze zmianą spoza okresu, jeszcze niezaczętą, nie liczy się (C2)', () {
      // zmiana 25.11 (po okresie, przyszła), wpis 18.11 (w okresie)
      final future = Shift(id: 12, date: DateTime(2026, 11, 25), startMin: 600, endMin: 840, tipId: 12);
      final tipIn = Tip(id: 12, date: DateTime(2026, 11, 18), cash: 3000);
      final st = stats([z1, future], [t1, tipIn]);
      expect(st.tipsNet, 9000);
      expect(st.tipCount, 2);
      expect(st.workedMin, 240);
      expect(st.remainingMin, 0); // zmiana spoza okresu nie wchodzi do godzin okresu
      expect(st.tipsPerHour, 1500);
    });

    test('wpis spoza okresu połączony ze zmianą z okresu nie jest doliczany', () {
      final tipOut = Tip(id: 1, date: DateTime(2026, 11, 25), cash: 6000, hours: 4);
      final st = stats([z1], [tipOut]);
      expect(st.tipsNet, 0);
      expect(st.tipCount, 0);
      expect(st.workedMin, 240); // godziny zmiany z okresu zostają
      expect(st.tipsPerHour, isNull); // brak kwalifikującego się wpisu, nie zero
    });
  });

  group('hourlyResult: granica okresu', () {
    test('tryb „Na zmianę”: para należy do okresu datą zmiany (wpis spoza okresu liczy się ze zmianą)', () {
      final tipOut = Tip(id: 1, date: DateTime(2026, 11, 25), cash: 6000, hours: 4);
      final r = hourly(TipsPerHourMode.shift, [z1], [tipOut]);
      expect(r.perHour, 1500);
      expect(r.shiftsCounted, 1);
      expect(r.shiftsWithoutEntry, 0);
      // ten sam układ w trybie okresowym: wpis należy do okresu swoją datą, więc go nie ma
      expect(hourly(TipsPerHourMode.period, [z1], [tipOut]).perHour, isNull);
    });

    test('tryb „Na zmianę”: zmiana spoza okresu nie liczy się, nawet gdy jej wpis jest w okresie', () {
      final outside = Shift(id: 11, date: DateTime(2026, 11, 10), startMin: 600, endMin: 840, tipId: 11);
      final tipIn = Tip(id: 11, date: DateTime(2026, 11, 18), cash: 3000);
      final r = hourly(TipsPerHourMode.shift, [outside], [tipIn]);
      expect(r.perHour, isNull);
      expect(r.shiftsCounted, 0);
      expect(r.shiftsWithoutEntry, 0);
    });

    test('wpis szukany tylko w przekazanej liście: brak go na liście to zmiana bez wpisu', () {
      final r = hourly(TipsPerHourMode.shift, [z1], const []);
      expect(r.perHour, isNull);
      expect(r.shiftsCounted, 0);
      expect(r.shiftsWithoutEntry, 1);
    });
  });
}
