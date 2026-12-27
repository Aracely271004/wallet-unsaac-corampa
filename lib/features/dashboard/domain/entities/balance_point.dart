import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Reto 1 (Sesión 8): saldo acumulado al cierre de un día.
class BalancePoint extends Equatable {
  const BalancePoint({required this.date, required this.balance});

  /// Día a las 00:00 (sin hora).
  final DateTime date;
  final double balance;

  @override
  List<Object?> get props => [date, balance];
}

/// Reto 1 (Sesión 8): serie del saldo acumulado por día, calculada en el
/// dominio. Recibe los movimientos ya filtrados por el panel.
abstract final class BalanceSeries {
  static List<BalancePoint> build(Iterable<Movement> movements) {
    // Suma del día: ingresos positivos y egresos negativos.
    // Sesión 9 (benchmark): la clave es un entero aaaammdd. Construir un
    // DateTime local por movimiento consulta la zona horaria del sistema y
    // era el costo dominante; ahora solo se construye uno por día.
    final byDay = <int, double>{};
    for (final movement in movements) {
      final date = movement.date;
      final day = date.year * 10000 + date.month * 100 + date.day;
      byDay.update(
        day,
        (value) => value + movement.signedAmount,
        ifAbsent: () => movement.signedAmount,
      );
    }

    final days = byDay.keys.toList()..sort();
    final points = <BalancePoint>[];
    var running = 0.0;
    for (final day in days) {
      running += byDay[day]!;
      points.add(
        BalancePoint(
          date: DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100),
          balance: running,
        ),
      );
    }
    return points;
  }
}
