import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

/// Sesión 9: WeatherBloc con un repositorio simulado. No se llama a
/// Open-Meteo: el mock devuelve el clima o lanza el error que se declara.
class _MockWeatherRepository extends Mock implements WeatherRepository {}

final Weather _weather = Weather(
  city: 'Cusco',
  temperatureC: 17.8,
  windSpeedKmh: 1.4,
  weatherCode: 51,
  condition: 'Llovizna',
  observedAt: DateTime(2026, 11, 30, 9, 30),
);

void main() {
  late _MockWeatherRepository repository;

  setUp(() {
    repository = _MockWeatherRepository();
  });

  blocTest<WeatherBloc, WeatherState>(
    'obtiene el clima con el repositorio simulado',
    build: () {
      when(
        () => repository.fetchCurrentWeather(),
      ).thenAnswer((_) async => _weather);
      return WeatherBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const WeatherRequested()),
    expect: () => [const WeatherLoading(), WeatherReady(_weather)],
    verify: (_) => verify(() => repository.fetchCurrentWeather()).called(1),
  );

  blocTest<WeatherBloc, WeatherState>(
    'falla con timeout simulado',
    build: () {
      when(() => repository.fetchCurrentWeather()).thenThrow(
        const WeatherException(
          WeatherFailureReason.timeout,
          WeatherMessages.timeout,
        ),
      );
      return WeatherBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const WeatherRequested()),
    expect: () => [
      const WeatherLoading(),
      const WeatherFailure(
        WeatherMessages.timeout,
        WeatherFailureReason.timeout,
      ),
    ],
  );
}
