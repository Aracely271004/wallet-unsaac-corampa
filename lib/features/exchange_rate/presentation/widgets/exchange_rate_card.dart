import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_bloc.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_event.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_state.dart';

/// Reto 1 (Sesión 7): tarjeta del tipo de cambio USD → PEN.
///
/// Igual que el clima, la consulta empieza con un botón. La línea «Rates By
/// Exchange Rate API» es la atribución que exige el proveedor para el acceso
/// abierto.
class ExchangeRateCard extends StatelessWidget {
  const ExchangeRateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    void request() =>
        context.read<ExchangeRateBloc>().add(const ExchangeRateRequested());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: BlocBuilder<ExchangeRateBloc, ExchangeRateState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: scheme.secondaryContainer,
                      child: Icon(
                        Icons.currency_exchange_rounded,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tipo de cambio',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Dólar estadounidense → sol peruano',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                switch (state) {
                  ExchangeRateInitial() => FilledButton.tonalIcon(
                    key: const Key('exchange_refresh'),
                    onPressed: request,
                    icon: const Icon(Icons.currency_exchange_rounded),
                    label: const Text('Consultar tipo de cambio'),
                  ),
                  ExchangeRateLoading() => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  ExchangeRateReady(:final rate) => _ReadyRate(
                    rate: rate,
                    onRefresh: request,
                  ),
                  ExchangeRateFailure(:final message) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.cloud_off_rounded, color: scheme.error),
                          const SizedBox(width: 8),
                          Expanded(child: Text(message)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        key: const Key('exchange_retry'),
                        onPressed: request,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                },
                const SizedBox(height: 10),
                Text(
                  'Rates By Exchange Rate API · exchangerate-api.com',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReadyRate extends StatelessWidget {
  const _ReadyRate({required this.rate, required this.onRefresh});

  final ExchangeRate rate;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final local = rate.updatedAt.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    final date = '${two(local.day)}/${two(local.month)}/${local.year}';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'S/ ${rate.rate.toStringAsFixed(3)}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text('por 1 ${rate.base} · actualizado el $date'),
            ],
          ),
        ),
        IconButton(
          key: const Key('exchange_refresh'),
          tooltip: 'Actualizar tipo de cambio',
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}
