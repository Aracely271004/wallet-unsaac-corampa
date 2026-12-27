import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Sesión 9: casos límite del panel que las pruebas de la Sesión 8 no
/// cubrían.
void main() {
  test('un filtro sin coincidencias devuelve un panel vacío', () {
    // Solo hay ingresos: el filtro «Egresos» no encuentra nada.
    final summary = WalletSummary(
      movements: [
        Movement(
          id: 'tx-1',
          title: 'Beca',
          category: 'Beca',
          amount: 450,
          type: MovementType.income,
          date: DateTime(2026, 11, 3),
        ),
      ],
    );

    final data = DashboardCalculator.build(
      summary,
      type: MovementType.expense,
    );

    expect(data.isEmpty, isTrue);
    expect(data.balance, 0);
    expect(data.byMonth, isEmpty);
    expect(data.dailyBalance, isEmpty);
    expect(data.expenseComparison, isNull);
  });

  test('un saldo negativo se conserva con signo', () {
    final summary = WalletSummary(
      movements: [
        Movement(
          id: 'tx-1',
          title: 'Propina',
          category: 'Ingreso extra',
          amount: 50,
          type: MovementType.income,
          date: DateTime(2026, 11, 3),
        ),
        Movement(
          id: 'tx-2',
          title: 'Matrícula',
          category: 'Educación',
          amount: 350,
          type: MovementType.expense,
          date: DateTime(2026, 11, 4),
        ),
      ],
    );

    final data = DashboardCalculator.build(summary);

    expect(data.balance, -300);
    expect(data.dailyBalance.last.balance, -300);
  });
}
