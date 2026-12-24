import 'package:wallet_unsaac/features/weather/domain/entities/cached_weather.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_cache.dart';

/// Reto 2 (Sesión 7): caché en memoria. Dura mientras la app está abierta;
/// se usa en las pruebas y cuando no se inyecta otra.
class InMemoryWeatherCache implements WeatherCache {
  InMemoryWeatherCache({CachedWeather? initial, DateTime Function()? clock})
    : _value = initial,
      _clock = clock ?? DateTime.now;

  CachedWeather? _value;
  final DateTime Function() _clock;

  @override
  Future<CachedWeather?> read() async => _value;

  @override
  Future<void> save(Weather weather) async {
    _value = CachedWeather(weather: weather, savedAt: _clock());
  }
}
