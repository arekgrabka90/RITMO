import 'package:flutter/material.dart';

import '../restore.dart';

const _emergencyText =
    'Nie można bezpiecznie odzyskać danych po przerwanym przywracaniu kopii: brakuje plików odzyskiwania. '
    'Stan danych w aplikacji jest nieznany. Nie usuwaj danych aplikacji ani jej nie odinstalowuj. '
    'Zachowaj plik kopii, z której przywracano dane.';

/// Ekran po przerwanym przywracaniu kopii (znacznik `restore_in_progress` przy starcie).
/// Dwie opcje, Dokończ i Wycofaj, bez działania automatycznego i bez opcji „Odłóż”. Gdy żadna
/// nie jest dostępna, to stan awaryjny: tylko komunikat, bez żadnej akcji zmieniającej dane.
class RecoveryScreen extends StatefulWidget {
  final RestoreService service;
  final RecoveryState state;

  /// Wywoływane po udanym Dokończ albo Wycofaj (aplikacja wczytuje dane i startuje normalnie).
  final Future<void> Function() onResolved;

  const RecoveryScreen({
    super.key,
    required this.service,
    required this.state,
    required this.onResolved,
  });

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  late RecoveryState _state = widget.state;
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      await widget.onResolved();
      if (mounted) setState(() => _busy = false);
    } catch (e) {
      RecoveryState? fresh;
      try {
        fresh = await widget.service.inspect();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '$e';
        if (fresh != null) _state = fresh;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _state;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final small = TextStyle(color: muted, fontSize: 13);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              s.emergency
                  ? 'Nie można bezpiecznie odzyskać danych'
                  : 'Przywracanie kopii zostało przerwane',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (s.emergency) ...[
              const Text(_emergencyText),
              const SizedBox(height: 16),
              Text('Dokończ jest niedostępne: ${s.finishBlocked}.', style: small),
              const SizedBox(height: 4),
              Text('Wycofaj jest niedostępne: ${s.rollbackBlocked}.', style: small),
            ] else ...[
              const Text(
                'Poprzednie przywracanie kopii zapasowej nie zostało dokończone, więc dane i ustawienia w aplikacji mogą być częściowo zmienione. Wybierz, co zrobić. Aplikacja niczego nie zrobi sama.',
              ),
              const SizedBox(height: 16),
              if (s.canFinish) ...[
                FilledButton(
                  onPressed: _busy ? null : () => _run(widget.service.finish),
                  child: const Text('Dokończ'),
                ),
                const SizedBox(height: 4),
                Text('Wczytaj dane i ustawienia z pliku kopii do końca.', style: small),
              ] else
                Text('Dokończ jest niedostępne: ${s.finishBlocked}.', style: small),
              const SizedBox(height: 16),
              if (s.canRollback) ...[
                OutlinedButton(
                  onPressed: _busy ? null : () => _run(widget.service.rollback),
                  child: const Text('Wycofaj'),
                ),
                const SizedBox(height: 4),
                Text('Przywróć dane i ustawienia sprzed przywracania kopii.', style: small),
              ] else
                Text('Wycofaj jest niedostępne: ${s.rollbackBlocked}.', style: small),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (_busy) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
