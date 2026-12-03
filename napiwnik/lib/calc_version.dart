/// Wersja kalkulatora (Architecture §5a). Numer rośnie wtedy i tylko wtedy, gdy to samo wejście daje
/// inny wynik. Na razie to tylko stała dla fikstur (test/calc_fixtures_test.dart): numer zapisuje się
/// dopiero przy zamknięciu okresu (M4).
///
/// Wartość 1 oznacza logikę `computePeriodStats` po M0-A, czyli logikę z `f39ac37` z dwiema
/// zaakceptowanymi zmianami wyniku (C1 i C2, patrz `RITMO_M0_Status.md`). Do rozstrzygnięcia przez
/// właściciela: czy te zmiany (zaakceptowane przed pierwszym zapisem numeru) są jeszcze wersją 1, czy
/// według zasady z §5a wersją 2. Zmiana wartości nie wpływa dziś na żadne dane.
const calcVersion = 1;
