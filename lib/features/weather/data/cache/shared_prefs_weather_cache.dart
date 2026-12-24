import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/cached_weather.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_cache.dart';

/// Reto 2 (Sesión 7): caché persistente con `shared_preferences`.
///
/// Guarda la última respuesta válida como JSON para que sobreviva a un
/// reinicio sin red. Solo guarda los campos de [Weather] y la hora: nunca la
/// API key, porque `shared_preferences` es texto plano en el dispositivo (y
/// entra en las copias de seguridad); la clave ya vive en la compilación con
/// `--dart-define` y no hace falta para mostrar un dato guardado.
class SharedPrefsWeatherCache implements WeatherCache {
  SharedPrefsWeatherCache(this._prefs, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const String storageKey = 'wallet.weather_last';

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  @override
  Future<CachedWeather?> read() async {
    try {
      final raw = _prefs.getString(storageKey);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return CachedWeather(
        weather: Weather(
          city: json['city'] as String,
          temperatureC: (json['temperatureC'] as num).toDouble(),
          windSpeedKmh: (json['windSpeedKmh'] as num).toDouble(),
          weatherCode: (json['weatherCode'] as num).toInt(),
          condition: json['condition'] as String,
          observedAt: DateTime.parse(json['observedAt'] as String),
        ),
        savedAt: DateTime.parse(json['savedAt'] as String),
      );
    } catch (_) {
      // Un valor corrupto o de otro tipo se ignora: sin caché, la tarjeta
      // muestra el error normal con «Reintentar».
      return null;
    }
  }

  @override
  Future<void> save(Weather weather) async {
    await _prefs.setString(
      storageKey,
      jsonEncode({
        'city': weather.city,
        'temperatureC': weather.temperatureC,
        'windSpeedKmh': weather.windSpeedKmh,
        'weatherCode': weather.weatherCode,
        'condition': weather.condition,
        'observedAt': weather.observedAt.toIso8601String(),
        'savedAt': _clock().toIso8601String(),
      }),
    );
  }
}
