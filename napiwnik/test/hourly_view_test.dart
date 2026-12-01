import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/hourly.dart';
import 'package:napiwnik/hourly_view.dart';
import 'package:napiwnik/util.dart';

HourlyResult res({int? perHour, int counted = 0, int without = 0, bool current = false}) =>
    HourlyResult(
      perHour: perHour,
      shiftsCounted: counted,
      shiftsWithoutEntry: without,
      hasCurrent: current,
      entriesWithoutHours: 0,
    );

void main() {
  test('nazwy trybów w Ustawieniach', () {
    expect(tipsPerHourModeName(TipsPerHourMode.period), 'Na okres rozliczeniowy');
    expect(tipsPerHourModeName(TipsPerHourMode.shift), 'Na zmianę');
  });

  test('etykiety: okres, zakres i zmiany z wpisem', () {
    expect(hourlyLabel(TipsPerHourMode.period), 'Średnio na godzinę – okres');
    expect(hourlyLabel(TipsPerHourMode.period, window: 'zakres'), 'Średnio na godzinę – zakres');
    expect(hourlyLabel(TipsPerHourMode.shift), 'Średnio na godzinę – zmiany z wpisem');
    expect(
      hourlyLabel(TipsPerHourMode.shift, window: 'zakres'),
      'Średnio na godzinę – zmiany z wpisem',
    );
  });

  test('wartość: brak wpisu to myślnik, potwierdzone zero to zero (zawsze netto)', () {
    expect(hourlyValueText(res()), '—');
    expect(hourlyValueText(res(perHour: 0)), '${fmtMoney(0)}/h netto');
    expect(hourlyValueText(res(perHour: 1800)), '${fmtMoney(1800)}/h netto');
  });

  test('wartość: oznaczenie, gdy w wyniku jest zmiana bieżąca', () {
    expect(
      hourlyValueText(res(perHour: 1800, current: true)),
      '${fmtMoney(1800)}/h netto (z bieżącą zmianą)',
    );
  });

  test('podpis w trybie okresowym: etykieta, wartość i zmiany bez wpisu', () {
    final lines = hourlyCaptionLines(
      TipsPerHourMode.period,
      res(perHour: 1286, counted: 2, without: 1),
    );
    expect(lines, [
      'Średnio na godzinę – okres: ${fmtMoney(1286)}/h netto',
      'zmiany bez wpisu: 1',
    ]);
  });

  test('podpis w trybie „Na zmianę”: liczba uwzględnionych zmian', () {
    final lines = hourlyCaptionLines(
      TipsPerHourMode.shift,
      res(perHour: 1800, counted: 2, without: 1),
    );
    expect(lines, [
      'Średnio na godzinę – zmiany z wpisem: ${fmtMoney(1800)}/h netto',
      'uwzględnione zmiany: 2',
      'zmiany bez wpisu: 1',
    ]);
  });

  test('podpis bez kwalifikujących się zmian: sam myślnik', () {
    expect(
      hourlyCaptionLines(TipsPerHourMode.shift, res()),
      ['Średnio na godzinę – zmiany z wpisem: —'],
    );
    expect(
      hourlyCaptionLines(TipsPerHourMode.period, res(), window: 'zakres'),
      ['Średnio na godzinę – zakres: —'],
    );
  });

  test('wynik zmiany: netto i oznaczenie zmiany bieżącej', () {
    expect(shiftRateText(const ShiftRate(2000, current: false)), '${fmtMoney(2000)}/h netto');
    expect(
      shiftRateText(const ShiftRate(3000, current: true)),
      '${fmtMoney(3000)}/h netto (bieżąca)',
    );
    expect(shiftRateText(const ShiftRate(0, current: false)), '${fmtMoney(0)}/h netto');
  });
}
