import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/failures/wallet_failure.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Bloc que gobierna el resumen de movimientos de Wallet UNSAAC.
///
/// Recibe intenciones ([MovementsEvent]), consulta el repositorio y emite
/// estados ([MovementsState]). No conoce widgets, `BuildContext` ni Firebase:
/// esa separación permite probarlo con `blocTest` en milisegundos.
///
/// Sesión 5: después de la primera carga, el bloc escucha
/// `repository.watchSummary()`. Así un cambio hecho en otro dispositivo (o
/// directamente en Firestore) llega a la lista sin recargar.
class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
    MovementsBloc({required this._repository, this.optimistic = false})
    : super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
    on<MovementAdded>(_onAdded);
    on<MovementRemoved>(_onRemoved);
    on<MovementUpdated>(_onUpdated);
    on<MovementsCleared>(_onCleared);
    on<MovementsFilterChanged>(_onFilterChanged);
    on<MovementsQueryChanged>(_onQueryChanged);
    on<MovementsReset>(_onReset);
    on<MovementsSummaryChanged>(_onSummaryChanged);
    on<MovementsSyncFailed>(_onSyncFailed);
  }

  final WalletRepository _repository;

  /// Reto 1 (Sesión 6): estrategia de escritura.
  ///
  /// - `false` (pesimista, la del taller): la lista cambia cuando el
  ///   repositorio confirma. Las pruebas de las Sesiones 2 a 5 usan este modo.
  /// - `true` (optimista, la de la app): la lista cambia en cuanto el usuario
  ///   guarda, con `isSaving: true` como estado de sincronización. Si el
  ///   repositorio falla, se vuelve al resumen anterior (rollback).
  final bool optimistic;

  /// Sesión 5: suscripción a `watchSummary`.
  StreamSubscription<WalletSummary>? _subscription;

  /// Sesión 5: operaciones en curso. Mientras haya alguna, las emisiones del
  /// stream se ignoran: el resultado de la operación ya trae ese cambio, y así
  /// el stream no intercala estados a mitad de un guardado.
  int _inFlight = 0;

  /// Sesión 5: cambia en cada [MovementsReset]. Un resultado que llega después
  /// de cerrar sesión pertenece a la sesión anterior y se descarta.
  int _generation = 0;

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
  static const String syncFailureMessage =
      'No se pudieron sincronizar los movimientos.';

  Future<void> _onStarted(
    MovementsStarted event,
    Emitter<MovementsState> emit,
  ) async {
    if (emit.isDone) return;
    emit(const MovementsLoading());
    await _execute(emit, loadFailureMessage, _repository.loadSummary);
    // Sesión 5: solo se escucha el stream si la carga funcionó; si falló, el
    // usuario reintenta con otro MovementsStarted.
    if (!emit.isDone && !isClosed && state is MovementsReady) _subscribe();
  }

  /// Sesión 5: (re)inicia la escucha de `watchSummary`.
  void _subscribe() {
    unawaited(_subscription?.cancel());
    _subscription = _repository.watchSummary().listen(
      (summary) {
        if (!isClosed) add(MovementsSummaryChanged(summary));
      },
      onError: (Object error) {
        if (isClosed) return;
        add(
          MovementsSyncFailed(
            error is WalletFailure ? error.message : syncFailureMessage,
          ),
        );
      },
    );
  }

  Future<void> _cancelSubscription() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }

  /// Sesión 5: la sesión terminó; se olvida el resumen sin tocar los datos.
  Future<void> _onReset(
    MovementsReset event,
    Emitter<MovementsState> emit,
  ) async {
    _generation++;
    await _cancelSubscription();
    if (emit.isDone) return;
    emit(const MovementsInitial());
  }

  /// Sesión 5: un resumen nuevo del stream. Conserva el filtro y el indicador
  /// de guardado; si no hay lista visible o hay una operación en curso, se
  /// ignora. Si el resumen es igual al actual, el estado no cambia.
  void _onSummaryChanged(
    MovementsSummaryChanged event,
    Emitter<MovementsState> emit,
  ) {
    final current = state;
    if (_inFlight > 0 || current is! MovementsReady) return;
    emit(current.copyWith(summary: event.summary));
  }

  /// Sesión 5: el stream falló. Igual que en el Reto 3 de la Sesión 2, se
  /// emite el fallo para el SnackBar y se vuelve a la lista visible.
  void _onSyncFailed(MovementsSyncFailed event, Emitter<MovementsState> emit) {
    final current = state;
    if (current is! MovementsReady) return;
    emit(MovementsFailure(event.message));
    emit(current.copyWith(isSaving: false));
  }

  @override
  Future<void> close() async {
    await _cancelSubscription();
    return super.close();
  }

  /// Reto 2: si la lista ya está visible, primero se emite una copia con
  /// `isSaving: true` para que el usuario vea que el botón respondió.
  /// Reto 1 (Sesión 6): en modo optimista esa copia ya trae el movimiento.
  Future<void> _onAdded(MovementAdded event, Emitter<MovementsState> emit) {
    final rollback = _applyOptimistic(
      emit,
      (movements) => [...movements, event.movement],
    );
    return _execute(
      emit,
      addFailureMessage,
      () => _repository.addMovement(event.movement),
      rollback: rollback,
    );
  }

  Future<void> _onRemoved(MovementRemoved event, Emitter<MovementsState> emit) {
    final rollback = optimistic
        ? _applyOptimistic(
            emit,
            (movements) => movements
                .where((movement) => movement.id != event.movementId)
                .toList(),
          )
        : null;
    return _execute(
      emit,
      removeFailureMessage,
      // Reto 2 (Sesión 5): borrado lógico; el movimiento va a la papelera.
      () => _repository.softDelete(event.movementId),
      rollback: rollback,
    );
  }

  /// Reto 1: igual que el alta y la baja, no emite `MovementsLoading`; la
  /// lista sigue visible y el saldo se recalcula en el dominio.
  Future<void> _onUpdated(
    MovementUpdated event,
    Emitter<MovementsState> emit,
  ) {
    final rollback = optimistic
        ? _applyOptimistic(
            emit,
            (movements) => [
              for (final movement in movements)
                movement.id == event.movement.id ? event.movement : movement,
            ],
          )
        : null;
    return _execute(
      emit,
      updateFailureMessage,
      () => _repository.updateMovement(event.movement),
      rollback: rollback,
    );
  }

  /// Reto 1 (Sesión 6): si la lista está visible, emite el cambio antes de
  /// llamar al repositorio y devuelve el resumen anterior para el rollback.
  ///
  /// En modo pesimista solo enciende `isSaving` (comportamiento del alta desde
  /// la Sesión 2) y no hay nada que revertir.
  WalletSummary? _applyOptimistic(
    Emitter<MovementsState> emit,
    List<Movement> Function(List<Movement> movements) change,
  ) {
    final current = state;
    if (current is! MovementsReady) return null;
    if (!optimistic) {
      emit(current.copyWith(isSaving: true));
      return null;
    }
    emit(
      current.copyWith(
        summary: WalletSummary(
          movements: List<Movement>.unmodifiable(
            change(current.summary.movements),
          ),
        ),
        isSaving: true,
      ),
    );
    return current.summary;
  }

  Future<void> _onCleared(
    MovementsCleared event,
    Emitter<MovementsState> emit,
  ) {
    return _execute(emit, clearFailureMessage, _repository.clearMovements);
  }

  /// Reto 2 (Sesión 6): como el filtro, la búsqueda no consulta el
  /// repositorio. Firestore no busca subcadenas; el filtro se aplica sobre los
  /// movimientos del usuario que ya están en el estado.
  void _onQueryChanged(
    MovementsQueryChanged event,
    Emitter<MovementsState> emit,
  ) {
    final current = state;
    if (current is! MovementsReady) return;
    emit(current.copyWith(query: event.query));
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
    Future<WalletSummary> Function() operation, {
    WalletSummary? rollback,
  }) async {
    if (emit.isDone) return;
    final generation = _generation;
    _inFlight++;
    try {
      final summary = await operation();
      if (emit.isDone || generation != _generation) return;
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
      if (emit.isDone || generation != _generation) return;
      final current = state;
      emit(MovementsFailure(failureMessage));
      // Reto 3: si la lista ya estaba visible (alta, baja, edición o
      // limpieza), se vuelve a ella. El `BlocListener` de la pantalla ya
      // recibió el fallo y muestra el SnackBar; el estado regresa a Ready para
      // que la lista no se pierda y el indicador de guardado se apague.
      // Reto 1 (Sesión 6): en modo optimista se revierte al resumen anterior;
      // la interfaz no se queda con un dato que el servidor no aceptó.
      if (current is MovementsReady) {
        emit(
          current.copyWith(
            summary: rollback ?? current.summary,
            isSaving: false,
          ),
        );
      }
    } finally {
      _inFlight--;
    }
  }
}
