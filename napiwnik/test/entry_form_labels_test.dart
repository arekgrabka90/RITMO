import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:napiwnik/labels.dart';
import 'package:napiwnik/screens/entry_form.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pl');
  });

  testWidgets('podgląd procentu utargu w formularzu jest oznaczony jako brutto', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: EntryForm()));
    await tester.pump();

    // gotówka 100 zł, utarg 1000 zł: napiwki brutto to 10% utargu
    await tester.enterText(find.widgetWithText(TextField, 'Gotówka'), '100');
    await tester.enterText(find.widgetWithText(TextField, 'Utarg (opcjonalnie)'), '1000');
    await tester.pump();

    expect(find.text(entrySalesShareText(10)), findsOneWidget);
    expect(find.text('Netto'), findsOneWidget);
  });
}
