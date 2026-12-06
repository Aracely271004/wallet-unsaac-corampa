import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';

/// Página que `errorBuilder` muestra cuando ninguna ruta coincide.
///
/// Explica el problema en lenguaje humano y ofrece salidas. No muestra la
/// excepción de GoRouter ni trazas internas: solo la ruta que se pidió.
class RouteErrorPage extends StatelessWidget {
  const RouteErrorPage({
    super.key,
    required this.location,
    this.message = 'La dirección que abriste no existe en la billetera.',
  });

  /// Ruta solicitada, por ejemplo `/ruta-que-no-existe`.
  final String location;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.explore_off_rounded, size: 64, color: scheme.error),
                const SizedBox(height: 16),
                Text(
                  'No pudimos abrir esta pantalla',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  location,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('route_error_home'),
                  onPressed: () => context.goNamed(AppRoutes.homeName),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Ir a la billetera'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('route_error_login'),
                  onPressed: () => context.goNamed(AppRoutes.loginName),
                  child: const Text('Ir al acceso'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
