import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/failures/exchange_rate_failure.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/repositories/exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_event.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_state.dart';

/// Reto 1 (Sesión 7): bloc del tipo de cambio. Independiente de
/// `WeatherBloc` y de `MovementsBloc`: si esta fuente falla, las otras dos
/// siguen funcionando.
class ExchangeRateBloc extends Bloc<ExchangeRateEvent, ExchangeRateState> {
  ExchangeRateBloc({required this._repository})
    : super(const ExchangeRateInitial()) {
    on<ExchangeRateRequested>(_onRequested);
  }

  final ExchangeRateRepository _repository;

  Future<void> _onRequested(
    ExchangeRateRequested event,
    Emitter<ExchangeRateState> emit,
  ) async {
    if (state is ExchangeRateLoading) return;
    emit(const ExchangeRateLoading());
    try {
      final rate = await _repository.fetchRate();
      if (emit.isDone) return;
      emit(ExchangeRateReady(rate));
    } on ExchangeRateException catch (error) {
      if (emit.isDone) return;
      emit(ExchangeRateFailure(error.message, error.reason));
    } on Exception {
      if (emit.isDone) return;
      emit(
        const ExchangeRateFailure(
          ExchangeRateMessages.unknown,
          ExchangeRateFailureReason.unknown,
        ),
      );
    }
  }
}
