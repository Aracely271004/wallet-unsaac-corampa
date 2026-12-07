import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/trash_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

/// Sesión 6 · Reto 3: papelera con los movimientos eliminados.
///
/// Se reconstruye desde los mismos documentos (los que tienen `deletedAt`) y
/// «Restaurar» devuelve cada movimiento a la billetera con su mismo `id`.
class TrashPage extends StatelessWidget {
  const TrashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TrashCubit(repository: context.read<WalletRepository>())..load(),
      child: const _TrashView(),
    );
  }
}

class _TrashView extends StatelessWidget {
  const _TrashView();

  /// Si se llegó por un enlace directo no hay pantalla anterior.
  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRoutes.homeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => _back(context)),
        title: const Text('Papelera'),
      ),
      body: BlocConsumer<TrashCubit, TrashState>(
        listenWhen: (previous, current) =>
            current is TrashReady &&
            current.message != null &&
            previous != current,
        listener: (context, state) {
          final message = state is TrashReady ? state.message : null;
          if (message == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
        builder: (context, state) => switch (state) {
          TrashLoading() => const Center(child: CircularProgressIndicator()),
          TrashFailure(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.read<TrashCubit>().load(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
          TrashReady(:final items) when items.isEmpty => const Center(
            key: Key('trash_empty'),
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'La papelera está vacía.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          TrashReady(:final items, :final restoringId) =>
            BlocSelector<PrivacyCubit, PrivacyState, bool>(
              selector: (privacy) => privacy.hidden,
              builder: (context, hidden) => ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final movement = items[index];
                  return Padding(
                    key: ValueKey('trash_${movement.id}'),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TrashTile(
                      movement: movement,
                      hidden: hidden,
                      restoring: restoringId == movement.id,
                      onRestore: restoringId == null
                          ? () => context.read<TrashCubit>().restore(movement)
                          : null,
                    ),
                  );
                },
              ),
            ),
        },
      ),
    );
  }
}

class _TrashTile extends StatelessWidget {
  const _TrashTile({
    required this.movement,
    required this.hidden,
    required this.restoring,
    required this.onRestore,
  });

  final Movement movement;
  final bool hidden;
  final bool restoring;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final amount = hidden
        ? MovementTile.mask
        : '${movement.isIncome ? '+' : '-'} '
              '${MoneyFormat.soles(movement.amount)}';
    final deletedAt = movement.deletedAt;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const Icon(Icons.delete_outline_rounded),
        title: Text(movement.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '$amount · ${movement.category}'
          '${deletedAt == null ? '' : '\nEliminado el ${formatShortDate(deletedAt)}'}',
        ),
        isThreeLine: deletedAt != null,
        trailing: restoring
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : TextButton.icon(
                key: Key('restore_${movement.id}'),
                onPressed: onRestore,
                icon: const Icon(Icons.restore_from_trash_rounded),
                label: const Text('Restaurar'),
              ),
      ),
    );
  }
}
