import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'helpers/fake_auth_repository.dart';

/// Repositorio cuyo stream controla la prueba. `signOut` entrega `null` por
/// el stream, como Firebase al cerrar sesión.
class _StreamAuthRepository extends FakeAuthRepository {
  _StreamAuthRepository(this.controller)
    : super(user: testUser, stream: controller.stream);

  final StreamController<AuthUser?> controller;

  @override
  Future<void> signOut() async {
    await super.signOut();
    controller.add(null);
  }
}

/// Entra con sesión y abre /profile. Devuelve el enrutador.
Future<GoRouter> _openProfile(
  WidgetTester tester,
  StreamController<AuthUser?> controller,
) async {
  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: _StreamAuthRepository(controller),
      walletRepository: InMemoryWalletRepository(latency: Duration.zero),
    ),
  );
  controller.add(testUser);
  await tester.pumpAndSettle();

  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  router.go('/profile');
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('profile_logout')), findsOneWidget);
  return router;
}

Uri _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri;

/// Sesión 4 · Reto 2 — Sesión expirada mientras el usuario está en /profile.
void main() {
  late StreamController<AuthUser?> controller;

  setUp(() => controller = StreamController<AuthUser?>());
  tearDown(() => controller.close());

  testWidgets('si la sesión expira en /profile, el guardián lleva al login '
      'con el aviso de expiración', (tester) async {
    final router = await _openProfile(tester, controller);

    // El token deja de ser válido: authStateChanges entrega null sin que el
    // usuario lo pidiera.
    controller.add(null);
    await tester.pumpAndSettle();

    expect(_location(router).path, '/login');
    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(find.text(AuthMessages.sessionExpired), findsOneWidget);
    expect(
      find.widgetWithText(SnackBarAction, 'Volver a iniciar sesión'),
      findsOneWidget,
    );
  });

  testWidgets('el cierre voluntario desde /profile no muestra el aviso', (
    tester,
  ) async {
    final router = await _openProfile(tester, controller);

    await tester.tap(find.byKey(const Key('profile_logout')));
    await tester.pumpAndSettle();

    expect(_location(router).path, '/login');
    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(find.text(AuthMessages.sessionExpired), findsNothing);
  });

  testWidgets('tras la expiración, volver a entrar regresa a /profile', (
    tester,
  ) async {
    final router = await _openProfile(tester, controller);
    controller.add(null);
    await tester.pumpAndSettle();
    expect(_location(router).queryParameters['from'], '/profile');

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'estudiante@unsaac.edu.pe',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'wallet123');
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(_location(router).path, '/profile');
    expect(find.byKey(const Key('profile_logout')), findsOneWidget);
  });
}
