import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Pruebas de igualdad por valor: sin ellas el bloc emitiría estados repetidos
/// y `blocTest` no podría comparar la secuencia esperada.
void main() {
  Movement movement({String id = 'tx-001', double amount = 1200}) => Movement(
    id: id,
    title: 'Sueldo de prácticas',
    category: 'Trabajo',
    amount: amount,
    type: MovementType.income,
    date: DateTime(2026, 11, 2),
  );

  group('Igualdad por valor', () {
    test('dos movimientos con los mismos campos son iguales', () {
      expect(movement(), movement());
      expect(movement(), isNot(movement(amount: 1300)));
    });

    test('dos resúmenes con la misma lista son iguales', () {
      expect(
        WalletSummary(movements: [movement()]),
        WalletSummary(movements: [movement()]),
      );
    });

    test('dos MovementsReady con el mismo resumen son iguales', () {
      expect(
        MovementsReady(WalletSummary(movements: [movement()])),
        MovementsReady(WalletSummary(movements: [movement()])),
      );
      expect(
        MovementsReady(WalletSummary(movements: [movement()])),
        isNot(MovementsReady(WalletSummary(movements: [movement(id: 'x')]))),
      );
    });

    test('MovementsFailure compara por mensaje', () {
      expect(const MovementsFailure('a'), const MovementsFailure('a'));
      expect(const MovementsFailure('a'), isNot(const MovementsFailure('b')));
    });

    test('los eventos comparan por su carga útil', () {
      expect(MovementAdded(movement()), MovementAdded(movement()));
      expect(
        const MovementRemoved('tx-001'),
        isNot(const MovementRemoved('tx-002')),
      );
      expect(const MovementsStarted(), const MovementsStarted());
    });
  });
}
