import 'models.dart';
import 'overview.dart';
import 'period.dart';

/// Jak pokazywać wskaźnik „napiwki na godzinę” (ustawienie użytkownika).
/// [period]: napiwki netto okresu / godziny okresu (zmiany bez wpisu też w mianowniku).
/// [shift]: napiwki netto zmian z wpisem / czas tych zmian (średnia ważona czasem).
enum TipsPerHourMode { period, shift }

/// Klucz w SharedPreferences. Ustawienie nie jest częścią kopii zapasowej.
const tipsPerHourModePrefKey = 'tips_per_hour_mode';

/// Brak klucza albo nieznana wartość daje tryb okresowy.
TipsPerHourMode tipsPerHourModeFromPref(String? raw) =>
    raw == 'shift' ? TipsPerHourMode.shift : TipsPerHourMode.period;

String tipsPerHourModeToPref(TipsPerHourMode m) => m == TipsPerHourMode.shift ? 'shift' : 'period';

/// Wynik pojedynczej zmiany: grosze netto na godzinę z czasu zmiany.
class ShiftRate {
  final int perHour;

  /// Zmiana jeszcze trwa (czas liczony do „teraz”).
  final bool current;
  const ShiftRate(this.perHour, {required this.current});
}

/// Indywidualny wynik zmiany: netto jej wpisu napiwków / czas zmiany, który już minął.
/// Null, gdy zmiana nie ma wpisu albo jeszcze się nie zaczęła. Wpis z netto 0 daje 0 (nie null).
/// Zaokrąglenie jak w reszcie aplikacji: [num.round] (połówki od zera).
ShiftRate? shiftRate(Shift s, Tip? tip, DateTime now) {
  if (tip == null) return null;
  final e = elapsedMin(s, now);
  if (e <= 0) return null;
  return ShiftRate(
    (tip.net * 60 / e).round(),
    current: phaseOf(s, now) == ShiftPhase.ongoing,
  );
}

/// Wynik wskaźnika godzinowego dla okna (okresu rozliczeniowego albo zakresu Statystyk).
class HourlyResult {
  /// Grosze netto na godzinę albo null (brak kwalifikującego się wpisu lub brak czasu w mianowniku).
  final int? perHour;

  /// Zmiany z wpisem, które się zaczęły (tyle zmian jest w liczniku trybu „Na zmianę”).
  final int shiftsCounted;

  /// Zmiany, które się zaczęły, ale nie mają wpisu napiwków.
  final int shiftsWithoutEntry;

  /// W wyniku jest czas zmiany, która jeszcze trwa.
  final bool hasCurrent;

  /// Wpisy samodzielne (bez zmiany) bez godzin: poza wskaźnikiem, ale w sumie napiwków netto.
  final int entriesWithoutHours;

  const HourlyResult({
    required this.perHour,
    required this.shiftsCounted,
    required this.shiftsWithoutEntry,
    required this.hasCurrent,
    required this.entriesWithoutHours,
  });
}

/// Wskaźnik „napiwki na godzinę” w wybranym trybie.
/// Tryb okresowy to dokładnie [PeriodStats.tipsPerHour] (jedno źródło wzoru). Tryb zmian to
/// Σ netto zmian z wpisem / Σ czas tych zmian. Zmiany jeszcze niezaczęte nie liczą się nigdzie.
/// Wpis szukany jest tylko w przekazanej liście [tips] (jak w [computePeriodStats]).
HourlyResult hourlyResult({
  required TipsPerHourMode mode,
  required BillingPeriod period,
  required List<Shift> shifts,
  required List<Tip> tips,
  required DateTime now,
}) {
  final tipById = <int, Tip>{
    for (final t in tips)
      if (t.id != null) t.id!: t,
  };
  final linked = <int>{
    for (final s in shifts)
      if (s.tipId != null) s.tipId!,
  };

  var counted = 0;
  var without = 0;
  var shiftNet = 0;
  var shiftMin = 0;
  var ongoingAny = false;
  var ongoingWithEntry = false;
  for (final s in shifts) {
    if (!period.contains(s.date)) continue;
    final e = elapsedMin(s, now);
    if (e <= 0) continue;
    final ongoing = phaseOf(s, now) == ShiftPhase.ongoing;
    if (ongoing) ongoingAny = true;
    final id = s.tipId;
    final tip = id == null ? null : tipById[id];
    if (tip == null) {
      without++;
      continue;
    }
    counted++;
    shiftNet += tip.net;
    shiftMin += e;
    if (ongoing) ongoingWithEntry = true;
  }

  var noHours = 0;
  for (final t in tips) {
    if (!period.contains(t.date)) continue;
    final id = t.id;
    if (id != null && linked.contains(id)) continue;
    final h = t.hours;
    if (h == null || h <= 0) noHours++;
  }

  final int? perHour;
  final bool current;
  if (mode == TipsPerHourMode.period) {
    // Stawki nie wpływają na napiwki na godzinę, więc przekazujemy pustą mapę.
    perHour = computePeriodStats(
      period: period,
      shifts: shifts,
      tips: tips,
      rates: const {},
      now: now,
    ).tipsPerHour;
    current = ongoingAny;
  } else {
    perHour = (shiftMin > 0 && counted > 0) ? (shiftNet * 60 / shiftMin).round() : null;
    current = ongoingWithEntry;
  }

  return HourlyResult(
    perHour: perHour,
    shiftsCounted: counted,
    shiftsWithoutEntry: without,
    hasCurrent: current,
    entriesWithoutHours: noHours,
  );
}
