import 'package:wallet_unsaac/features/exchange_rate/domain/entities/exchange_rate.dart';

/// Reto 1 (Sesión 7): contrato del tipo de cambio. Independiente del clima y
/// de Firestore. Si la consulta falla, lanza `ExchangeRateException`.
abstract interface class ExchangeRateRepository {
  Future<ExchangeRate> fetchRate();
}
