import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/db.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Testy schematu i migracji na prawdziwej bazie SQLite (sqflite_common_ffi), przez ten sam kod co
// aplikacja (AppDb.openAt: wersja 4, onConfigure, onCreate, onUpgrade).
//
// DDL starszych wersji (1, 2, 3) jest odtworzony z kroków onUpgrade w db.dart, bo oryginalnych
// instalacji nie mamy: v2 dodała tabelę shifts, v3 kolumnę workplaces.hourly_rate, v4 kolumnę
// tips.sales. Test pokazuje więc, że migracje z tak zbudowanych baz zachowują dane i prowadzą do
// tego samego schematu co baza utworzona od zera, ale nie jest dowodem na prawdziwe stare instalacje.

const _workplacesV1 = '''
  CREATE TABLE workplaces(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL
  )''';

const _workplacesV3 = '''
  CREATE TABLE workplaces(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    hourly_rate INTEGER NOT NULL DEFAULT 0
  )''';

const _tipsV3 = '''
  CREATE TABLE tips(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    workplace_id INTEGER REFERENCES workplaces(id) ON DELETE SET NULL,
    date TEXT NOT NULL,
    cash INTEGER NOT NULL DEFAULT 0,
    card INTEGER NOT NULL DEFAULT 0,
    tip_out INTEGER NOT NULL DEFAULT 0,
    hours REAL,
    note TEXT NOT NULL DEFAULT ''
  )''';

const _shifts = '''
  CREATE TABLE shifts(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    workplace_id INTEGER REFERENCES workplaces(id) ON DELETE SET NULL,
    date TEXT NOT NULL,
    start_min INTEGER NOT NULL,
    end_min INTEGER NOT NULL,
    note TEXT NOT NULL DEFAULT '',
    tip_id INTEGER REFERENCES tips(id) ON DELETE SET NULL
  )''';

final _expectedTips = <Map<String, Object?>>[
  {'id': 1, 'workplace_id': 1, 'date': '2026-11-17', 'cash': 1000, 'card': 0, 'tip_out': 0, 'hours': 4.0, 'note': 'a'},
  {'id': 2, 'workplace_id': 1, 'date': '2026-11-18', 'cash': 0, 'card': 500, 'tip_out': 100, 'hours': null, 'note': ''},
  {'id': 3, 'workplace_id': null, 'date': '2026-11-19', 'cash': 700, 'card': 300, 'tip_out': 200, 'hours': 2.5, 'note': 'b'},
];

final _expectedShifts = <Map<String, Object?>>[
  {'id': 1, 'workplace_id': 1, 'date': '2026-11-17', 'start_min': 600, 'end_min': 840, 'note': '', 'tip_id': 1},
  {'id': 2, 'workplace_id': null, 'date': '2026-11-19', 'start_min': 1320, 'end_min': 360, 'note': 'noc', 'tip_id': null},
];

late Directory _tmp;

String _path(String name) => p.join(_tmp.path, name);

/// Tworzy bazę w danej starszej wersji (1, 2 albo 3) z przykładowymi danymi i zamyka ją.
Future<void> _createLegacy(String path, int version) async {
  final db = await databaseFactory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: version,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await db.execute(version >= 3 ? _workplacesV3 : _workplacesV1);
        await db.execute(_tipsV3);
        await db.execute('CREATE INDEX idx_tips_date ON tips(date)');
        if (version >= 2) {
          await db.execute(_shifts);
          await db.execute('CREATE INDEX idx_shifts_date ON shifts(date)');
        }
      },
    ),
  );
  await db.insert('workplaces', {'id': 1, 'name': 'Bar', if (version >= 3) 'hourly_rate': 3000});
  for (final t in _expectedTips) {
    await db.insert('tips', t);
  }
  if (version >= 2) {
    for (final s in _expectedShifts) {
      await db.insert('shifts', s);
    }
  }
  await db.close();
}

Future<Set<String>> _schemaOf(Database db) async {
  final out = <String>{};
  for (final t in ['workplaces', 'tips', 'shifts']) {
    for (final c in await db.rawQuery('PRAGMA table_info($t)')) {
      out.add('$t.${c['name']}:${c['type']}:${c['notnull']}:${c['dflt_value']}:${c['pk']}');
    }
    for (final f in await db.rawQuery('PRAGMA foreign_key_list($t)')) {
      out.add('$t.fk:${f['from']}->${f['table']}.${f['to']}:${f['on_delete']}');
    }
  }
  final idx = await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'");
  for (final i in idx) {
    out.add('index:${i['name']}');
  }
  return out;
}

Future<Object?> _pragma(Database db, String name) async =>
    (await db.rawQuery('PRAGMA $name')).first[name];

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    _tmp = Directory.systemTemp.createTempSync('napiwnik_db_');
  });

  tearDown(() {
    _tmp.deleteSync(recursive: true);
  });

  group('migracje do wersji 4', () {
    for (final from in [1, 2, 3]) {
      test('z wersji $from: dane zostają, nowe kolumny mają wartości domyślne', () async {
        final path = _path('old.db');
        await _createLegacy(path, from);

        final db = await AppDb.openAt(path, singleInstance: false);
        try {
          expect(await _pragma(db, 'user_version'), 4);
          expect(await _pragma(db, 'foreign_keys'), 1);

          // workplaces.hourly_rate: zachowana z v3, w v1 i v2 dodana z wartością 0
          expect(await db.query('workplaces'), [
            {'id': 1, 'name': 'Bar', 'hourly_rate': from >= 3 ? 3000 : 0},
          ]);

          // tips: wszystkie dotychczasowe kolumny bez zmian, nowa kolumna sales ma NULL
          final tips = await db.rawQuery(
              'SELECT id, workplace_id, date, cash, card, tip_out, hours, note FROM tips ORDER BY id');
          expect(tips, _expectedTips);
          final sales = await db.rawQuery('SELECT sales FROM tips');
          expect(sales.length, 3);
          expect(sales.every((r) => r['sales'] == null), isTrue);

          // shifts: tabela istnieje (od v2), dane zachowane
          final shifts = await db.query('shifts', orderBy: 'id');
          expect(shifts, from >= 2 ? _expectedShifts : isEmpty);

          // sumy kwot i godzin takie same jak przed migracją
          final sums = (await db.rawQuery(
                  'SELECT SUM(cash) AS c, SUM(card) AS d, SUM(tip_out) AS o, SUM(hours) AS h FROM tips'))
              .single;
          expect(sums, {'c': 1700, 'd': 800, 'o': 300, 'h': 6.5});
        } finally {
          await db.close();
        }
      });
    }

    test('ponowne otwarcie bazy w wersji 4 niczego nie zmienia', () async {
      final path = _path('old.db');
      await _createLegacy(path, 1);

      final first = await AppDb.openAt(path, singleInstance: false);
      final before = await first.rawQuery('SELECT * FROM tips ORDER BY id');
      final schemaBefore = await _schemaOf(first);
      await first.close();

      final second = await AppDb.openAt(path, singleInstance: false);
      try {
        expect(await _pragma(second, 'user_version'), 4);
        expect(await second.rawQuery('SELECT * FROM tips ORDER BY id'), before);
        expect(await _schemaOf(second), schemaBefore);
      } finally {
        await second.close();
      }
    });

    test('schemat po migracji z v1, v2 i v3 jest taki sam jak w bazie utworzonej od zera', () async {
      final fresh = await AppDb.openAt(_path('fresh.db'), singleInstance: false);
      final expected = await _schemaOf(fresh);
      await fresh.close();

      for (final from in [1, 2, 3]) {
        final path = _path('old$from.db');
        await _createLegacy(path, from);
        final db = await AppDb.openAt(path, singleInstance: false);
        try {
          expect(await _schemaOf(db), expected, reason: 'migracja z wersji $from');
        } finally {
          await db.close();
        }
      }
    });
  });

  group('schemat wersji 4 utworzony od zera', () {
    late Database db;

    setUp(() async {
      db = await AppDb.openAt(inMemoryDatabasePath, singleInstance: false);
    });

    tearDown(() async {
      await db.close();
    });

    test('klucze obce są włączone, wersja to 4', () async {
      expect(await _pragma(db, 'foreign_keys'), 1);
      expect(await _pragma(db, 'user_version'), 4);
    });

    test('usunięcie miejsca zeruje workplace_id we wpisach i zmianach, rekordy zostają', () async {
      await db.insert('workplaces', {'id': 1, 'name': 'Bar'});
      await db.insert('tips', {'id': 1, 'workplace_id': 1, 'date': '2026-11-17', 'cash': 100});
      await db.insert('shifts', {'id': 1, 'workplace_id': 1, 'date': '2026-11-17', 'start_min': 600, 'end_min': 840});

      await db.delete('workplaces', where: 'id = 1');

      expect((await db.query('tips')).single['workplace_id'], isNull);
      expect((await db.query('shifts')).single['workplace_id'], isNull);
    });

    test('usunięcie wpisu zeruje tip_id w zmianie, zmiana zostaje', () async {
      await db.insert('tips', {'id': 1, 'date': '2026-11-17', 'cash': 100});
      await db.insert('shifts', {'id': 1, 'date': '2026-11-17', 'start_min': 600, 'end_min': 840, 'tip_id': 1});

      await db.delete('tips', where: 'id = 1');

      expect((await db.query('shifts')).single['tip_id'], isNull);
    });

    test('wpis z nieistniejącym miejscem pracy jest odrzucany (klucz obcy)', () async {
      await expectLater(
        db.insert('tips', {'date': '2026-11-17', 'cash': 100, 'workplace_id': 99}),
        throwsA(anything),
      );
    });

    test('obecne zachowanie: brak UNIQUE na shifts.tip_id (dwie zmiany mogą wskazywać ten sam wpis)', () async {
      await db.insert('tips', {'id': 1, 'date': '2026-11-17', 'cash': 100});
      await db.insert('shifts', {'date': '2026-11-17', 'start_min': 600, 'end_min': 840, 'tip_id': 1});
      await db.insert('shifts', {'date': '2026-11-18', 'start_min': 600, 'end_min': 840, 'tip_id': 1});

      final rows = await db.query('shifts');
      expect(rows.length, 2);
      expect(rows.every((r) => r['tip_id'] == 1), isTrue);
    });
  });
}
