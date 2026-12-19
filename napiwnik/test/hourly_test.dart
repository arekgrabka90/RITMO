import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/hourly.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/overview.dart';
import 'package:napiwnik/period.dart';

void main() {
  final period = BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 22));
  // sobota 21.11.2026, 12:00: zmiany z 18-20.11 są już zakończone
  final now = DateTime(2026, 11, 21, 12, 0);

  // Z1: 18.11 18:00–22:00 (240 min), Z2: 19.11 18:00–00:00 (360 min, przez północ),
  // Z3: 20.11 10:00–14:00 (240 min, bez wpisu)
  final z1 = Shift(id: 1, date: DateTime(2026, 11, 18), startMin: 1080, endMin: 1320, tipId: 1);
  final z2 = Shift(id: 2, date: DateTime(2026, 11, 19), startMin: 1080, endMin: 0, tipId: 2);
  final z3 = Shift(id: 3, date: DateTime(2026, 11, 20), startMin: 600, endMin: 840);
  final t1 = Tip(id: 1, date: DateTime(2026, 11, 18), cash: 6000, hours: 4);
  final t2 = Tip(id: 2, date: DateTime(2026, 11, 19), cash: 12000, hours: 6);

  group('tryb z ustawień', () {
    test('brak klucza i nieznana wartość dają tryb okresowy', () {
      expect(tipsPerHourModeFromPref(null), TipsPerHourMode.period);
      expect(tipsPerHourModeFromPref(''), TipsPerHourMode.period);
      expect(tipsPerHourModeFromPref('cokolwiek'), TipsPerHourMode.period);
    });

    test('zapis i odczyt', () {
      for (final m in TipsPerHourMode.values) {
        expect(tipsPerHourModeFromPref(tipsPerHourModeToPref(m)), m);
      }
      expect(tipsPerHourModeFromPref('shift'), TipsPerHourMode.shift);
    });
  });

  group('shiftRate (wynik zmiany)', () {
    test('netto / czas zmiany', () {
      expect(shiftRate(z1, t1, now)!.perHour, 1500);
      expect(shiftRate(z2, t2, now)!.perHour, 2000); // zmiana przez północ: 360 min
      expect(shiftRate(z1, t1, now)!.current, isFalse);
    });

    test('brak wpisu to null, nie zero', () {
      expect(shiftRate(z3, null, now), isNull);
    });

    test('wpis z netto 0 to potwierdzone 0, nie null', () {
      final zero = Tip(id: 1, date: DateTime(2026, 11, 18), hours: 5);
      expect(shiftRate(z1, zero, now)!.perHour, 0);
    });

    test('zmiana w toku liczy czas do teraz i jest oznaczona jako bieżąca', () {
      final r = shiftRate(z1, t1, DateTime(2026, 11, 18, 20, 0))!;
      expect(r.perHour, 3000); // 6000 / 120 min
      expect(r.current, isTrue);
    });

    test('przed początkiem zmiany null', () {
      expect(shiftRate(z1, t1, DateTime(2026, 11, 18, 17, 0)), isNull);
      expect(shiftRate(z1, t1, DateTime(2026, 11, 18, 18, 0)), isNull);
    });

    test('zmiana przez północ: w trakcie i po końcu', () {
      final mid = shiftRate(z2, t2, DateTime(2026, 11, 19, 23, 0))!;
      expect(mid.perHour, 2400); // 12000 / 300 min
      expect(mid.current, isTrue);
      final after = shiftRate(z2, t2, DateTime(2026, 11, 20, 0, 30))!;
      expect(after.perHour, 2000); // limit 360 min
      expect(after.current, isFalse);
    });

    test('połówki zaokrąglane od zera (jak .round())', () {
      final s = Shift(id: 9, date: DateTime(2026, 11, 18), startMin: 600, endMin: 720, tipId: 9);
      expect(shiftRate(s, Tip(id: 9, date: DateTime(2026, 11, 18), cash: 1), now)!.perHour, 1);
      expect(shiftRate(s, Tip(id: 9, date: DateTime(2026, 11, 18), tipOut: 1), now)!.perHour, -1);
    });
  });

  group('hourlyResult', () {
    HourlyResult run(TipsPerHourMode mode,
            {List<Shift>? shifts, List<Tip>? tips, DateTime? at}) =>
        hourlyResult(
          mode: mode,
          period: period,
          shifts: shifts ?? [z1, z2, z3],
          tips: tips ?? [t1, t2],
          now: at ?? now,
        );

    test('tryb „Na zmianę” to średnia ważona czasem, nie zwykła średnia stawek', () {
      final r = run(TipsPerHourMode.shift);
      expect(r.perHour, 1800); // 18000 / 600 min; zwykła średnia dałaby 1750
      expect(r.shiftsCounted, 2);
      expect(r.shiftsWithoutEntry, 1);
      expect(r.hasCurrent, isFalse);
    });

    test('tryb okresowy: zmiana bez wpisu jest w mianowniku', () {
      final r = run(TipsPerHourMode.period);
      expect(r.perHour, 1286); // 18000 / 840 min
      expect(r.shiftsCounted, 2);
      expect(r.shiftsWithoutEntry, 1);
    });

    test('brak kwalifikującej się zmiany to null', () {
      final r = run(TipsPerHourMode.shift, shifts: [z3], tips: const []);
      expect(r.perHour, isNull);
      expect(r.shiftsCounted, 0);
      expect(r.shiftsWithoutEntry, 1);
      expect(run(TipsPerHourMode.period, shifts: [z3], tips: const []).perHour, isNull);
    });

    test('zmiana jeszcze niezaczęta nie liczy się w żadnym trybie', () {
      final future = Shift(id: 4, date: DateTime(2026, 11, 22), startMin: 600, endMin: 840);
      for (final m in TipsPerHourMode.values) {
        final r = run(m, shifts: [z1, future], tips: [t1]);
        expect(r.perHour, 1500, reason: '$m');
        expect(r.shiftsWithoutEntry, 0, reason: '$m');
      }
    });

    test('zmiana w toku z wpisem jest oznaczona jako bieżąca', () {
      final at = DateTime(2026, 11, 18, 20, 0);
      final r = run(TipsPerHourMode.shift, shifts: [z1], tips: [t1], at: at);
      expect(r.perHour, 3000);
      expect(r.hasCurrent, isTrue);
    });

    test('wpis samodzielny bez godzin: poza wskaźnikiem, w sumie netto (zmiana C1)', () {
      final standalone = Tip(id: 5, date: DateTime(2026, 11, 19), cash: 4000);
      final r = run(TipsPerHourMode.period, shifts: [z1], tips: [t1, standalone]);
      expect(r.perHour, 1500); // wcześniej: 10000 * 60 / 240 = 2500
      expect(r.entriesWithoutHours, 1);
      final st = computePeriodStats(
        period: period,
        shifts: [z1],
        tips: [t1, standalone],
        rates: const {},
        now: now,
      );
      expect(st.tipsNet, 10000);
      expect(st.tipCount, 2);
      expect(st.workedMin, 240);
    });

    test('wpis samodzielny z godzinami liczy się do licznika i mianownika', () {
      final standalone = Tip(id: 5, date: DateTime(2026, 11, 19), cash: 3000, hours: 2);
      final r = run(TipsPerHourMode.period, shifts: [z1], tips: [t1, standalone]);
      expect(r.perHour, 1500); // 9000 / 360 min
      expect(r.entriesWithoutHours, 0);
    });
  });

  group('computePeriodStats: stawka godzinowa', () {
    test('wpis połączony ze zmianą jeszcze niezaczętą nie wchodzi do licznika (zmiana C2)', () {
      final future = Shift(id: 7, date: DateTime(2026, 11, 22), startMin: 600, endMin: 840, tipId: 7);
      final tf = Tip(id: 7, date: DateTime(2026, 11, 21), cash: 3000);
      final st = computePeriodStats(
        period: period,
        shifts: [z1, future],
        tips: [t1, tf],
        rates: const {},
        now: now,
      );
      expect(st.tipsPerHour, 1500); // wcześniej: 9000 * 60 / 240 = 2250
      expect(st.tipsNet, 9000);
      expect(st.tipCount, 2);
      expect(st.workedMin, 240);
      expect(st.remainingMin, 240);
    });

    test('połówki: .round() zaokrągla od zera, także dla ujemnych', () {
      PeriodStats withNet(int net) => PeriodStats(
            tipsNet: net,
            tipsGross: net,
            tipCount: 1,
            shiftCount: 0,
            workedMin: 120,
            remainingMin: 0,
            wages: 0,
            hasRates: false,
          );
      expect(withNet(1).tipsPerHour, 1);
      expect(withNet(-1).tipsPerHour, -1);
      expect(withNet(3).tipsPerHour, 2);
      expect(withNet(0).tipsPerHour, 0);
    });

    test('stare wywołania PeriodStats bez nowych pól liczą jak dawniej', () {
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
      expect(st.tipsPerHour, 348);
    });

    test('prognoza korzysta z tej samej stawki co okres', () {
      final shifts = [
        Shift(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), startMin: 600, endMin: 840, tipId: 1),
        Shift(id: 2, workplaceId: 1, date: DateTime(2026, 11, 25), startMin: 600, endMin: 840),
      ];
      final tips = [Tip(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), cash: 2000)];
      final st = computePeriodStats(
        period: BillingPeriod(DateTime(2026, 11, 16), DateTime(2026, 11, 30)),
        shifts: shifts,
        tips: tips,
        rates: {1: 3000},
        now: DateTime(2026, 11, 21, 12, 0),
      );
      expect(st.tipsPerHour, 500);
      expect(st.forecastTotal, 28000);
    });

    test('obecne zachowanie: przy filtrze miejsca wpis bez swojej zmiany liczy się jak samodzielny', () {
      // zmiana odfiltrowana (np. inne miejsce niż wpis), więc nie ma jej na liście
      final st = computePeriodStats(
        period: period,
        shifts: const [],
        tips: [t1],
        rates: const {},
        now: now,
      );
      expect(st.workedMin, 240); // z Tip.hours
      expect(st.tipsPerHour, 1500);
    });
  });
}
