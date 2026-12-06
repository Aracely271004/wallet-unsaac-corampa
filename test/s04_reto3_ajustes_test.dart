import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/settings/presentation/settings_section.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'helpers/fake_auth_repository.dart';

Future<GoRouter> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: signedInAuthRepository(),
      walletRepository: InMemoryWalletRepository(latency: Duration.zero),
    ),
  );
  await tester.pumpAndSettle();
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Uri _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri;

/// Sesión 4 · Reto 3 — Ruta de ajustes con parámetros.
void main() {
  test('fromSlug acepta solo las secciones conocidas', () {
    expect(SettingsSection.fromSlug('apariencia'), SettingsSection.apariencia);
    expect(SettingsSection.fromSlug('privacidad'), SettingsSection.privacidad);
    expect(SettingsSection.fromSlug('xyz'), isNull);
    expect(SettingsSection.fromSlug(null), isNull);
  });

  testWidgets('la pestaña Ajustes navega con goNamed y lee el parámetro', (
    tester,
  ) async {
    final router = await _pumpApp(tester);

    await tester.tap(find.byKey(const Key('nav_settings')));
    await tester.pumpAndSettle();
    expect(_location(router).path, '/settings');

    await tester.tap(find.byKey(const Key('settings_privacidad')));
    await tester.pumpAndSettle();

    expect(_location(router).path, '/settings/privacidad');
    expect(find.byKey(const Key('settings_page_privacidad')), findsOneWidget);
    expect(find.byKey(const Key('settings_privacy_switch')), findsOneWidget);
  });

  testWidgets('un parámetro inválido muestra la página de error', (
    tester,
  ) async {
    final router = await _pumpApp(tester);

    router.go('/settings/xyz');
    await tester.pumpAndSettle();

    expect(find.text('No pudimos abrir esta pantalla'), findsOneWidget);
    expect(
      find.text('La sección de ajustes «xyz» no existe.'),
      findsOneWidget,
    );
  });

  testWidgets('las tres ramas conservan su estado al cambiar de pestaña', (
    tester,
  ) async {
    final router = await _pumpApp(tester);

    router.go('/settings/apariencia');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings_page_apariencia')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pumpAndSettle();
    expect(_location(router).path, '/home');

    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    expect(_location(router).path, '/profile');

    // Al volver a Ajustes sigue abierta la subsección, no la raíz.
    await tester.tap(find.byKey(const Key('nav_settings')));
    await tester.pumpAndSettle();
    expect(_location(router).path, '/settings/apariencia');
    expect(find.byKey(const Key('settings_page_apariencia')), findsOneWidget);
  });
}
