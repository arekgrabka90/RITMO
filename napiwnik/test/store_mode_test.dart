import 'package:flutter_test/flutter_test.dart';
import 'package:napiwnik/hourly.dart';
import 'package:napiwnik/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('domyślnie tryb okresowy', () {
    expect(Store().tipsPerHourMode, TipsPerHourMode.period);
  });

  test('setter zmienia tryb, powiadamia słuchaczy i zapisuje go w SharedPreferences', () async {
    final s = Store();
    var notified = 0;
    s.addListener(() => notified++);

    await s.setTipsPerHourMode(TipsPerHourMode.shift);
    expect(s.tipsPerHourMode, TipsPerHourMode.shift);
    expect(notified, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(tipsPerHourModePrefKey), 'shift');

    await s.setTipsPerHourMode(TipsPerHourMode.period);
    expect(s.tipsPerHourMode, TipsPerHourMode.period);
    expect(prefs.getString(tipsPerHourModePrefKey), 'period');
  });

  test('zapisany klucz odczytuje się z powrotem do tego samego trybu', () async {
    final s = Store();
    await s.setTipsPerHourMode(TipsPerHourMode.shift);
    final prefs = await SharedPreferences.getInstance();
    expect(tipsPerHourModeFromPref(prefs.getString(tipsPerHourModePrefKey)), TipsPerHourMode.shift);
  });

  test('kopia zapasowa nie zawiera ustawienia trybu', () async {
    final s = Store();
    await s.setTipsPerHourMode(TipsPerHourMode.shift);
    expect(s.backupJson().contains('tips_per_hour'), isFalse);
  });
}
