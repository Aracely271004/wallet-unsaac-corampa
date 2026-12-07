import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movement_filter.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movement_search.dart';

export 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movement_filter.dart';

/// Estados que el [MovementsBloc] puede emitir.
///
/// La jerarquía es sellada y exclusiva: en un instante el bloc está en una de
/// estas cuatro situaciones, nunca en dos. Cada subtipo lleva solo los datos
/// que necesita, de modo que la interfaz no tenga que revisar banderas
/// opcionales ni desreferenciar valores nulos.
sealed class MovementsState extends Equatable {
  const MovementsState();

  @override
  List<Object?> get props => const [];
}

/// Estado anterior a la primera carga.
final class MovementsInitial extends MovementsState {
  const MovementsInitial();
}

/// Hay una operación de lectura en curso.
final class MovementsLoading extends MovementsState {
  const MovementsLoading();
}

/// El resumen está disponible para pintarse.
final class MovementsReady extends MovementsState {
  const MovementsReady(
    this.summary, {
    this.isSaving = false,
    this.filter = MovementFilter.all,
    this.query = '',
  });

  final WalletSummary summary;

  /// Reto 2: hay un alta en curso. La lista sigue visible y la interfaz
  /// muestra un indicador de guardado dentro del mismo estado.
  final bool isSaving;

  /// Reto 4: filtro elegido por el usuario. No cambia el resumen ni el saldo.
  final MovementFilter filter;

  /// Reto 2 (Sesión 6): texto de búsqueda por título o categoría.
  final String query;

  /// Reto 4: movimientos que la lista debe mostrar con el [filter] actual.
  /// Reto 2 (Sesión 6): también con la búsqueda [query].
  List<Movement> get visibleMovements => List<Movement>.unmodifiable(
    summary.movements.where(
      (movement) =>
          filter.matches(movement) && MovementSearch.matches(movement, query),
    ),
  );

  /// Reto 2 (Sesión 6): hay un filtro o una búsqueda activos.
  bool get isFiltering =>
      filter != MovementFilter.all || query.trim().isNotEmpty;

  /// Reto 2: copia inmutable con cambios. Nunca se modifica el estado actual.
  MovementsReady copyWith({
    WalletSummary? summary,
    bool? isSaving,
    MovementFilter? filter,
    String? query,
  }) {
    return MovementsReady(
      summary ?? this.summary,
      isSaving: isSaving ?? this.isSaving,
      filter: filter ?? this.filter,
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [summary, isSaving, filter, query];
}

/// La última operación falló; [message] es apto para mostrarse al usuario.
final class MovementsFailure extends MovementsState {
  const MovementsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
