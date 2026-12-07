import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'helpers/fake_auth_repository.dart';

import 'support/movements_fixtures.dart';

/// Reto 4 — Filtro por tipo con BlocSelector.
///
/// Cada prueba parte de su propio `seed`: son independientes y el orden de
/// ejecución no importa. Saldo de la semilla: 1200 − 48 = 1152.
void main() {
  group('MovementsBloc · MovementsFilterChanged', () {
    blocTest<MovementsBloc, MovementsState>(
      'filtro de ingresos: solo el ingreso es visible y el saldo no cambia',
      build: buildBloc,
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) =>
          bloc.add(const MovementsFilterChanged(MovementFilter.income)),
      expect: () => [
        MovementsReady(summaryOf(seed), filter: MovementFilter.income),
      ],
      verify: (bloc) {
        final state = bloc.state as MovementsReady;
        expect(state.visibleMovements, [income]);
        expect(state.summary, summaryOf(seed));
        expect(state.summary.balance, 1152);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'filtro de egresos: solo el egreso es visible y el saldo no cambia',
      build: buildBloc,
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) =>
          bloc.add(const MovementsFilterChanged(MovementFilter.expense)),
      expect: () => [
        MovementsReady(summaryOf(seed), filter: MovementFilter.expense),
      ],
      verify: (bloc) {
        final state = bloc.state as MovementsReady;
        expect(state.visibleMovements, [expense]);
        expect(state.summary.balance, 1152);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'filtro «todos»: vuelve a mostrar todo y el saldo no cambia',
      build: buildBloc,
      seed: () =>
          MovementsReady(summaryOf(seed), filter: MovementFilter.income),
      act: (bloc) => bloc.add(const MovementsFilterChanged(MovementFilter.all)),
      expect: () => [MovementsReady(summaryOf(seed))],
      verify: (bloc) {
        final state = bloc.state as MovementsReady;
        expect(state.visibleMovements, seed);
        expect(state.summary.balance, 1152);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'el filtro se conserva al agregar un movimiento',
      build: buildBloc,
      seed: () =>
          MovementsReady(summaryOf(seed), filter: MovementFilter.expense),
      act: (bloc) => bloc.add(MovementAdded(newMovement)),
      expect: () => [
        MovementsReady(
          summaryOf(seed),
          isSaving: true,
          filter: MovementFilter.expense,
        ),
        MovementsReady(
          summaryOf([...seed, newMovement]),
          filter: MovementFilter.expense,
        ),
      ],
      verify: (bloc) => expect(
        (bloc.state as MovementsReady).visibleMovements,
        [expense, newMovement],
      ),
    );

    blocTest<MovementsBloc, MovementsState>(
      'sin resumen cargado el evento se ignora',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const MovementsFilterChanged(MovementFilter.income)),
      expect: () => <MovementsState>[],
    );
  });

  testWidgets('filtrar egresos oculta los ingresos y conserva el saldo', (
    tester,
  ) async {
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: signedInAuthRepository(),
      ),
    );
    await tester.pumpAndSettle();

    Finder segment(String label) => find.descendant(
      of: find.byType(SegmentedButton<MovementFilter>),
      matching: find.text(label),
    );

    expect(find.text('Sueldo de prácticas'), findsOneWidget);

    await tester.ensureVisible(segment('Egresos'));
    await tester.pumpAndSettle();
    await tester.tap(segment('Egresos'));
    await tester.pumpAndSettle();

    expect(find.text('Sueldo de prácticas'), findsNothing);
    expect(find.text('Pensión universitaria'), findsOneWidget);
    // El saldo total de la tarjeta no cambia al filtrar. ensureVisible bajó
    // la lista; se vuelve arriba para que la tarjeta de saldo se construya.
    // Sesión 6: hay un ListView anidado; se desplaza el de la pantalla.
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('S/ 1,274.60'), findsOneWidget);

    await tester.ensureVisible(segment('Todos'));
    await tester.pumpAndSettle();
    await tester.tap(segment('Todos'));
    await tester.pumpAndSettle();
    expect(find.text('Sueldo de prácticas'), findsOneWidget);
  });
}
