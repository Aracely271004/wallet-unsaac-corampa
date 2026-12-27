// Sesión 9, paso 8: resume coverage/lcov.info sin instalar lcov.
//
// Uso (después de `flutter test --coverage`):
//   dart run tool/coverage_summary.dart
//   dart run tool/coverage_summary.dart coverage/lcov.info
//
// Imprime el total de líneas cubiertas, el desglose por capa y los diez
// archivos con menor cobertura, en formato de tabla Markdown para copiarlo en
// docs/cobertura.md.
import 'dart:io';

class _FileCoverage {
  _FileCoverage(this.path);

  final String path;
  int found = 0;
  int hit = 0;

  double get percent => found == 0 ? 100 : hit * 100 / found;
}

String _layerOf(String path) {
  final normalized = path.replaceAll(r'\', '/');
  if (normalized.contains('/domain/')) return 'Dominio';
  if (normalized.contains('/data/')) return 'Datos';
  if (normalized.contains('/presentation/')) return 'Presentación';
  if (normalized.contains('lib/core/')) return 'Núcleo (core)';
  return 'Otros';
}

String _pct(int hit, int found) =>
    found == 0 ? '—' : '${(hit * 100 / found).toStringAsFixed(1)} %';

void main(List<String> args) {
  final file = File(args.isEmpty ? 'coverage/lcov.info' : args.first);
  if (!file.existsSync()) {
    stderr.writeln(
      'No existe ${file.path}. Ejecuta primero: flutter test --coverage',
    );
    exit(1);
  }

  final files = <_FileCoverage>[];
  _FileCoverage? current;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = _FileCoverage(line.substring(3));
      files.add(current);
    } else if (line.startsWith('LF:') && current != null) {
      current.found = int.parse(line.substring(3));
    } else if (line.startsWith('LH:') && current != null) {
      current.hit = int.parse(line.substring(3));
    }
  }

  final totalFound = files.fold<int>(0, (sum, f) => sum + f.found);
  final totalHit = files.fold<int>(0, (sum, f) => sum + f.hit);

  stdout.writeln('## Resumen');
  stdout.writeln();
  stdout.writeln(
    'Total: $totalHit / $totalFound líneas = ${_pct(totalHit, totalFound)} '
    '(${files.length} archivos)',
  );
  stdout.writeln();

  final byLayer = <String, List<int>>{};
  for (final f in files) {
    final layer = byLayer.putIfAbsent(_layerOf(f.path), () => [0, 0]);
    layer[0] += f.hit;
    layer[1] += f.found;
  }
  stdout.writeln('| Capa | Líneas cubiertas | Cobertura |');
  stdout.writeln('|---|---|---|');
  for (final entry in byLayer.entries) {
    stdout.writeln(
      '| ${entry.key} | ${entry.value[0]} / ${entry.value[1]} | '
      '${_pct(entry.value[0], entry.value[1])} |',
    );
  }
  stdout.writeln();

  final worst = files.where((f) => f.found > 0).toList()
    ..sort((a, b) => a.percent.compareTo(b.percent));
  stdout.writeln('## Diez archivos con menor cobertura');
  stdout.writeln();
  stdout.writeln('| Archivo | Líneas | Cobertura |');
  stdout.writeln('|---|---|---|');
  for (final f in worst.take(10)) {
    stdout.writeln(
      '| `${f.path.replaceAll(r'\', '/')}` | ${f.hit} / ${f.found} | '
      '${_pct(f.hit, f.found)} |',
    );
  }
}
