import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/backup.dart';
import 'package:napiwnik/restore.dart';

import 'restore_fakes.dart';

// Testy restore wg D14 na atrapach portów (bez sqflite_common_ffi): błąd wstrzykiwany w każdym
// kroku oraz symulacja zabicia procesu po każdej operacji. Kryteria D14-K1 ... K11, K15, K17.

Future<RestoreFailure> _failure(Future<void> f) async {
  try {
    await f;
  } on RestoreFailure catch (e) {
    return e;
  }
  fail('oczekiwano RestoreFailure');
}

void _expectUntouched(Harness h) {
  expect(h.dbDump, h.initialDump);
  expect(h.prefsView, initialPrefs());
  expect(h.hasFlag, isFalse);
}

void main() {
  group('restore z pliku', () {
    test('sukces: dane, ustawienia i pliki tylko tej operacji; klucze spoza kopii nietknięte (K9, K11)', () async {
      final h = Harness();
      await h.svc.run(h.backupJson);
      expect(h.dbDump, h.backupDump);
      expect(h.prefsView, finalPrefs()); // theme, PIN, onboarded, last_backup, tips_per_hour_mode bez zmian
      expect(h.hasFlag, isFalse);
      expect(h.files.files.keys.toSet(), {
        'restore-source-1000.json',
        'pre-restore-1000.json',
        'pre-restore-settings-1000.json',
      });
    });

    test('K9 retencja: po drugim udanym restore zostają pliki tylko ostatniej operacji', () async {
      final h = Harness();
      await h.svc.run(h.backupJson);
      await h.svc.run(h.backupJson);
      expect(h.files.files.length, 3);
      expect(h.files.files.keys.every((n) => n.endsWith('-1001.json')), isTrue);
    });

    test('K1 zły plik: FormatException, brak zmian, brak zapisów i plików', () async {
      final h = Harness();
      await expectLater(h.svc.run('to nie jest kopia'), throwsFormatException);
      _expectUntouched(h);
      expect(h.totalWrites, 0);
      expect(h.files.files, isEmpty);
    });

    final fileCases = <String, bool Function(String)>{
      'plik źródła': (n) => n.startsWith('restore-source'),
      'plik stanu poprzedniego': (n) => RegExp(r'^pre-restore-\d').hasMatch(n),
      'plik ustawień poprzednich': (n) => n.startsWith('pre-restore-settings'),
    };
    for (final e in fileCases.entries) {
      test('K2 błąd zapisu: ${e.key}: brak zmian, pliki tej operacji sprzątnięte', () async {
        final h = Harness();
        h.files.failWrite = e.value;
        final f = await _failure(h.svc.run(h.backupJson));
        expect(f.recoveryNeeded, isFalse);
        _expectUntouched(h);
        expect(h.db.replaceCalls, 0);
        expect(h.files.files, isEmpty);
      });
    }

    test('K2 błąd zapisu znacznika: brak zmian, pliki sprzątnięte', () async {
      final h = Harness();
      h.prefs.failFlagWrite = true;
      final f = await _failure(h.svc.run(h.backupJson));
      expect(f.recoveryNeeded, isFalse);
      _expectUntouched(h);
      expect(h.db.replaceCalls, 0);
      expect(h.files.files, isEmpty);
    });

    test('K3, K8 błąd zapisu ustawienia: dokładny stan prefs (brak klucza zostaje brakiem), znacznik zdjęty po wycofaniu', () async {
      final h = Harness();
      h.prefs.failWriteKeys = {'period_anchor'};
      final f = await _failure(h.svc.run(h.backupJson));
      expect(f.recoveryNeeded, isFalse);
      _expectUntouched(h);
      expect(h.db.replaceCalls, 0); // baza nietknięta, bo błąd był przed krokiem 6
      expect(h.prefs.map.containsKey('period_type'), isFalse);
      expect(h.prefs.map.containsKey('period_anchor'), isFalse);
      expect(h.prefs.map['pay_day'], 0); // istniał, więc nadal istnieje
      expect(h.files.files, isEmpty);
    });

    test('K4 błąd transakcji bazy: baza bez zmian i ustawienia wycofane', () async {
      final h = Harness();
      h.db.failReplaceCalls = {1};
      final f = await _failure(h.svc.run(h.backupJson));
      expect(f.recoveryNeeded, isFalse);
      _expectUntouched(h);
      expect(h.files.files, isEmpty);
    });

    test('K5 błąd weryfikacji po zatwierdzeniu: baza odtworzona z pre-restore, ustawienia wycofane', () async {
      final h = Harness();
      h.db.corruptCalls = {1}; // pierwszy zapis gubi wpis, wykrywa to weryfikacja
      final f = await _failure(h.svc.run(h.backupJson));
      expect(f.recoveryNeeded, isFalse);
      expect(h.db.replaceCalls, 2); // zapis z kopii i odtworzenie
      _expectUntouched(h);
      expect(h.files.files, isEmpty);
    });

    test('K6, K10 nieudane wycofanie: znacznik i pliki zostają, pre-restore wczytywalny, potem Wycofaj z ekranu odzyskiwania', () async {
      final h = Harness();
      h.db.failReplaceCalls = {1, 2}; // zapis i odtworzenie zawodzą
      final f = await _failure(h.svc.run(h.backupJson));
      expect(f.recoveryNeeded, isTrue);
      expect(h.hasFlag, isTrue);
      expect(h.files.files.length, 3);
      // pre-restore to zwykły plik v2 wczytywalny normalną ścieżką
      final pre = parseBackup(h.files.files['pre-restore-1000.json']!);
      expect(dumpOf(pre), h.initialDump);

      h.db.failReplaceCalls = {};
      final state = (await h.svc.inspect())!;
      expect(state.canRollback, isTrue);
      await h.svc.rollback();
      _expectUntouched(h);
      expect(h.files.files, isEmpty);
    });

    test('restore przy istniejącym znaczniku jest odrzucony i niczego nie zapisuje', () async {
      final h = await interruptedHarness();
      h.resetCounters();
      await _failure(h.svc.run(h.backupJson));
      expect(h.totalWrites, 0);
    });
  });

  group('K7 przerwanie procesu po każdej operacji', () {
    for (final finish in [false, true]) {
      test(
        finish
            ? 'Dokończ po przerwaniu w dowolnym kroku daje stan z kopii'
            : 'Wycofaj po przerwaniu w dowolnym kroku daje stan sprzed operacji',
        () async {
          var completed = false;
          var interruptedWithFlag = 0;
          for (var n = 0; n < 500 && !completed; n++) {
            final h = Harness()..env.killAfter = n;
            try {
              await h.svc.run(h.backupJson);
              completed = true;
            } catch (_) {}
            h.env.killAfter = null; // proces wstaje po awarii
            final state = await h.svc.inspect();
            if (state == null) {
              expect(h.hasFlag, isFalse, reason: 'n=$n');
              if (h.dbDump == h.initialDump) {
                expect(h.prefsView, initialPrefs(), reason: 'przerwano przed znacznikiem, n=$n');
              } else {
                expect(h.dbDump, h.backupDump, reason: 'n=$n');
                expect(h.prefsView, finalPrefs(), reason: 'n=$n');
              }
              continue;
            }
            interruptedWithFlag++;
            expect(state.canFinish, isTrue, reason: 'n=$n');
            expect(state.canRollback, isTrue, reason: 'n=$n');
            if (finish) {
              await h.svc.finish();
              expect(h.dbDump, h.backupDump, reason: 'n=$n');
              expect(h.prefsView, finalPrefs(), reason: 'n=$n');
            } else {
              await h.svc.rollback();
              expect(h.dbDump, h.initialDump, reason: 'n=$n');
              expect(h.prefsView, initialPrefs(), reason: 'n=$n');
            }
            expect(h.hasFlag, isFalse, reason: 'n=$n');
            expect(await h.svc.inspect(), isNull, reason: 'n=$n');
          }
          expect(completed, isTrue);
          expect(interruptedWithFlag, greaterThan(5));
        },
      );
    }

    test('powtórzenie po przerwaniu Dokończ albo Wycofaj w trakcie daje ten sam stan końcowy', () async {
      // Dokończ przerwany po n operacjach, potem ponowiony.
      for (var n = 0; n < 60; n++) {
        final h = await interruptedHarness();
        h.env.killAfter = n;
        try {
          await h.svc.finish();
        } catch (_) {}
        h.env.killAfter = null;
        if (await h.svc.inspect() != null) await h.svc.finish();
        expect(h.dbDump, h.backupDump, reason: 'Dokończ, n=$n');
        expect(h.prefsView, finalPrefs(), reason: 'Dokończ, n=$n');
        expect(h.hasFlag, isFalse);
      }
      for (var n = 0; n < 60; n++) {
        final h = await interruptedHarness();
        h.env.killAfter = n;
        try {
          await h.svc.rollback();
        } catch (_) {}
        h.env.killAfter = null;
        if (await h.svc.inspect() != null) await h.svc.rollback();
        expect(h.dbDump, h.initialDump, reason: 'Wycofaj, n=$n');
        expect(h.prefsView, initialPrefs(), reason: 'Wycofaj, n=$n');
        expect(h.hasFlag, isFalse);
      }
    });
  });

  group('odzyskiwanie przy starcie', () {
    test('K15 stan awaryjny: znacznik bez plików nic nie zmienia, nie zapisuje i nie usuwa znacznika', () async {
      final h = await interruptedHarness();
      h.files.files.clear();
      final dbBefore = h.dbDump;
      final prefsBefore = {...h.prefs.map};
      h.resetCounters();

      final state = (await h.svc.inspect())!;
      expect(state.emergency, isTrue);
      expect(state.finishBlocked, isNotNull);
      expect(state.rollbackBlocked, isNotNull);
      await _failure(h.svc.finish());
      await _failure(h.svc.rollback());

      expect(h.totalWrites, 0); // żadnego zapisu w bazie, prefs ani plikach
      expect(h.dbDump, dbBefore);
      expect(h.prefs.map, prefsBefore);
      expect(h.hasFlag, isTrue);
    });

    test('K15 nieczytelny znacznik to też stan awaryjny', () async {
      final h = Harness();
      h.prefs.map[restoreFlagKey] = 'nie json';
      final state = (await h.svc.inspect())!;
      expect(state.emergency, isTrue);
    });

    test('brak znacznika: inspect zwraca null', () async {
      expect(await Harness().svc.inspect(), isNull);
    });

    test('K17 tylko Dokończ: brak pliku stanu poprzedniego', () async {
      final h = await interruptedHarness();
      h.files.files.remove('pre-restore-1000.json');
      final s = (await h.svc.inspect())!;
      expect(s.canFinish, isTrue);
      expect(s.canRollback, isFalse);
      expect(s.rollbackBlocked, isNotNull);
      expect(s.emergency, isFalse);
      h.resetCounters();
      await _failure(h.svc.rollback());
      expect(h.totalWrites, 0);
    });

    test('K17 tylko Dokończ: brak pliku ustawień poprzednich (pre-restore bez pre-restore-settings)', () async {
      final h = await interruptedHarness();
      h.files.files.remove('pre-restore-settings-1000.json');
      final s = (await h.svc.inspect())!;
      expect(s.canFinish, isTrue);
      expect(s.canRollback, isFalse);
    });

    test('K17 tylko Wycofaj: brak pliku źródła', () async {
      final h = await interruptedHarness();
      h.files.files.remove('restore-source-1000.json');
      final s = (await h.svc.inspect())!;
      expect(s.canFinish, isFalse);
      expect(s.canRollback, isTrue);
      expect(s.finishBlocked, isNotNull);
    });

    test('K17 niezgodny skrót źródła: Dokończ niedostępne, Wycofaj dostępne i działa', () async {
      final h = await interruptedHarness();
      h.files.files['restore-source-1000.json'] = 'zmieniona treść';
      final s = (await h.svc.inspect())!;
      expect(s.canFinish, isFalse);
      expect(s.finishBlocked, contains('skrót'));
      expect(s.canRollback, isTrue);
      await h.svc.rollback();
      _expectUntouched(h);
    });
  });
}
