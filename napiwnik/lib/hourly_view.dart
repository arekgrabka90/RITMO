import 'hourly.dart';
import 'labels.dart';

/// Nazwa trybu w Ustawieniach.
String tipsPerHourModeName(TipsPerHourMode m) =>
    m == TipsPerHourMode.shift ? 'Na zmianę' : 'Na okres rozliczeniowy';

/// Etykieta wskaźnika. [window] to nazwa okna w trybie okresowym: „okres” (okres rozliczeniowy)
/// albo „zakres” (7 dni, rok, całość na ekranie Statystyki).
String hourlyLabel(TipsPerHourMode mode, {String window = 'okres'}) =>
    mode == TipsPerHourMode.shift
        ? 'Średnio na godzinę – zmiany z wpisem'
        : 'Średnio na godzinę – $window';

/// Wartość wskaźnika: „—” przy braku kwalifikującego się wpisu (to nie jest zero),
/// a „0,00 zł/h netto” to potwierdzone zero. Wartość jest zawsze netto.
String hourlyValueText(HourlyResult r) {
  final v = r.perHour;
  if (v == null) return '—';
  return '${perHourNet(v)}${r.hasCurrent ? ' (z bieżącą zmianą)' : ''}';
}

/// Linie podpisu pod wskaźnikiem: etykieta i wartość, liczba uwzględnionych zmian (tryb „Na zmianę”)
/// oraz liczba zmian bez wpisu napiwków.
List<String> hourlyCaptionLines(TipsPerHourMode mode, HourlyResult r, {String window = 'okres'}) => [
      '${hourlyLabel(mode, window: window)}: ${hourlyValueText(r)}',
      if (mode == TipsPerHourMode.shift && r.shiftsCounted > 0)
        'uwzględnione zmiany: ${r.shiftsCounted}',
      if (r.shiftsWithoutEntry > 0) 'zmiany bez wpisu: ${r.shiftsWithoutEntry}',
    ];

/// Indywidualny wynik zmiany (netto), np. „25,00 zł/h netto” albo „25,00 zł/h netto (bieżąca)”.
String shiftRateText(ShiftRate r) => '${perHourNet(r.perHour)}${r.current ? ' (bieżąca)' : ''}';
