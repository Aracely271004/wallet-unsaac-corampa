/// Sesión 7: configuración de servicios externos leída en tiempo de
/// compilación.
///
/// Los valores se inyectan con `--dart-define`; nunca se escriben en el
/// repositorio. Open-Meteo no requiere clave, pero el mecanismo queda listo
/// para un servicio que sí la necesite.
///
/// `String.fromEnvironment` devuelve el valor de compilación o el valor por
/// defecto: no lee un archivo `.env` en tiempo de ejecución.
abstract final class ApiConfig {
  static const String openMeteoBaseUrl = String.fromEnvironment(
    'OPEN_METEO_BASE_URL',
    defaultValue: 'https://api.open-meteo.com',
  );

  static const String openMeteoApiKey = String.fromEnvironment(
    'OPEN_METEO_API_KEY',
    defaultValue: '',
  );

  static const double cuscoLatitude = -13.5318;
  static const double cuscoLongitude = -71.9675;
  static const String cuscoName = 'Cusco';

  /// Reto 1: segunda fuente REST, tipo de cambio de ExchangeRate-API (acceso
  /// abierto, sin clave). Datos: https://www.exchangerate-api.com/docs/free
  static const String exchangeRateBaseUrl = String.fromEnvironment(
    'EXCHANGE_RATE_BASE_URL',
    defaultValue: 'https://open.er-api.com',
  );

  /// Reto 3: servicio autenticado. Con `EXCHANGE_RATE_API_KEY` la app usa el
  /// endpoint con clave de ExchangeRate-API y la envía en
  /// `Authorization: Bearer`, nunca en la URL. Sin clave, vuelve al acceso
  /// abierto. La clave no se escribe aquí ni en el README.
  static const String exchangeRateApiKey = String.fromEnvironment(
    'EXCHANGE_RATE_API_KEY',
    defaultValue: '',
  );
  static const String exchangeRateKeyedBaseUrl =
      'https://v6.exchangerate-api.com';

  static const String exchangeBaseCurrency = 'USD';
  static const String exchangeTargetCurrency = 'PEN';
}
