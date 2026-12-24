import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

/// Sesión 7: tarjeta del clima de Cusco alimentada por Open-Meteo.
///
/// La consulta se inicia con el botón «Consultar clima» para que la pantalla
/// no dependa de la red al construirse. Cuatro estados visibles: inicial,
/// carga, clima listo y error con «Reintentar».
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: BlocBuilder<WeatherBloc, WeatherState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(
                        Icons.cloud_outlined,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Clima en Cusco',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Open-Meteo · datos en tiempo real',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                switch (state) {
                  WeatherInitial() => _InitialWeather(
                    onRefresh: () => context.read<WeatherBloc>().add(
                      const WeatherRequested(),
                    ),
                  ),
                  WeatherLoading() => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  WeatherReady(:final weather) => _ReadyWeather(
                    weather: weather,
                    onRefresh: () => context.read<WeatherBloc>().add(
                      const WeatherRequested(),
                    ),
                  ),
                  // Reto 2: último dato válido, marcado como desactualizado.
                  WeatherStale(
                    :final weather,
                    :final savedAt,
                    :final message,
                  ) =>
                    _StaleWeather(
                      weather: weather,
                      savedAt: savedAt,
                      message: message,
                      onRetry: () => context.read<WeatherBloc>().add(
                        const WeatherRetryRequested(),
                      ),
                    ),
                  WeatherFailure(:final message) => _FailureWeather(
                    message: message,
                    onRetry: () => context.read<WeatherBloc>().add(
                      const WeatherRetryRequested(),
                    ),
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InitialWeather extends StatelessWidget {
  const _InitialWeather({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Consulta el clima actual de Cusco.'),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          key: const Key('weather_refresh'),
          onPressed: onRefresh,
          icon: const Icon(Icons.cloud_sync_outlined),
          label: const Text('Consultar clima'),
        ),
      ],
    );
  }
}

class _ReadyWeather extends StatelessWidget {
  const _ReadyWeather({required this.weather, required this.onRefresh});

  final Weather weather;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weather.temperatureC.toStringAsFixed(1)} °C',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${weather.condition} · viento '
                '${weather.windSpeedKmh.toStringAsFixed(1)} km/h',
              ),
              // Reto 2: el dato actual se distingue del guardado.
              Text(
                'Actual · observado a las ${_hour(weather.observedAt)}',
                key: const Key('weather_fresh'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          key: const Key('weather_refresh'),
          tooltip: 'Actualizar clima',
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}

class _FailureWeather extends StatelessWidget {
  const _FailureWeather({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: scheme.error),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          key: const Key('weather_retry'),
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Reintentar'),
        ),
      ],
    );
  }
}

/// Reto 2 (Sesión 7): último clima guardado, con la marca «Desactualizado»,
/// la hora en que se guardó, el motivo del fallo y «Reintentar».
class _StaleWeather extends StatelessWidget {
  const _StaleWeather({
    required this.weather,
    required this.savedAt,
    required this.message,
    required this.onRetry,
  });

  final Weather weather;
  final DateTime savedAt;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weather.temperatureC.toStringAsFixed(1)} °C',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${weather.condition} · viento '
                '${weather.windSpeedKmh.toStringAsFixed(1)} km/h',
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Chip(
          key: const Key('weather_stale'),
          avatar: Icon(Icons.history_rounded, color: scheme.onTertiaryContainer),
          backgroundColor: scheme.tertiaryContainer,
          label: Text(
            'Desactualizado · guardado el ${_dayHour(savedAt)}',
            style: TextStyle(color: scheme.onTertiaryContainer),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: scheme.error),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          key: const Key('weather_retry'),
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Reintentar'),
        ),
      ],
    );
  }
}

String _two(int value) => value.toString().padLeft(2, '0');

String _hour(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';

String _dayHour(DateTime time) =>
    '${_two(time.day)}/${_two(time.month)} a las ${_hour(time)}';
