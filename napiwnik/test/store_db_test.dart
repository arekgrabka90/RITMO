import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/db.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/restore.dart';
import 'package:napiwnik/store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'restore_fakes.dart';

// Testy Store na prawdziwej bazie SQLite w pamięci (sqflite_common_ffi), przez ten sam kod co
// aplikacja. Od M0-B restore idzie przez orkiestrację D14 (restore.dart), a pliki robocze są tu
// w pamięci (FakeFiles). Szczegółowe scenariusze błędów restore są w restore_test.dart (atrapy).

late Database _db;

Future<Database> _freshDb() async {
  final db = await AppDb.openAt(inMemoryDatabasePath, singleInstance: false);
  AppDb.testInstance = db;
  return db;
}

Shift _shiftOn(int day, {int? workplaceId}) =>
    Shift(workplaceId: workplaceId, date: DateTime(2026, 11, day), startMin: 600, endMin: 840);

Tip _tipOn(int day, {int cash = 1000, int? workplaceId}) =>
    Tip(workplaceId: workplaceId, date: DateTime(2026, 11, day), cash: cash);

/// Miejsce, zmiana z wpisem napiwków, wpis samodzielny i cel: komplet danych do kopii zapasowej.
Future<Store> _populated() async {
  final s = Store();
  await s.addWorkplace('Bar', rate: 3000);
  final wid = s.workplaces.single.id!;
  await s.addShift(_shiftOn(17, workplaceId: wid));
  await s.addTipForShift(
    Tip(
      workplaceId: wid,
      date: DateTime(2026, 11, 17),
      cash: 1000,
      card: 500,
      tipOut: 200,
      hours: 4,
      note: 'x',
      sales: 15000,
    ),
    s.shifts.single,
  );
  await s.addTip(Tip(date: DateTime(2026, 11, 19), cash: 700, hours: 2.5));
  await s.setGoal(300000);
  return s;
}

List<Map<String, Object?>> _tips(Store s) => [for (final t in s.tips) t.toMap()];
List<Map<String, Object?>> _shifts(Store s) => [for (final x in s.shifts) x.toMap()];
List<Map<String, Object?>> _places(Store s) => [for (final w in s.workplaces) w.toMap()];

Future<int> _count(String table) async =>
    (await _db.rawQuery('SELECT COUNT(*) AS n FROM $table')).first['n']! as int;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    testRestoreFiles = FakeFiles();
    _db = await _freshDb();
  });

  tearDown(() async {
    AppDb.testInstance = null;
    testRestoreFiles = null;
    await _db.close();
  });

  group('odczyt i miejsca pracy', () {
    test('load na pustej bazie', () async {
      final s = Store();
      await s.load();
      expect(s.workplaces, isEmpty);
      expect(s.tips, isEmpty);
      expect(s.shifts, isEmpty);
      expect(s.goal, 0);
    });

    test('miejsca pracy: dodanie, zmiana i kolejność alfabetyczna bez względu na wielkość liter', () async {
      final s = Store();
      await s.addWorkplace('bar', rate: 3000);
      await s.addWorkplace('Aula');
      expect(s.workplaces.map((w) => w.name), ['Aula', 'bar']);
      final bar = s.workplaces.last;
      await s.updateWorkplace(bar.id!, 'Bar', 3500);
      expect(s.workplaces.map((w) => w.name), ['Aula', 'Bar']);
      expect(s.rates, {bar.id!: 3500}); // miejsce bez stawki nie jest w mapie stawek
    });
  });

  group('wpisy napiwków i zmiany', () {
    test('wpisy: dodanie nadaje id i sortuje od najnowszego, potem zmiana i usunięcie', () async {
      final s = Store();
      await s.addTip(_tipOn(10));
      await s.addTip(_tipOn(12, cash: 500));
      expect(s.tips.map((t) => t.date.day), [12, 10]);
      expect(s.tips.every((t) => t.id != null), isTrue);

      final first = s.tips.first;
      await s.updateTip(Tip(id: first.id, date: first.date, cash: 700));
      expect(s.tips.first.cash, 700);
      expect((await _db.query('tips', where: 'id = ?', whereArgs: [first.id])).single['cash'], 700);

      expect(await s.deleteTip(s.tips.first), isTrue);
      expect(s.tips.length, 1);
      expect(await _count('tips'), 1);
    });

    test('addTipForShift łączy wpis ze zmianą w bazie i w pamięci', () async {
      final s = Store();
      await s.addShift(_shiftOn(10));
      await s.addTipForShift(_tipOn(10), s.shifts.single);
      final tip = s.tips.single;
      expect(s.shifts.single.tipId, tip.id);
      expect((await _db.query('shifts')).single['tip_id'], tip.id);
    });

    test('druga próba wpisu do tej samej zmiany kończy się StateError, bez drugiego wpisu', () async {
      final s = Store();
      await s.addShift(_shiftOn(10));
      await s.addTipForShift(_tipOn(10), s.shifts.single);
      await expectLater(
        s.addTipForShift(_tipOn(11), s.shifts.single),
        throwsA(isA<StateError>()),
      );
      expect(s.tips.length, 1);
      expect(await _count('tips'), 1);
    });

    test('usunięcie zmiany zostawia jej wpis napiwków jako wpis samodzielny', () async {
      final s = Store();
      await s.addShift(_shiftOn(10));
      await s.addTipForShift(_tipOn(10), s.shifts.single);
      expect(await s.deleteShift(s.shifts.single), isTrue);
      expect(s.shifts, isEmpty);
      expect(s.tips.length, 1);
      expect(await _count('tips'), 1);
      expect(await _count('shifts'), 0);
    });

    test('usunięcie wpisu odczącza go od zmiany, zmiana zostaje', () async {
      final s = Store();
      await s.addShift(_shiftOn(10));
      await s.addTipForShift(_tipOn(10), s.shifts.single);
      expect(await s.deleteTip(s.tips.single), isTrue);
      expect(s.tips, isEmpty);
      expect(s.shifts.single.tipId, isNull);
      expect((await _db.query('shifts')).single['tip_id'], isNull);
    });

    test('usunięcie miejsca zeruje przypisanie we wpisach i zmianach, filtr się czyści', () async {
      final s = Store();
      await s.addWorkplace('Bar');
      final wid = s.workplaces.single.id!;
      await s.addTip(_tipOn(10, workplaceId: wid));
      await s.addShift(_shiftOn(10, workplaceId: wid));
      s.setFilter(wid);

      await s.deleteWorkplace(wid);

      expect(s.workplaces, isEmpty);
      expect(s.filterId, isNull);
      expect(s.tips.single.workplaceId, isNull);
      expect(s.shifts.single.workplaceId, isNull);
    });

    test('applyBulk dodaje i zastępuje zmiany, revertBulk przywraca dane (zastąpiona zmiana wraca pod nowym id)', () async {
      final s = Store();
      await s.addShift(_shiftOn(10));
      final old = s.shifts.single;

      final result = await s.applyBulk(add: [_shiftOn(11), _shiftOn(12)], replace: [old]);
      expect(s.shifts.map((x) => x.date.day), [11, 12]);

      await s.revertBulk(result);
      expect(s.shifts.map((x) => x.date.day), [10]);
      // obecne zachowanie: cofnięcie wstawia zastąpioną zmianę jako nowy rekord (z nowym id)
      expect(s.shifts.single.id, isNot(old.id));
      expect(await _count('shifts'), 1);
    });
  });

  group('kopia zapasowa i restore (przez orkiestrację D14)', () {
    test('kopia przywrócona do pustej bazy daje te same dane i identyfikatory', () async {
      final src = await _populated();
      final json = src.backupJson();
      final tips = _tips(src);
      final shifts = _shifts(src);
      final places = _places(src);

      // nowa, pusta baza
      await _db.close();
      _db = await _freshDb();
      final dst = Store();
      await dst.restore(json);

      expect(_tips(dst), tips);
      expect(_shifts(dst), shifts);
      expect(_places(dst), places);
      expect(dst.goal, 300000);
      expect(dst.shifts.single.tipId, dst.tips.firstWhere((t) => t.sales == 15000).id);
    });

    test('restore zastępuje wszystkie dotychczasowe dane', () async {
      final src = await _populated();
      final json = src.backupJson();
      final tips = _tips(src);

      await _db.close();
      _db = await _freshDb();
      final other = Store();
      await other.addWorkplace('Stary');
      await other.addTip(_tipOn(1, cash: 123));
      await other.addShift(_shiftOn(2));

      await other.restore(json);

      expect(other.workplaces.map((w) => w.name), ['Bar']);
      expect(_tips(other), tips);
      expect(other.shifts.length, 1);
      expect(await _count('tips'), 2);
    });

    test('po udanym restore nie ma znacznika, a pliki ostatniej operacji zostają', () async {
      final src = await _populated();
      final json = src.backupJson();
      final files = FakeFiles();
      testRestoreFiles = files;

      await _db.close();
      _db = await _freshDb();
      await Store().restore(json);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(restoreFlagKey), isFalse);
      expect(files.files.length, 3);
    });

    test('uszkodzony plik: FormatException i dane bez zmian (w pamięci i w bazie)', () async {
      final s = await _populated();
      final tips = _tips(s);
      final shifts = _shifts(s);

      await expectLater(s.restore('to nie jest kopia'), throwsFormatException);

      expect(_tips(s), tips);
      expect(_shifts(s), shifts);
      expect(await _count('tips'), 2);
      expect(await _count('shifts'), 1);
      expect(await _count('workplaces'), 1);
    });
  });
}
