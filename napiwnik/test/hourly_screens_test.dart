import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:napiwnik/dates.dart';
import 'package:napiwnik/hourly.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/screens/dashboard.dart';
import 'package:napiwnik/screens/period_details.dart';
import 'package:napiwnik/screens/schedule.dart';
import 'package:napiwnik/screens/settings.dart';
import 'package:napiwnik/screens/stats.dart';
import 'package:napiwnik/store.dart';
import 'package:napiwnik/util.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Dane są ustawiane bezpośrednio w globalnym store (bez bazy). Ekrany liczą „teraz” z zegara,
// więc zmiany leżą dzisiaj o 00:00–00:01 i 00:10–00:11 (są już zakończone, o ile test nie
// uruchomiono tuż po północy; wtedy testy się pomijają).
//
// Zmiana 1 (1 min) ma wpis netto 6,00 zł, zmiana 2 (1 min) nie ma wpisu:
// - wynik zmiany 1: 600 gr * 60 / 1 min = 36000 gr/h,
// - tryb „Na zmianę”: 36000 gr/h z 1 zmiany, 1 zmiana bez wpisu,
// - tryb okresowy: 600 gr * 60 / 2 min = 18000 gr/h, 1 zmiana bez wpisu.
const _shiftRate = 36000;
const _periodRate = 18000;

bool _tooEarly() {
  final n = DateTime.now();
  return n.hour == 0 && n.minute < 12;
}

void _seed() {
  final today = dateOnly(DateTime.now());
  store.workplaces = [];
  store.filterId = null;
  store.tipsPerHourMode = TipsPerHourMode.period;
  store.shifts = [
    Shift(id: 1, date: today, startMin: 0, endMin: 1, tipId: 1),
    Shift(id: 2, date: today, startMin: 10, endMin: 11),
  ];
  store.tips = [Tip(id: 1, date: today, cash: 600)];
}

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pump();
}

Future<void> _setMode(WidgetTester tester, TipsPerHourMode mode) async {
  store.tipsPerHourMode = mode;
  store.refreshClock();
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pl');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _seed();
  });

  tearDown(() {
    store.shifts = [];
    store.tips = [];
    store.workplaces = [];
    store.filterId = null;
    store.tipsPerHourMode = TipsPerHourMode.period;
  });

  group('Dashboard', () {
    testWidgets('tryb okresowy: etykieta, wartość netto i zmiany bez wpisu', (tester) async {
      if (_tooEarly()) return;
      await _pump(tester, const DashboardScreen());
      expect(
        find.textContaining('Średnio na godzinę – okres: ${fmtMoney(_periodRate)}/h netto'),
        findsOneWidget,
      );
      expect(find.textContaining('zmiany bez wpisu: 1'), findsOneWidget);
      expect(find.textContaining('uwzględnione zmiany'), findsNothing);
    });

    testWidgets('tryb „Na zmianę”: etykieta, wartość netto i liczba uwzględnionych zmian', (tester) async {
      if (_tooEarly()) return;
      await _pump(tester, const DashboardScreen());
      await _setMode(tester, TipsPerHourMode.shift);
      expect(
        find.textContaining('Średnio na godzinę – zmiany z wpisem: ${fmtMoney(_shiftRate)}/h netto'),
        findsOneWidget,
      );
      expect(find.textContaining('uwzględnione zmiany: 1'), findsOneWidget);
      expect(find.textContaining('zmiany bez wpisu: 1'), findsOneWidget);
    });
  });

  group('Szczegóły okresu', () {
    testWidgets('tryb okresowy i tryb „Na zmianę”', (tester) async {
      if (_tooEarly()) return;
      await _pump(tester, const PeriodDetailsScreen());
      expect(
        find.textContaining('Średnio na godzinę – okres: ${fmtMoney(_periodRate)}/h netto'),
        findsOneWidget,
      );
      await _setMode(tester, TipsPerHourMode.shift);
      expect(
        find.textContaining('Średnio na godzinę – zmiany z wpisem: ${fmtMoney(_shiftRate)}/h netto'),
        findsOneWidget,
      );
      expect(find.textContaining('uwzględnione zmiany: 1'), findsOneWidget);
    });
  });

  group('Statystyki', () {
    testWidgets('zakres „Okres”: etykieta „okres”, po zmianie zakresu „zakres”', (tester) async {
      if (_tooEarly()) return;
      await _pump(tester, const StatsScreen());
      expect(find.text('Średnio na godzinę – okres'), findsOneWidget);
      expect(find.text('${fmtMoney(_periodRate)}/h netto'), findsOneWidget);

      await tester.tap(find.text('Całość'));
      await tester.pump();
      expect(find.text('Średnio na godzinę – zakres'), findsOneWidget);
      expect(find.text('Średnio na godzinę – okres'), findsNothing);
      expect(find.text('${fmtMoney(_periodRate)}/h netto'), findsOneWidget);
    });

    testWidgets('tryb „Na zmianę”: etykieta i wartość z wpisów zmian', (tester) async {
      if (_tooEarly()) return;
      await _pump(tester, const StatsScreen());
      await _setMode(tester, TipsPerHourMode.shift);
      expect(find.text('Średnio na godzinę – zmiany z wpisem'), findsOneWidget);
      expect(find.text('${fmtMoney(_shiftRate)}/h netto'), findsOneWidget);
    });
  });

  group('Grafik', () {
    testWidgets('kafelek zmiany pokazuje jej indywidualny wynik netto, niezależnie od trybu', (tester) async {
      if (_tooEarly()) return;
      final expected =
          'Napiwki wpisane: netto ${fmtMoney(600)} · ${fmtMoney(_shiftRate)}/h netto';
      await _pump(tester, const ScheduleScreen());
      expect(find.text(expected), findsOneWidget);
      await _setMode(tester, TipsPerHourMode.shift);
      expect(find.text(expected), findsOneWidget);
    });
  });

  group('Ustawienia', () {
    testWidgets('wybór trybu zmienia ustawienie i pokazuje ograniczenie', (tester) async {
      await _pump(tester, const SettingsScreen());
      expect(find.text('Na okres rozliczeniowy'), findsOneWidget);
      expect(find.textContaining('nie ma statusu zmiany'), findsOneWidget);

      await tester.tap(find.text('Napiwki na godzinę'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Na zmianę'));
      await tester.pumpAndSettle();

      expect(store.tipsPerHourMode, TipsPerHourMode.shift);
      expect(find.text('Na zmianę'), findsOneWidget);
    });
  });
}
