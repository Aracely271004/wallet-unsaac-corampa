import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_cache.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

/// Sesión 7: bloc que gobierna la consulta del clima externo.
///
/// Depende del contrato [WeatherRepository], no de `http`: no conoce HTTP ni
/// JSON. Emite `Loading`, llama al repositorio y emite `Ready` o `Failure`.
/// `WeatherRequested` y `WeatherRetryRequested` comparten el manejador.
///
/// Reto 2: con una [WeatherCache], cada respuesta válida se guarda y, si la
/// consulta falla, se emite `WeatherStale` con el último dato en lugar de un
/// error vacío.
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc({required this._repository, this._cache})
    : super(const WeatherInitial()) {
    on<WeatherRequested>(_onRequested);
    on<WeatherRetryRequested>(_onRequested);
  }

  final WeatherRepository _repository;
  final WeatherCache? _cache;

  Future<void> _onRequested(
    WeatherEvent event,
    Emitter<WeatherState> emit,
  ) async {
    // Un segundo toque mientras se consulta no lanza otra petición.
    if (state is WeatherLoading) return;
    emit(const WeatherLoading());
    try {
      final weather = await _repository.fetchCurrentWeather();
      await _save(weather);
      if (emit.isDone) return;
      emit(WeatherReady(weather));
    } on WeatherException catch (error) {
      await _emitFailure(emit, error.message, error.reason);
    } on Exception {
      await _emitFailure(
        emit,
        WeatherMessages.unknown,
        WeatherFailureReason.unknown,
      );
    }
  }

  /// Reto 2: guardar en caché nunca debe convertir un éxito en error.
  Future<void> _save(Weather weather) async {
    try {
      await _cache?.save(weather);
    } on Exception {
      // Se ignora: el dato actual se muestra igual.
    }
  }

  /// Reto 2: si hay un dato guardado, se muestra marcado como desactualizado;
  /// si no, el error normal con «Reintentar».
  Future<void> _emitFailure(
    Emitter<WeatherState> emit,
    String message,
    WeatherFailureReason reason,
  ) async {
    final cached = await _cache?.read();
    if (emit.isDone) return;
    if (cached == null) {
      emit(WeatherFailure(message, reason));
      return;
    }
    emit(
      WeatherStale(
        weather: cached.weather,
        savedAt: cached.savedAt,
        message: message,
        reason: reason,
      ),
    );
  }
}
