import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/flaky_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

import 'helpers/fake_auth_repository.dart';

/// Pantalla alta: así las dos gráficas quedan dentro de la parte visible
/// y `find` las encuentra sin desplazar la lista.
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  WalletRepository? repository,
}) async {
  _useTallScreen(tester);
  final source =
      repository ?? InMemoryWalletRepository(latency: Duration.zero);
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<MovementsBloc>(
        create: (_) =>
            MovementsBloc(repository: source)..add(const MovementsStarted()),
        child: const DashboardPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el panel muestra indicadores y las dos gráficas', (
    tester,
  ) async {
    await _pumpDashboard(tester);

    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('Distribución por categoría'), findsOneWidget);
    expect(find.text('Ingresos y egresos por mes'), findsOneWidget);
    expect(find.text('Ingresos'), findsWidgets);
    expect(find.text('Egresos'), findsWidgets);
    expect(
      find.text('7 movimientos en el período seleccionado'),
      findsOneWidget,
    );
  });

  testWidgets('los filtros de tipo actualizan el panel', (tester) async {
    await _pumpDashboard(tester);

    await tester.tap(find.byKey(const Key('dashboard_filter_expense')));
    await tester.pumpAndSettle();

    expect(
      find.text('4 movimientos en el período seleccionado'),
      findsOneWidget,
    );
  });

  testWidgets('sin movimientos muestra el estado vacío, no un error', (
    tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: InMemoryWalletRepository(
        latency: Duration.zero,
        movements: const [],
      ),
    );

    expect(
      find.text('0 movimientos en el período seleccionado'),
      findsOneWidget,
    );
    expect(find.text('No hay datos para estos filtros.'), findsNWidgets(2));
    expect(find.text('S/ 0.00'), findsNWidgets(3));
  });

  testWidgets('un error muestra el mensaje y «Reintentar» recupera', (
    tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: FlakyWalletRepository(latency: Duration.zero),
    );

    expect(find.byKey(const Key('dashboard_retry')), findsOneWidget);
    expect(find.text('Distribución por categoría'), findsNothing);

    await tester.tap(find.byKey(const Key('dashboard_retry')));
    await tester.pumpAndSettle();

    expect(find.text('Distribución por categoría'), findsOneWidget);
  });

  testWidgets('la pestaña Panel abre el panel desde la app', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: signedInAuthRepository(),
        walletRepository: InMemoryWalletRepository(latency: Duration.zero),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_dashboard')));
    await tester.pumpAndSettle();

    expect(find.text('Resumen financiero'), findsOneWidget);
    expect(
      find.text('7 movimientos en el período seleccionado'),
      findsOneWidget,
    );
  });
}
