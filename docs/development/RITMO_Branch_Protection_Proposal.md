# RITMO — propozycja ochrony gałęzi ritmo-develop

*Propozycja do osobnej akceptacji właściciela. Nie zastosowano ustawień GitHub.*

## Cel

Chronić `ritmo-develop` przed przypadkowym bezpośrednim pushem,
wymusić przejście przez Pull Request i automatyczne kontrole CI.

## Proponowane ustawienia

| Ustawienie | Propozycja |
|---|---|
| Require a pull request before merging | Włączone |
| Required approvals | 0 |
| Require status checks to pass | Włączone |
| Required check | `checks` |
| Require branches to be up to date | Włączone |
| Require conversation resolution | Włączone |
| Allow force pushes | Wyłączone |
| Allow deletions | Wyłączone |
| Restrict who can push | Bez dodatkowego ograniczenia na tym etapie |
| Require signed commits | Nie włączać w tym pakiecie |
| Require linear history | Wyłączone — zachować merge commits |

## Dlaczego 0 wymaganych zatwierdzeń?

To repozytorium jest prowadzone jednoosobowo.
Wymaganie dodatkowego review może zablokować zwykły proces pracy.
Kontrola `checks` ma być obowiązkowa, ale liczba zatwierdzeń pozostaje 0.

## Zakres

- Dotyczy wyłącznie `ritmo-develop`.
- Nie zmienia `main`.
- Nie zmienia Environment `release-signing`.
- Nie zmienia sekretów.
- Nie usuwa ani nie modyfikuje istniejących gałęzi.
- Nie wprowadza żadnej zmiany w kodzie aplikacji.

## Warunki przed wdrożeniem

1. Potwierdzić dokładną nazwę status check `checks`.
2. Sprawdzić zachowanie workflow na nowym PR.
3. Osobno zatwierdzić ustawienia właścicielskie.
4. Wdrożyć przez GitHub UI lub API dopiero po osobnej zgodzie.

## Status

**Propozycja — niezatwierdzona i niewdrożona.**

## Ograniczenia i stan weryfikacji

- Propozycja nie została wdrożona w ustawieniach GitHub.
- Nie potwierdzono w ramach tego pakietu kompletnej konfiguracji reguł
  dla wszystkich scenariuszy pracy właściciela.
- Nazwa `checks` wymaga potwierdzenia jako dokładna nazwa wymaganego
  status check w ustawieniach ochrony.
- Ustawienie 0 wymaganych approvals jest propozycją, a nie obowiązującą
  konfiguracją.
- Wdrożenie wymaga osobnej zgody właściciela.
