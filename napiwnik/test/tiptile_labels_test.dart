import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/labels.dart';
import 'package:napiwnik/models.dart';
import 'package:napiwnik/screens/home.dart' as home;
import 'package:napiwnik/screens/shared.dart' as shared;
import 'package:napiwnik/util.dart';

// TipTile jest w dwóch identycznych kopiach (home.dart i shared.dart): obie muszą mieć te same oznaczenia.
// Wpis: gotówka 10,00 zł, karta 5,00 zł, odliczenie 2,00 zł (brutto 15,00 zł, netto 13,00 zł),
// 2 h, utarg 150,00 zł: 13,00 zł / 2 h = 6,50 zł/h netto, 15,00 zł / 150,00 zł = 10% brutto.
void main() {
  final tip = Tip(
    id: 1,
    date: DateTime(2026, 11, 20),
    cash: 1000,
    card: 500,
    tipOut: 200,
    hours: 2,
    sales: 15000,
  );

  Future<void> pumpTile(WidgetTester tester, Widget tile) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ListView(children: [tile]))));
    await tester.pump();
  }

  void expectLabels() {
    expect(find.text('${fmtHours(2)} h · ${fmtMoney(650)}/h netto'), findsOneWidget);
    expect(find.text('utarg ${fmtMoney(15000)} · 10% brutto'), findsOneWidget);
    expect(find.text(fmtMoney(1300)), findsOneWidget);
    expect(find.text(netLabel), findsOneWidget);
  }

  testWidgets('TipTile z home.dart: netto przy godzinach i kwocie, brutto przy procencie', (tester) async {
    await pumpTile(tester, home.TipTile(tip: tip));
    expectLabels();
  });

  testWidgets('TipTile z shared.dart: te same oznaczenia', (tester) async {
    await pumpTile(tester, shared.TipTile(tip: tip));
    expectLabels();
  });
}
