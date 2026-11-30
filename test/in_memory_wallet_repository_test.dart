import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  test('el repositorio en memoria entrega los movimientos de demostración', () async {
    final repository = InMemoryWalletRepository(latency: Duration.zero);

    final summary = await repository.loadSummary();

    expect(summary.movements, hasLength(7));
    expect(summary.income, 1770);
    expect(summary.expenses, 495.40);
    expect(summary.balance, closeTo(1274.60, 0.001));
  });

  test('alta, baja y limpieza devuelven el resumen actualizado', () async {
    final repository = InMemoryWalletRepository(latency: Duration.zero);
    final movement = Movement(
      id: 'tx-100',
      title: 'Prueba',
      category: 'Otros',
      amount: 10,
      type: MovementType.expense,
      date: DateTime(2026, 11, 10),
    );

    expect((await repository.addMovement(movement)).movements, hasLength(8));
    expect((await repository.removeMovement('tx-100')).movements, hasLength(7));
    // Idempotente: un identificador inexistente no falla.
    expect((await repository.removeMovement('no-existe')).movements, hasLength(7));
    expect((await repository.clearMovements()).isEmpty, isTrue);
  });

  test('entrega vistas inmutables y no altera la semilla recibida', () async {
    final seed = <Movement>[];
    final repository = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: seed,
    );

    final summary = await repository.loadSummary();

    expect(() => summary.movements.clear(), throwsUnsupportedError);
    await repository.addMovement(
      Movement(
        id: 'tx-1',
        title: 'Prueba',
        category: 'Otros',
        amount: 1,
        type: MovementType.income,
        date: DateTime(2026, 11, 10),
      ),
    );
    expect(seed, isEmpty);
  });
}
