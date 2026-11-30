import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Bloc que gobierna el resumen de movimientos de Wallet UNSAAC.
///
/// Recibe intenciones ([MovementsEvent]), consulta el repositorio y emite
/// estados ([MovementsState]). No conoce widgets, `BuildContext` ni Firebase:
/// esa separación permite probarlo con `blocTest` en milisegundos.
class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc({required WalletRepository repository})
    : _repository = repository,
      super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
    on<MovementAdded>(_onAdded);
    on<MovementRemoved>(_onRemoved);
    on<MovementUpdated>(_onUpdated);
    on<MovementsCleared>(_onCleared);
    on<MovementsFilterChanged>(_onFilterChanged);
  }

  final WalletRepository _repository;

  /// Mensajes estables que la interfaz puede mostrar tal cual. Al vivir en el
  /// bloc, las pruebas verifican el texto sin duplicarlo.
  static const String loadFailureMessage =
      'No se pudieron cargar los movimientos.';
  static const String addFailureMessage = 'No se pudo registrar el movimiento.';
  static const String removeFailureMessage =
      'No se pudo eliminar el movimiento.';
  static const String clearFailureMessage = 'No se pudo vaciar el historial.';
  static const String updateFailureMessage =
      'No se pudo actualizar el movimiento.';

  Future<void> _onStarted(
    MovementsStarted event,
    Emitter<MovementsState> emit,
  ) async {
    if (emit.isDone) return;
    emit(const MovementsLoading());
    await _execute(emit, loadFailureMessage, _repository.loadSummary);
  }

  /// Reto 2: si la lista ya está visible, primero se emite una copia con
  /// `isSaving: true` para que el usuario vea que el botón respondió.
  Future<void> _onAdded(MovementAdded event, Emitter<MovementsState> emit) {
    final current = state;
    if (current is MovementsReady) {
      emit(current.copyWith(isSaving: true));
    }
    return _execute(
      emit,
      addFailureMessage,
      () => _repository.addMovement(event.movement),
    );
  }

  Future<void> _onRemoved(MovementRemoved event, Emitter<MovementsState> emit) {
    return _execute(
      emit,
      removeFailureMessage,
      () => _repository.removeMovement(event.movementId),
    );
  }

  /// Reto 1: igual que el alta y la baja, no emite `MovementsLoading`; la
  /// lista sigue visible y el saldo se recalcula en el dominio.
  Future<void> _onUpdated(
    MovementUpdated event,
    Emitter<MovementsState> emit,
  ) {
    return _execute(
      emit,
      updateFailureMessage,
      () => _repository.updateMovement(event.movement),
    );
  }

  Future<void> _onCleared(
    MovementsCleared event,
    Emitter<MovementsState> emit,
  ) {
    return _execute(emit, clearFailureMessage, _repository.clearMovements);
  }

  /// Reto 4: cambiar el filtro no consulta el repositorio; es una copia del
  /// estado actual. Si todavía no hay resumen, el evento se ignora.
  void _onFilterChanged(
    MovementsFilterChanged event,
    Emitter<MovementsState> emit,
  ) {
    final current = state;
    if (current is! MovementsReady) return;
    emit(current.copyWith(filter: event.filter));
  }

  /// Patrón común de las cuatro operaciones: ejecutar, emitir el resumen o
  /// emitir un estado de error. La interfaz nunca ve la excepción original:
  /// ve un mensaje que puede mostrar.
  ///
  /// `emit.isDone` se comprueba después de cada `await` porque el bloc pudo
  /// cerrarse mientras la operación estaba en curso; emitir en ese momento
  /// lanzaría un `StateError`.
  Future<void> _execute(
    Emitter<MovementsState> emit,
    String failureMessage,
    Future<WalletSummary> Function() operation,
  ) async {
    if (emit.isDone) return;
    try {
      final summary = await operation();
      if (emit.isDone) return;
      // Reto 2: se parte del estado actual (leído después del await) para
      // conservar lo que no es el resumen y apagar el indicador de guardado.
      // Reto 4: así también se conserva el filtro al agregar o eliminar.
      final current = state;
      emit(
        current is MovementsReady
            ? current.copyWith(summary: summary, isSaving: false)
            : MovementsReady(summary),
      );
    } on Exception {
      if (emit.isDone) return;
      final current = state;
      emit(MovementsFailure(failureMessage));
      // Reto 3: si la lista ya estaba visible (alta, baja, edición o
      // limpieza), se vuelve a ella. El `BlocListener` de la pantalla ya
      // recibió el fallo y muestra el SnackBar; el estado regresa a Ready para
      // que la lista no se pierda y el indicador de guardado se apague.
      if (current is MovementsReady) {
        emit(current.copyWith(isSaving: false));
      }
    }
  }
}
