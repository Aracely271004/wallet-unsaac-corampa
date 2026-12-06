import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

/// Detalle de un movimiento, alcanzado con una ruta que recibe `:id`.
///
/// Busca el movimiento en `MovementsBloc`. Si el identificador no existe,
/// muestra un estado vacío con salida en lugar de lanzar una excepción.
class MovementDetailPage extends StatelessWidget {
  const MovementDetailPage({super.key, required this.id});

  final String id;

  Movement? _find(MovementsState state) {
    if (state is! MovementsReady) return null;
    for (final movement in state.summary.movements) {
      if (movement.id == id) return movement;
    }
    return null;
  }

  /// Si la pantalla se abrió con un enlace directo no hay pila a la que volver;
  /// en ese caso se va a la billetera.
  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRoutes.homeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detalle del movimiento',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: BackButton(onPressed: () => _back(context)),
      ),
      body: BlocBuilder<MovementsBloc, MovementsState>(
        builder: (context, state) {
          if (state is MovementsInitial || state is MovementsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final movement = _find(state);
          if (movement == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 56,
                      color: scheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No encontramos el movimiento',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'El identificador «$id» no existe en la billetera.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.tonal(
                      key: const Key('detail_back'),
                      onPressed: () => _back(context),
                      child: const Text('Volver a la billetera'),
                    ),
                  ],
                ),
              ),
            );
          }

          final accent = movement.isIncome ? scheme.primary : scheme.error;
          return BlocBuilder<PrivacyCubit, PrivacyState>(
            builder: (context, privacy) {
              final amount = privacy.hidden
                  ? MovementTile.mask
                  : '${movement.isIncome ? '+' : '-'} '
                        '${MoneyFormat.soles(movement.amount)}';
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: accent.withValues(alpha: 0.12),
                                child: Icon(
                                  movement.isIncome
                                      ? Icons.south_west_rounded
                                      : Icons.north_east_rounded,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  movement.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            amount,
                            semanticsLabel: privacy.hidden
                                ? 'Importe oculto'
                                : null,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.swap_vert_rounded),
                          title: const Text('Tipo'),
                          subtitle: Text(
                            movement.isIncome ? 'Ingreso' : 'Egreso',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.category_outlined),
                          title: const Text('Categoría'),
                          subtitle: Text(movement.category),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.event_outlined),
                          title: const Text('Fecha'),
                          subtitle: Text(formatShortDate(movement.date)),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.tag_rounded),
                          title: const Text('Identificador'),
                          subtitle: Text(movement.id),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ruta: ${AppRoutes.movementDetail.replaceFirst(':id', movement.id)}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
