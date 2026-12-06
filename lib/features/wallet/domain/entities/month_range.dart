import 'package:equatable/equatable.dart';

/// Sesión 5 · Reto 1: intervalo semiabierto `[start, end)` de un mes.
///
/// `end` es el primer instante del mes siguiente y no se incluye. Así un
/// movimiento del 30 de noviembre a las 23:59 entra en noviembre y uno del
/// 1 de diciembre a las 00:00 no, sin calcular cuántos días tiene el mes.
class MonthRange extends Equatable {
  const MonthRange._(this.start, this.end);

  /// Mes que contiene a [month]; solo importan el año y el mes.
  factory MonthRange.of(DateTime month) {
    // DateTime normaliza el mes 13 como enero del año siguiente.
    return MonthRange._(
      DateTime(month.year, month.month),
      DateTime(month.year, month.month + 1),
    );
  }

  final DateTime start;
  final DateTime end;

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  @override
  List<Object?> get props => [start, end];
}
