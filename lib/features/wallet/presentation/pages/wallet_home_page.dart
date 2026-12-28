import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/config/app_info.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/display_name_dialog.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/widgets/exchange_rate_card.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/firebase_status_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_form_sheet.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/seed_color_sheet.dart';
import 'package:wallet_unsaac/features/weather/presentation/widgets/weather_card.dart';

/// Pantalla principal de Wallet UNSAAC.
///
/// Sesión 2: la pantalla no llama al repositorio ni guarda datos en un
/// `setState`. Escucha a [MovementsBloc], traduce cada estado a una vista con
/// un `switch` exhaustivo y envía intenciones (eventos) cuando el usuario
/// actúa.
///
/// Sesión 6: CRUD completo. «Nueva transacción» y el lápiz de cada fila abren
/// el mismo formulario; eliminar pide confirmación; la lista es un
/// `ListView.builder` con claves estables; los estados de carga, vacío, datos
/// y error se distinguen.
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
              // Reto 3 (Sesión 6): la papelera es una ruta privada.
              'trash' => context.pushNamed(AppRoutes.trashName),
              _ => _confirmClear(context),
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                key: Key('wallet_trash'),
                value: 'trash',
                child: Text('Papelera'),
              ),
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
      // Sesión 6: botón siempre visible para crear. Solo existe cuando hay
      // un resumen listo; mientras se guarda queda deshabilitado.
      floatingActionButton:
          BlocSelector<MovementsBloc, MovementsState, bool?>(
            selector: (state) =>
                state is MovementsReady ? state.isSaving : null,
            builder: (context, isSaving) {
              if (isSaving == null) return const SizedBox.shrink();
              return FloatingActionButton.extended(
                key: const Key('add_movement'),
                tooltip: 'Registrar una transacción',
                onPressed: isSaving ? null : () => _openMovementForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nueva transacción'),
              );
            },
          ),
      // Sesión 6: BlocConsumer = BlocListener (SnackBar) + BlocBuilder (vista).
      body: BlocConsumer<MovementsBloc, MovementsState>(
        // Reto 3 (Sesión 2): solo fallos nuevos. El fallo de la carga inicial
        // ya tiene su vista de error con «Reintentar», por eso no repite el
        // mensaje.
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
        // Un fallo de alta, edición o baja no reemplaza la lista por la vista
        // de error: el SnackBar lo comunica y el bloc vuelve a Ready.
        buildWhen: (previous, current) =>
            !(previous is MovementsReady && current is MovementsFailure),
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
            final MovementsReady ready =>
              BlocBuilder<PrivacyCubit, PrivacyState>(
                builder: (context, privacy) => _MovementsView(
                  ready: ready,
                  hidden: privacy.hidden,
                  firebaseStatus: firebaseStatus,
                  onAdd: () => _openMovementForm(context),
                  onEdit: (movement) =>
                      _openMovementForm(context, movement: movement),
                  onDelete: (movement) => _confirmDelete(context, movement),
                ),
              ),
          };
        },
      ),
    );
  }

  /// Sesión 6: abre el formulario. Sin movimiento es un alta; con
  /// movimiento, una edición. Si el usuario no cambió nada, no se envía nada.
  Future<void> _openMovementForm(
    BuildContext context, {
    Movement? movement,
  }) async {
    final result = await MovementFormSheet.show(context, movement: movement);
    if (!context.mounted) return;
    if (result == null || result == movement) return;
    context.read<MovementsBloc>().add(
      movement == null ? MovementAdded(result) : MovementUpdated(result),
    );
  }

  /// Sesión 6: una acción destructiva no se ejecuta con un solo toque. Solo
  /// si el usuario confirma se envía `MovementRemoved`.
  Future<void> _confirmDelete(BuildContext context, Movement movement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar movimiento?'),
        content: Text(
          // Reto 3 (Sesión 6): es un borrado lógico; se puede deshacer.
          '«${movement.title}» irá a la papelera y dejará de contar en el '
          'saldo. Puedes restaurarlo desde el menú ⋮ › Papelera.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('delete_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (confirmed != true) return;
    context.read<MovementsBloc>().add(MovementRemoved(movement.id));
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

/// Contenido del estado listo: saldo, filtro y movimientos.
///
/// Sesión 6: las filas de movimientos se construyen con `ListView.builder`,
/// cada una con una `ValueKey` estable (el id). Va dentro de la lista de la
/// pantalla, con `shrinkWrap`, como en la guía.
class _MovementsView extends StatelessWidget {
  const _MovementsView({
    required this.ready,
    required this.hidden,
    required this.firebaseStatus,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final MovementsReady ready;
  final bool hidden;
  final FirebaseStatus firebaseStatus;
  final VoidCallback onAdd;
  final ValueChanged<Movement> onEdit;
  final ValueChanged<Movement> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = ready.summary;
    final visible = ready.visibleMovements;

    final header = <Widget>[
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
      // Sesión 9 (DevTools): `const` para que esta vista no la reconstruya
      // al buscar o filtrar; la sección escucha sola el resumen y la
      // privacidad.
      const _BalanceSection(),
      // Reto 2 (Sesión 2): indicador dentro del estado Ready.
      if (ready.isSaving) const _SavingIndicator(),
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
      // Sesión 6: búsqueda, filtro y filas van en un mismo bloque, así el
      // bloque empieza en la parte visible y las filas se construyen con él.
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Reto 2 (Sesión 6): búsqueda por título o categoría.
          _SearchField(query: ready.query),
          const SizedBox(height: 8),
          _FilterSelector(filter: ready.filter),
          const SizedBox(height: 12),
          // Sesión 6: vacío no es error. Explica y ofrece la acción de crear.
          // Reto 2: el estado vacío de la billetera tiene prioridad sobre el de
          // la búsqueda, así un filtro nunca lo oculta.
          if (summary.isEmpty)
            _EmptyMovements(
              key: const Key('empty_movements'),
              actionKey: const Key('empty_add_movement'),
              actionLabel: 'Registrar mi primer movimiento',
              onAction: onAdd,
            )
          else if (visible.isEmpty && ready.query.trim().isNotEmpty)
            _EmptyMovements(
              key: const Key('empty_filtered'),
              message: 'Ningún movimiento coincide con «${ready.query.trim()}».',
              icon: Icons.search_off_rounded,
              actionKey: const Key('clear_search'),
              actionLabel: 'Limpiar búsqueda',
              onAction: () => context.read<MovementsBloc>().add(
                const MovementsQueryChanged(''),
              ),
            )
          else if (visible.isEmpty)
            const _EmptyMovements(
              key: Key('empty_filtered'),
              message: 'No hay movimientos de este tipo.',
            )
          else
            // Sesión 6: filas con ListView.builder y una clave estable por id.
            // shrinkWrap + NeverScrollableScrollPhysics: la lista exterior se
            // encarga del desplazamiento, porque arriba están el saldo, la
            // búsqueda y el filtro.
            ListView.builder(
              key: const Key('movements_list'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: visible.length,
              itemBuilder: (context, index) {
                final movement = visible[index];
                return Padding(
                  // Clave estable: el id, nunca el índice.
                  key: ValueKey('movement_${movement.id}'),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MovementTile(
                    movement: movement,
                    hideAmount: hidden,
                    onEdit: () => onEdit(movement),
                    onDelete: () => onDelete(movement),
                    // Sesión 4: ruta nombrada con parámetro; push conserva la
                    // billetera debajo para volver con pop.
                    onTap: () => context.pushNamed(
                      AppRoutes.movementDetailName,
                      pathParameters: {'id': movement.id},
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    ];

    final footer = <Widget>[
      const SizedBox(height: 12),
      // Sesión 7: el clima va después de los movimientos y antes de la
      // tarjeta de Firebase. Escucha WeatherBloc, no MovementsBloc.
      const WeatherCard(),
      const SizedBox(height: 16),
      // Reto 1 (Sesión 7): segunda fuente REST, con su propio bloc.
      const ExchangeRateCard(),
      const SizedBox(height: 16),
      FirebaseStatusCard(status: firebaseStatus),
      const SizedBox(height: 16),
      Center(
        child: Text(
          firebaseStatus.isReady
              ? 'Datos en Cloud Firestore · Wallet UNSAAC ${AppInfo.version}'
              : 'Datos de demostración · Wallet UNSAAC ${AppInfo.version}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ];

    return ListView(
      // Espacio inferior para que el botón flotante no tape la última fila.
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      children: [
        ...header,
        ...footer,
      ],
    );
  }
}

/// Sesión 9: tarjeta de saldo que solo se reconstruye cuando cambia el
/// resumen o la privacidad.
///
/// Antes, el `BlocSelector` vivía dentro de `_MovementsView`: cada letra de
/// la búsqueda reconstruía la vista y, con ella, el `BalanceCard` (Rebuild
/// Stats: 7 de 7). Al ser `const`, el padre entrega siempre la misma
/// instancia y Flutter omite su `build`.
class _BalanceSection extends StatelessWidget {
  const _BalanceSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovementsBloc, MovementsState>(
      // Un fallo pasajero no cambia el saldo mostrado: solo se reconstruye
      // con un resumen nuevo.
      buildWhen: (previous, current) =>
          current is MovementsReady &&
          (previous is! MovementsReady ||
              !identical(previous.summary, current.summary)),
      builder: (context, state) {
        if (state is! MovementsReady) return const SizedBox.shrink();
        final WalletSummary summary = state.summary;
        return BlocSelector<PrivacyCubit, PrivacyState, bool>(
          selector: (privacy) => privacy.hidden,
          builder: (context, hidden) => BalanceCard(
            summary: summary,
            hideBalance: hidden,
            onToggleVisibility: () => context.read<PrivacyCubit>().toggle(),
          ),
        );
      },
    );
  }
}

/// Reto 2 (Sesión 6): campo de búsqueda. Guarda su propio controlador para
/// no perder el cursor, pero el texto vive en el estado del bloc: si el bloc
/// limpia la búsqueda («Limpiar búsqueda»), el campo se sincroniza.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.query});

  final String query;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.query,
  );

  @override
  void didUpdateWidget(covariant _SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _controller.text) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String value) =>
      context.read<MovementsBloc>().add(MovementsQueryChanged(value));

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('movement_search'),
      controller: _controller,
      onChanged: _changed,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Buscar por título o categoría',
        prefixIcon: const Icon(Icons.search_rounded),
        isDense: true,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        suffixIcon: widget.query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpiar búsqueda',
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _controller.clear();
                  _changed('');
                },
              ),
      ),
    );
  }
}

/// Reto 4 (Sesión 2): filtro por tipo. Cambiarlo no consulta el repositorio.
class _FilterSelector extends StatelessWidget {
  const _FilterSelector({required this.filter});

  final MovementFilter filter;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<MovementFilter>(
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
      selected: {filter},
      onSelectionChanged: (selection) => context.read<MovementsBloc>().add(
        MovementsFilterChanged(selection.first),
      ),
    );
  }
}

/// Sesión 6: estado de error con explicación y reintento.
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

/// Reto 2 (Sesión 2): barra lineal y texto «Guardando…» mientras `isSaving`
/// es `true`.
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

/// Sesión 6: estado vacío. Con [onAction], ofrece la acción para salir de él.
class _EmptyMovements extends StatelessWidget {
  const _EmptyMovements({
    super.key,
    this.message = 'Todavía no registraste movimientos.',
    this.icon = Icons.receipt_long_outlined,
    this.actionKey,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final Key? actionKey;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final action = onAction;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: actionKey,
                onPressed: action,
                icon: const Icon(Icons.add_rounded),
                label: Text(actionLabel ?? 'Registrar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
