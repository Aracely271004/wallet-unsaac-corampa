import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/month_range.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

Movement _movement(String id, DateTime date) => Movement(
  id: id,
  title: 'Movimiento $id',
  category: 'Prueba',
  amount: 10,
  type: MovementType.expense,
  date: date,
);

/// Sesión 5 · Reto 1 — Consulta por rango de fechas.
void main() {
  group('MonthRange', () {
    test('es semiabierto: incluye el inicio y excluye el mes siguiente', () {
      final range = MonthRange.of(DateTime(2026, 11, 23, 18, 30));

      expect(range.start, DateTime(2026, 11));
      expect(range.end, DateTime(2026, 12));
      expect(range.contains(DateTime(2026, 11)), isTrue);
      expect(range.contains(DateTime(2026, 11, 30, 23, 59)), isTrue);
      expect(range.contains(DateTime(2026, 12)), isFalse);
      expect(range.contains(DateTime(2026, 10, 31, 23, 59)), isFalse);
    });

    test('diciembre termina en enero del año siguiente', () {
      final range = MonthRange.of(DateTime(2026, 12, 5));

      expect(range.end, DateTime(2027));
    });
  });

  test('watchMonth no trae movimientos de otro mes y ordena por fecha', () async {
    final repository = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: [
        _movement('oct', DateTime(2026, 10, 31, 23, 59)),
        _movement('nov-a', DateTime(2026, 11, 2)),
        _movement('nov-b', DateTime(2026, 11, 20)),
        _movement('dic', DateTime(2026, 12)),
      ],
    );
    final events = <WalletSummary>[];
    final subscription = repository
        .watchMonth(DateTime(2026, 11))
        .listen(events.add);

    await Future<void>.delayed(Duration.zero);
    // Un movimiento de noviembre llega al stream; uno de diciembre, no.
    await repository.addMovement(_movement('nov-c', DateTime(2026, 11, 25)));
    await repository.addMovement(_movement('dic-b', DateTime(2026, 12, 3)));
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    await repository.dispose();

    expect(events.first.movements.map((m) => m.id), ['nov-b', 'nov-a']);
    expect(events.last.movements.map((m) => m.id), [
      'nov-c',
      'nov-b',
      'nov-a',
    ]);
  });
}
