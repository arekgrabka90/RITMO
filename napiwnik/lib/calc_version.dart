/// Wersja kalkulatora (Architecture §5a). Numer rośnie wtedy i tylko wtedy, gdy to samo wejście daje
/// inny wynik. Wersja 1 to logika `computePeriodStats` po M0-A, czyli logika z `f39ac37` z dwiema
/// zaakceptowanymi zmianami wyniku (C1 i C2, patrz `RITMO_M0_Status.md`). Na razie to tylko stała dla
/// fikstur (test/calc_fixtures_test.dart): numer zapisuje się dopiero przy zamknięciu okresu (M4).
const calcVersion = 1;
