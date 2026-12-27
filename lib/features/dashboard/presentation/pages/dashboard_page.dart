import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/dashboard_csv.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/balance_line_chart.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/expense_comparison_card.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
/// Ingresos con el mismo verde que la lista de la billetera (MovementTile);
/// egresos con `colorScheme.error`. En el tema granate, `primary` y `error`
/// son casi iguales y las barras no se distinguían.
Color _incomeColor(ThemeData theme) => theme.brightness == Brightness.dark
    ? const Color(0xFF81C784)
    : const Color(0xFF2E7D32);
/// Sesión 8: panel con indicadores, gráfico circular por categoría y barras
/// por mes.
///
/// Escucha el mismo `MovementsBloc` de la billetera: no crea una segunda
/// fuente de datos ni guarda una copia de los movimientos. Los filtros viven
/// en el estado de esta pantalla y se aplican en `DashboardCalculator`.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardFilter _filter = const DashboardFilter();

  // Paso 12: memoria del último cálculo. Solo se recalcula si cambia el
  // resumen (otro objeto) o el filtro.
  WalletSummary? _memoSummary;
  DashboardFilter? _memoFilter;
  DashboardData? _memoData;

  DashboardData _dataFor(WalletSummary summary) {
    final cached = _memoData;
    if (cached != null &&
        identical(summary, _memoSummary) &&
        _filter == _memoFilter) {
      return cached;
    }
    final data = DashboardCalculator.build(
      summary,
      type: _filter.type,
      from: _filter.from,
      to: _filter.to,
    );
    _memoSummary = summary;
    _memoFilter = _filter;
    _memoData = data;
    return data;
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _filter.from != null && _filter.to != null
          ? DateTimeRange(start: _filter.from!, end: _filter.to!)
          : DateTimeRange(start: DateTime(now.year, now.month), end: now),
    );
    if (range == null || !mounted) return;
    setState(() {
      // `to` llega a las 23:59 para incluir los movimientos del último día.
      _filter = _filter.copyWith(
        from: DateTime(range.start.year, range.start.month, range.start.day),
        to: DateTime(range.end.year, range.end.month, range.end.day, 23, 59),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Panel',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocBuilder<MovementsBloc, MovementsState>(
        // Paso 12: la búsqueda de la billetera, «Guardando…» o un mensaje
        // emiten estados nuevos con el mismo resumen; el panel no se
        // reconstruye por ellos.
        buildWhen: (previous, current) {
          if (previous is MovementsReady && current is MovementsReady) {
            return !identical(previous.summary, current.summary);
          }
          return previous.runtimeType != current.runtimeType;
        },
        builder: (context, state) {
          return switch (state) {
            MovementsInitial() || MovementsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            MovementsFailure(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 56,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const Key('dashboard_retry'),
                      onPressed: () => context.read<MovementsBloc>().add(
                        const MovementsStarted(),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
            MovementsReady(:final summary) => _DashboardView(
              data: _dataFor(summary),
              filter: _filter,
              onFilterChanged: (filter) => setState(() => _filter = filter),
              onPickRange: _pickRange,
            ),
          };
        },
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({
    required this.data,
    required this.filter,
    required this.onFilterChanged,
    required this.onPickRange,
  });

  final DashboardData data;
  final DashboardFilter filter;
  final ValueChanged<DashboardFilter> onFilterChanged;
  final VoidCallback onPickRange;

  Future<void> _copyCsv(BuildContext context) => _copyCsvOf(context, data);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          'Resumen financiero',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Indicadores y gráficas calculados en el dominio.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              key: const Key('dashboard_filter_all'),
              label: const Text('Todos'),
              selected: filter.type == null,
              onSelected: (_) =>
                  onFilterChanged(filter.copyWith(clearType: true)),
            ),
            ChoiceChip(
              key: const Key('dashboard_filter_income'),
              label: const Text('Ingresos'),
              selected: filter.type == MovementType.income,
              onSelected: (_) =>
                  onFilterChanged(filter.copyWith(type: MovementType.income)),
            ),
            ChoiceChip(
              key: const Key('dashboard_filter_expense'),
              label: const Text('Egresos'),
              selected: filter.type == MovementType.expense,
              onSelected: (_) =>
                  onFilterChanged(filter.copyWith(type: MovementType.expense)),
            ),
            OutlinedButton.icon(
              key: const Key('dashboard_date_range'),
              onPressed: onPickRange,
              icon: const Icon(Icons.date_range_outlined, size: 18),
              label: Text(
                filter.from == null || filter.to == null
                    ? 'Todo el período'
                    : '${formatShortDate(filter.from!)} – '
                          '${formatShortDate(filter.to!)}',
              ),
            ),
            if (filter.from != null)
              TextButton(
                key: const Key('dashboard_clear_range'),
                onPressed: () =>
                    onFilterChanged(filter.copyWith(clearRange: true)),
                child: const Text('Quitar fechas'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${data.movementCount} '
          '${data.movementCount == 1 ? 'movimiento' : 'movimientos'} '
          'en el período seleccionado',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _SummaryTile(
                label: 'Ingresos',
                value: MoneyFormat.soles(data.income),
                color: _incomeColor(theme),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryTile(
                label: 'Egresos',
                value: MoneyFormat.soles(data.expenses),
                color: scheme.error,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryTile(
                label: 'Saldo',
                value: MoneyFormat.soles(data.balance),
                color: data.balance >= 0 ? _incomeColor(theme) : scheme.error,
              ),
            ),
          ],
        ),
        // Reto 2: variación de egresos frente al mes anterior.
        // Con el filtro «Ingresos» no hay egresos que comparar.
        if (data.expenseComparison case final comparison?
            when filter.type != MovementType.income) ...[
          const SizedBox(height: 8),
          ExpenseComparisonCard(comparison: comparison),
        ],
        const SizedBox(height: 16),
        // Paso 12: cada gráfica repinta por separado de la lista.
        RepaintBoundary(child: _CategoryChart(data: data)),
        // Reto 3: copia el resumen por categoría como CSV.
        if (!data.isEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const Key('dashboard_export_csv'),
              onPressed: () => _copyCsv(context),
              icon: const Icon(Icons.content_copy_rounded, size: 18),
              label: const Text('Copiar CSV'),
            ),
          ),
        const SizedBox(height: 16),
        RepaintBoundary(child: _MonthlyChart(data: data)),
        const SizedBox(height: 16),
        // Reto 1: saldo acumulado por día.
        RepaintBoundary(child: BalanceLineChart(points: data.dailyBalance)),
      ],
    );
  }
}

/// Reto 3: el CSV se copia al portapapeles; no se escribe ningún archivo ni
/// se agrega una dependencia nueva.
Future<void> _copyCsvOf(BuildContext context, DashboardData data) async {
  await Clipboard.setData(ClipboardData(text: DashboardCsv.categories(data)));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          'Resumen copiado como CSV (${data.byCategory.length} '
          '${data.byCategory.length == 1 ? 'categoría' : 'categorías'}).',
        ),
      ),
    );
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChart extends StatelessWidget {
  const _CategoryChart({required this.data});

  final DashboardData data;

  static const _palette = [
    Color(0xFF7A1F2B),
    Color(0xFFB25B3C),
    Color(0xFF2E7D6B),
    Color(0xFF315C8C),
    Color(0xFF8A6A1F),
    Color(0xFF6B4C7A),
    Color(0xFF4F6B2E),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Seis sectores como máximo; el resto se agrupa en «Otras».
    final slices = data.topCategories();
    final total = slices.fold<double>(0, (sum, item) => sum + item.total);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Distribución por categoría',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Participación de cada categoría en el período.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (slices.isEmpty)
              const _EmptyChart(message: 'No hay datos para estos filtros.')
            else
              Row(
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 34,
                        sections: [
                          for (var i = 0; i < slices.length; i++)
                            PieChartSectionData(
                              value: slices[i].total,
                              color: _palette[i % _palette.length],
                              radius: 40,
                              // Lectura (4.2): sin etiqueta en sectores
                              // menores al 8 % para evitar solapamientos.
                              showTitle: slices[i].total / total >= 0.08,
                              title:
                                  '${(slices[i].total / total * 100).round()}%',
                              titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < slices.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _palette[i % _palette.length],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    slices[i].category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Text(
                                  MoneyFormat.soles(slices[i].total),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxValue = data.byMonth.fold<double>(0, (max, item) {
      final current = item.income > item.expenses ? item.income : item.expenses;
      return current > max ? current : max;
    });
    // El eje Y empieza en cero y deja un 25 % de margen arriba.
    final maxY = maxValue <= 0 ? 10.0 : maxValue * 1.25;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ingresos y egresos por mes',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _LegendDot(color: _incomeColor(theme), label: 'Ingresos'),
                const SizedBox(width: 14),
                _LegendDot(color: scheme.error, label: 'Egresos'),
              ],
            ),
            const SizedBox(height: 12),
            if (data.byMonth.isEmpty)
              const _EmptyChart(message: 'No hay datos para estos filtros.')
            else
              SizedBox(
                height: 190,
                child: BarChart(
                  BarChartData(
                    maxY: maxY,
                    alignment: BarChartAlignment.spaceAround,
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: maxY / 4,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          getTitlesWidget: (value, meta) => Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              value.toStringAsFixed(0),
                              style: TextStyle(
                                fontSize: 9,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= data.byMonth.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                data.byMonth[index].label,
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
                    barGroups: [
                      for (var i = 0; i < data.byMonth.length; i++)
                        BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: data.byMonth[i].income,
                              color: _incomeColor(theme),
                              width: 10,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            BarChartRodData(
                              toY: data.byMonth[i].expenses,
                              color: scheme.error,
                              width: 10,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

/// Estado vacío de una gráfica: un filtro sin datos no es un error.
class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(Icons.insights_outlined, size: 36, color: scheme.outline),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
