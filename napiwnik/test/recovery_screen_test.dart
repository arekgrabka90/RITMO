import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/restore.dart';
import 'package:napiwnik/screens/recovery.dart';

import 'restore_fakes.dart';

Widget _app(Harness h, RecoveryState s, Future<void> Function() onResolved) => MaterialApp(
      home: RecoveryScreen(service: h.svc, state: s, onResolved: onResolved),
    );

void main() {
  testWidgets('K12, K16 stan awaryjny: komunikat o nieznanym stanie, bez przycisków i bez Odłóż', (tester) async {
    final h = await interruptedHarness();
    h.files.files.clear();
    final state = (await h.svc.inspect())!;

    await tester.pumpWidget(_app(h, state, () async {}));

    expect(find.textContaining('nieznany'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(find.text('Odłóż'), findsNothing);
    expect(find.textContaining('bez zmian'), findsNothing);
  });

  testWidgets('K12 dwie opcje: Dokończ i Wycofaj, bez trzeciej', (tester) async {
    final h = await interruptedHarness();
    final state = (await h.svc.inspect())!;

    await tester.pumpWidget(_app(h, state, () async {}));

    expect(find.text('Dokończ'), findsOneWidget);
    expect(find.text('Wycofaj'), findsOneWidget);
    expect(find.text('Odłóż'), findsNothing);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('K17 jedna opcja: przycisk tylko dostępnej i powód niedostępności drugiej', (tester) async {
    final h = await interruptedHarness();
    h.files.files.remove('pre-restore-1000.json');
    final state = (await h.svc.inspect())!;

    await tester.pumpWidget(_app(h, state, () async {}));

    expect(find.text('Dokończ'), findsOneWidget);
    expect(find.text('Wycofaj'), findsNothing);
    expect(find.textContaining('Wycofaj jest niedostępne'), findsOneWidget);
  });

  testWidgets('dotknięcie Wycofaj przywraca stan sprzed i kończy ekran odzyskiwania', (tester) async {
    final h = await interruptedHarness();
    final state = (await h.svc.inspect())!;
    var resolved = false;

    await tester.pumpWidget(_app(h, state, () async => resolved = true));
    await tester.tap(find.text('Wycofaj'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(resolved, isTrue);
    expect(h.hasFlag, isFalse);
    expect(h.dbDump, h.initialDump);
    expect(h.prefsView, initialPrefs());
  });

  testWidgets('dotknięcie Dokończ wczytuje dane z pliku kopii', (tester) async {
    final h = await interruptedHarness();
    final state = (await h.svc.inspect())!;
    var resolved = false;

    await tester.pumpWidget(_app(h, state, () async => resolved = true));
    await tester.tap(find.text('Dokończ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(resolved, isTrue);
    expect(h.hasFlag, isFalse);
    expect(h.dbDump, h.backupDump);
    expect(h.prefsView, finalPrefs());
  });
}
