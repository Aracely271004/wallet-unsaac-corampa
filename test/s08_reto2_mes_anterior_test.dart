import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/expense_comparison.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/expense_comparison_card.dart';

MonthlyTotal _month(int year, int month, double expenses) =>
    MonthlyTotal(year: year, month: month, income: 0, expenses: expenses);

Future<void> _pumpCard(WidgetTester tester, ExpenseComparison comparison) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: ExpenseComparisonCard(comparison: comparison)),
    ),
  );
}

void main() {
  group('Reto 2 · ExpenseComparison', () {
    test('calcula el aumento frente al mes anterior', () {
      final comparison = ExpenseComparison.fromMonths([
        _month(2026, 11, 400),
        _month(2026, 12, 500),
      ])!;

      expect(comparison.currentLabel, 'dic 26');
      expect(comparison.previousLabel, 'nov 26');
      expect(comparison.changePercent, closeTo(25, 1e-9));
    });

    test('calcula la disminución', () {
      final comparison = ExpenseComparison.fromMonths([
        _month(2026, 11, 400),
        _month(2026, 12, 300),
      ])!;

      expect(comparison.changePercent, closeTo(-25, 1e-9));
    });

    test('sin egresos el mes anterior no divide entre cero', () {
      // Octubre no aparece en la serie: sus egresos cuentan como 0.
      final comparison = ExpenseComparison.fromMonths([
        _month(2026, 11, 495.4),
      ])!;

      expect(comparison.previousLabel, 'oct 26');
      expect(comparison.previousExpenses, 0);
      expect(comparison.changePercent, isNull);
    });

    test('enero se compara con diciembre del año anterior', () {
      final comparison = ExpenseComparison.fromMonths([
        _month(2026, 12, 200),
        _month(2027, 1, 100),
      ])!;

      expect(comparison.previousLabel, 'dic 26');
      expect(comparison.changePercent, closeTo(-50, 1e-9));
    });

    test('sin meses no hay comparación', () {
      expect(ExpenseComparison.fromMonths(const []), isNull);
    });
  });

  group('Reto 2 · ExpenseComparisonCard', () {
    testWidgets('muestra la flecha hacia arriba y el porcentaje', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        ExpenseComparison.fromMonths([
          _month(2026, 11, 400),
          _month(2026, 12, 500),
        ])!,
      );

      expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
      expect(
        find.text('+25.0 % frente a nov 26 (S/ 400.00)'),
        findsOneWidget,
      );
    });

    testWidgets('sin base explica por qué no hay porcentaje', (tester) async {
      await _pumpCard(
        tester,
        ExpenseComparison.fromMonths([_month(2026, 11, 495.4)])!,
      );

      expect(find.byKey(const Key('comparison_no_base')), findsOneWidget);
      expect(find.byKey(const Key('comparison_percent')), findsNothing);
    });
  });
}
