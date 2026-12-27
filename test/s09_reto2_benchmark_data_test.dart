import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

import '../tool/benchmark_data.dart';

/// Reto 2 (Sesión 9): los datos del benchmark son deterministas y el cálculo
/// sigue siendo correcto con 10 000 movimientos. Los tiempos no se prueban
/// aquí (dependen de la máquina); se miden con tool/benchmark_dashboard.dart.
void main() {
  test('el generador es determinista y produce la cantidad pedida', () {
    final first = benchmarkSummary(1000);
    final second = benchmarkSummary(1000);

    expect(first.movements, hasLength(1000));
    expect(first, second);
  });

  test('con 10 000 movimientos el panel cuenta y agrega todo', () {
    final summary = benchmarkSummary(10000);
    final total = summary.movements.fold<double>(
      0,
      (sum, movement) => sum + movement.amount,
    );

    final data = DashboardCalculator.build(summary);

    expect(data.movementCount, 10000);
    expect(data.income + data.expenses, closeTo(total, 0.01));
    expect(data.byCategory, hasLength(benchmarkCategories.length));
    expect(data.byMonth, hasLength(12));
    expect(data.dailyBalance.last.balance, closeTo(data.balance, 0.01));
  });
}
