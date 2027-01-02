import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDb {
  static Database? _db;
  static Future<Database> get instance async => _db ??= await _open();

  /// Tylko dla testów: podmienia bazę używaną przez aplikację (null = następne otwarcie czyta plik).
  @visibleForTesting
  static set testInstance(Database? db) => _db = db;

  static Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openAt(p.join(dir, 'napiwnik.db'));
  }

  /// Otwiera bazę w podanej ścieżce z obecnym schematem i migracjami (wersja 4). Aplikacja woła to
  /// z [_open] ze ścieżką `napiwnik.db`; testy podają własną ścieżkę (plik tymczasowy albo baza w pamięci).
  static Future<Database> openAt(String path, {bool singleInstance = true}) {
    return openDatabase(
      path,
      version: 4,
      singleInstance: singleInstance,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE workplaces(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            hourly_rate INTEGER NOT NULL DEFAULT 0
          )''');
        await db.execute('''
          CREATE TABLE tips(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            workplace_id INTEGER REFERENCES workplaces(id) ON DELETE SET NULL,
            date TEXT NOT NULL,
            cash INTEGER NOT NULL DEFAULT 0,
            card INTEGER NOT NULL DEFAULT 0,
            tip_out INTEGER NOT NULL DEFAULT 0,
            hours REAL,
            note TEXT NOT NULL DEFAULT '',
            sales INTEGER
          )''');
        await db.execute('CREATE INDEX idx_tips_date ON tips(date)');
        await _createShifts(db);
      },
      // Każda zmiana schematu = nowa wersja + migracja tutaj (bez kasowania danych).
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) await _createShifts(db);
        if (oldV < 3) {
          // Wersja 3: stawka godzinowa miejsca pracy (grosze za godzinę, 0 = brak).
          await db.execute(
              'ALTER TABLE workplaces ADD COLUMN hourly_rate INTEGER NOT NULL DEFAULT 0');
        }
        if (oldV < 4) {
          // Wersja 4: utarg podany przez kelnera (grosze, NULL = nie podano). Dana tylko informacyjna.
          await db.execute('ALTER TABLE tips ADD COLUMN sales INTEGER');
        }
      },
    );
  }

  /// Wersja 2: grafik. date = dzień rozpoczęcia zmiany, start_min i end_min = minuty od północy.
  /// Gdy end_min <= start_min, zmiana kończy się następnego dnia. tip_id = wpis napiwków do tej zmiany.
  static Future<void> _createShifts(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS shifts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workplace_id INTEGER REFERENCES workplaces(id) ON DELETE SET NULL,
        date TEXT NOT NULL,
        start_min INTEGER NOT NULL,
        end_min INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        tip_id INTEGER REFERENCES tips(id) ON DELETE SET NULL
      )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_shifts_date ON shifts(date)');
  }
}
