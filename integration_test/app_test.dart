import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/demo_credentials.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';

/// Sesión 9: prueba de integración del flujo crítico, en un emulador o
/// dispositivo real:
///
///   flutter test integration_test/app_test.dart
///
/// Usa el modo local (Firebase sin configurar): la cuenta de demostración y
/// los datos en memoria. Así la prueba no depende de la red ni toca los datos
/// reales de Firestore.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('flujo de acceso, billetera y panel', (tester) async {
    await tester.pumpWidget(
      const WalletApp(firebaseStatus: FirebaseStatus.notConfigured()),
    );
    await tester.pumpAndSettle();

    // 1. Acceso con la cuenta de demostración.
    expect(find.text('Inicia sesión'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('login_email')),
      DemoCredentials.email,
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      DemoCredentials.password,
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    // 2. Billetera.
    expect(find.text('Saldo disponible'), findsOneWidget);

    // 3. Pestaña Panel.
    await tester.tap(find.byKey(const Key('nav_dashboard')));
    await tester.pumpAndSettle();
    expect(find.text('Resumen financiero'), findsOneWidget);

    // 4. Las dos gráficas. En un teléfono la segunda queda debajo: se
    //    desplaza el panel hasta verla.
    final panelScroll = find.descendant(
      of: find.byType(DashboardPage),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Distribución por categoría'),
      200,
      scrollable: panelScroll.first,
    );
    expect(find.text('Distribución por categoría'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ingresos y egresos por mes'),
      200,
      scrollable: panelScroll.first,
    );
    expect(find.text('Ingresos y egresos por mes'), findsOneWidget);
  });
}
