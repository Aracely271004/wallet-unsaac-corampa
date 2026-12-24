import 'package:equatable/equatable.dart';

/// Sesión 7: intenciones de la tarjeta de clima.
sealed class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => const [];
}

/// «Consultar clima» o «Actualizar clima».
final class WeatherRequested extends WeatherEvent {
  const WeatherRequested();
}

/// «Reintentar» después de un error.
final class WeatherRetryRequested extends WeatherEvent {
  const WeatherRetryRequested();
}
