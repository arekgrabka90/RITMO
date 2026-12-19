import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/dates.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/period.dart';
import 'package:napiwnik/planning.dart';
import 'package:napiwnik/store.dart';
import 'package:napiwnik/util.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Zapis ustawień w Store (M0-B, część `await` w setterach): wynik zapisu, brak zmiany stanu przy błędzie,
// brak wyjątków. Setery nie dotykają bazy, więc testy nie potrzebują SQLite.

/// SharedPreferences, którego zapisy zawsze się nie udają (zwracają false).
class _FailingPrefs implements SharedPreferences {
  @override
  Future<bool> setInt(String key, int value) async => false;

  @override
  Future<bool> setString(String key, String value) async => false;

  @override
  Future<bool> setBool(String key, bool value) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('udany zapis', () {
    test('każde ustawienie trafia do pamięci telefonu i do stanu, wynik to true', () async {
      final s = Store();
      var notified = 0;
      s.addListener(() => notified++);

      expect(await s.setGoal(5000), isTrue);
      expect(await s.setThemeMode(ThemeMode.dark), isTrue);
      expect(await s.setWeekStartDay(3), isTrue);
      expect(await s.setPeriodType(PeriodType.values[1]), isTrue);
      expect(await s.setPeriodAnchor(DateTime(2026, 11, 16, 13, 30)), isTrue);
      expect(await s.setPayDay(10), isTrue);
      expect(await s.setPayOffset(3), isTrue);
      expect(await s.setLastRange(const TimeRange(600, 840)), isTrue);
      expect(await s.markBackupDone(), isTrue);
      expect(await s.markOnboarded(), isTrue);
      expect(await s.setTemplates(const []), isTrue);

      expect(s.goal, 5000);
      expect(s.themeMode, ThemeMode.dark);
      expect(s.weekStartDay, 3);
      expect(s.periodType, PeriodType.values[1]);
      expect(s.periodAnchor, dateOnly(DateTime(2026, 11, 16)));
      expect(s.payDay, 10);
      expect(s.payOffset, 3);
      expect(s.lastRange, const TimeRange(600, 840));
      expect(s.lastBackupAt, isNotNull);
      expect(s.onboarded, isTrue);
      expect(notified, greaterThan(0));

      final p = await SharedPreferences.getInstance();
      expect(p.getInt('goal'), 5000);
      expect(p.getInt('theme'), ThemeMode.dark.index);
      expect(p.getInt('week_start'), 3);
      expect(p.getInt('period_type'), 1);
      expect(p.getString('period_anchor'), dayKey(DateTime(2026, 11, 16)));
      expect(p.getInt('pay_day'), 10);
      expect(p.getInt('pay_offset'), 3);
      expect(p.getInt('range_start'), 600);
      expect(p.getInt('range_end'), 840);
      expect(p.getInt('last_backup'), s.lastBackupAt!.millisecondsSinceEpoch);
      expect(p.getBool('onboarded'), isTrue);
      expect(p.getString('templates'), '[]');
    });
  });

  group('nieudany zapis', () {
    test('wynik to false, stan w pamięci bez zmian, bez powiadomień i bez wyjątku', () async {
      final s = Store()..prefsProvider = () async => _FailingPrefs();
      final anchor = s.periodAnchor;
      final range = s.lastRange;
      var notified = 0;
      s.addListener(() => notified++);

      expect(await s.setGoal(5000), isFalse);
      expect(await s.setThemeMode(ThemeMode.dark), isFalse);
      expect(await s.setWeekStartDay(3), isFalse);
      expect(await s.setPeriodType(PeriodType.values[1]), isFalse);
      expect(await s.setPeriodAnchor(DateTime(2026, 11, 16)), isFalse);
      expect(await s.setPayDay(10), isFalse);
      expect(await s.setPayOffset(3), isFalse);
      expect(await s.setLastRange(const TimeRange(600, 840)), isFalse);
      expect(await s.markBackupDone(), isFalse);
      expect(await s.markOnboarded(), isFalse);

      expect(s.goal, 0);
      expect(s.themeMode, ThemeMode.system);
      expect(s.weekStartDay, DateTime.monday);
      expect(s.periodType, PeriodType.monthly);
      expect(s.periodAnchor, anchor);
      expect(s.payDay, 0);
      expect(s.payOffset, -1);
      expect(s.lastRange, range);
      expect(s.lastBackupAt, isNull);
      expect(s.onboarded, isFalse);
      expect(notified, 0);

      final p = await SharedPreferences.getInstance();
      expect(p.getKeys(), isEmpty);
    });

    test('lista szablonów zmienia się od razu, a po nieudanym zapisie wraca do poprzedniej', () async {
      final s = Store()..prefsProvider = () async => _FailingPrefs();
      var notified = 0;
      s.addListener(() => notified++);

      expect(await s.setTemplates(const []), isFalse);

      expect(s.templates, isEmpty);
      expect(notified, 2); // zmiana od razu i cofnięcie
    });

    test('wyjątek przy dostępie do pamięci też daje false, a nie wyjątek', () async {
      final s = Store()..prefsProvider = () async => throw Exception('brak dostępu');

      expect(await s.setGoal(5000), isFalse);
      expect(await s.setLastRange(const TimeRange(600, 840)), isFalse);
      expect(await s.markBackupDone(), isFalse);
      expect(s.goal, 0);
    });

    test('wartości spoza zakresu to false i nic nie jest zapisane', () async {
      final s = Store();

      expect(await s.setWeekStartDay(0), isFalse);
      expect(await s.setWeekStartDay(8), isFalse);
      expect(await s.setPayDay(-1), isFalse);
      expect(await s.setPayDay(32), isFalse);
      expect(await s.setPayOffset(-2), isFalse);
      expect(await s.setPayOffset(15), isFalse);

      final p = await SharedPreferences.getInstance();
      expect(p.getKeys(), isEmpty);
      expect(s.weekStartDay, DateTime.monday);
      expect(s.payDay, 0);
      expect(s.payOffset, -1);
    });
  });
}
