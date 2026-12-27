import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/balance_point.dart';

/// Reto 1 (Sesión 8): gráfica de líneas del saldo acumulado por día.
///
/// Recibe la serie ya calculada en el dominio. El eje X es el tiempo real
/// (días desde el primer movimiento), no el índice del punto, para que dos
/// días seguidos y dos días con una semana de diferencia no se vean igual.
/// El eje Y siempre incluye el cero.
class BalanceLineChart extends StatelessWidget {
  const BalanceLineChart({super.key, required this.points});

  final List<BalancePoint> points;

  static const String emptyMessage = 'Sin movimientos para trazar el saldo.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Saldo acumulado por día',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              points.isEmpty
                  ? 'Evolución del saldo en el período.'
                  : 'Cierre: ${MoneyFormat.soles(points.last.balance)} al '
                        '${formatShortDate(points.last.date)}.',
              key: const Key('balance_line_last'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (points.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Icon(
                      Icons.show_chart_rounded,
                      size: 36,
                      color: scheme.outline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      emptyMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              )
            else
              SizedBox(height: 180, child: _chart(scheme)),
          ],
        ),
      ),
    );
  }

  Widget _chart(ColorScheme scheme) {
    final first = points.first.date;
    double xOf(DateTime date) => date.difference(first).inHours / 24;

    final spots = [
      for (final point in points) FlSpot(xOf(point.date), point.balance),
    ];
    final maxX = math.max(1.0, spots.last.x);
    final values = points.map((point) => point.balance);
    final lowest = math.min(0.0, values.reduce(math.min));
    final highest = math.max(0.0, values.reduce(math.max));
    final span = highest - lowest;
    final margin = span == 0 ? 10.0 : span * 0.15;
    final minY = lowest < 0 ? lowest - margin : 0.0;
    final maxY = highest + margin;
    final color = points.last.balance >= 0 ? scheme.primary : scheme.error;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) / 4,
          getDrawingHorizontalLine: (value) => FlLine(
            // La línea del cero se marca más fuerte.
            color: value == 0 ? scheme.outline : scheme.outlineVariant,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 46,
                            getTitlesWidget: (value, meta) {
                // Los extremos con margen (431, 460…) se encimaban con la
                // etiqueta vecina: solo se muestran los múltiplos del
                // intervalo.
                final remainder = (value % meta.appliedInterval).abs();
                final isStep =
                    remainder < 0.01 ||
                    (meta.appliedInterval - remainder) < 0.01;
                if (!isStep) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    value.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 9,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              // Solo el primer y el último día: el resto se lee en la línea.
              interval: maxX,
              getTitlesWidget: (value, meta) {
                final date = first.add(Duration(hours: (value * 24).round()));
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${date.day.toString().padLeft(2, '0')}/'
                    '${date.month.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 9,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: color,
            barWidth: 2.5,
            dotData: FlDotData(show: spots.length <= 31),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}
