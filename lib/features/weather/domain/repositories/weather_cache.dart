import 'package:wallet_unsaac/features/weather/domain/entities/cached_weather.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';

/// Reto 2 (Sesión 7): contrato de la caché del clima.
///
/// El bloc guarda cada respuesta válida y, si la red falla, lee la última
/// para mostrarla marcada como «desactualizada». Una caché que falla nunca
/// debe romper la consulta: [read] devuelve `null` ante un valor corrupto.
abstract interface class WeatherCache {
  Future<CachedWeather?> read();

  Future<void> save(Weather weather);
}
