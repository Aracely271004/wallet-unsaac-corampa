import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Reto 2 (Sesión 8): egresos del último mes del período frente al mes
/// calendario anterior.
class ExpenseComparison extends Equatable {
  const ExpenseComparison({
    required this.currentLabel,
    required this.previousLabel,
    required this.currentExpenses,
    required this.previousExpenses,
  });

  final String currentLabel;
  final String previousLabel;
  final double currentExpenses;
  final double previousExpenses;

  /// Variación porcentual. Es `null` si el mes anterior no tuvo egresos:
  /// dividir entre cero no da un porcentaje con sentido.
  double? get changePercent {
    if (previousExpenses == 0) return null;
    return (currentExpenses - previousExpenses) / previousExpenses * 100;
  }

  /// Compara el último mes de la serie con el mes calendario anterior,
  /// aunque ese mes no tenga movimientos (entonces sus egresos son 0).
  /// Devuelve `null` si no hay meses.
  static ExpenseComparison? fromMonths(List<MonthlyTotal> byMonth) {
    if (byMonth.isEmpty) return null;
    final current = byMonth.last;
    final previousYear = current.month == 1 ? current.year - 1 : current.year;
    final previousMonth = current.month == 1 ? 12 : current.month - 1;

    var previousExpenses = 0.0;
    for (final month in byMonth) {
      if (month.year == previousYear && month.month == previousMonth) {
        previousExpenses = month.expenses;
      }
    }

    final previousLabel = MonthlyTotal(
      year: previousYear,
      month: previousMonth,
      income: 0,
      expenses: 0,
    ).label;

    return ExpenseComparison(
      currentLabel: current.label,
      previousLabel: previousLabel,
      currentExpenses: current.expenses,
      previousExpenses: previousExpenses,
    );
  }

  @override
  List<Object?> get props => [
    currentLabel,
    previousLabel,
    currentExpenses,
    previousExpenses,
  ];
}
