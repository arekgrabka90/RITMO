import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// PoC D1 (identyfikatory stref IANA i pakiet `timezone`). To NIE jest kod produkcyjny: nic z `lib/` nie
// używa tego pakietu, a pakiet jest tylko w `dev_dependencies`. Testy podają strefy jawnie, więc
// wynik nie zależy od strefy maszyny CI (wymóg E2-K2). Opis i granice PoC: RITMO_D1_Timezone_PoC.md.
// Z pakietu używamy tylko: initializeTimeZones, getLocation i TZDateTime (jego odpowiedź na chwilę UTC).

const _msPerMin = 60000;
const _msPerDay = 86400000;

/// Przesunięcie strefy od UTC (ms) obowiązujące w danej chwili UTC.
int offsetMs(tz.Location loc, int utcMs) =>
    tz.TZDateTime.fromMillisecondsSinceEpoch(loc, utcMs).timeZoneOffset.inMilliseconds;

/// Chwile UTC (ms), którym odpowiada czas „z ściany” w strefie: 0 = godzina nie istnieje (luka
/// wiosną), 1 = zwykła, 2 = niejednoznaczna (druga godzina jesieni). Wynik jest posortowany.
List<int> resolveLocal(tz.Location loc, int y, int mo, int d, int h, int mi) {
  final wall = DateTime.utc(y, mo, d, h, mi).millisecondsSinceEpoch;
  // Możliwe przesunięcia to te sprzed i po ewentualnej zmianie czasu w okolicy tej doby.
  final offsets = <int>{
    offsetMs(loc, wall - _msPerDay),
    offsetMs(loc, wall + _msPerDay),
  };
  final instants = <int>[];
  for (final off in offsets) {
    final utc = wall - off;
    if (offsetMs(loc, utc) == off) instants.add(utc);
  }
  instants.sort();
  return instants;
}

/// Dotychczasowa reguła czasu zmiany w aplikacji: nominalna, ze startem równym końcowi jako 24 h.
int nominalMinutes(int startMin, int endMin) =>
    endMin <= startMin ? endMin + 1440 - startMin : endMin - startMin;

/// Rzeczywisty czas zmiany (minuty) z różnicy chwil UTC. Start i koniec muszą być jednoznaczne.
int realMinutes(tz.Location loc, int y, int mo, int d, int startMin, int endMin) {
  final s = resolveLocal(loc, y, mo, d, startMin ~/ 60, startMin % 60);
  final endDay = endMin <= startMin
      ? DateTime.utc(y, mo, d).add(const Duration(days: 1))
      : DateTime.utc(y, mo, d);
  final e = resolveLocal(loc, endDay.year, endDay.month, endDay.day, endMin ~/ 60, endMin % 60);
  expect(s.length, 1, reason: 'start musi być jednoznaczny');
  expect(e.length, 1, reason: 'koniec musi być jednoznaczny');
  return (e.first - s.first) ~/ _msPerMin;
}

int offsetMinutes(String zone, int y, int mo, int d) =>
    offsetMs(tz.getLocation(zone), DateTime.utc(y, mo, d, 12).millisecondsSinceEpoch) ~/ _msPerMin;

void main() {
  late tz.Location warsaw;

  setUpAll(() {
    tzdata.initializeTimeZones();
    warsaw = tz.getLocation('Europe/Warsaw');
  });

  group('Europe/Warsaw: zmiana czasu 2026 (domyślna strefa)', () {
    test('noc zmiany 22:00–06:00 trwa 7 h wiosną, 9 h jesienią i 8 h w zwykłą noc', () {
      expect(realMinutes(warsaw, 2026, 3, 28, 22 * 60, 6 * 60), 420); // 29.03.2026, 02:00 → 03:00
      expect(realMinutes(warsaw, 2026, 10, 24, 22 * 60, 6 * 60), 540); // 25.10.2026, 03:00 → 02:00
      expect(realMinutes(warsaw, 2026, 1, 14, 22 * 60, 6 * 60), 480);
    });

    test('dotychczasowy czas nominalny ignoruje zmianę czasu (różnica ±60 min względem rzeczywistości)', () {
      expect(nominalMinutes(22 * 60, 6 * 60), 480);
      expect(nominalMinutes(22 * 60, 6 * 60) - realMinutes(warsaw, 2026, 3, 28, 22 * 60, 6 * 60), 60);
      expect(nominalMinutes(22 * 60, 6 * 60) - realMinutes(warsaw, 2026, 10, 24, 22 * 60, 6 * 60), -60);
    });

    test('godzina z luki wiosennej nie istnieje, a zwykła ma jedną chwilę', () {
      expect(resolveLocal(warsaw, 2026, 3, 29, 2, 30), isEmpty);
      expect(resolveLocal(warsaw, 2026, 3, 29, 1, 30).length, 1);
      expect(resolveLocal(warsaw, 2026, 3, 29, 4, 0).length, 1);
    });

    test('godzina 02:30 w noc jesienną jest niejednoznaczna: dwie chwile co 60 min, pierwsza letnia, druga zimowa', () {
      final r = resolveLocal(warsaw, 2026, 10, 25, 2, 30);
      expect(r.length, 2);
      expect(r[1] - r[0], 60 * _msPerMin);
      expect(offsetMs(warsaw, r[0]), 2 * 60 * _msPerMin); // czas letni, UTC+2
      expect(offsetMs(warsaw, r[1]), 60 * _msPerMin); // czas zimowy, UTC+1
    });

    test('wybór pierwszej albo drugiej godziny zmienia czas zmiany o 60 min', () {
      final start = resolveLocal(warsaw, 2026, 10, 25, 1, 30);
      final end = resolveLocal(warsaw, 2026, 10, 25, 2, 30);
      final after = resolveLocal(warsaw, 2026, 10, 25, 4, 30);
      expect(start.length, 1);
      expect(after.length, 1);
      expect((end[0] - start.first) ~/ _msPerMin, 60);
      expect((end[1] - start.first) ~/ _msPerMin, 120);
      expect((after.first - start.first) ~/ _msPerMin, 240); // 4 h rzeczywiście, a zegar pokazuje 3 h
    });

    test('własność: każda chwila w obu dobach zmiany czasu wraca do siebie przez czas lokalny', () {
      void check(DateTime from, DateTime to) {
        for (var ms = from.millisecondsSinceEpoch;
            ms < to.millisecondsSinceEpoch;
            ms += 15 * _msPerMin) {
          final l = tz.TZDateTime.fromMillisecondsSinceEpoch(warsaw, ms);
          final back = resolveLocal(warsaw, l.year, l.month, l.day, l.hour, l.minute);
          expect(back, contains(ms), reason: 'chwila $ms');
          expect(back.length, lessThanOrEqualTo(2));
        }
      }

      check(DateTime.utc(2026, 3, 28), DateTime.utc(2026, 3, 30));
      check(DateTime.utc(2026, 10, 24), DateTime.utc(2026, 10, 26));
    });
  });

  group('strefy z całego świata (D1: nie tylko Europe/Warsaw)', () {
    test('identyfikatory stref ze wszystkich regionów są znane', () {
      for (final n in [
        'Europe/Warsaw',
        'America/New_York',
        'America/Sao_Paulo',
        'Asia/Kolkata',
        'Asia/Kathmandu',
        'Asia/Tokyo',
        'Australia/Sydney',
        'Pacific/Auckland',
        'Pacific/Honolulu',
        'Africa/Johannesburg',
      ]) {
        expect(tz.getLocation(n).name, n);
      }
    });

    test('przesunięcia od UTC w styczniu i lipcu 2026 (półkule, pół godziny, kwadranse, brak DST)', () {
      // [12:00 UTC 15.01.2026, 12:00 UTC 15.07.2026] w minutach
      const expected = <String, List<int>>{
        'Europe/Warsaw': [60, 120],
        'Europe/London': [0, 60],
        'America/New_York': [-300, -240],
        'America/Los_Angeles': [-480, -420],
        'Asia/Kolkata': [330, 330],
        'Asia/Kathmandu': [345, 345],
        'Asia/Tokyo': [540, 540],
        'Australia/Sydney': [660, 600],
        'Australia/Lord_Howe': [660, 630],
        'Pacific/Chatham': [825, 765],
        'America/Sao_Paulo': [-180, -180],
        'Pacific/Honolulu': [-600, -600],
        'Pacific/Kiritimati': [840, 840],
      };
      expected.forEach((zone, want) {
        expect(offsetMinutes(zone, 2026, 1, 15), want[0], reason: '$zone styczeń');
        expect(offsetMinutes(zone, 2026, 7, 15), want[1], reason: '$zone lipiec');
      });
    });

    test('przesunięcie DST może wynosić 30 minut (Lord Howe), a na południu lato jest w styczniu', () {
      expect(offsetMinutes('Australia/Lord_Howe', 2026, 1, 15) - offsetMinutes('Australia/Lord_Howe', 2026, 7, 15), 30);
      expect(offsetMinutes('Australia/Sydney', 2026, 1, 15), greaterThan(offsetMinutes('Australia/Sydney', 2026, 7, 15)));
    });

    test('nieznany identyfikator strefy jest odrzucany (podstawa walidacji zapisanej strefy)', () {
      expect(() => tz.getLocation('Europe/Nowhere'), throwsA(anything));
    });
  });

  group('model zapisu: chwila UTC plus identyfikator strefy zmiany', () {
    test('ta sama zapisana chwila ma różną datę lokalną w różnych strefach, a sama się nie zmienia', () {
      final ms = DateTime.utc(2026, 3, 28, 23, 30).millisecondsSinceEpoch;
      final w = tz.TZDateTime.fromMillisecondsSinceEpoch(warsaw, ms);
      final ny = tz.TZDateTime.fromMillisecondsSinceEpoch(tz.getLocation('America/New_York'), ms);
      expect([w.year, w.month, w.day, w.hour, w.minute], [2026, 3, 29, 0, 30]);
      expect([ny.year, ny.month, ny.day, ny.hour, ny.minute], [2026, 3, 28, 19, 30]);
      expect(w.millisecondsSinceEpoch, ms);
      expect(ny.millisecondsSinceEpoch, ms);
    });

    test('ten sam plan 22:00 w innej strefie to inna chwila (strefa zmiany musi być zapisana)', () {
      final london = tz.getLocation('Europe/London');
      final inWarsaw = resolveLocal(warsaw, 2026, 1, 14, 22, 0).single;
      final inLondon = resolveLocal(london, 2026, 1, 14, 22, 0).single;
      expect((inLondon - inWarsaw) ~/ _msPerMin, 60);
    });
  });

  group('sonda intl (informacja do osobnych decyzji o formatach, poza D1)', () {
    test('intl formatuje liczby, waluty i daty wg lokalizacji', () async {
      for (final l in ['pl', 'de', 'en_US']) {
        await initializeDateFormatting(l);
      }
      expect(NumberFormat.currency(locale: 'pl', symbol: 'zł').format(1234.5), contains('234,50'));
      expect(NumberFormat.currency(locale: 'de', symbol: '€').format(1234.5), contains('1.234,50'));
      expect(NumberFormat.currency(locale: 'en_US', symbol: r'$').format(1234.5), contains('1,234.50'));
      expect(DateFormat.yMMMd('en_US').format(DateTime(2026, 12, 8)), contains('Dec'));
      expect(DateFormat.yMMMd('de').format(DateTime(2026, 12, 8)), contains('Dez'));
    });
  });
}
