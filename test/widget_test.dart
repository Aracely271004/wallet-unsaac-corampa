import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';

import 'helpers/fake_auth_repository.dart';

void main() {
  testWidgets('la pantalla principal muestra el saldo de demostración', (
    tester,
  ) async {
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: signedInAuthRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wallet UNSAAC'), findsOneWidget);
    expect(find.text('Saldo disponible'), findsOneWidget);
    expect(find.text('S/ 1,274.60'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Firebase: no configurado (modo local)'),
      // Sesión 6: la lista de movimientos es un ListView anidado; se desplaza
      // la lista de la pantalla, que es la primera.
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(find.text('Firebase: no configurado (modo local)'), findsOneWidget);
  });

  testWidgets('el botón de tema recorre claro → oscuro → sistema', (
    tester,
  ) async {
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: signedInAuthRepository(),
      ),
    );
    await tester.pumpAndSettle();

    MaterialApp app() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app().themeMode, ThemeMode.system);

    await tester.tap(find.byTooltip('Tema del sistema · cambiar a claro'));
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.light);

    await tester.tap(find.byTooltip('Tema claro · cambiar a oscuro'));
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.dark);

    await tester.tap(find.byTooltip('Tema oscuro · cambiar a sistema'));
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.system);
  });
}
