import 'percent.dart';
import 'util.dart';

/// Jedno źródło tekstów z oznaczeniem podstawy kwoty (Product Specification §4.2): napiwki na
/// godzinę to netto (gotówka + karta − odliczenie), procent utargu to brutto (gotówka + karta),
/// a brutto i netto nigdy nie mieszają się w jednej liczbie. Wzory liczb nie zależą od tych tekstów.

/// Podpis przy kwocie netto bez własnego kontekstu (np. pod kwotą w wierszu wpisu).
const netLabel = 'netto';

/// Wartość napiwków na godzinę: „12,86 zł/h netto”.
String perHourNet(int grosze) => '${fmtMoney(grosze)}/h netto';

/// Procent utargu w podsumowaniach i raporcie: „8% napiwków brutto”.
String salesShareText(double pct) => '${fmtPercent(pct)} napiwków brutto';

/// Procent utargu w wierszu wpisu: „8% brutto”.
String salesShareShortText(double pct) => '${fmtPercent(pct)} brutto';

/// Procent utargu na karcie „Dziś”: „8% utargu (brutto)”.
String salesShareOfSalesText(double pct) => '${fmtPercent(pct)} utargu (brutto)';

/// Podgląd w formularzu wpisu: „napiwek brutto ok. 8% utargu”.
String entrySalesShareText(double pct) => 'napiwek brutto ok. ${fmtPercent(pct)} utargu';

/// Linia raportu okresu z napiwkami na godzinę.
const reportHourlyLabel = 'Napiwki na godzinę (netto)';

/// Cel napiwków na pasku postępu (cel liczy się od netto): „Cel netto 3 000,00 zł”.
String goalLabel(int grosze) => 'Cel netto ${fmtMoney(grosze)}';

/// Etykiety kwot netto w Statystykach i szczegółach okresu.
const statsAvgPerShiftLabel = 'Średnio na zmianę (netto)';
const statsBestShiftLabel = 'Najlepsza zmiana (netto)';
const statsByWorkplaceTitle = 'Wg miejsca pracy (netto)';
const statsWeekdayChartTitle = 'Średnio na zmianę (netto) wg dnia tygodnia';
const periodByPlaceTitle = 'Napiwki według miejsca (netto)';
