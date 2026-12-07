import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movement_filter.dart';

/// Intenciones que la interfaz puede enviar al [MovementsBloc].
///
/// Los eventos se modelan con una clase sellada: el compilador conoce todos
/// los subtipos y el bloc puede registrar un manejador por cada uno. El nombre
/// se escribe en pasado porque describe algo que ya ocurrió.
sealed class MovementsEvent extends Equatable {
  const MovementsEvent();

  @override
  List<Object?> get props => const [];
}

/// Pide la carga inicial del resumen.
final class MovementsStarted extends MovementsEvent {
  const MovementsStarted();
}

/// Pide registrar un movimiento nuevo.
final class MovementAdded extends MovementsEvent {
  const MovementAdded(this.movement);

  final Movement movement;

  @override
  List<Object?> get props => [movement];
}

/// Pide eliminar el movimiento con [movementId].
final class MovementRemoved extends MovementsEvent {
  const MovementRemoved(this.movementId);

  final String movementId;

  @override
  List<Object?> get props => [movementId];
}

/// Reto 1: pide reemplazar un movimiento existente por su versión editada.
/// El bloc lo identifica por `movement.id`.
final class MovementUpdated extends MovementsEvent {
  const MovementUpdated(this.movement);

  final Movement movement;

  @override
  List<Object?> get props => [movement];
}

/// Reto 4: el usuario eligió otro filtro para la lista.
final class MovementsFilterChanged extends MovementsEvent {
  const MovementsFilterChanged(this.filter);

  final MovementFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Reto 2 (Sesión 6): el usuario escribió en la búsqueda.
final class MovementsQueryChanged extends MovementsEvent {
  const MovementsQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Pide vaciar el historial de movimientos.
final class MovementsCleared extends MovementsEvent {
  const MovementsCleared();
}

/// Sesión 5: la sesión terminó. El bloc olvida el resumen y deja de escuchar
/// el stream, sin tocar el repositorio: los datos de un usuario no quedan en
/// memoria para el siguiente.
final class MovementsReset extends MovementsEvent {
  const MovementsReset();
}

/// Sesión 5: el stream del repositorio (`watchSummary`) emitió un resumen.
/// Lo agrega el propio bloc; la interfaz no lo envía.
final class MovementsSummaryChanged extends MovementsEvent {
  const MovementsSummaryChanged(this.summary);

  final WalletSummary summary;

  @override
  List<Object?> get props => [summary];
}

/// Sesión 5: el stream del repositorio falló; [message] ya es comprensible.
final class MovementsSyncFailed extends MovementsEvent {
  const MovementsSyncFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
