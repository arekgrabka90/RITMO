import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup.dart';
import 'dates.dart';
import 'db.dart';
import 'hourly.dart';
import 'models.dart';
import 'period.dart';
import 'planning.dart';
import 'restore.dart';

final store = Store();

/// Wynik masowego dodania zmian: pozwala to cofnąć (usuwa dodane i przywraca zastąpione).
class BulkResult {
  final List<int> addedIds;
  final List<Shift> replaced;
  const BulkResult(this.addedIds, this.replaced);
}

class Store extends ChangeNotifier {
  List<Workplace> workplaces = [];
  List<Tip> tips = [];
  List<Shift> shifts = [];
  int? filterId; // null = wszystkie miejsca; filtr działa we wszystkich zakładkach
  int goal = 0; // cel napiwków na okres rozliczeniowy w groszach, 0 = brak
  ThemeMode themeMode = ThemeMode.system;

  // ---- ustawienia okresu, tygodnia i wypłaty (są też w kopii zapasowej) ----
  /// Dzień tygodnia, od którego zaczyna się tydzień w kalendarzach (1 = pn ... 7 = nd).
  int weekStartDay = DateTime.monday;
  PeriodType periodType = PeriodType.monthly;

  /// Pierwszy dzień jednego z okresów rozliczeniowych (dla okresów tygodniowych i dwutygodniowych).
  DateTime periodAnchor = weekStart(dateOnly(DateTime.now()));

  /// Dzień miesiąca, w którym przychodzi wypłata (1–31), 0 = nie ustawiono. Dotyczy okresu miesięcznego.
  int payDay = 0;

  /// Dla okresu tygodniowego i dwutygodniowego: ile dni po końcu okresu przychodzi wypłata
  /// (0–14, 0 = w ostatnim dniu okresu), -1 = nie ustawiono.
  int payOffset = -1;

  /// Szablony zmian (np. „Lunch 10:00–16:00”).
  List<ShiftTemplate> templates = [];

  /// Ostatnio użyte godziny zmiany: podpowiedź przy planowaniu.
  TimeRange lastRange = const TimeRange(960, 1320);

  /// Kiedy ostatnio zrobiono kopię zapasową (null = nigdy).
  DateTime? lastBackupAt;

  bool onboarded = false;

  /// Jak pokazywać „napiwki na godzinę”: na okres rozliczeniowy (domyślnie) albo na zmianę.
  /// Ustawienie jest tylko w SharedPreferences (nie ma go w kopii zapasowej); brak klucza = okresowo.
  TipsPerHourMode tipsPerHourMode = TipsPerHourMode.period;

  /// Tylko testy: skąd Store bierze SharedPreferences przy zapisie ustawień (setery poniżej).
  Future<SharedPreferences> Function() prefsProvider = SharedPreferences.getInstance;

  // Blokada PIN: w pamięci telefonu jest tylko hash z solą, nigdy sam PIN.
  String? _pinHash;
  String? _pinSalt;

  bool get hasPin => _pinHash != null && _pinSalt != null;

  bool get hasData => tips.isNotEmpty || shifts.isNotEmpty || workplaces.isNotEmpty;

  /// Kreator pierwszego uruchomienia pokazujemy tylko, gdy aplikacja jest pusta i nikt go jeszcze nie przeszedł.
  bool get needsOnboarding => !onboarded && !hasData;

  List<Tip> get visible => filterId == null
      ? tips
      : tips.where((t) => t.workplaceId == filterId).toList();

  List<Shift> get visibleShifts => filterId == null
      ? shifts
      : shifts.where((s) => s.workplaceId == filterId).toList();

  List<Shift> shiftsOn(DateTime day) =>
      visibleShifts.where((s) => sameDay(s.date, day)).toList();

  Tip? tipById(int id) {
    for (final t in tips) {
      if (t.id == id) return t;
    }
    return null;
  }

  String workplaceName(int? id) {
    if (id == null) return 'Bez miejsca';
    for (final w in workplaces) {
      if (w.id == id) return w.name;
    }
    return 'Bez miejsca';
  }

  /// Stawki godzinowe miejsc pracy (id miejsca -> grosze za godzinę), tylko ustawione.
  Map<int, int> get rates => {
        for (final w in workplaces)
          if (w.id != null && w.hourlyRate > 0) w.id!: w.hourlyRate,
      };

  /// Bieżący okres rozliczeniowy według ustawień.
  BillingPeriod get currentPeriod => periodFor(DateTime.now(), periodType, periodAnchor);

  /// Najbliższa wypłata według ustawień: w okresie miesięcznym dzień miesiąca, w tygodniowym i
  /// dwutygodniowym określona liczba dni po końcu okresu. Null, gdy wypłata nie jest ustawiona.
  DateTime? get nextPay {
    final today = dateOnly(DateTime.now());
    if (periodType == PeriodType.monthly) return nextPayday(today, payDay);
    return nextPaydayAfterPeriod(today, periodType, periodAnchor, payOffset);
  }

  /// Ile dni do najbliższej wypłaty (0 = dzisiaj) albo null.
  int? get daysToPay {
    final n = nextPay;
    return n == null ? null : daysBetween(dateOnly(DateTime.now()), n);
  }

  /// Wywoływane po powrocie do aplikacji: ekrany przeliczają „dzisiaj” i bieżący okres
  /// (aplikacja mogła leżeć w tle przez północ).
  void refreshClock() => notifyListeners();

  Future<void> load() async {
    final db = await AppDb.instance;
    workplaces = (await db.query('workplaces', orderBy: 'name COLLATE NOCASE'))
        .map(Workplace.fromMap)
        .toList();
    await _reloadTips();
    await _reloadShifts();
    final prefs = await SharedPreferences.getInstance();
    goal = prefs.getInt('goal') ?? 0;
    final theme = prefs.getInt('theme') ?? 0;
    themeMode = (theme >= 0 && theme < ThemeMode.values.length)
        ? ThemeMode.values[theme]
        : ThemeMode.system;
    final rs = prefs.getInt('range_start');
    final re = prefs.getInt('range_end');
    if (rs != null && re != null && TimeRange(rs, re).valid) lastRange = TimeRange(rs, re);

    final ws = prefs.getInt('week_start');
    weekStartDay = (ws != null && ws >= 1 && ws <= 7) ? ws : DateTime.monday;
    final pt = prefs.getInt('period_type');
    periodType = (pt != null && pt >= 0 && pt < PeriodType.values.length)
        ? PeriodType.values[pt]
        : PeriodType.monthly;
    final pa = DateTime.tryParse(prefs.getString('period_anchor') ?? '');
    if (pa != null) {
      periodAnchor = dateOnly(pa);
    } else {
      // Pierwsze uruchomienie: początek bieżącego tygodnia, zapisany na stałe.
      periodAnchor = weekStart(dateOnly(DateTime.now()), weekStartDay);
      await prefs.setString('period_anchor', dayKey(periodAnchor));
    }
    final pd = prefs.getInt('pay_day');
    payDay = (pd != null && pd >= 1 && pd <= 31) ? pd : 0;
    final po = prefs.getInt('pay_offset');
    payOffset = (po != null && po >= 0 && po <= 14) ? po : -1;
    templates = _decodeTemplates(prefs.getString('templates'));
    final lb = prefs.getInt('last_backup');
    lastBackupAt = lb == null ? null : DateTime.fromMillisecondsSinceEpoch(lb);
    _pinHash = prefs.getString('pin_hash');
    _pinSalt = prefs.getString('pin_salt');
    onboarded = prefs.getBool('onboarded') ?? false;
    tipsPerHourMode = tipsPerHourModeFromPref(prefs.getString(tipsPerHourModePrefKey));
    notifyListeners();
  }

  List<ShiftTemplate> _decodeTemplates(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final data = jsonDecode(raw);
      if (data is! List) return [];
      return data.map(ShiftTemplate.tryParse).whereType<ShiftTemplate>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _reloadTips() async {
    final db = await AppDb.instance;
    tips = (await db.query('tips')).map(Tip.fromMap).toList();
    _sort();
  }

  Future<void> _reloadShifts() async {
    final db = await AppDb.instance;
    shifts = (await db.query('shifts', orderBy: 'date, start_min')).map(Shift.fromMap).toList();
  }

  void _sort() {
    tips.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : (b.id ?? 0).compareTo(a.id ?? 0);
    });
  }

  // ---- wpisy ----
  // Zapis do bazy idzie PRZED zmianą w pamięci i błąd jest rzucany do wywołującego,
  // więc ekran może go pokazać zamiast zamykać się po cichu.
  Future<void> addTip(Tip t) async {
    final db = await AppDb.instance;
    final id = await db.insert('tips', t.toMap()..remove('id'));
    tips.add(t.withId(id));
    _sort();
    notifyListeners();
  }

  /// Dodaje wpis napiwków i w tej samej transakcji łączy go ze zmianą z grafiku.
  Future<void> addTipForShift(Tip t, Shift s) async {
    final current = shifts.firstWhere((x) => x.id == s.id, orElse: () => s);
    if (current.tipId != null) throw StateError('Zmiana ma już wpis napiwków');
    final db = await AppDb.instance;
    late int id;
    await db.transaction((txn) async {
      id = await txn.insert('tips', t.toMap()..remove('id'));
      await txn.update('shifts', {'tip_id': id}, where: 'id = ?', whereArgs: [s.id]);
    });
    tips.add(t.withId(id));
    _sort();
    final i = shifts.indexWhere((x) => x.id == s.id);
    if (i >= 0) shifts[i] = shifts[i].withTip(id);
    notifyListeners();
  }

  Future<void> updateTip(Tip t) async {
    final db = await AppDb.instance;
    await db.update('tips', t.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [t.id]);
    final i = tips.indexWhere((x) => x.id == t.id);
    if (i >= 0) tips[i] = t;
    _sort();
    notifyListeners();
  }

  /// Wpis znika z listy od razu (Dismissible tego wymaga), a baza jest aktualizowana zaraz potem.
  /// Zmiana z grafiku, która była z nim połączona, wraca do stanu „bez napiwków” (baza robi to sama).
  /// Zwraca false, gdy usunięcie z bazy się nie udało; wtedy dane są odczytywane z bazy na nowo.
  Future<bool> deleteTip(Tip t) async {
    tips.removeWhere((x) => x.id == t.id);
    shifts = [for (final s in shifts) s.tipId == t.id ? s.withTip(null) : s];
    notifyListeners();
    try {
      final db = await AppDb.instance;
      await db.delete('tips', where: 'id = ?', whereArgs: [t.id]);
      return true;
    } catch (_) {
      try {
        await _reloadTips();
        await _reloadShifts();
      } catch (_) {}
      notifyListeners();
      return false;
    }
  }

  // ---- grafik ----
  Future<void> addShift(Shift s) async {
    final db = await AppDb.instance;
    await db.insert('shifts', s.toMap()..remove('id'));
    await _reloadShifts();
    notifyListeners();
  }

  Future<void> updateShift(Shift s) async {
    final db = await AppDb.instance;
    await db.update('shifts', s.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [s.id]);
    await _reloadShifts();
    notifyListeners();
  }

  /// Jak [deleteTip]: znika od razu, a przy błędzie bazy lista jest odczytywana na nowo i wynik to false.
  Future<bool> deleteShift(Shift s) async {
    shifts.removeWhere((x) => x.id == s.id);
    notifyListeners();
    try {
      final db = await AppDb.instance;
      await db.delete('shifts', where: 'id = ?', whereArgs: [s.id]);
      return true;
    } catch (_) {
      try {
        await _reloadShifts();
      } catch (_) {}
      notifyListeners();
      return false;
    }
  }

  /// Dodaje wiele zmian naraz (i usuwa zastępowane) w jednej transakcji.
  Future<BulkResult> applyBulk({required List<Shift> add, List<Shift> replace = const []}) async {
    final db = await AppDb.instance;
    final ids = <int>[];
    await db.transaction((txn) async {
      for (final s in replace) {
        await txn.delete('shifts', where: 'id = ?', whereArgs: [s.id]);
      }
      for (final s in add) {
        ids.add(await txn.insert('shifts', s.toMap()..remove('id')));
      }
    });
    await _reloadShifts();
    notifyListeners();
    return BulkResult(ids, replace);
  }

  Future<void> revertBulk(BulkResult r) async {
    final db = await AppDb.instance;
    await db.transaction((txn) async {
      for (final id in r.addedIds) {
        await txn.delete('shifts', where: 'id = ?', whereArgs: [id]);
      }
      for (final s in r.replaced) {
        await txn.insert('shifts', s.toMap()..remove('id'));
      }
    });
    await _reloadShifts();
    notifyListeners();
  }

  // ---- miejsca pracy ----
  Future<void> addWorkplace(String name, {int rate = 0}) async {
    final db = await AppDb.instance;
    await db.insert('workplaces', {'name': name, 'hourly_rate': rate});
    await _reloadWorkplaces();
  }

  Future<void> updateWorkplace(int id, String name, int rate) async {
    final db = await AppDb.instance;
    await db.update('workplaces', {'name': name, 'hourly_rate': rate},
        where: 'id = ?', whereArgs: [id]);
    await _reloadWorkplaces();
  }

  /// Miejsce znika z listy od razu (Dismissible tego wymaga). Wpisy i zmiany zostają, tylko tracą
  /// przypisanie do miejsca. Przy błędzie bazy rzuca wyjątek (wołający odczytuje dane na nowo).
  Future<void> deleteWorkplace(int id) async {
    workplaces.removeWhere((w) => w.id == id);
    if (filterId == id) filterId = null;
    notifyListeners();
    final db = await AppDb.instance;
    await db.delete('workplaces', where: 'id = ?', whereArgs: [id]);
    await _reloadTips();
    await _reloadShifts();
    await _reloadWorkplaces();
  }

  Future<void> _reloadWorkplaces() async {
    final db = await AppDb.instance;
    workplaces = (await db.query('workplaces', orderBy: 'name COLLATE NOCASE'))
        .map(Workplace.fromMap)
        .toList();
    notifyListeners();
  }

  void setFilter(int? id) {
    filterId = id;
    notifyListeners();
  }

  // ---- ustawienia ----
  // Zapis ustawienia jest oczekiwany (await) i sprawdzany: stan w pamięci zmienia się dopiero po
  // udanym zapisie, a wynik (true = zapisano) dostaje wołający. Bez wyjątków, więc wywołania, które
  // wynik ignorują, nadal działają, ale ekrany ustawień pokazują komunikat o błędzie.

  /// Wykonuje zapis do SharedPreferences; błąd albo wyjątek to false.
  Future<bool> _persist(Future<bool> Function(SharedPreferences prefs) write) async {
    try {
      return await write(await prefsProvider());
    } catch (_) {
      return false;
    }
  }

  /// Podpowiedź godzin zmiany: jej brak zapisu nie jest błędem zapisu zmiany, dlatego nie rzuca.
  Future<bool> setLastRange(TimeRange r) async {
    if (!r.valid) return false;
    final ok = await _persist(
        (p) async => await p.setInt('range_start', r.start) && await p.setInt('range_end', r.end));
    if (ok) lastRange = r;
    return ok;
  }

  Future<bool> setGoal(int grosze) async {
    final ok = await _persist((p) => p.setInt('goal', grosze));
    if (ok) {
      goal = grosze;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> setThemeMode(ThemeMode m) async {
    final ok = await _persist((p) => p.setInt('theme', m.index));
    if (ok) {
      themeMode = m;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> setWeekStartDay(int day) async {
    if (day < 1 || day > 7) return false;
    final ok = await _persist((p) => p.setInt('week_start', day));
    if (ok) {
      weekStartDay = day;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> setPeriodType(PeriodType t) async {
    final ok = await _persist((p) => p.setInt('period_type', t.index));
    if (ok) {
      periodType = t;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> setPeriodAnchor(DateTime d) async {
    final anchor = dateOnly(d);
    final ok = await _persist((p) => p.setString('period_anchor', dayKey(anchor)));
    if (ok) {
      periodAnchor = anchor;
      notifyListeners();
    }
    return ok;
  }

  /// [day] 1–31, 0 = bez wypłaty.
  Future<bool> setPayDay(int day) async {
    if (day < 0 || day > 31) return false;
    final ok = await _persist((p) => p.setInt('pay_day', day));
    if (ok) {
      payDay = day;
      notifyListeners();
    }
    return ok;
  }

  /// [days] 0–14 dni po końcu okresu, -1 = bez wypłaty.
  Future<bool> setPayOffset(int days) async {
    if (days < -1 || days > 14) return false;
    final ok = await _persist((p) => p.setInt('pay_offset', days));
    if (ok) {
      payOffset = days;
      notifyListeners();
    }
    return ok;
  }

  /// Lista zmienia się od razu (ekran z Dismissible tego wymaga), a przy nieudanym zapisie wraca
  /// do poprzedniej.
  Future<bool> setTemplates(List<ShiftTemplate> list) async {
    final previous = templates;
    templates = [for (final t in list) if (t.valid) t];
    notifyListeners();
    final json = jsonEncode(templates.map((t) => t.toMap()).toList());
    final ok = await _persist((p) => p.setString('templates', json));
    if (!ok) {
      templates = previous;
      notifyListeners();
    }
    return ok;
  }

  /// Znacznik czasu kopii jest tylko przypomnieniem: brak jego zapisu nie jest błędem kopii, więc
  /// nie rzuca.
  Future<bool> markBackupDone() async {
    final now = DateTime.now();
    final ok = await _persist((p) => p.setInt('last_backup', now.millisecondsSinceEpoch));
    if (ok) {
      lastBackupAt = now;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> markOnboarded() async {
    final ok = await _persist((p) => p.setBool('onboarded', true));
    if (ok) {
      onboarded = true;
      notifyListeners();
    }
    return ok;
  }

  /// Tryb pokazywania „napiwków na godzinę”. Zmiana jest od razu widoczna, a zapis do pamięci
  /// telefonu jest oczekiwany (w odróżnieniu od starszych ustawień).
  Future<void> setTipsPerHourMode(TipsPerHourMode m) async {
    tipsPerHourMode = m;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tipsPerHourModePrefKey, tipsPerHourModeToPref(m));
  }

  // ---- blokada PIN ----
  String _hashPin(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  Future<void> setPin(String pin) async {
    final r = Random.secure();
    final salt = base64UrlEncode(List<int>.generate(16, (_) => r.nextInt(256)));
    final hash = _hashPin(pin, salt);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pin_salt', salt);
    await prefs.setString('pin_hash', hash);
    _pinSalt = salt;
    _pinHash = hash;
    notifyListeners();
  }

  bool checkPin(String pin) {
    final salt = _pinSalt;
    final hash = _pinHash;
    if (salt == null || hash == null) return false;
    return _hashPin(pin, salt) == hash;
  }

  Future<void> clearPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pin_salt');
    await prefs.remove('pin_hash');
    _pinSalt = null;
    _pinHash = null;
    notifyListeners();
  }

  // ---- kopia zapasowa ----
  String backupJson() => encodeBackup(
        workplaces: workplaces,
        tips: tips,
        shifts: shifts,
        goal: goal,
        settings: BackupSettings(
          weekStartDay: weekStartDay,
          periodType: periodType,
          periodAnchor: periodAnchor,
          payDay: payDay,
          payOffset: payOffset,
          templates: templates,
        ),
      );

  /// Zastępuje całą bazę zawartością kopii wg D14 (orkiestracja w restore.dart). Plik jest w całości
  /// sprawdzany ZANIM cokolwiek się zmieni, a przed zmianą danych zapisywane są pliki odzyskiwania i
  /// znacznik `restore_in_progress`. Przy błędzie dane i ustawienia wracają do stanu sprzed operacji;
  /// jeśli wycofanie się nie uda, znacznik i pliki zostają, a przy następnym starcie działa ekran
  /// odzyskiwania. Ustawienia z kopii (jeśli są) nadpisują obecne. Rzuca FormatException przy złym
  /// pliku, a przy innych błędach [RestoreFailure].
  Future<void> restore(String json) async {
    await productionRestoreService().run(json);
    filterId = null;
    await load();
  }
}
