import 'package:equatable/equatable.dart';

/// Reto 1 (Sesión 7): tipo de cambio entre dos monedas, ya normalizado.
///
/// [rate] es cuántas unidades de [target] vale 1 unidad de [base]
/// (por ejemplo, 1 USD = 3.48 PEN). [updatedAt] es la hora de la última
/// actualización que informa el proveedor, en UTC.
class ExchangeRate extends Equatable {
  const ExchangeRate({
    required this.base,
    required this.target,
    required this.rate,
    required this.updatedAt,
  });

  final String base;
  final String target;
  final double rate;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [base, target, rate, updatedAt];
}
