import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:napiwnik/dates.dart';
import 'package:napiwnik/period.dart';
import 'package:napiwnik/screens/dashboard.dart';
import 'package:napiwnik/screens/settings.dart';
import 'package:napiwnik/store.dart';
import 'package:napiwnik/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

// M0-C: kontrolka „Dni po końcu okresu” w Ustawieniach i licznik do wypłaty na Dashboardzie
// dla okresu tygodniowego i dwutygodniowego. Testy opierają się na dzisiejszej dacie (jak inne
// testy widżetów), a oczekiwane wartości liczą z niej.

void _resetStore() {
  store
    ..workplaces = []
    ..tips = []
    ..shifts = []
    ..filterId = null
    ..periodType = PeriodType.monthly
    ..periodAnchor = weekStart(dateOnly(DateTime.now()))
    ..payDay = 0
    ..payOffset = -1
    ..goal = 0;
}

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pump(WidgetTester tester, Widget screen) async {
  _tallScreen(tester);
  await tester.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), home: screen));
  await tester.pump();
}

/// Zamyka ekran, żeby zatrzymać jego timery przed końcem testu.
Future<void> _dispose(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pl');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _resetStore();
  });

  group('Ustawienia: sekcja Wypłata', () {
    testWidgets('okres miesięczny: Dzień wypłaty, bez Dni po końcu okresu', (tester) async {
      await _pump(tester, const SettingsScreen());
      expect(find.text('Dzień wypłaty'), findsOneWidget);
      expect(find.text('Dni po końcu okresu'), findsNothing);
      await _dispose(tester);
    });

    for (final type in [PeriodType.weekly, PeriodType.biweekly]) {
      testWidgets('$type: Dni po końcu okresu zamiast Dnia wypłaty, domyślnie Nie ustawiono', (tester) async {
        store.periodType = type;
        await _pump(tester, const SettingsScreen());
        expect(find.text('Dni po końcu okresu'), findsOneWidget);
        expect(find.text('Dzień wypłaty'), findsNothing);
        expect(find.text('Nie ustawiono'), findsOneWidget);
        await _dispose(tester);
      });
    }

    testWidgets('zapis wartości 0–14 zmienia payOffset, puste pole wraca do -1', (tester) async {
      store.periodType = PeriodType.weekly;
      await _pump(tester, const SettingsScreen());

      await tester.tap(find.text('Dni po końcu okresu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '3');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(store.payOffset, 3);
      expect(find.textContaining('3 dni po końcu okresu, najbliższa'), findsOneWidget);

      await tester.tap(find.text('Dni po końcu okresu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '0');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(store.payOffset, 0);
      expect(find.textContaining('w ostatnim dniu okresu, najbliższa'), findsOneWidget);

      await tester.tap(find.text('Dni po końcu okresu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(store.payOffset, -1);
      expect(find.text('Nie ustawiono'), findsOneWidget);

      await _dispose(tester);
    });

    testWidgets('wartości spoza 0–14 i nie-liczby są odrzucane, okno zostaje otwarte', (tester) async {
      store.periodType = PeriodType.biweekly;
      store.payOffset = 4;
      await _pump(tester, const SettingsScreen());

      await tester.tap(find.text('Dni po końcu okresu'));
      await tester.pumpAndSettle();
      for (final bad in ['15', '-1', 'abc', '2,5']) {
        await tester.enterText(find.byType(TextField), bad);
        await tester.tap(find.text('Zapisz'));
        await tester.pumpAndSettle();
        expect(find.text('Podaj liczbę od 0 do 14'), findsOneWidget, reason: bad);
        expect(store.payOffset, 4, reason: bad);
      }

      await tester.enterText(find.byType(TextField), '14');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(store.payOffset, 14);

      await _dispose(tester);
    });
  });

  group('Dashboard: licznik do wypłaty', () {
    testWidgets('okres tygodniowy z payOffset: licznik pojawia się (wypłata w ciągu 7 dni)', (tester) async {
      store.periodType = PeriodType.weekly;
      store.periodAnchor = weekStart(dateOnly(DateTime.now()));
      store.payOffset = 0; // koniec bieżącego tygodnia: 0–6 dni od dziś
      await _pump(tester, const DashboardScreen());
      expect(store.daysToPay, isNotNull);
      expect(find.text('Do wypłaty'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('okres dwutygodniowy z payOffset: licznik pojawia się tylko w ostatnim tygodniu przed wypłatą', (tester) async {
      store.periodType = PeriodType.biweekly;
      store.periodAnchor = weekStart(dateOnly(DateTime.now()));
      store.payOffset = 0; // koniec bieżącego okresu: 7–13 dni od dziś, licznik tylko gdy 7 lub mniej
      await _pump(tester, const DashboardScreen());
      final days = store.daysToPay!;
      expect(find.text('Do wypłaty'), days <= 7 ? findsOneWidget : findsNothing);
      await _dispose(tester);
    });

    testWidgets('brak payOffset (-1): bez licznika, nawet gdy payDay jest ustawiony', (tester) async {
      store.periodType = PeriodType.weekly;
      store.payDay = dateOnly(DateTime.now()).day;
      store.payOffset = -1;
      await _pump(tester, const DashboardScreen());
      expect(find.text('Do wypłaty'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('okres miesięczny: licznik z dnia miesiąca działa jak dotychczas', (tester) async {
      store.periodType = PeriodType.monthly;
      store.payDay = dateOnly(DateTime.now()).day; // dzisiaj
      store.payOffset = -1;
      await _pump(tester, const DashboardScreen());
      expect(find.text('Do wypłaty'), findsOneWidget);
      expect(find.text('Dziś wypłata!'), findsOneWidget);
      await _dispose(tester);
    });
  });
}
