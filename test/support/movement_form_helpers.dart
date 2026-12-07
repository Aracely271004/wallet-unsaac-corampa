import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sesión 6: abre «Nueva transacción», completa el formulario y guarda.
Future<void> addMovementWithForm(
  WidgetTester tester, {
  String title = 'Almuerzo',
  String category = 'Alimentación',
  String amount = '12.50',
}) async {
  await tester.tap(find.byKey(const Key('add_movement')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('movement_title')), title);
  await tester.enterText(find.byKey(const Key('movement_category')), category);
  await tester.enterText(find.byKey(const Key('movement_amount')), amount);
  await tester.ensureVisible(find.byKey(const Key('movement_save')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('movement_save')));
  await tester.pumpAndSettle();
}

/// Sesión 6: pulsa el tacho de una fila y confirma en el diálogo.
Future<void> deleteMovementConfirmed(WidgetTester tester, Finder delete) async {
  await tester.ensureVisible(delete);
  await tester.pumpAndSettle();
  await tester.tap(delete);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('delete_confirm')));
  await tester.pumpAndSettle();
}
