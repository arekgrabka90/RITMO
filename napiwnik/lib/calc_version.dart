/// Wersja kalkulatora (Architecture §5a). Numer rośnie wtedy i tylko wtedy, gdy to samo wejście daje
/// inny wynik. Na razie to tylko stała dla fikstur (test/calc_fixtures_test.dart, fikstury wersji 1
/// i 2): numer zapisuje się dopiero przy zamknięciu okresu (M4).
///
/// - Wersja 1: logika `computePeriodStats` z `f39ac37` (licznik stawki godzinowej to napiwki netto
///   wszystkich wpisów okresu).
/// - Wersja 2 (obecna): logika po M0-A. Zaakceptowane zmiany C1 i C2 zmieniają wynik stawki godzinowej
///   dla tych samych wejść (wpis samodzielny bez godzin, wpis ze zmianą jeszcze niezaczętą), więc
///   według §5a to nowa wersja algorytmu (decyzja właściciela, 3.12.2026).
const calcVersion = 2;
