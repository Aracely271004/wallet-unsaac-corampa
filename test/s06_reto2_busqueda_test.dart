import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movement_search.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'helpers/fake_auth_repository.dart';
import 'support/movements_fixtures.dart';

Future<void> _pumpWallet(
  WidgetTester tester, {
  List<Movement>? movements,
}) async {
  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: signedInAuthRepository(),
      // Sin `movements`, el repositorio usa los 7 de demostración.
      walletRepository: InMemoryWalletRepository(
        latency: Duration.zero,
        movements: movements,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Sesión 6 · Reto 2 — Búsqueda y filtro.
void main() {
  group('MovementSearch', () {
    test('ignora mayúsculas, tildes y espacios de los extremos', () {
      expect(MovementSearch.normalize('  Pensión ÚNICA '), 'pension unica');
      expect(MovementSearch.matches(expense, 'PASAJES'), isTrue);
      expect(MovementSearch.matches(expense, 'transpórte'), isTrue);
      expect(MovementSearch.matches(expense, 'sueldo'), isFalse);
      expect(MovementSearch.matches(expense, '   '), isTrue);
    });
  });

  group('MovementsReady.visibleMovements', () {
    test('combina la búsqueda con el filtro por tipo', () {
      final ready = MovementsReady(summaryOf(seed));

      expect(ready.copyWith(query: 'campus').visibleMovements, [expense]);
      expect(ready.copyWith(query: 'trabajo').visibleMovements, [income]);
      expect(
        ready
            .copyWith(query: 'trabajo', filter: MovementFilter.expense)
            .visibleMovements,
        isEmpty,
      );
      // La búsqueda no cambia el saldo: se calcula sobre todos.
      expect(ready.copyWith(query: 'campus').summary.balance, 1152);
    });
  });

  group('MovementsBloc · MovementsQueryChanged', () {
    blocTest<MovementsBloc, MovementsState>(
      'guarda el texto sin consultar el repositorio',
      build: () => MovementsBloc(repository: FailingRepository()),
      seed: () => MovementsReady(summaryOf(seed)),
      act: (bloc) => bloc.add(const MovementsQueryChanged('campus')),
      expect: () => [MovementsReady(summaryOf(seed), query: 'campus')],
    );

    blocTest<MovementsBloc, MovementsState>(
      'se ignora si todavía no hay resumen',
      build: () => MovementsBloc(repository: FailingRepository()),
      act: (bloc) => bloc.add(const MovementsQueryChanged('campus')),
      expect: () => <MovementsState>[],
    );
  });

  testWidgets('buscar filtra la lista y «Limpiar búsqueda» la restaura', (
    tester,
  ) async {
    await _pumpWallet(tester);
    final search = find.byKey(const Key('movement_search'));
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();

    await tester.enterText(search, 'pension');
    await tester.pumpAndSettle();
    expect(find.text('Pensión universitaria'), findsOneWidget);
    expect(find.text('Sueldo de prácticas'), findsNothing);
    // El contador muestra el total: buscar no cambia los datos.
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('7 registros'), findsOneWidget);

    await tester.enterText(search, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Ningún movimiento coincide con «zzz».'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('clear_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('clear_search')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('empty_filtered')), findsNothing);
    expect(find.text('Sueldo de prácticas'), findsOneWidget);
    // El campo también se limpió (se vuelve arriba para que se construya).
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(search);
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('la búsqueda no oculta el estado vacío de la billetera', (
    tester,
  ) async {
    await _pumpWallet(tester, movements: const []);
    final search = find.byKey(const Key('movement_search'));
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();

    await tester.enterText(search, 'algo');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty_movements')), findsOneWidget);
    expect(find.text('Todavía no registraste movimientos.'), findsOneWidget);
    expect(find.byKey(const Key('empty_filtered')), findsNothing);
  });
}
