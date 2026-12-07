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

import 'support/movement_form_helpers.dart';
import 'support/movements_fixtures.dart';

/// Lee bien, pero falla al escribir. Permite probar el SnackBar sin red ni
/// Firebase: la carga inicial funciona y el alta o la baja fallan.
class _WriteFailingRepository extends InMemoryWalletRepository {
  _WriteFailingRepository() : super(latency: Duration.zero);

  int loads = 0;

  @override
  Future<WalletSummary> loadSummary() {
    loads++;
    return super.loadSummary();
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async =>
      throw Exception('Sin conexión');

  @override
  Future<WalletSummary> removeMovement(String movementId) async =>
      throw Exception('Sin conexión');

  /// Sesión 5, Reto 2: la interfaz elimina con borrado lógico.
  @override
  Future<WalletSummary> softDelete(String movementId) async =>
      throw Exception('Sin conexión');
}

/// Reto 3 — Error visible y reintento.
void main() {
  group('MovementsBloc · vuelta a la lista tras un fallo', () {
    blocTest<MovementsBloc, MovementsState>(
      'un fallo de baja emite el error y vuelve a la lista',
      build: () => MovementsBloc(repository: FailingRepository()),
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(const MovementRemoved('tx-001')),
      expect: () => [
        const MovementsFailure(MovementsBloc.removeFailureMessage),
        MovementsReady(summaryOf(seed)),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'un fallo de la carga inicial se queda en el error',
      build: () => MovementsBloc(repository: FailingRepository()),
      act: (bloc) => bloc.add(const MovementsStarted()),
      expect: () => [
        const MovementsLoading(),
        const MovementsFailure(MovementsBloc.loadFailureMessage),
      ],
    );
  });

  group('Pantalla', () {
    testWidgets(
      'un fallo de alta muestra un SnackBar y la lista sigue visible',
      (tester) async {
        final repository = _WriteFailingRepository();
        await tester.pumpWidget(
          WalletApp(
            firebaseStatus: const FirebaseStatus.notConfigured(),
            authRepository: signedInAuthRepository(),
            walletRepository: repository,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Sueldo de prácticas'), findsOneWidget);

        // Sesión 6: el alta se hace con el formulario.
        await addMovementWithForm(tester);

        // Un solo SnackBar con el mensaje del estado.
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text(MovementsBloc.addFailureMessage), findsOneWidget);
        // La lista no se perdió y no apareció la vista de error.
        expect(find.text('Sueldo de prácticas'), findsOneWidget);
        expect(find.text('Revisa la conexión y vuelve a intentarlo.'),
            findsNothing);
        // El indicador de guardado se apagó.
        expect(find.byType(LinearProgressIndicator), findsNothing);

        // «Reintentar» envía MovementsStarted: el repositorio se lee de nuevo.
        await tester.tap(find.widgetWithText(SnackBarAction, 'Reintentar'));
        await tester.pumpAndSettle();

        expect(repository.loads, 2);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Sueldo de prácticas'), findsOneWidget);
      },
    );

    testWidgets('un fallo de baja tampoco borra la lista', (tester) async {
      await tester.pumpWidget(
        WalletApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          authRepository: signedInAuthRepository(),
          walletRepository: _WriteFailingRepository(),
        ),
      );
      await tester.pumpAndSettle();

      // Sesión 6: eliminar pide confirmación.
      await deleteMovementConfirmed(
        tester,
        find.byTooltip('Eliminar movimiento').first,
      );

      expect(find.text(MovementsBloc.removeFailureMessage), findsOneWidget);
      expect(find.text('Sueldo de prácticas'), findsOneWidget);
    });

    testWidgets('el fallo de carga inicial usa la vista de error, sin SnackBar',
        (tester) async {
      await tester.pumpWidget(
        WalletApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          authRepository: signedInAuthRepository(),
          walletRepository: FailingRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(MovementsBloc.loadFailureMessage), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
