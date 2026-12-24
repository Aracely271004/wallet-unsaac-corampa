import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';

/// Sesión 7: repositorio falso del clima para las pruebas del bloc y de la
/// tarjeta. [result] y [error] se pueden cambiar entre consultas para simular
/// un fallo y luego la recuperación; [calls] cuenta las consultas.
class FakeWeatherRepository implements WeatherRepository {
  FakeWeatherRepository({this.result, this.error});

  Weather? result;
  WeatherException? error;
  int calls = 0;

  @override
  Future<Weather> fetchCurrentWeather() async {
    calls++;
    final failure = error;
    if (failure != null) throw failure;
    final weather = result;
    if (weather == null) {
      throw const WeatherException(
        WeatherFailureReason.unknown,
        WeatherMessages.unknown,
      );
    }
    return weather;
  }
}
