import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';

/// Sesión 7: contrato del servicio de clima.
///
/// El dominio no importa `http` ni `dart:convert`. Define qué operación
/// ofrece el repositorio; la implementación decide cómo se obtiene el dato.
/// Si la consulta falla, lanza `WeatherException`.
abstract interface class WeatherRepository {
  Future<Weather> fetchCurrentWeather();
}
