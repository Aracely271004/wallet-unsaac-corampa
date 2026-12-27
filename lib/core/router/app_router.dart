import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/router/go_router_refresh_stream.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/register_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/route_error_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/splash_page.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/navigation/presentation/pages/profile_page.dart';
import 'package:wallet_unsaac/features/navigation/presentation/widgets/shell_scaffold.dart';
import 'package:wallet_unsaac/features/settings/presentation/pages/settings_page.dart';
import 'package:wallet_unsaac/features/settings/presentation/pages/settings_section_page.dart';
import 'package:wallet_unsaac/features/settings/presentation/settings_section.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/movement_detail_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/trash_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Configuración declarativa de rutas y guardián de sesión.
///
/// El `redirect` es la única autoridad de acceso: si no hay sesión, cualquier
/// ruta privada termina en `/login`; si hay sesión, `/login`, `/register` y
/// `/splash` terminan en `/home`.
class AppRouter {
  AppRouter({required this._authBloc, required this._firebaseStatus}) {
    _refresh = GoRouterRefreshStream(_authBloc.stream);
    router = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _refresh,
      redirect: _redirect,
      routes: _routes(),
      errorBuilder: (context, state) =>
          RouteErrorPage(location: state.uri.toString()),
    );
  }

  final AuthBloc _authBloc;
  final FirebaseStatus _firebaseStatus;

  late final GoRouter router;
  late final GoRouterRefreshStream _refresh;

  /// Decide la ruta efectiva después de cada evento de autenticación.
  String? _redirect(BuildContext context, GoRouterState state) {
    final authState = _authBloc.state;
    final location = state.matchedLocation;
    final isSplash = location == AppRoutes.splash;
    final isAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;

    // Reto 1: destino pendiente. Un enlace profundo que llega antes de
    // resolver la sesión (o sin sesión) viaja en `?from=` por /splash y
    // /login, y se recupera al autenticarse.
    final pending = (isSplash || isAuthPage)
        ? safeFrom(state.uri.queryParameters['from'])
        : safeFrom(internalLocation(state.uri));

    if (authState is AuthInitial) {
      return isSplash ? null : withFrom(AppRoutes.splash, pending);
    }

    // Loading puede ser el arranque o el envío de un formulario. En ambos
    // casos se conserva la pantalla actual; el botón del formulario muestra
    // la carga.
    if (authState is AuthLoading) return null;

    if (authState is AuthAuthenticated) {
      return (isSplash || isAuthPage) ? (pending ?? AppRoutes.home) : null;
    }

    if (authState is AuthUnauthenticated) {
      return isAuthPage ? null : withFrom(AppRoutes.login, pending);
    }

    return null;
  }

  /// Reto 1: solo acepta rutas internas (`/algo`). Rechaza URLs externas o
  /// `//host` para no convertir `from` en una redirección abierta, y descarta
  /// las rutas públicas y `/home`, que ya es el destino por defecto.
  @visibleForTesting
  static String? safeFrom(String? value) {
    if (value == null || !value.startsWith('/') || value.startsWith('//')) {
      return null;
    }
    final path = Uri.tryParse(value)?.path;
    if (path == null ||
        path == AppRoutes.home ||
        path == AppRoutes.splash ||
        path == AppRoutes.login ||
        path == AppRoutes.register) {
      return null;
    }
    return value;
  }

  /// Reto 1: un enlace que llega con la app abierta trae la URI completa
  /// (`wallet://unsaac/movement/tx-001`); para `from` se usa solo la ruta
  /// interna y su consulta.
  @visibleForTesting
  static String internalLocation(Uri uri) =>
      uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
  /// Reto 1: agrega `?from=` solo cuando hay un destino pendiente.
  @visibleForTesting
  static String withFrom(String base, String? from) {
    if (from == null) return base;
    return Uri(path: base, queryParameters: {'from': from}).toString();
  }

  List<RouteBase> _routes() {
    return [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) =>
            LoginPage(showDemoHint: !_firebaseStatus.isReady),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterPage(),
      ),
      // El detalle va fuera del shell: se abre a pantalla completa, sobre la
      // barra inferior, con su botón de volver.
      GoRoute(
        path: AppRoutes.movementDetail,
        name: AppRoutes.movementDetailName,
        builder: (context, state) =>
            MovementDetailPage(id: state.pathParameters['id'] ?? ''),
      ),
      // Sesión 6 · Reto 3: la papelera también queda fuera del shell; el
      // guardián la protege igual que cualquier ruta privada.
      GoRoute(
        path: AppRoutes.trash,
        name: AppRoutes.trashName,
        builder: (context, state) => const TrashPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: AppRoutes.homeName,
                builder: (context, state) =>
                    WalletHomePage(firebaseStatus: _firebaseStatus),
              ),
            ],
          ),
          // Sesión 8: el panel es la segunda rama. Observa el mismo
          // MovementsBloc de la billetera; el shell conserva su filtro al
          // cambiar de pestaña.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
          // Reto 3: tercera rama. StatefulShellRoute.indexedStack conserva
          // la subruta abierta al cambiar de pestaña.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: AppRoutes.settingsName,
                builder: (context, state) => const SettingsPage(),
                routes: [
                  GoRoute(
                    path: AppRoutes.settingsSection,
                    name: AppRoutes.settingsSectionName,
                    // La ruta valida el parámetro: una sección desconocida
                    // muestra la página de error con salida.
                    builder: (context, state) {
                      final slug = state.pathParameters[AppRoutes.sectionParam];
                      final section = SettingsSection.fromSlug(slug);
                      if (section == null) {
                        return RouteErrorPage(
                          location: state.uri.toString(),
                          message: 'La sección de ajustes «$slug» no existe.',
                        );
                      }
                      return SettingsSectionPage(section: section);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ];
  }

  void dispose() {
    _refresh.dispose();
    router.dispose();
  }
}
