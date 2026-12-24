import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/features/weather/data/cache/in_memory_weather_cache.dart';
import 'package:wallet_unsaac/features/weather/data/cache/shared_prefs_weather_cache.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/cached_weather.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';
import 'package:wallet_unsaac/features/weather/presentation/widgets/weather_card.dart';

import 'helpers/fake_weather_repository.dart';

final Weather _weather = Weather(
  city: 'Cusco',
  temperatureC: 17.8,
  windSpeedKmh: 1.4,
  weatherCode: 51,
  condition: 'Llovizna',
  observedAt: DateTime(2026, 11, 30, 9, 30),
);

final DateTime _savedAt = DateTime(2026, 11, 30, 9, 31);

const WeatherException _offline = WeatherException(
  WeatherFailureReason.network,
  WeatherMessages.network,
);

void main() {
  group('Reto 2 · WeatherBloc con caché', () {
    test('una respuesta válida se guarda en la caché', () async {
      final cache = InMemoryWeatherCache(clock: () => _savedAt);
      final bloc = WeatherBloc(
        repository: FakeWeatherRepository(result: _weather),
        cache: cache,
      )..add(const WeatherRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(WeatherReady(_weather)),
      );

      expect(
        await cache.read(),
        CachedWeather(weather: _weather, savedAt: _savedAt),
      );
      await bloc.close();
    });

    blocTest<WeatherBloc, WeatherState>(
      'sin red y con caché emite el último dato desactualizado',
      build: () => WeatherBloc(
        repository: FakeWeatherRepository(error: _offline),
        cache: InMemoryWeatherCache(
          initial: CachedWeather(weather: _weather, savedAt: _savedAt),
        ),
      ),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [
        const WeatherLoading(),
        WeatherStale(
          weather: _weather,
          savedAt: _savedAt,
          message: WeatherMessages.network,
          reason: WeatherFailureReason.network,
        ),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'sin red y sin caché emite el error normal',
      build: () => WeatherBloc(
        repository: FakeWeatherRepository(error: _offline),
        cache: InMemoryWeatherCache(),
      ),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [
        const WeatherLoading(),
        const WeatherFailure(
          WeatherMessages.network,
          WeatherFailureReason.network,
        ),
      ],
    );
  });

  group('Reto 2 · SharedPrefsWeatherCache', () {
    test('guarda y recupera el último clima, sin ninguna clave', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = SharedPrefsWeatherCache(prefs, clock: () => _savedAt);

      await cache.save(_weather);

      expect(
        await cache.read(),
        CachedWeather(weather: _weather, savedAt: _savedAt),
      );
      final raw = prefs.getString(SharedPrefsWeatherCache.storageKey)!;
      expect(raw, isNot(contains('key')));
      expect(raw, isNot(contains('Authorization')));
    });

    test('un valor corrupto se ignora y devuelve null', () async {
      SharedPreferences.setMockInitialValues({
        SharedPrefsWeatherCache.storageKey: '{"city": 42}',
      });
      final prefs = await SharedPreferences.getInstance();

      expect(await SharedPrefsWeatherCache(prefs).read(), isNull);
    });
  });

  testWidgets('Reto 2 · la tarjeta distingue el dato en caché y se recupera', (
    tester,
  ) async {
    final repository = FakeWeatherRepository(error: _offline);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<WeatherBloc>(
          create: (_) => WeatherBloc(
            repository: repository,
            cache: InMemoryWeatherCache(
              initial: CachedWeather(weather: _weather, savedAt: _savedAt),
            ),
          ),
          child: const Scaffold(body: WeatherCard()),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('weather_refresh')));
    await tester.pumpAndSettle();
    expect(find.text('17.8 °C'), findsOneWidget);
    expect(find.byKey(const Key('weather_stale')), findsOneWidget);
    expect(find.textContaining('Desactualizado'), findsOneWidget);
    expect(find.text(WeatherMessages.network), findsOneWidget);

    repository.error = null;
    repository.result = _weather;
    await tester.tap(find.byKey(const Key('weather_retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weather_stale')), findsNothing);
    expect(find.byKey(const Key('weather_fresh')), findsOneWidget);
  });
}
