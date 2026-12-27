// Reto 2 (Sesión 9): benchmark de DashboardCalculator.build.
//
// Mide el cálculo del panel con 1 000 y 10 000 movimientos y lo compara con
// hacerlo en otro isolate (lo que haría `compute`). Así la decisión de usar o
// no `compute` se basa en números.
//
// Uso (JIT, rápido de lanzar):
//   dart run tool/benchmark_dashboard.dart
//
// Más cerca de una app en release (AOT):
//   dart compile exe tool/benchmark_dashboard.dart -o build/benchmark_dashboard.exe
//   build/benchmark_dashboard.exe
//
// El cálculo es Dart puro (no importa Flutter), por eso corre con `dart`.
import 'dart:io';
import 'dart:isolate';

import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

import 'benchmark_data.dart';

/// Presupuesto de un cuadro a 60 Hz.
const double frameBudgetMs = 16.7;

double _ms(Duration d) => d.inMicroseconds / 1000;

/// Mediana y percentil 95 de una lista de tiempos (ms).
(double, double) _stats(List<double> samples) {
  final sorted = [...samples]..sort();
  double at(double q) => sorted[((sorted.length - 1) * q).round()];
  return (at(0.5), at(0.95));
}

DashboardData _buildAll(WalletSummary summary) =>
    DashboardCalculator.build(summary);

DashboardData _buildExpenses(WalletSummary summary) =>
    DashboardCalculator.build(summary, type: MovementType.expense);

/// Función aparte para que el closure que viaja al isolate solo capture el
/// resumen.
Future<DashboardData> _buildInIsolate(WalletSummary summary) =>
    Isolate.run(() => _buildAll(summary));

Future<void> main() async {
  stdout.writeln('Benchmark de DashboardCalculator.build');
  stdout.writeln(
    'Dart ${Platform.version.split(' ').first} · '
    '${Platform.operatingSystem} · ${Platform.numberOfProcessors} núcleos',
  );
  stdout.writeln();
  stdout.writeln(
    '| Movimientos | Caso | Mediana (ms) | p95 (ms) | % del cuadro (mediana) |',
  );
  stdout.writeln('|---|---|---|---|---|');

  for (final count in [1000, 10000]) {
    final summary = benchmarkSummary(count);

    // Calentamiento: el JIT optimiza después de varias ejecuciones.
    for (var i = 0; i < 30; i++) {
      _buildAll(summary);
    }

    for (final (label, build) in [
      ('Todos, en el mismo hilo', _buildAll),
      ('Solo egresos, en el mismo hilo', _buildExpenses),
    ]) {
      final samples = <double>[];
      for (var i = 0; i < 50; i++) {
        final watch = Stopwatch()..start();
        final data = build(summary);
        watch.stop();
        if (data.movementCount == 0) throw StateError('sin datos');
        samples.add(_ms(watch.elapsed));
      }
      final (median, p95) = _stats(samples);
      stdout.writeln(
        '| $count | $label | ${median.toStringAsFixed(3)} | '
        '${p95.toStringAsFixed(3)} | '
        '${(median / frameBudgetMs * 100).toStringAsFixed(1)} % |',
      );
    }

    // `compute` = Isolate.run: incluye crear el isolate y copiar los
    // movimientos de ida y el resultado de vuelta.
    final isolateSamples = <double>[];
    for (var i = 0; i < 15; i++) {
      final watch = Stopwatch()..start();
      final data = await _buildInIsolate(summary);
      watch.stop();
      if (data.movementCount != count) throw StateError('resultado distinto');
      isolateSamples.add(_ms(watch.elapsed));
    }
    final (median, p95) = _stats(isolateSamples);
    stdout.writeln(
      '| $count | Todos, con Isolate.run (como compute) | '
      '${median.toStringAsFixed(3)} | ${p95.toStringAsFixed(3)} | '
      '${(median / frameBudgetMs * 100).toStringAsFixed(1)} % |',
    );
  }

  stdout.writeln();
  stdout.writeln(
    'Regla de decisión: compute solo aporta si el cálculo en el mismo hilo '
    'supera una fracción importante del cuadro (por ejemplo, más de 8 ms) y '
    'además es más lento que crear el isolate y copiar los datos.',
  );
}
