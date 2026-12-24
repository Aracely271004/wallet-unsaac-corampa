import 'package:wallet_unsaac/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/failures/exchange_rate_failure.dart';

/// Reto 1 (Sesión 7): traduce el JSON de ExchangeRate-API a [ExchangeRate].
///
/// El acceso abierto (`open.er-api.com`) devuelve las tasas en `rates`; el
/// endpoint con clave (`v6.exchangerate-api.com`) las devuelve en
/// `conversion_rates`. El mapper acepta los dos.
abstract final class ExchangeRateMapper {
  static ExchangeRate fromJson(
    Map<String, dynamic> json, {
    required String target,
  }) {
    final bodyError = errorFromBody(json);
    if (bodyError != null) throw bodyError;

    final base = json['base_code'];
    final rates = json['rates'] ?? json['conversion_rates'];
    final updated = json['time_last_update_unix'];
    if (base is! String || rates is! Map<String, dynamic> || updated is! num) {
      throw _invalid;
    }
    final rate = rates[target];
    if (rate == null) {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.notFound,
        ExchangeRateMessages.notFound,
      );
    }
    if (rate is! num || rate <= 0) throw _invalid;

    return ExchangeRate(
      base: base,
      target: target,
      rate: rate.toDouble(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        updated.toInt() * 1000,
        isUtc: true,
      ),
    );
  }

  /// El proveedor informa errores con `"result": "error"` y un
  /// `"error-type"`. Devuelve `null` si el cuerpo no es un error.
  static ExchangeRateException? errorFromBody(Map<String, dynamic> json) {
    if (json['result'] != 'error') return null;
    return switch (json['error-type']) {
      // Reto 3: errores de credencial con su propio mensaje.
      'invalid-key' => const ExchangeRateException(
        ExchangeRateFailureReason.unauthorized,
        ExchangeRateMessages.unauthorized,
      ),
      'inactive-account' => const ExchangeRateException(
        ExchangeRateFailureReason.forbidden,
        ExchangeRateMessages.forbidden,
      ),
      'unsupported-code' => const ExchangeRateException(
        ExchangeRateFailureReason.notFound,
        ExchangeRateMessages.notFound,
      ),
      'quota-reached' => const ExchangeRateException(
        ExchangeRateFailureReason.rateLimited,
        ExchangeRateMessages.rateLimited,
      ),
      _ => _invalid,
    };
  }

  static const ExchangeRateException _invalid = ExchangeRateException(
    ExchangeRateFailureReason.invalidResponse,
    ExchangeRateMessages.invalidResponse,
  );
}
