import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/labels.dart';
import 'package:napiwnik/util.dart';

void main() {
  test('wartość godzinowa jest oznaczona jako netto', () {
    expect(perHourNet(1286), '${fmtMoney(1286)}/h netto');
    expect(perHourNet(0), '${fmtMoney(0)}/h netto');
  });

  test('procent utargu jest oznaczony jako brutto', () {
    expect(salesShareText(8), '8% napiwków brutto');
    expect(salesShareShortText(10), '10% brutto');
    expect(salesShareOfSalesText(8), '8% utargu (brutto)');
    expect(entrySalesShareText(11.234), 'napiwek brutto ok. 11,2% utargu');
  });

  test('cel i raport sa oznaczone jako netto', () {
    expect(goalLabel(300000), 'Cel netto ${fmtMoney(300000)}');
    expect(reportHourlyLabel, 'Napiwki na godzinę (netto)');
  });

  test('etykiety kwot netto w Statystykach i szczegółach okresu', () {
    expect(statsAvgPerShiftLabel, 'Średnio na zmianę (netto)');
    expect(statsBestShiftLabel, 'Najlepsza zmiana (netto)');
    expect(statsByWorkplaceTitle, 'Wg miejsca pracy (netto)');
    expect(statsWeekdayChartTitle, 'Średnio na zmianę (netto) wg dnia tygodnia');
    expect(periodByPlaceTitle, 'Napiwki według miejsca (netto)');
    expect(netLabel, 'netto');
  });

  test('żaden tekst nie miesza brutto i netto w jednej liczbie', () {
    final texts = <String>[
      perHourNet(1000),
      salesShareText(8),
      salesShareShortText(8),
      salesShareOfSalesText(8),
      entrySalesShareText(8),
      goalLabel(1000),
      reportHourlyLabel,
      statsAvgPerShiftLabel,
      statsBestShiftLabel,
      statsByWorkplaceTitle,
      statsWeekdayChartTitle,
      periodByPlaceTitle,
    ];
    for (final t in texts) {
      expect(t.contains('brutto') && t.contains('netto'), isFalse, reason: t);
    }
  });
}
