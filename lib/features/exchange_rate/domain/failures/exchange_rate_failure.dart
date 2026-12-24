/// Reto 1 (Sesión 7): motivos por los que la consulta del tipo de cambio
/// puede fallar. Sigue la misma taxonomía que el clima, más `rateLimited`
/// (429): ExchangeRate-API limita las consultas por IP.
///
/// Reto 3: `unauthorized` (401 o `invalid-key`) y `forbidden` (403 o
/// `inactive-account`) tienen mensajes propios y nunca se reintentan: con la
/// misma credencial, el resultado sería el mismo.
enum ExchangeRateFailureReason {
  network,
  timeout,
  unauthorized,
  forbidden,
  rateLimited,
  notFound,
  server,
  invalidResponse,
  unknown,
}

class ExchangeRateException implements Exception {
  const ExchangeRateException(this.reason, this.message);

  final ExchangeRateFailureReason reason;
  final String message;

  @override
  String toString() => 'ExchangeRateException(${reason.name}): $message';
}

/// Mensajes estables para la interfaz.
abstract final class ExchangeRateMessages {
  static const String network =
      'Sin conexión. No se pudo consultar el tipo de cambio.';
  static const String timeout =
      'El servicio de tipo de cambio tardó demasiado. Inténtalo de nuevo.';
  static const String unauthorized =
      'La clave del tipo de cambio no es válida o no se envió. '
      'Revisa la clave configurada.';
  static const String forbidden =
      'La clave fue reconocida, pero no tiene permiso: confirma la cuenta '
      'del proveedor o revisa su plan.';
  static const String rateLimited =
      'Se hicieron demasiadas consultas. Espera unos minutos e inténtalo.';
  static const String notFound = 'La moneda solicitada no está disponible.';
  static const String server =
      'El servicio de tipo de cambio no está disponible en este momento.';
  static const String invalidResponse =
      'La respuesta del tipo de cambio no tiene el formato esperado.';
  static const String unknown =
      'Ocurrió un error inesperado al consultar el tipo de cambio.';
}
