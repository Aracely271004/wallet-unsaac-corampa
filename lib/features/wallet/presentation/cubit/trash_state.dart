import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Sesión 6 · Reto 3: estados de la papelera.
sealed class TrashState extends Equatable {
  const TrashState();

  @override
  List<Object?> get props => const [];
}

/// Se está leyendo la papelera.
final class TrashLoading extends TrashState {
  const TrashLoading();
}

/// Movimientos con borrado lógico, del más reciente al más antiguo.
final class TrashReady extends TrashState {
  const TrashReady(this.items, {this.restoringId, this.message});

  final List<Movement> items;

  /// Movimiento que se está restaurando; su botón muestra la carga.
  final String? restoringId;

  /// Aviso para el SnackBar («Se restauró…» o el error).
  final String? message;

  @override
  List<Object?> get props => [items, restoringId, message];
}

/// No se pudo leer la papelera.
final class TrashFailure extends TrashState {
  const TrashFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
