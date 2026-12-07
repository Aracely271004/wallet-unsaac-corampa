import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/trash_state.dart';

export 'package:wallet_unsaac/features/wallet/presentation/cubit/trash_state.dart';

/// Sesión 6 · Reto 3: lee la papelera y restaura movimientos.
///
/// Es un cubit porque solo tiene dos acciones (cargar y restaurar). No toca
/// el `MovementsBloc`: al restaurar, el repositorio emite por
/// `watchSummary()` y la billetera se actualiza sola.
class TrashCubit extends Cubit<TrashState> {
  TrashCubit({required this._repository}) : super(const TrashLoading());

  final WalletRepository _repository;

  static const String loadFailureMessage = 'No se pudo abrir la papelera.';
  static const String restoreFailureMessage =
      'No se pudo restaurar el movimiento.';

  Future<void> load() async {
    emit(const TrashLoading());
    try {
      final items = await _repository.loadTrash();
      if (isClosed) return;
      emit(TrashReady(sortedByDeletion(items)));
    } on Exception {
      if (isClosed) return;
      emit(const TrashFailure(loadFailureMessage));
    }
  }

  Future<void> restore(Movement movement) async {
    final current = state;
    if (current is! TrashReady || current.restoringId != null) return;
    emit(TrashReady(current.items, restoringId: movement.id));
    try {
      await _repository.restoreMovement(movement.id);
      final items = await _repository.loadTrash();
      if (isClosed) return;
      emit(
        TrashReady(
          sortedByDeletion(items),
          message: 'Se restauró «${movement.title}».',
        ),
      );
    } on Exception {
      if (isClosed) return;
      emit(TrashReady(current.items, message: restoreFailureMessage));
    }
  }

  /// El último eliminado aparece primero.
  static List<Movement> sortedByDeletion(List<Movement> items) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    return List<Movement>.unmodifiable(
      [...items]..sort(
        (a, b) => (b.deletedAt ?? epoch).compareTo(a.deletedAt ?? epoch),
      ),
    );
  }
}
