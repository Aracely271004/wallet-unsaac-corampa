import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

/// Sesión 7: estados de la tarjeta de clima.
sealed class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => const [];
}

/// Antes de la primera consulta: la pantalla no depende de la red al
/// construirse.
final class WeatherInitial extends WeatherState {
  const WeatherInitial();
}

final class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

final class WeatherReady extends WeatherState {
  const WeatherReady(this.weather);

  final Weather weather;

  @override
  List<Object?> get props => [weather];
}

final class WeatherFailure extends WeatherState {
  const WeatherFailure(this.message, this.reason);

  final String message;
  final WeatherFailureReason reason;

  @override
  List<Object?> get props => [message, reason];
}

/// Reto 2 (Sesión 7): la consulta falló, pero hay una respuesta guardada.
///
/// La tarjeta muestra el último clima válido con la marca «Desactualizado»,
/// la hora en que se guardó, el motivo del fallo y «Reintentar». Así el
/// usuario distingue un dato actual de uno en caché.
final class WeatherStale extends WeatherState {
  const WeatherStale({
    required this.weather,
    required this.savedAt,
    required this.message,
    required this.reason,
  });

  final Weather weather;
  final DateTime savedAt;
  final String message;
  final WeatherFailureReason reason;

  @override
  List<Object?> get props => [weather, savedAt, message, reason];
}
