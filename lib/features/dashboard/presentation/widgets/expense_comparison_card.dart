import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/expense_comparison.dart';

/// Reto 2 (Sesión 8): egresos del último mes frente al anterior, con flecha y
/// porcentaje.
///
/// Gastar más es una alerta (flecha hacia arriba, color de error); gastar
/// menos es una mejora (flecha hacia abajo, color primario). Si el mes
/// anterior no tuvo egresos, no se inventa un porcentaje: se explica.
class ExpenseComparisonCard extends StatelessWidget {
  const ExpenseComparisonCard({super.key, required this.comparison});

  final ExpenseComparison comparison;

  /// «+12.5 %», «-8.0 %» o «0.0 %».
  static String formatPercent(double percent) {
    final sign = percent > 0 ? '+' : '';
    return '$sign${percent.toStringAsFixed(1)} %';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = comparison.changePercent;

    var icon = Icons.horizontal_rule_rounded;
    var color = scheme.outline;
    if (percent != null && percent > 0) {
      icon = Icons.arrow_upward_rounded;
      color = scheme.error;
    } else if (percent != null && percent < 0) {
      icon = Icons.arrow_downward_rounded;
      color = scheme.primary;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Egresos de ${comparison.currentLabel}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    MoneyFormat.soles(comparison.currentExpenses),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (percent == null)
                    Text(
                      comparison.currentExpenses == 0
                          ? 'Sin egresos en ${comparison.currentLabel} ni en '
                                '${comparison.previousLabel}.'
                          : 'Sin egresos en ${comparison.previousLabel}: no '
                                'hay base para calcular el porcentaje.',
                      key: const Key('comparison_no_base'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Text(
                      '${formatPercent(percent)} frente a '
                      '${comparison.previousLabel} '
                      '(${MoneyFormat.soles(comparison.previousExpenses)})',
                      key: const Key('comparison_percent'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
