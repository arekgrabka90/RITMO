import 'package:napiwnik/backup.dart';
import 'package:napiwnik/dates.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/period.dart';
import 'package:napiwnik/restore.dart';

// Atrapy portów restore (D14) z wstrzykiwaniem błędów i symulacją zabicia procesu.
// To nie jest plik testowy (nie ma „_test” w nazwie), tylko wspólne narzędzia testów.

/// Wspólny licznik operacji wszystkich portów. Po ustawieniu [killAfter] = n, po n kolejnych
/// operacjach (liczonych od teraz) każde wywołanie rzuca wyjątek, jakby proces został zabity
/// (stan atrap zostaje zamrożony). null = działa normalnie.
class FakeEnv {
  int ops = 0;
  int? _killAt;

  set killAfter(int? n) => _killAt = n == null ? null : ops + n;

  void tick() {
    final k = _killAt;
    if (k != null && ops >= k) throw Exception('proces przerwany');
    ops++;
  }
}

class FakeDb implements RestoreDbPort {
  final FakeEnv? env;
  BackupData data;
  int replaceCalls = 0;
  int writes = 0;

  /// Numery wywołań replaceAll (od 1), które mają rzucić wyjątek (dane bez zmian).
  Set<int> failReplaceCalls = {};

  /// Numery wywołań replaceAll, po których w bazie brakuje ostatniego wpisu (błąd wykrywany weryfikacją).
  Set<int> corruptCalls = {};

  FakeDb(this.env, this.data);

  @override
  Future<BackupData> readAll() async {
    env?.tick();
    return data;
  }

  @override
  Future<void> replaceAll(BackupData b) async {
    env?.tick();
    replaceCalls++;
    if (failReplaceCalls.contains(replaceCalls)) throw Exception('błąd bazy');
    final tips = corruptCalls.contains(replaceCalls) && b.tips.isNotEmpty
        ? b.tips.sublist(0, b.tips.length - 1)
        : b.tips;
    data = BackupData(workplaces: b.workplaces, tips: tips, shifts: b.shifts, goal: 0);
    writes++;
  }
}

class FakePrefs implements RestorePrefsPort {
  final FakeEnv? env;
  final Map<String, Object> map;
  int writes = 0;
  Set<String> failWriteKeys = {};
  bool failFlagWrite = false;

  FakePrefs(this.env, this.map);

  @override
  Future<Map<String, Object>> read(List<String> keys) async {
    env?.tick();
    return {for (final k in keys) if (map.containsKey(k)) k: map[k]!};
  }

  @override
  Future<bool> write(String key, Object value) async {
    env?.tick();
    if (failWriteKeys.contains(key)) return false;
    map[key] = value;
    writes++;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    env?.tick();
    map.remove(key);
    writes++;
    return true;
  }

  @override
  Future<String?> readFlag() async {
    env?.tick();
    final v = map[restoreFlagKey];
    return v is String ? v : null;
  }

  @override
  Future<bool> writeFlag(String value) async {
    env?.tick();
    if (failFlagWrite) return false;
    map[restoreFlagKey] = value;
    writes++;
    return true;
  }

  @override
  Future<bool> clearFlag() async {
    env?.tick();
    map.remove(restoreFlagKey);
    writes++;
    return true;
  }
}

class FakeFiles implements RestoreFilesPort {
  final FakeEnv? env;
  final Map<String, String> files = {};
  int writes = 0;

  /// Nazwy plików, których zapis ma rzucić wyjątek.
  bool Function(String name)? failWrite;

  FakeFiles([this.env]);

  @override
  Future<void> write(String name, String content) async {
    env?.tick();
    if (failWrite != null && failWrite!(name)) throw Exception('błąd zapisu pliku');
    files[name] = content;
    writes++;
  }

  @override
  Future<String?> read(String name) async {
    env?.tick();
    return files[name];
  }

  @override
  Future<void> delete(String name) async {
    env?.tick();
    files.remove(name);
    writes++;
  }

  @override
  Future<List<String>> list() async {
    env?.tick();
    return files.keys.toList();
  }
}

String dumpOf(BackupData d) => encodeBackup(
      workplaces: d.workplaces,
      tips: d.tips,
      shifts: d.shifts,
      goal: 0,
    );

BackupData initialDb() => BackupData(
      workplaces: [Workplace.fromMap({'id': 7, 'name': 'Stary', 'hourly_rate': 0})],
      tips: [Tip(id: 9, date: DateTime(2026, 10, 1), cash: 123)],
      shifts: const [],
      goal: 0,
    );

/// Stan SharedPreferences przed restore. Brakuje m.in. `period_type`, `period_anchor` i `pay_offset`
/// (restore zapisze dwa pierwsze), a `pay_day` ma wartość 0 (istnieje, choć jak domyślna).
Map<String, Object> initialPrefs() => {
      'goal': 111,
      'week_start': 1,
      'pay_day': 0,
      'theme': 2,
      'tips_per_hour_mode': 'shift',
      'onboarded': true,
      'last_backup': 5,
      'pin_hash': 'h',
    };

BackupData sampleBackup() => BackupData(
      workplaces: [Workplace.fromMap({'id': 1, 'name': 'Bar', 'hourly_rate': 3000})],
      tips: [
        Tip(
          id: 1,
          workplaceId: 1,
          date: DateTime(2026, 11, 17),
          cash: 1000,
          card: 500,
          tipOut: 200,
          hours: 4,
          note: 'x',
          sales: 15000,
        ),
        Tip(id: 2, date: DateTime(2026, 11, 19), cash: 700, hours: 2.5),
      ],
      shifts: [
        Shift(id: 1, workplaceId: 1, date: DateTime(2026, 11, 17), startMin: 600, endMin: 840, tipId: 1),
      ],
      goal: 300000,
      settings: BackupSettings(
        weekStartDay: 3,
        periodType: PeriodType.values[1],
        periodAnchor: DateTime(2026, 11, 16),
        payDay: 10,
      ),
    );

/// Stan SharedPreferences po udanym restore z [sampleBackup].
Map<String, Object> finalPrefs() => {
      ...initialPrefs(),
      'goal': 300000,
      'week_start': 3,
      'period_type': 1,
      'period_anchor': dayKey(DateTime(2026, 11, 16)),
      'pay_day': 10,
    };

class Harness {
  final env = FakeEnv();
  late final FakeDb db;
  late final FakePrefs prefs;
  late final FakeFiles files;
  late final RestoreService svc;
  final String backupJson;
  int _n = 1000;

  Harness()
      : backupJson = encodeBackup(
          workplaces: sampleBackup().workplaces,
          tips: sampleBackup().tips,
          shifts: sampleBackup().shifts,
          goal: sampleBackup().goal,
          settings: sampleBackup().settings,
        ) {
    db = FakeDb(env, initialDb());
    prefs = FakePrefs(env, initialPrefs());
    files = FakeFiles(env);
    svc = RestoreService(db: db, prefs: prefs, files: files, newId: () => '${_n++}');
  }

  String get dbDump => dumpOf(db.data);
  String get initialDump => dumpOf(initialDb());
  String get backupDump => dumpOf(parseBackup(backupJson));

  /// Stan prefs bez znacznika operacji.
  Map<String, Object> get prefsView => {...prefs.map}..remove(restoreFlagKey);

  bool get hasFlag => prefs.map.containsKey(restoreFlagKey);

  int get totalWrites => db.writes + prefs.writes + files.writes;

  void resetCounters() {
    db.writes = 0;
    prefs.writes = 0;
    files.writes = 0;
  }
}

/// Harness po przerwaniu procesu w pierwszym kroku, w którym znacznik już istnieje (pliki są).
Future<Harness> interruptedHarness() async {
  for (var n = 0; n < 500; n++) {
    final h = Harness()..env.killAfter = n;
    try {
      await h.svc.run(h.backupJson);
    } catch (_) {}
    h.env.killAfter = null;
    if (await h.svc.inspect() != null) return h;
  }
  throw StateError('nie znaleziono przerwania ze znacznikiem');
}
