import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_form_sheet.dart';

import 'support/movements_fixtures.dart';

/// Reto 1 — Edición de un movimiento.
void main() {
  group('Movement.copyWith', () {
    test('cambia los campos pedidos y conserva el identificador', () {
      final edited = expense.copyWith(title: 'Pasajes', amount: 60);

      expect(edited.id, expense.id);
      expect(edited.title, 'Pasajes');
      expect(edited.amount, 60);
      expect(edited.category, expense.category);
      expect(edited.date, expense.date);
    });

    test('sin argumentos devuelve una copia igual por valor', () {
      expect(expense.copyWith(), expense);
    });
  });

  group('InMemoryWalletRepository.updateMovement', () {
    test('reemplaza en la misma posición y no duplica', () async {
      final repository = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: seed,
      );

      final summary = await repository.updateMovement(
        expense.copyWith(amount: 60),
      );

      expect(summary.movements, hasLength(2));
      expect(summary.movements[1].id, expense.id);
      expect(summary.movements[1].amount, 60);
    });
  });

  group('MovementsBloc · MovementUpdated', () {
    blocTest<MovementsBloc, MovementsState>(
      'el movimiento editado conserva su posición y el saldo cambia',
      build: buildBloc,
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementUpdated(expense.copyWith(amount: 60))),
      expect: () => [
        MovementsReady(summaryOf([income, expense.copyWith(amount: 60)])),
      ],
      verify: (bloc) {
        final summary = (bloc.state as MovementsReady).summary;
        // Antes: 1200 − 48 = 1152. Después: 1200 − 60 = 1140.
        expect(summary.balance, 1140);
        expect(summary.movements.indexWhere((m) => m.id == 'tx-002'), 1);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'no duplica ni emite si el identificador no existe',
      build: buildBloc,
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementUpdated(newMovement)),
      expect: () => <MovementsState>[],
    );

    blocTest<MovementsBloc, MovementsState>(
      'emite error cuando falla la edición',
      build: () => MovementsBloc(repository: FailingRepository()),
      act: (bloc) => bloc.add(MovementUpdated(expense.copyWith(amount: 60))),
      expect: () => [
        const MovementsFailure(MovementsBloc.updateFailureMessage),
      ],
    );
  });

  // Sesión 6: el formulario de alta y edición reemplazó al diálogo.
  group('MovementFormSheet.parseAmount', () {
    test('acepta punto o coma decimal y rechaza texto', () {
      expect(MovementFormSheet.parseAmount('25.50'), 25.5);
      expect(MovementFormSheet.parseAmount(' 25,50 '), 25.5);
      expect(MovementFormSheet.parseAmount('abc'), isNull);
    });
  });
}
