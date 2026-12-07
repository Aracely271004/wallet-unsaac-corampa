import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'helpers/fake_auth_repository.dart';
import 'support/movements_fixtures.dart';

MovementsBloc _optimisticBloc() => MovementsBloc(
  repository: InMemoryWalletRepository(latency: Duration.zero, movements: seed),
  optimistic: true,
);

/// El alta espera a que la prueba decida si el servidor la acepta.
class _PendingWriteRepository extends InMemoryWalletRepository {
  _PendingWriteRepository() : super(latency: Duration.zero, movements: seed);

  final Completer<void> server = Completer<void>();

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    await server.future;
    throw Exception('El servidor rechazó la escritura');
  }
}

/// Sesión 6 · Reto 1 — Actualización optimista.
void main() {
  final edited = expense.copyWith(amount: 60);

  group('MovementsBloc optimista', () {
    blocTest<MovementsBloc, MovementsState>(
      'la edición se ve de inmediato y se confirma al guardar',
      build: _optimisticBloc,
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementUpdated(edited)),
      expect: () => [
        MovementsReady(summaryOf([income, edited]), isSaving: true),
        MovementsReady(summaryOf([income, edited])),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'si la edición falla, vuelve al resumen anterior',
      build: () => MovementsBloc(
        repository: FailingRepository(),
        optimistic: true,
      ),
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementUpdated(edited)),
      expect: () => [
        MovementsReady(summaryOf([income, edited]), isSaving: true),
        const MovementsFailure(MovementsBloc.updateFailureMessage),
        MovementsReady(summaryOf(seed)),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'si el alta falla, el movimiento nuevo desaparece',
      build: () => MovementsBloc(
        repository: FailingRepository(),
        optimistic: true,
      ),
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementAdded(newMovement)),
      expect: () => [
        MovementsReady(summaryOf([...seed, newMovement]), isSaving: true),
        const MovementsFailure(MovementsBloc.addFailureMessage),
        MovementsReady(summaryOf(seed)),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'si la baja falla, el movimiento vuelve a la lista',
      build: () => MovementsBloc(
        repository: FailingRepository(),
        optimistic: true,
      ),
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementRemoved(income.id)),
      expect: () => [
        MovementsReady(summaryOf([expense]), isSaving: true),
        const MovementsFailure(MovementsBloc.removeFailureMessage),
        MovementsReady(summaryOf(seed)),
      ],
    );
  });

  testWidgets('la fila nueva aparece al guardar y se revierte si falla', (
    tester,
  ) async {
    final repository = _PendingWriteRepository();
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: signedInAuthRepository(),
        walletRepository: repository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_movement')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('movement_title')), 'Almuerzo');
    await tester.enterText(
      find.byKey(const Key('movement_category')),
      'Alimentación',
    );
    await tester.enterText(find.byKey(const Key('movement_amount')), '12.50');
    await tester.ensureVisible(find.byKey(const Key('movement_save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('movement_save')));
    // Sin pumpAndSettle: el indicador de guardado se anima mientras el
    // servidor no responde.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Optimista: la fila ya está y se ve el estado de sincronización.
    expect(find.text('Almuerzo'), findsOneWidget);
    expect(find.text('Guardando…'), findsOneWidget);
    expect(find.text('3 registros'), findsOneWidget);

    repository.server.complete();
    await tester.pumpAndSettle();

    // Rollback: la lista vuelve a los dos movimientos y se avisa el error.
    expect(find.text('Almuerzo'), findsNothing);
    expect(find.text('2 registros'), findsOneWidget);
    expect(find.text(MovementsBloc.addFailureMessage), findsOneWidget);
    expect(find.text('Guardando…'), findsNothing);
  });
}
