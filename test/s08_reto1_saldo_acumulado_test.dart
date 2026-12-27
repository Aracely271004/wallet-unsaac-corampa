import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/balance_point.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/balance_line_chart.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

Movement _movement(String id, double amount, MovementType type, DateTime date) {
  return Movement(
    id: id,
    title: 'Movimiento $id',
    category: 'General',
    amount: amount,
    type: type,
    date: date,
  );
}

final List<Movement> _movements = [
  // Desordenados a propósito: la serie debe ordenarlos por día.
  _movement('3', 200, MovementType.expense, DateTime(2026, 11, 4, 18)),
  _movement('1', 1200, MovementType.income, DateTime(2026, 11, 2, 9)),
  _movement('2', 50, MovementType.expense, DateTime(2026, 11, 2, 20)),
  _movement('4', 300, MovementType.expense, DateTime(2026, 12, 1)),
];

void main() {
  group('Reto 1 · BalanceSeries', () {
    test('acumula el saldo por día, en orden y uniendo el mismo día', () {
      final points = BalanceSeries.build(_movements);

      expect(points, [
        BalancePoint(date: DateTime(2026, 11, 2), balance: 1150),
        BalancePoint(date: DateTime(2026, 11, 4), balance: 950),
        BalancePoint(date: DateTime(2026, 12, 1), balance: 650),
      ]);
    });

    test('sin movimientos la serie está vacía', () {
      expect(BalanceSeries.build(const []), isEmpty);
    });

    test('la calculadora usa los movimientos ya filtrados', () {
      final data = DashboardCalculator.build(
        WalletSummary(movements: _movements),
        type: MovementType.expense,
      );

      // Solo egresos: el saldo acumulado baja desde cero.
      expect(data.dailyBalance.map((point) => point.balance), [
        -50,
        -250,
        -550,
      ]);
    });
  });

  group('Reto 1 · BalanceLineChart', () {
    testWidgets('muestra el cierre del período', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BalanceLineChart(
              points: BalanceSeries.build(_movements),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Saldo acumulado por día'), findsOneWidget);
      expect(find.text('Cierre: S/ 650.00 al 01/12/2026.'), findsOneWidget);
    });

    testWidgets('sin datos muestra el estado vacío', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: BalanceLineChart(points: [])),
        ),
      );

      expect(find.text(BalanceLineChart.emptyMessage), findsOneWidget);
    });
  });
}
