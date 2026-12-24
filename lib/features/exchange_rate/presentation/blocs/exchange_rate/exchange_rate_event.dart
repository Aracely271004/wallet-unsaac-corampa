import 'package:equatable/equatable.dart';

/// Reto 1 (Sesión 7): intenciones de la tarjeta de tipo de cambio.
sealed class ExchangeRateEvent extends Equatable {
  const ExchangeRateEvent();

  @override
  List<Object?> get props => const [];
}

/// «Consultar», «Actualizar» o «Reintentar»: las tres piden el dato de nuevo.
final class ExchangeRateRequested extends ExchangeRateEvent {
  const ExchangeRateRequested();
}
