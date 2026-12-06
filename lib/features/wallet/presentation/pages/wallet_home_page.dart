import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/display_name_dialog.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/edit_movement_dialog.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/firebase_status_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/seed_color_sheet.dart';

/// Pantalla principal de Wallet UNSAAC.
///
/// Sesión 2: la pantalla no llama al repositorio ni guarda datos en un
/// `setState`. Escucha a [MovementsBloc], traduce cada estado a una vista con
/// un `switch` exhaustivo y envía intenciones (eventos) cuando el usuario
/// actúa.
class WalletHomePage extends StatelessWidget {
  const WalletHomePage({super.key, required this.firebaseStatus});

  final FirebaseStatus firebaseStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        // Reto 2 (Sesión 3): inicial y nombre del usuario en la barra. Solo
        // esta parte se reconstruye cuando cambia el usuario.
        title: BlocSelector<AuthBloc, AuthState, AuthUser?>(
          selector: (state) =>
              state is AuthAuthenticated ? state.user : null,
          builder: (context, user) => Row(
            children: [
              Tooltip(
                message: 'Editar nombre',
                child: InkWell(
                  key: const Key('profile_avatar'),
                  customBorder: const CircleBorder(),
                  onTap: user == null
                      ? null
                      : () => _editDisplayName(context, user),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      user?.initial ?? '?',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Wallet UNSAAC',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    if (user != null)
                      Text(
                        user.visibleName,
                        key: const Key('profile_name'),
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Reto 4: abre el selector de color semilla.
          IconButton(
            tooltip: 'Cambiar color del tema',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => SeedColorSheet.show(context),
          ),
          // Reto 1: el icono y el tooltip reflejan el modo actual. Solo este
          // botón se reconstruye cuando cambia `mode`.
          BlocSelector<ThemeCubit, ThemeState, ThemeMode>(
            selector: (state) => state.mode,
            builder: (context, mode) {
              final (icon, tooltip) = switch (mode) {
                ThemeMode.light => (
                  Icons.light_mode_outlined,
                  'Tema claro · cambiar a oscuro',
                ),
                ThemeMode.dark => (
                  Icons.dark_mode_outlined,
                  'Tema oscuro · cambiar a sistema',
                ),
                ThemeMode.system => (
                  Icons.brightness_auto_outlined,
                  'Tema del sistema · cambiar a claro',
                ),
              };
              return IconButton(
                tooltip: tooltip,
                icon: Icon(icon),
                onPressed: () => context.read<ThemeCubit>().toggle(),
              );
            },
          ),
          // Sesión 2: «Vaciar historial». Sesión 3: «Cerrar sesión».
          PopupMenuButton<String>(
            key: const Key('wallet_menu'),
            tooltip: 'Más opciones',
            onSelected: (value) => switch (value) {
              'logout' => _confirmLogout(context),
              _ => _confirmClear(context),
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'clear',
                child: Text('Vaciar historial'),
              ),
              PopupMenuItem<String>(
                key: Key('wallet_logout'),
                value: 'logout',
                child: Text('Cerrar sesión'),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocListener<MovementsBloc, MovementsState>(
        // Reto 3: solo fallos nuevos. El fallo de la carga inicial ya tiene su
        // vista de error con «Reintentar», por eso no repite el mensaje.
        listenWhen: (previous, current) =>
            current is MovementsFailure &&
            previous != current &&
            previous is! MovementsLoading,
        listener: (context, state) {
          if (state is! MovementsFailure) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                action: SnackBarAction(
                  label: 'Reintentar',
                  onPressed: () => context.read<MovementsBloc>().add(
                    const MovementsStarted(),
                  ),
                ),
              ),
            );
        },
        child: BlocBuilder<MovementsBloc, MovementsState>(
          buildWhen: (previous, current) {
            // Reto 3: un fallo de alta o baja no reemplaza la lista por la
            // vista de error; el SnackBar lo comunica.
            if (previous is MovementsReady && current is MovementsFailure) {
              return false;
            }
            // Reto 4: si solo cambió el filtro, el BlocSelector de la lista
            // se encarga y la tarjeta de saldo no se reconstruye.
            if (previous is MovementsReady && current is MovementsReady) {
              return previous.summary != current.summary ||
                  previous.isSaving != current.isSaving;
            }
            return true;
          },
          builder: (context, state) {
            return switch (state) {
              MovementsInitial() || MovementsLoading() => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Cargando el resumen de la billetera',
                ),
              ),
              MovementsFailure(:final message) => _ErrorView(
                message: message,
                onRetry: () => context.read<MovementsBloc>().add(
                  const MovementsStarted(),
                ),
              ),
              // Reto 2 (Sesión 1): la bandera de privacidad viene del
              // PrivacyCubit.
              MovementsReady(:final summary, :final isSaving) =>
                BlocBuilder<PrivacyCubit, PrivacyState>(
                  builder: (context, privacy) => _MovementsView(
                    summary: summary,
                    isSaving: isSaving,
                    hidden: privacy.hidden,
                    firebaseStatus: firebaseStatus,
                    onToggleVisibility: () =>
                        context.read<PrivacyCubit>().toggle(),
                  ),
                ),
            };
          },
        ),
      ),
    );
  }

  /// Reto 2 (Sesión 3): abre el formulario y envía el nombre al AuthBloc.
  Future<void> _editDisplayName(BuildContext context, AuthUser user) async {
    final name = await DisplayNameDialog.show(context, user.displayName ?? '');
    if (!context.mounted) return;
    if (name == null) return;
    context.read<AuthBloc>().add(AuthDisplayNameChanged(name));
  }

  /// Sesión 3: pide confirmación y envía `AuthLogoutRequested`. Si el cierre
  /// falla, el AuthBloc conserva la sesión y la app muestra el mensaje.
  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres salir de tu billetera?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('logout_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (confirmed != true) return;
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  /// Pide confirmación antes de vaciar el historial. `context.mounted` evita
  /// usar un contexto desmontado si el usuario navegó con el diálogo abierto.
  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Vaciar historial'),
        content: const Text(
          'Se eliminarán todos los movimientos. Esta acción no se puede '
          'deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (confirmed != true) return;
    context.read<MovementsBloc>().add(const MovementsCleared());
  }
}

/// Contenido del estado listo: saldo, acciones y movimientos.
class _MovementsView extends StatelessWidget {
  const _MovementsView({
    required this.summary,
    required this.isSaving,
    required this.hidden,
    required this.firebaseStatus,
    required this.onToggleVisibility,
  });

  final WalletSummary summary;

  /// Reto 2: hay un alta en curso.
  final bool isSaving;
  final bool hidden;
  final FirebaseStatus firebaseStatus;
  final VoidCallback onToggleVisibility;

  /// Construye un movimiento de demostración y envía la intención al bloc.
  /// El identificador usa microsegundos para no repetirse.
  void _addDemoMovement(BuildContext context, MovementType type) {
    final now = DateTime.now();
    final isIncome = type == MovementType.income;
    final movement = Movement(
      id: 'tx-${now.microsecondsSinceEpoch}',
      title: isIncome ? 'Ingreso de demostración' : 'Egreso de demostración',
      category: isIncome ? 'Ingreso extra' : 'Alimentación',
      amount: isIncome ? 150 : 25.50,
      type: type,
      date: now,
    );
    context.read<MovementsBloc>().add(MovementAdded(movement));
  }

  /// Reto 1: abre el formulario y, si el usuario guarda un cambio real, envía
  /// la intención. La pantalla no calcula el saldo: lo hace el dominio.
  Future<void> _editMovement(BuildContext context, Movement movement) async {
    final edited = await EditMovementDialog.show(context, movement);
    if (!context.mounted) return;
    if (edited == null || edited == movement) return;
    context.read<MovementsBloc>().add(MovementUpdated(edited));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          'Hola, estudiante UNSAAC',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Este es el resumen de tus finanzas en noviembre de 2026.',
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        BalanceCard(
          summary: summary,
          hideBalance: hidden,
          onToggleVisibility: onToggleVisibility,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                // Reto 2: deshabilitado mientras se guarda, así un doble
                // toque no registra dos movimientos.
                onPressed: isSaving
                    ? null
                    : () => _addDemoMovement(context, MovementType.income),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Ingreso'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isSaving
                    ? null
                    : () => _addDemoMovement(context, MovementType.expense),
                icon: const Icon(Icons.remove_rounded),
                label: const Text('Egreso'),
              ),
            ),
          ],
        ),
        // Reto 2: indicador dentro del estado Ready; la lista no desaparece.
        if (isSaving) const _SavingIndicator(),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: Text(
                'Últimos movimientos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${summary.movements.length} registros',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Reto 4: solo esta parte se reconstruye al cambiar el filtro. Se
        // selecciona el estado Ready sin `isSaving`, así el indicador de
        // guardado tampoco reconstruye la lista.
        BlocSelector<MovementsBloc, MovementsState, MovementsReady?>(
          selector: (state) =>
              state is MovementsReady ? state.copyWith(isSaving: false) : null,
          builder: (context, ready) {
            if (ready == null) return const SizedBox.shrink();
            return _FilteredMovements(
              ready: ready,
              hidden: hidden,
              onEdit: (movement) => _editMovement(context, movement),
            );
          },
        ),
        const SizedBox(height: 12),
        FirebaseStatusCard(status: firebaseStatus),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Datos de demostración · Wallet UNSAAC 2.0.0',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: scheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Revisa la conexión y vuelve a intentarlo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reto 4: selector de filtro y lista de movimientos visibles.
class _FilteredMovements extends StatelessWidget {
  const _FilteredMovements({
    required this.ready,
    required this.hidden,
    required this.onEdit,
  });

  final MovementsReady ready;
  final bool hidden;
  final ValueChanged<Movement> onEdit;

  @override
  Widget build(BuildContext context) {
    final visible = ready.visibleMovements;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<MovementFilter>(
          // Ocupa todo el ancho y reparte los tres segmentos por igual.
          expandedInsets: EdgeInsets.zero,
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: MovementFilter.all,
              label: Text('Todos'),
              tooltip: 'Mostrar todos los movimientos',
            ),
            ButtonSegment(
              value: MovementFilter.income,
              label: Text('Ingresos'),
              tooltip: 'Mostrar solo ingresos',
            ),
            ButtonSegment(
              value: MovementFilter.expense,
              label: Text('Egresos'),
              tooltip: 'Mostrar solo egresos',
            ),
          ],
          selected: {ready.filter},
          onSelectionChanged: (selection) => context.read<MovementsBloc>().add(
            MovementsFilterChanged(selection.first),
          ),
        ),
        const SizedBox(height: 12),
        if (ready.summary.isEmpty)
          const _EmptyMovements()
        else if (visible.isEmpty)
          const _EmptyMovements(message: 'No hay movimientos de este tipo.')
        else
          for (final movement in visible) ...[
            MovementTile(
              movement: movement,
              hideAmount: hidden,
              onDelete: () => context.read<MovementsBloc>().add(
                MovementRemoved(movement.id),
              ),
              onEdit: () => onEdit(movement),
              // Sesión 4: ruta nombrada con parámetro; push conserva la
              // billetera debajo para volver con pop.
              onTap: () => context.pushNamed(
                AppRoutes.movementDetailName,
                pathParameters: {'id': movement.id},
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

/// Reto 2: barra lineal y texto «Guardando…» mientras `isSaving` es `true`.
class _SavingIndicator extends StatelessWidget {
  const _SavingIndicator();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        liveRegion: true,
        label: 'Guardando movimiento',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LinearProgressIndicator(),
              const SizedBox(height: 6),
              Text(
                'Guardando…',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyMovements extends StatelessWidget {
  const _EmptyMovements({
    this.message = 'Todavía no registraste movimientos.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
