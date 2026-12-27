import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Reto 3 (Sesión 8): exporta el resumen por categoría como CSV.
///
/// Solo sale el agregado (categoría, total y número de movimientos). No se
/// exportan identificadores, el uid, el correo, los títulos (texto libre que
/// puede contener datos personales) ni las marcas de auditoría: quien recibe
/// el archivo no necesita nada de eso para entender el resumen.
abstract final class DashboardCsv {
  static const String header = 'categoria,total,movimientos';

  /// Una línea por categoría, de mayor a menor total. Montos con punto
  /// decimal y dos cifras, sin «S/» ni separador de miles, para que una hoja
  /// de cálculo los lea como números.
  static String categories(DashboardData data) {
    final buffer = StringBuffer()..writeln(header);
    for (final item in data.byCategory) {
      buffer.writeln(
        '${field(item.category)},${item.total.toStringAsFixed(2)},'
        '${item.count}',
      );
    }
    return buffer.toString();
  }

  /// Escapa un campo de texto según RFC 4180 y evita la inyección de
  /// fórmulas: una categoría que empieza con `=`, `+`, `-` o `@` se
  /// antepone con `'` para que Excel o Sheets no la ejecuten.
  static String field(String value) {
    var safe = value;
    if (safe.isNotEmpty && '=+-@\t\r'.contains(safe[0])) {
      safe = "'$safe";
    }
    final needsQuotes =
        safe.contains(',') ||
        safe.contains('"') ||
        safe.contains('\n') ||
        safe.contains('\r');
    if (!needsQuotes) return safe;
    return '"${safe.replaceAll('"', '""')}"';
  }
}
