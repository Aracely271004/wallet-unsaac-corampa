import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'support/movements_fixtures.dart';

/// Reto 2 — Guardado visible con copyWith.
void main() {
  group('MovementsReady.isSaving', () {
    // Equatable + `isSaving` en props: dos estados con el mismo valor son
    // iguales, y el bloc no emite un estado igual al actual.
    test('vale false por defecto y participa en la igualdad', () {
      final ready = MovementsReady(summaryOf(seed));

      expect(ready.isSaving, isFalse);
      expect(ready.copyWith(isSaving: true), isNot(ready));
      expect(ready.copyWith(isSaving: true).copyWith(isSaving: false), ready);
    });

    test('copyWith no modifica el estado original', () {
      final ready = MovementsReady(summaryOf(seed));
      final saving = ready.copyWith(isSaving: true);

      expect(ready.isSaving, isFalse);
      expect(saving.summary, same(ready.summary));
    });
  });

  group('MovementsBloc · alta con indicador', () {
    blocTest<MovementsBloc, MovementsState>(
      'emite [Ready(isSaving: true), Ready(isSaving: false)] al agregar',
      build: buildBloc,
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementAdded(newMovement)),
      expect: () => [
        MovementsReady(summaryOf(seed), isSaving: true),
        MovementsReady(summaryOf([...seed, newMovement])),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'la lista sigue en el estado mientras se guarda',
      build: () => MovementsBloc(
        repository: InMemoryWalletRepository(
          latency: const Duration(milliseconds: 20),
          movements: seed,
        ),
      ),
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementAdded(newMovement)),
      wait: const Duration(milliseconds: 50),
      expect: () => [
        isA<MovementsReady>()
            .having((s) => s.isSaving, 'isSaving', isTrue)
            .having((s) => s.summary.movements, 'movimientos', seed),
        isA<MovementsReady>()
            .having((s) => s.isSaving, 'isSaving', isFalse)
            .having((s) => s.summary.movements, 'movimientos', hasLength(3)),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'sin lista visible (estado inicial) no emite el indicador',
      build: buildBloc,
      act: (bloc) => bloc.add(MovementAdded(newMovement)),
      expect: () => [MovementsReady(summaryOf([...seed, newMovement]))],
    );

    blocTest<MovementsBloc, MovementsState>(
      // Reto 3 cambió el diseño de forma consciente: tras el error se vuelve
      // a la lista con `isSaving: false`.
      'si el alta falla, emite el error y vuelve a la lista sin indicador',
      build: () => MovementsBloc(repository: FailingRepository()),
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(MovementAdded(newMovement)),
      expect: () => [
        MovementsReady(summaryOf(seed), isSaving: true),
        const MovementsFailure(MovementsBloc.addFailureMessage),
        MovementsReady(summaryOf(seed)),
      ],
    );
  });
}
