import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/trash_cubit.dart';

import 'helpers/fake_auth_repository.dart';
import 'support/movement_form_helpers.dart';
import 'support/movements_fixtures.dart';

InMemoryWalletRepository _repository() =>
    InMemoryWalletRepository(latency: Duration.zero, movements: seed);

/// Lee bien, pero no puede restaurar.
class _RestoreFailingRepository extends InMemoryWalletRepository {
  _RestoreFailingRepository() : super(latency: Duration.zero, movements: seed);

  @override
  Future<WalletSummary> restoreMovement(String movementId) async =>
      throw Exception('Sin conexión');
}

/// Sesión 6 · Reto 3 — Papelera y restauración.
void main() {
  test('restored() vuelve a activar el movimiento con el mismo id', () {
    final deleted = expense.copyWith(deletedAt: DateTime(2026, 11, 30));

    final restored = deleted.restored();

    expect(deleted.isDeleted, isTrue);
    expect(restored.isDeleted, isFalse);
    expect(restored.id, expense.id);
    expect(restored, expense);
  });

  test('ciclo eliminar → papelera → restaurar en el repositorio', () async {
    final repository = _repository();

    final afterDelete = await repository.softDelete(income.id);
    expect(afterDelete.movements, [expense]);
    expect((await repository.loadTrash()).single.id, income.id);

    final afterRestore = await repository.restoreMovement(income.id);
    expect(afterRestore.movements.map((m) => m.id), [income.id, expense.id]);
    expect(await repository.loadTrash(), isEmpty);

    // Idempotente: restaurar algo activo o inexistente no falla.
    expect((await repository.restoreMovement(income.id)).movements, hasLength(2));
    expect((await repository.restoreMovement('no-existe')).movements, hasLength(2));
  });

  group('TrashCubit', () {
    test('ordena la papelera con el último eliminado primero', () {
      final older = income.copyWith(deletedAt: DateTime(2026, 11, 20));
      final newer = expense.copyWith(deletedAt: DateTime(2026, 11, 28));

      final sorted = TrashCubit.sortedByDeletion([older, newer]);

      expect(sorted.map((m) => m.id), [expense.id, income.id]);
    });

    blocTest<TrashCubit, TrashState>(
      'carga la papelera vacía',
      build: () => TrashCubit(repository: _repository()),
      act: (cubit) => cubit.load(),
      expect: () => [const TrashLoading(), const TrashReady([])],
    );

    test('restaurar saca el movimiento y avisa con un mensaje', () async {
      final repository = _repository();
      await repository.softDelete(income.id);
      final cubit = TrashCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load();
      expect((cubit.state as TrashReady).items.single.id, income.id);

      await cubit.restore((cubit.state as TrashReady).items.single);

      final state = cubit.state as TrashReady;
      expect(state.items, isEmpty);
      expect(state.message, 'Se restauró «Sueldo de prácticas».');
      expect((await repository.loadSummary()).movements, hasLength(2));
    });

    test('si restaurar falla, el movimiento sigue en la papelera', () async {
      final repository = _RestoreFailingRepository();
      await repository.softDelete(income.id);
      final cubit = TrashCubit(repository: repository);
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.restore((cubit.state as TrashReady).items.single);

      final state = cubit.state as TrashReady;
      expect(state.items.single.id, income.id);
      expect(state.message, TrashCubit.restoreFailureMessage);
    });

    blocTest<TrashCubit, TrashState>(
      'si no se puede leer, muestra el error',
      build: () => TrashCubit(repository: FailingRepository()),
      act: (cubit) => cubit.load(),
      expect: () => [
        const TrashLoading(),
        const TrashFailure(TrashCubit.loadFailureMessage),
      ],
    );
  });

  testWidgets('eliminar, abrir la papelera y restaurar desde la app', (
    tester,
  ) async {
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: signedInAuthRepository(),
        walletRepository: _repository(),
      ),
    );
    await tester.pumpAndSettle();

    await deleteMovementConfirmed(
      tester,
      find.byTooltip('Eliminar movimiento').first,
    );
    expect(find.text('Sueldo de prácticas'), findsNothing);

    await tester.tap(find.byKey(const Key('wallet_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wallet_trash')));
    await tester.pumpAndSettle();

    expect(find.text('Papelera'), findsOneWidget);
    expect(find.text('Sueldo de prácticas'), findsOneWidget);

    await tester.tap(find.byKey(Key('restore_${income.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('trash_empty')), findsOneWidget);
    expect(find.text('Se restauró «Sueldo de prácticas».'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    // La billetera lo recibió por el stream, con su mismo id.
    expect(find.text('Sueldo de prácticas'), findsOneWidget);
    expect(find.byKey(ValueKey('movement_${income.id}')), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('2 registros'), findsOneWidget);
  });

  test('un movimiento de la papelera conserva sus datos', () {
    final movement = Movement(
      id: 'tx-9',
      title: 'Prueba',
      category: 'Otros',
      amount: 5,
      type: MovementType.expense,
      date: DateTime(2026, 11, 1),
      deletedAt: DateTime(2026, 11, 2),
      createdBy: 'uid-001',
    );

    expect(movement.restored().createdBy, 'uid-001');
    expect(movement.restored().amount, 5);
  });
}
