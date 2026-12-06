import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/router/app_router.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'helpers/fake_auth_repository.dart';

Future<GoRouter> _pumpApp(
  WidgetTester tester,
  FakeAuthRepository repository,
) async {
  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: repository,
      walletRepository: InMemoryWalletRepository(latency: Duration.zero),
    ),
  );
  await tester.pumpAndSettle();
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Uri _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri;

/// Sesión 4 · Reto 1 — Enlace profundo a un movimiento.
void main() {
  group('AppRouter.safeFrom', () {
    test('acepta rutas internas de la app', () {
      expect(AppRouter.safeFrom('/movement/tx-001'), '/movement/tx-001');
      expect(AppRouter.safeFrom('/profile'), '/profile');
    });

    test('rechaza URLs externas, rutas públicas y el inicio', () {
      expect(AppRouter.safeFrom(null), isNull);
      expect(AppRouter.safeFrom('https://evil.example/x'), isNull);
      expect(AppRouter.safeFrom('//evil.example/x'), isNull);
      expect(AppRouter.safeFrom('/login'), isNull);
      expect(AppRouter.safeFrom('/home'), isNull);
    });
    
    test('un enlace wallet:// se reduce a su ruta interna', () {
      final uri = Uri.parse('wallet://unsaac/movement/tx-001');
      expect(AppRouter.internalLocation(uri), '/movement/tx-001');
      expect(
        AppRouter.safeFrom(AppRouter.internalLocation(uri)),
        '/movement/tx-001',
      );
    });
  });

  testWidgets('sin sesión, el enlace pide acceso y luego abre el detalle', (
    tester,
  ) async {
    final router = await _pumpApp(
      tester,
      FakeAuthRepository(
        stream: Stream<AuthUser?>.value(null),
        signInResult: testUser,
      ),
    );

    router.go('/movement/tx-001');
    await tester.pumpAndSettle();

    // El guardián pide sesión y guarda el destino.
    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(_location(router).path, '/login');
    expect(_location(router).queryParameters['from'], '/movement/tx-001');

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'estudiante@unsaac.edu.pe',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'wallet123');
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Detalle del movimiento'), findsOneWidget);
    expect(find.text('Ruta: /movement/tx-001'), findsOneWidget);
  });

  testWidgets('en frío con sesión, el enlace abre el detalle', (tester) async {
    // Simula que Android entregó wallet://unsaac/movement/tx-001 al abrir.
    tester.platformDispatcher.defaultRouteNameTestValue = '/movement/tx-001';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    final router = await _pumpApp(tester, signedInAuthRepository());

    expect(find.text('Detalle del movimiento'), findsOneWidget);
    expect(find.text('Sueldo de prácticas'), findsOneWidget);

    // Sin pila previa, «volver» lleva a la billetera.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(_location(router).path, '/home');
    expect(find.text('Saldo disponible'), findsOneWidget);
  });

  testWidgets('desde la billetera, el tile abre el detalle y vuelve con pop', (
    tester,
  ) async {
    await _pumpApp(tester, signedInAuthRepository());

    // La barra inferior reduce el alto visible: primero se desplaza la lista.
    final tile = find.text('Sueldo de prácticas');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    // Con push, la ubicación base del enrutador sigue siendo /home; se
    // verifica la pantalla apilada.
    expect(find.text('Detalle del movimiento'), findsOneWidget);
    expect(find.text('Ruta: /movement/tx-001'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Detalle del movimiento'), findsNothing);
    // La lista quedó desplazada: la tarjeta de saldo ya no está construida,
    // pero el movimiento tocado sigue visible en la billetera.
    expect(find.text('Sueldo de prácticas'), findsOneWidget);
  });
}
