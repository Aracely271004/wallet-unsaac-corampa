import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/failures/wallet_failure.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'support/movements_fixtures.dart';

/// Repositorio en memoria cuyo stream controla la prueba.
class _ControlledStreamRepository extends InMemoryWalletRepository {
  _ControlledStreamRepository()
    : super(latency: Duration.zero, movements: seed);

  final StreamController<WalletSummary> controller =
      StreamController<WalletSummary>.broadcast();

  @override
  Stream<WalletSummary> watchSummary() => controller.stream;
}

/// Da tiempo a que se procesen los eventos y las emisiones pendientes.
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 20));

/// Sesión 5: el bloc consume `watchSummary()`.
void main() {
  test('un cambio fuera del bloc llega a la lista sin recargar', () async {
    final repository = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: seed,
    );
    final bloc = MovementsBloc(repository: repository)
      ..add(const MovementsStarted());
    addTearDown(bloc.close);
    await _settle();
    expect((bloc.state as MovementsReady).summary.movements, hasLength(2));

    // Simula otro dispositivo: escribe en el repositorio, no en el bloc.
    await repository.addMovement(newMovement);
    await _settle();

    final state = bloc.state as MovementsReady;
    expect(state.summary.movements, hasLength(3));
    expect(state.summary.movements.last, newMovement);
  });

  test('al cerrar sesión olvida el resumen y deja de escuchar', () async {
    final repository = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: seed,
    );
    final bloc = MovementsBloc(repository: repository)
      ..add(const MovementsStarted());
    addTearDown(bloc.close);
    await _settle();

    bloc.add(const MovementsReset());
    await _settle();
    expect(bloc.state, isA<MovementsInitial>());

    await repository.addMovement(newMovement);
    await _settle();
    expect(bloc.state, isA<MovementsInitial>());
  });

  test('un resultado que llega después de cerrar sesión se descarta', () async {
    final repository = InMemoryWalletRepository(
      latency: const Duration(milliseconds: 50),
      movements: seed,
    );
    final bloc = MovementsBloc(repository: repository)
      ..add(const MovementsStarted())
      ..add(const MovementsReset());
    addTearDown(bloc.close);

    await Future<void>.delayed(const Duration(milliseconds: 120));

    expect(bloc.state, isA<MovementsInitial>());
  });

  test('si el stream falla, avisa con el mensaje y conserva la lista', () async {
    final repository = _ControlledStreamRepository();
    final bloc = MovementsBloc(repository: repository)
      ..add(const MovementsStarted());
    addTearDown(bloc.close);
    await _settle();
    final ready = bloc.state as MovementsReady;

    final states = <MovementsState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);
    repository.controller.addError(
      const WalletFailure('No tienes permiso para acceder a estos datos.'),
    );
    await _settle();

    expect(states, [
      const MovementsFailure('No tienes permiso para acceder a estos datos.'),
      ready,
    ]);
  });
}
