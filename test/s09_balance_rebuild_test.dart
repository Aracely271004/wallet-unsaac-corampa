import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';

import 'helpers/fake_auth_repository.dart';

/// Sesión 9 · Hallazgo de DevTools (Rebuild Stats).
///
/// Si el padre reconstruye la tarjeta, Flutter recibe una instancia nueva de
/// `BalanceCard`. Si la omite, la instancia es la misma: `identical` lo
/// comprueba sin depender de DevTools.
Future<void> _pumpWallet(WidgetTester tester) async {
  // Pantalla alta: la tarjeta de saldo y el buscador caben sin desplazar.
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: signedInAuthRepository(),
      walletRepository: InMemoryWalletRepository(latency: Duration.zero),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('buscar no reconstruye la tarjeta de saldo', (tester) async {
    await _pumpWallet(tester);
    final before = tester.widget<BalanceCard>(find.byType(BalanceCard));

    final search = find.byKey(const Key('movement_search'));
    for (final text in ['a', 'al', 'alm', 'al', 'a', '']) {
      await tester.enterText(search, text);
      await tester.pumpAndSettle();
    }

    final after = tester.widget<BalanceCard>(find.byType(BalanceCard));
    expect(identical(before, after), isTrue);
    expect(find.text('S/ 1,274.60'), findsOneWidget);
  });

  testWidgets('ocultar el saldo sí reconstruye la tarjeta', (tester) async {
    await _pumpWallet(tester);
    final before = tester.widget<BalanceCard>(find.byType(BalanceCard));

    await tester.tap(find.byTooltip('Ocultar saldo'));
    await tester.pumpAndSettle();

    final after = tester.widget<BalanceCard>(find.byType(BalanceCard));
    expect(identical(before, after), isFalse);
    expect(after.hideBalance, isTrue);
    expect(find.text('S/ 1,274.60'), findsNothing);
  });
}
