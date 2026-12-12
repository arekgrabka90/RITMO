import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup.dart';
import 'dates.dart';
import 'db.dart';
import 'models.dart';

// Bezpieczny restore wg D14 = A (docs/development/RITMO_D14_Safe_Restore.md, Architecture §6a).
// Orkiestracja jest oddzielona od bazy, SharedPreferences i plików trzema małymi portami,
// więc testy używają atrap z wstrzykiwaniem błędów w każdym kroku.

/// Klucz znacznika przerwanej operacji. Wartość to JSON: id operacji i skróty SHA-256 trzech plików.
const restoreFlagKey = 'restore_in_progress';

/// Klucze SharedPreferences, które restore może zmienić. Ich dokładny stan (wartość albo brak)
/// jest zapisywany przed operacją i przywracany przy wycofaniu.
const restorePrefsKeys = <String>[
  'goal',
  'week_start',
  'period_type',
  'period_anchor',
  'pay_day',
  'pay_offset',
  'templates',
];

/// Port bazy: odczyt całej zawartości i zastąpienie jej w jednej transakcji.
abstract class RestoreDbPort {
  /// Zawartość bazy (cel jest w SharedPreferences, więc goal = 0).
  Future<BackupData> readAll();

  /// Zastępuje wszystkie dane danymi z kopii (z zachowaniem identyfikatorów) w jednej transakcji.
  Future<void> replaceAll(BackupData data);
}

/// Port ustawień: dokładny odczyt, zapis z wynikiem, usuwanie klucza i znacznik operacji.
abstract class RestorePrefsPort {
  /// Dokładny stan kluczy: klucz jest w mapie tylko wtedy, gdy istnieje (wartość int albo String).
  Future<Map<String, Object>> read(List<String> keys);
  Future<bool> write(String key, Object value);
  Future<bool> remove(String key);
  Future<String?> readFlag();
  Future<bool> writeFlag(String value);
  Future<bool> clearFlag();
}

/// Port plików roboczych w katalogu dokumentów aplikacji.
abstract class RestoreFilesPort {
  Future<void> write(String name, String content);

  /// Null, gdy pliku nie ma.
  Future<String?> read(String name);
  Future<void> delete(String name);
  Future<List<String>> list();
}

/// Błąd przywracania z komunikatem po polsku. [recoveryNeeded] = znacznik i pliki odzyskiwania
/// zostały zachowane, a przy następnym starcie aplikacja pokaże ekran odzyskiwania.
class RestoreFailure implements Exception {
  final String message;
  final bool recoveryNeeded;
  const RestoreFailure(this.message, {this.recoveryNeeded = false});

  @override
  String toString() => message;
}

/// Liczby wierszy oraz sumy kwot i godzin: odcisk do weryfikacji po zapisie i po wycofaniu.
List<int> restoreFingerprint(BackupData d) {
  var cash = 0;
  var card = 0;
  var tipOut = 0;
  var hours = 0; // w tysięcznych godziny, żeby suma nie zależała od kolejności dodawania
  for (final t in d.tips) {
    cash += t.cash;
    card += t.card;
    tipOut += t.tipOut;
    hours += ((t.hours ?? 0) * 1000).round();
  }
  return [d.workplaces.length, d.tips.length, d.shifts.length, cash, card, tipOut, hours];
}

bool _sameFingerprint(BackupData a, BackupData b) {
  final x = restoreFingerprint(a);
  final y = restoreFingerprint(b);
  if (x.length != y.length) return false;
  for (var i = 0; i < x.length; i++) {
    if (x[i] != y[i]) return false;
  }
  return true;
}

/// Stan przerwanej operacji widziany przy starcie. Gdy nie da się wykonać żadnej z dwóch opcji,
/// to stan awaryjny ([emergency]): aplikacja niczego nie zmienia i blokuje korzystanie.
class RecoveryState {
  final String id;
  final bool canFinish;
  final String? finishBlocked;
  final bool canRollback;
  final String? rollbackBlocked;
  const RecoveryState({
    required this.id,
    required this.canFinish,
    this.finishBlocked,
    required this.canRollback,
    this.rollbackBlocked,
  });

  bool get emergency => !canFinish && !canRollback;
}

class _Op {
  final String id;
  final String source;
  final String pre;
  final String preSettings;
  const _Op(this.id, this.source, this.pre, this.preSettings);

  String encode() => jsonEncode({
        'id': id,
        'source': source,
        'pre': pre,
        'settings': preSettings,
      });

  static _Op? tryParse(String? raw) {
    if (raw == null) return null;
    try {
      final d = jsonDecode(raw);
      if (d is! Map) return null;
      final id = d['id'];
      final source = d['source'];
      final pre = d['pre'];
      final settings = d['settings'];
      if (id is! String || !RegExp(r'^\d+$').hasMatch(id)) return null;
      if (source is! String || pre is! String || settings is! String) return null;
      return _Op(id, source, pre, settings);
    } catch (_) {
      return null;
    }
  }
}

String _timestampId() => DateTime.now().millisecondsSinceEpoch.toString();

String _sourceName(String id) => 'restore-source-$id.json';
String _preName(String id) => 'pre-restore-$id.json';
String _settingsName(String id) => 'pre-restore-settings-$id.json';

String _hash(String s) => sha256.convert(utf8.encode(s)).toString();

class RestoreService {
  final RestoreDbPort db;
  final RestorePrefsPort prefs;
  final RestoreFilesPort files;
  final String Function() _newId;

  RestoreService({
    required this.db,
    required this.prefs,
    required this.files,
    String Function()? newId,
  }) : _newId = newId ?? _timestampId;

  // ---- restore z pliku kopii (kroki 1-8 z D14) ----

  /// Rzuca FormatException przy złym pliku (przed jakąkolwiek zmianą) albo [RestoreFailure].
  Future<void> run(String json) async {
    final backup = parseBackup(json); // krok 1: walidacja całego pliku
    if (await prefs.readFlag() != null) {
      throw const RestoreFailure(
          'Poprzednie przywracanie nie zostało dokończone. Uruchom aplikację ponownie i wybierz Dokończ albo Wycofaj.');
    }
    final op = await _prepare(json); // kroki 2-4
    var dbTouched = false;
    try {
      await _applySettings(backup); // krok 5
      dbTouched = true;
      await db.replaceAll(backup); // krok 6
      await _verify(backup); // krok 7
    } catch (e) {
      final ok = await _rollbackOp(op, restoreDb: dbTouched);
      if (ok) {
        throw RestoreFailure(
            'Przywracanie nie powiodło się. Dane i ustawienia wróciły do stanu sprzed operacji. ($e)');
      }
      throw const RestoreFailure(
        'Przywracanie nie powiodło się i nie udało się cofnąć zmian. Uruchom aplikację ponownie: pojawi się ekran odzyskiwania.',
        recoveryNeeded: true,
      );
    }
    await _finalize(op); // krok 8
  }

  /// Kroki 2-4: pliki robocze z odczytem kontrolnym i znacznik. Błąd = nic się nie zmienia, pliki
  /// tej operacji są sprzątane.
  Future<_Op> _prepare(String json) async {
    final id = _newId();
    try {
      final sourceHash = await _writeVerified(_sourceName(id), json);
      final current = await db.readAll();
      final goalNow = (await prefs.read(const ['goal']))['goal'];
      final preJson = encodeBackup(
        workplaces: current.workplaces,
        tips: current.tips,
        shifts: current.shifts,
        goal: goalNow is int && goalNow >= 0 ? goalNow : 0,
      );
      final preParsed = parseBackup(preJson);
      if (!_sameFingerprint(current, preParsed)) {
        throw const RestoreFailure('Nie można bezpiecznie zapisać obecnych danych przed przywracaniem.');
      }
      final preHash = await _writeVerified(_preName(id), preJson);
      final before = await prefs.read(restorePrefsKeys);
      final settingsHash = await _writeVerified(_settingsName(id), _encodeSettings(before));
      final op = _Op(id, sourceHash, preHash, settingsHash);
      if (!await prefs.writeFlag(op.encode())) {
        throw const RestoreFailure('Nie udało się zapisać znacznika przywracania.');
      }
      return op;
    } catch (e) {
      await _abort(id);
      if (e is RestoreFailure) rethrow;
      throw RestoreFailure('Nie udało się przygotować przywracania. Dane nie zostały zmienione. ($e)');
    }
  }

  Future<String> _writeVerified(String name, String content) async {
    await files.write(name, content);
    final back = await files.read(name);
    if (back == null || back != content || _hash(back) != _hash(content)) {
      throw const RestoreFailure('Nie udało się zapisać pliku roboczego przywracania.');
    }
    return _hash(content);
  }

  Future<void> _applySettings(BackupData b) async {
    await _put('goal', b.goal);
    final st = b.settings;
    if (st == null) return;
    final ws = st.weekStartDay;
    if (ws != null) await _put('week_start', ws);
    final pt = st.periodType;
    if (pt != null) await _put('period_type', pt.index);
    final pa = st.periodAnchor;
    if (pa != null) await _put('period_anchor', dayKey(pa));
    final pd = st.payDay;
    if (pd != null) await _put('pay_day', pd);
    final po = st.payOffset;
    if (po != null) await _put('pay_offset', po);
    final tl = st.templates;
    if (tl != null) {
      await _put('templates', jsonEncode([for (final t in tl) if (t.valid) t.toMap()]));
    }
  }

  Future<void> _put(String key, Object value) async {
    if (!await prefs.write(key, value)) {
      throw RestoreFailure('Nie udało się zapisać ustawienia $key.');
    }
  }

  Future<void> _verify(BackupData expected) async {
    final after = await db.readAll();
    if (!_sameFingerprint(after, expected)) {
      throw const RestoreFailure('Weryfikacja danych po przywróceniu nie powiodła się.');
    }
  }

  /// Krok 8: zdjęcie znacznika, potem sprzątanie plików wcześniejszych operacji (zostają pliki
  /// tylko tej, ostatniej).
  Future<void> _finalize(_Op op) async {
    try {
      if (!await prefs.clearFlag()) throw StateError('znacznik nie został usunięty');
    } catch (_) {
      throw const RestoreFailure(
        'Dane zostały przywrócone, ale nie udało się zakończyć operacji. Uruchom aplikację ponownie i wybierz Dokończ.',
        recoveryNeeded: true,
      );
    }
    await _deleteOtherOperations(op.id);
  }

  // ---- wycofanie ----

  /// Przywraca stan sprzed operacji z plików `pre-restore`. Wszystkie wymagane pliki są wczytane
  /// i sprawdzone ZANIM cokolwiek zostanie zapisane. Znacznik i pliki zostają, jeśli się nie uda.
  Future<bool> _rollbackOp(_Op op, {required bool restoreDb}) async {
    try {
      BackupData? pre;
      if (restoreDb) {
        final raw = await files.read(_preName(op.id));
        if (raw == null || _hash(raw) != op.pre) return false;
        pre = parseBackup(raw);
      }
      final rawSettings = await files.read(_settingsName(op.id));
      if (rawSettings == null || _hash(rawSettings) != op.preSettings) return false;
      final exact = _decodeSettings(rawSettings);
      if (exact == null) return false;
      if (pre != null) {
        await db.replaceAll(pre);
        if (!_sameFingerprint(await db.readAll(), pre)) return false;
      }
      await _restoreSettings(exact);
      if (!await prefs.clearFlag()) return false;
      await _cleanup(op.id);
      return true;
    } catch (_) {
      return false;
    }
  }

  String _encodeSettings(Map<String, Object> before) => jsonEncode({
        for (final k in restorePrefsKeys)
          k: before.containsKey(k) ? {'v': before[k]} : {'absent': true},
      });

  /// Klucz -> wartość albo null (klucza nie było). Null jako wynik = plik nieczytelny.
  Map<String, Object?>? _decodeSettings(String raw) {
    try {
      final d = jsonDecode(raw);
      if (d is! Map) return null;
      final out = <String, Object?>{};
      for (final k in restorePrefsKeys) {
        final e = d[k];
        if (e is! Map) return null;
        if (e['absent'] == true) {
          out[k] = null;
        } else {
          final v = e['v'];
          if (v is int || v is String) {
            out[k] = v;
          } else {
            return null;
          }
        }
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  /// Ustawia lub usuwa każdy klucz dokładnie wg pliku (operacja zastępująca, więc powtarzalna).
  Future<void> _restoreSettings(Map<String, Object?> exact) async {
    for (final e in exact.entries) {
      final v = e.value;
      final ok = v == null ? await prefs.remove(e.key) : await prefs.write(e.key, v);
      if (!ok) throw RestoreFailure('Nie udało się przywrócić ustawienia ${e.key}.');
    }
    final now = await prefs.read(restorePrefsKeys);
    for (final e in exact.entries) {
      final v = e.value;
      final same = v == null ? !now.containsKey(e.key) : now[e.key] == v;
      if (!same) throw RestoreFailure('Weryfikacja ustawienia ${e.key} nie powiodła się.');
    }
  }

  // ---- odzyskiwanie przy starcie (znacznik obecny) ----

  /// Null, gdy nie ma przerwanej operacji. Tylko odczyty: nic nie zapisuje i nie otwiera bazy.
  Future<RecoveryState?> inspect() async {
    final raw = await prefs.readFlag();
    if (raw == null) return null;
    final op = _Op.tryParse(raw);
    if (op == null) {
      const why = 'znacznik przerwanej operacji jest nieczytelny';
      return const RecoveryState(
        id: '',
        canFinish: false,
        finishBlocked: why,
        canRollback: false,
        rollbackBlocked: why,
      );
    }
    final finishWhy = await _checkSource(op);
    final rollbackWhy = await _checkRollback(op);
    return RecoveryState(
      id: op.id,
      canFinish: finishWhy == null,
      finishBlocked: finishWhy,
      canRollback: rollbackWhy == null,
      rollbackBlocked: rollbackWhy,
    );
  }

  /// Dokończ: kroki 5-8 z `restore-source`. Znacznik zostaje do udanej weryfikacji.
  Future<void> finish() async {
    final op = await _requireOp();
    final reason = await _checkSource(op);
    if (reason != null) throw RestoreFailure('Nie można dokończyć: $reason.');
    final backup = parseBackup((await files.read(_sourceName(op.id)))!);
    try {
      await _applySettings(backup);
      await db.replaceAll(backup);
      await _verify(backup);
    } catch (e) {
      throw RestoreFailure(
        'Nie udało się dokończyć przywracania. Pliki odzyskiwania zostały zachowane, możesz spróbować ponownie. ($e)',
        recoveryNeeded: true,
      );
    }
    await _finalize(op);
  }

  /// Wycofaj: baza i ustawienia z plików `pre-restore`, potem weryfikacja.
  Future<void> rollback() async {
    final op = await _requireOp();
    final reason = await _checkRollback(op);
    if (reason != null) throw RestoreFailure('Nie można wycofać: $reason.');
    if (!await _rollbackOp(op, restoreDb: true)) {
      throw const RestoreFailure(
        'Nie udało się wycofać zmian. Pliki odzyskiwania zostały zachowane, możesz spróbować ponownie.',
        recoveryNeeded: true,
      );
    }
  }

  Future<_Op> _requireOp() async {
    final op = _Op.tryParse(await prefs.readFlag());
    if (op == null) {
      throw const RestoreFailure('Nie ma przerwanej operacji przywracania do obsłużenia.');
    }
    return op;
  }

  /// Null = Dokończ dostępne, w przeciwnym razie powód niedostępności.
  Future<String?> _checkSource(_Op op) async {
    try {
      final raw = await files.read(_sourceName(op.id));
      if (raw == null) return 'brak pliku kopii, z której przywracano dane';
      if (_hash(raw) != op.source) return 'plik kopii jest niezgodny z zapisanym skrótem';
      parseBackup(raw);
      return null;
    } on FormatException {
      return 'plik kopii jest uszkodzony';
    } catch (_) {
      return 'nie można odczytać pliku kopii';
    }
  }

  /// Null = Wycofaj dostępne, w przeciwnym razie powód niedostępności.
  Future<String?> _checkRollback(_Op op) async {
    try {
      final pre = await files.read(_preName(op.id));
      if (pre == null) return 'brak pliku z danymi sprzed przywracania';
      if (_hash(pre) != op.pre) return 'plik z danymi sprzed przywracania jest niezgodny z zapisanym skrótem';
      parseBackup(pre);
      final settings = await files.read(_settingsName(op.id));
      if (settings == null) return 'brak pliku z ustawieniami sprzed przywracania';
      if (_hash(settings) != op.preSettings) {
        return 'plik z ustawieniami sprzed przywracania jest niezgodny z zapisanym skrótem';
      }
      if (_decodeSettings(settings) == null) return 'plik z ustawieniami sprzed przywracania jest uszkodzony';
      return null;
    } on FormatException {
      return 'plik z danymi sprzed przywracania jest uszkodzony';
    } catch (_) {
      return 'nie można odczytać plików sprzed przywracania';
    }
  }

  // ---- sprzątanie (najlepszy wysiłek, nigdy nie zmienia wyniku operacji) ----

  Future<void> _abort(String id) async {
    try {
      await prefs.clearFlag();
    } catch (_) {}
    await _cleanup(id);
  }

  Future<void> _cleanup(String id) async {
    for (final name in [_sourceName(id), _preName(id), _settingsName(id)]) {
      try {
        await files.delete(name);
      } catch (_) {}
    }
  }

  Future<void> _deleteOtherOperations(String keepId) async {
    try {
      final re = RegExp(r'^(?:restore-source|pre-restore-settings|pre-restore)-(\d+)\.json$');
      for (final name in await files.list()) {
        final m = re.firstMatch(name);
        if (m == null || m.group(1) == keepId) continue;
        try {
          await files.delete(name);
        } catch (_) {}
      }
    } catch (_) {}
  }
}

// ---- implementacje produkcyjne portów ----

class SqfliteRestoreDb implements RestoreDbPort {
  @override
  Future<BackupData> readAll() async {
    final db = await AppDb.instance;
    final workplaces = (await db.query('workplaces', orderBy: 'id')).map(Workplace.fromMap).toList();
    final tips = (await db.query('tips', orderBy: 'id')).map(Tip.fromMap).toList();
    final shifts = (await db.query('shifts', orderBy: 'id')).map(Shift.fromMap).toList();
    return BackupData(workplaces: workplaces, tips: tips, shifts: shifts, goal: 0);
  }

  @override
  Future<void> replaceAll(BackupData backup) async {
    final db = await AppDb.instance;
    await db.transaction((txn) async {
      await txn.delete('shifts');
      await txn.delete('tips');
      await txn.delete('workplaces');
      for (final w in backup.workplaces) {
        await txn.insert('workplaces', w.toMap());
      }
      for (final t in backup.tips) {
        await txn.insert('tips', t.toMap());
      }
      for (final s in backup.shifts) {
        await txn.insert('shifts', s.toMap());
      }
    });
  }
}

class SharedPrefsRestorePrefs implements RestorePrefsPort {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<Map<String, Object>> read(List<String> keys) async {
    final p = await _prefs;
    final out = <String, Object>{};
    for (final k in keys) {
      if (!p.containsKey(k)) continue;
      final v = p.get(k);
      if (v is int || v is String) {
        out[k] = v!;
      } else {
        throw StateError('Nieobsługiwany typ ustawienia $k');
      }
    }
    return out;
  }

  @override
  Future<bool> write(String key, Object value) async {
    final p = await _prefs;
    if (value is int) return p.setInt(key, value);
    if (value is String) return p.setString(key, value);
    return false;
  }

  @override
  Future<bool> remove(String key) async => (await _prefs).remove(key);

  @override
  Future<String?> readFlag() async => (await _prefs).getString(restoreFlagKey);

  @override
  Future<bool> writeFlag(String value) async => (await _prefs).setString(restoreFlagKey, value);

  @override
  Future<bool> clearFlag() async => (await _prefs).remove(restoreFlagKey);
}

/// Pliki w katalogu dokumentów aplikacji. Zapis przez plik tymczasowy i zmianę nazwy.
/// Pliki są niezaszyfrowanym JSON-em z pełnymi danymi (patrz „Prywatność” w dokumentacji D14).
class DocumentsRestoreFiles implements RestoreFilesPort {
  Future<Directory> _dir() => getApplicationDocumentsDirectory();

  @override
  Future<void> write(String name, String content) async {
    final path = p.join((await _dir()).path, name);
    final tmp = File('$path.tmp');
    await tmp.writeAsString(content, flush: true);
    await tmp.rename(path);
  }

  @override
  Future<String?> read(String name) async {
    final f = File(p.join((await _dir()).path, name));
    if (!await f.exists()) return null;
    return f.readAsString();
  }

  @override
  Future<void> delete(String name) async {
    final f = File(p.join((await _dir()).path, name));
    if (await f.exists()) await f.delete();
  }

  @override
  Future<List<String>> list() async {
    final names = <String>[];
    await for (final e in (await _dir()).list()) {
      if (e is File) names.add(p.basename(e.path));
    }
    return names;
  }
}

/// Tylko dla testów: podmienia pliki robocze (null = katalog dokumentów aplikacji).
RestoreFilesPort? testRestoreFiles;

RestoreService productionRestoreService() => RestoreService(
      db: SqfliteRestoreDb(),
      prefs: SharedPrefsRestorePrefs(),
      files: testRestoreFiles ?? DocumentsRestoreFiles(),
    );
