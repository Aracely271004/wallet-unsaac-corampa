/// Rutas nombradas de Wallet UNSAAC.
///
/// Centralizar las rutas evita cadenas mágicas repartidas por la app y facilita
/// que las pruebas naveguen por nombre.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';

  /// Sesión 8: pestaña «Panel», segunda rama del shell.
  static const String dashboard = '/dashboard';
  static const String movementDetail = '/movement/:id';

  /// Sesión 6 · Reto 3: papelera (privada, fuera del shell).
  static const String trash = '/trash';

  /// Reto 3: tercera rama del shell y su subruta con parámetro. La subruta es
  /// relativa porque se declara dentro de `/settings`.
  static const String settings = '/settings';
  static const String sectionParam = 'section';
  static const String settingsSection = ':$sectionParam';

  static const String splashName = 'splash';
  static const String loginName = 'login';
  static const String registerName = 'register';
  static const String homeName = 'home';
  static const String profileName = 'profile';
  static const String dashboardName = 'dashboard';
  static const String movementDetailName = 'movementDetail';
  static const String trashName = 'trash';
  static const String settingsName = 'settings';
  static const String settingsSectionName = 'settingsSection';
}
