/// Sesión 10: versión visible de la app.
///
/// Debe coincidir con el `versionName` de `pubspec.yaml` (`version: 10.0.0+10`).
/// La prueba `test/s10_version_test.dart` falla si se cambia uno sin el otro.
abstract final class AppInfo {
  static const String version = '10.0.0';
}
