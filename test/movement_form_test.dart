import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import 'helpers/fake_auth_repository.dart';
import 'support/movement_form_helpers.dart';
import 'support/movements_fixtures.dart';

Future<InMemoryWalletRepository> _pumpWallet(
  WidgetTester tester, {
  List<Movement> movements = const [],
}) async {
  final repository = InMemoryWalletRepository(
    latency: Duration.zero,
    movements: movements,
  );
  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: signedInAuthRepository(),
      walletRepository: repository,
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

/// Sesión 6, paso 14: estado vacío, formulario, edición y confirmación.
void main() {
  testWidgets('el estado vacío se muestra con una acción para crear', (
    tester,
  ) async {
    await _pumpWallet(tester);

    expect(find.byKey(const Key('empty_movements')), findsOneWidget);
    expect(find.text('Todavía no registraste movimientos.'), findsOneWidget);
    expect(find.byKey(const Key('add_movement')), findsOneWidget);
    expect(find.byKey(const Key('empty_add_movement')), findsOneWidget);
  });

  testWidgets('el formulario crea una transacción y actualiza la lista', (
    tester,
  ) async {
    await _pumpWallet(tester);

    await tester.tap(find.byKey(const Key('add_movement')));
    await tester.pumpAndSettle();
    expect(find.text('Nueva transacción'), findsWidgets);
    // El formulario se cierra al registrar.
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    await addMovementWithForm(tester);

    expect(find.text('Almuerzo'), findsOneWidget);
    expect(find.byKey(const Key('empty_movements')), findsNothing);
    expect(find.text('1 registros'), findsOneWidget);
    expect(find.text('Registrar'), findsNothing);
  });

  testWidgets('el formulario no se cierra con título vacío o monto inválido', (
    tester,
  ) async {
    await _pumpWallet(tester);
    await tester.tap(find.byKey(const Key('add_movement')));
    await tester.pumpAndSettle();

    Future<void> save() async {
      await tester.ensureVisible(find.byKey(const Key('movement_save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('movement_save')));
      await tester.pumpAndSettle();
    }

    await save();
    expect(find.text('Escribe un título.'), findsOneWidget);
    expect(find.text('Escribe una categoría.'), findsOneWidget);
    expect(find.text('Ingresa un monto mayor que 0.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('movement_title')), 'Pasaje');
    await tester.enterText(
      find.byKey(const Key('movement_category')),
      'Transporte',
    );
    for (final invalid in ['0', '-5', 'abc']) {
      await tester.enterText(find.byKey(const Key('movement_amount')), invalid);
      await save();
      expect(find.text('Ingresa un monto mayor que 0.'), findsOneWidget);
    }
    // El formulario sigue abierto y no se registró nada: debajo de la hoja,
    // la billetera sigue vacía.
    expect(find.byKey(const Key('movement_save')), findsOneWidget);
    expect(find.byKey(const Key('empty_movements')), findsOneWidget);
  });

  testWidgets('el lápiz abre el formulario con los datos y guarda la edición', (
    tester,
  ) async {
    await _pumpWallet(tester, movements: seed);

    final edit = find.byTooltip('Editar movimiento').first;
    await tester.ensureVisible(edit);
    await tester.pumpAndSettle();
    await tester.tap(edit);
    await tester.pumpAndSettle();

    expect(find.text('Editar movimiento'), findsWidgets);
    expect(find.text('Sueldo de prácticas'), findsWidgets);
    await tester.enterText(
      find.byKey(const Key('movement_title')),
      'Sueldo de noviembre',
    );
    await tester.ensureVisible(find.byKey(const Key('movement_save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('movement_save')));
    await tester.pumpAndSettle();

    expect(find.text('Sueldo de noviembre'), findsOneWidget);
    expect(find.text('Sueldo de prácticas'), findsNothing);
        expect(find.text('Sueldo de noviembre'), findsOneWidget);
    expect(find.text('Sueldo de prácticas'), findsNothing);
    // El lápiz quedó más abajo: se vuelve arriba para ver el contador.
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('2 registros'), findsOneWidget);
  });

  testWidgets('eliminar pide confirmación y «Cancelar» no borra', (
    tester,
  ) async {
    await _pumpWallet(tester, movements: seed);
    final delete = find.byTooltip('Eliminar movimiento').first;

    await tester.ensureVisible(delete);
    await tester.pumpAndSettle();
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar movimiento?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Sueldo de prácticas'), findsOneWidget);

    await deleteMovementConfirmed(tester, delete);
    expect(find.text('Sueldo de prácticas'), findsNothing);
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('1 registros'), findsOneWidget);
  });

  testWidgets('cada fila tiene una clave estable con el id', (tester) async {
    await _pumpWallet(tester, movements: seed);

    expect(find.byKey(const ValueKey('movement_tx-001')), findsOneWidget);
    expect(find.byKey(const ValueKey('movement_tx-002')), findsOneWidget);
  });
}
