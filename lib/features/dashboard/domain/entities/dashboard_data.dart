import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/balance_point.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/expense_comparison.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Sesión 8: total agregado por categoría para el gráfico circular.
class CategoryTotal extends Equatable {
  const CategoryTotal({
    required this.category,
    required this.total,
    required this.count,
  });

  final String category;
  final double total;
  final int count;

  @override
  List<Object?> get props => [category, total, count];
}

/// Sesión 8: ingresos y egresos de un mes para el gráfico de barras.
class MonthlyTotal extends Equatable {
  const MonthlyTotal({
    required this.year,
    required this.month,
    required this.income,
    required this.expenses,
  });

  final int year;
  final int month;
  final double income;
  final double expenses;

  /// Etiqueta abreviada del eje X: «nov 26».
  String get label {
    const names = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'set',
      'oct',
      'nov',
      'dic',
    ];
    return '${names[month - 1]} ${year.toString().substring(2)}';
  }

  @override
  List<Object?> get props => [year, month, income, expenses];
}

/// Sesión 8: resultado del panel. Indicadores y series ya agregados: los
/// widgets solo pintan estos valores, no suman ni ordenan.
class DashboardData extends Equatable {
  const DashboardData({
    required this.income,
    required this.expenses,
    required this.balance,
    required this.byCategory,
    required this.byMonth,
    required this.movementCount,
    this.dailyBalance = const [],
    this.expenseComparison,
  });

  final double income;
  final double expenses;
  final double balance;
  final List<CategoryTotal> byCategory;
  final List<MonthlyTotal> byMonth;
  final int movementCount;

  /// Reto 1: saldo acumulado por día del conjunto filtrado.
  final List<BalancePoint> dailyBalance;

  /// Reto 2: egresos del último mes frente al anterior; `null` sin meses.
  final ExpenseComparison? expenseComparison;

  bool get isEmpty => movementCount == 0;

  /// Lectura (4.2): el gráfico circular no debe pasar de 6 o 7 colores. Si
  /// hay más categorías, las más pequeñas se agrupan en «Otras». La leyenda
  /// y la exportación siguen usando [byCategory] completo.
  List<CategoryTotal> topCategories({int maxSlices = 6}) {
    if (byCategory.length <= maxSlices) return byCategory;
    final top = byCategory.take(maxSlices - 1).toList();
    final rest = byCategory.skip(maxSlices - 1);
    return [
      ...top,
      CategoryTotal(
        category: 'Otras',
        total: rest.fold<double>(0, (sum, item) => sum + item.total),
        count: rest.fold<int>(0, (sum, item) => sum + item.count),
      ),
    ];
  }

  @override
  List<Object?> get props => [
    income,
    expenses,
    balance,
    byCategory,
    byMonth,
    movementCount,
    dailyBalance,
    expenseComparison,
  ];
}

/// Sesión 8: filtros del panel, tipo de movimiento y rango de fechas.
class DashboardFilter extends Equatable {
  const DashboardFilter({this.type, this.from, this.to});

  final MovementType? type;
  final DateTime? from;
  final DateTime? to;

  DashboardFilter copyWith({
    MovementType? type,
    DateTime? from,
    DateTime? to,
    bool clearType = false,
    bool clearRange = false,
  }) {
    return DashboardFilter(
      type: clearType ? null : (type ?? this.type),
      from: clearRange ? null : (from ?? this.from),
      to: clearRange ? null : (to ?? this.to),
    );
  }

  @override
  List<Object?> get props => [type, from, to];
}

/// Sesión 8: calcula el panel en el dominio, sin widgets, Firestore ni
/// fl_chart. Filtra primero y agrega después, para que los indicadores y las
/// gráficas cuenten exactamente los mismos movimientos.
abstract final class DashboardCalculator {
  static DashboardData build(
    WalletSummary summary, {
    MovementType? type,
    DateTime? from,
    DateTime? to,
  }) {
    final filtered = summary.movements.where((movement) {
      if (type != null && movement.type != type) return false;
      if (from != null && movement.date.isBefore(from)) return false;
      if (to != null && movement.date.isAfter(to)) return false;
      return true;
    }).toList();

    var income = 0.0;
    var expenses = 0.0;
    final categoryMap = <String, double>{};
    final categoryCount = <String, int>{};
    // Sesión 9 (benchmark): clave entera aaaamm en lugar de un texto
    // interpolado por movimiento.
    final monthIncome = <int, double>{};
    final monthExpenses = <int, double>{};
    final monthKeys = <int, (int, int)>{};

    for (final movement in filtered) {
      if (movement.isIncome) {
        income += movement.amount;
      } else {
        expenses += movement.amount;
      }
      categoryMap.update(
        movement.category,
        (value) => value + movement.amount,
        ifAbsent: () => movement.amount,
      );
      categoryCount.update(
        movement.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      final key = movement.date.year * 100 + movement.date.month;
      monthKeys[key] = (movement.date.year, movement.date.month);
      if (movement.isIncome) {
        monthIncome.update(
          key,
          (value) => value + movement.amount,
          ifAbsent: () => movement.amount,
        );
      } else {
        monthExpenses.update(
          key,
          (value) => value + movement.amount,
          ifAbsent: () => movement.amount,
        );
      }
    }

    final byCategory =
        categoryMap.entries
            .map(
              (entry) => CategoryTotal(
                category: entry.key,
                total: entry.value,
                count: categoryCount[entry.key] ?? 0,
              ),
            )
            .toList()
          ..sort((a, b) => b.total.compareTo(a.total));

    final byMonth =
        monthKeys.entries
            .map(
              (entry) => MonthlyTotal(
                year: entry.value.$1,
                month: entry.value.$2,
                income: monthIncome[entry.key] ?? 0,
                expenses: monthExpenses[entry.key] ?? 0,
              ),
            )
            .toList()
          ..sort((a, b) {
            final yearCompare = a.year.compareTo(b.year);
            return yearCompare != 0 ? yearCompare : a.month.compareTo(b.month);
          });

    return DashboardData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      byCategory: byCategory,
      byMonth: byMonth,
      movementCount: filtered.length,
      // Reto 1: la serie usa los mismos movimientos filtrados.
      dailyBalance: BalanceSeries.build(filtered),
      // Reto 2: se deriva de la serie mensual ya ordenada.
      expenseComparison: ExpenseComparison.fromMonths(byMonth),
    );
  }
}
