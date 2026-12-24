import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:wallet_unsaac/core/config/api_config.dart';
import 'package:wallet_unsaac/features/exchange_rate/data/exchange_rate_mapper.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/failures/exchange_rate_failure.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/repositories/exchange_rate_repository.dart';

/// Reto 1 (Sesión 7): cliente REST de ExchangeRate-API (acceso abierto).
///
/// Misma política que el clima: `Uri` construida, `Accept: application/json`,
/// timeout, código HTTP antes de decodificar y un reintento automático solo
/// para red, tiempo agotado o 5xx. Un 429 no se reintenta: el proveedor
/// levanta el límite después de varios minutos.
class HttpExchangeRateRepository implements ExchangeRateRepository {
  HttpExchangeRateRepository({
    http.Client? client,
    Uri? endpoint,
    this.target = ApiConfig.exchangeTargetCurrency,
    this.timeout = const Duration(seconds: 8),
    this.maxRetries = 1,
    this.retryDelay = const Duration(milliseconds: 400),
  }) : _client = client ?? http.Client(),
       _endpoint = endpoint ?? _defaultEndpoint();

  final http.Client _client;
  final Uri _endpoint;
  final String target;
  final Duration timeout;
  final int maxRetries;
  final Duration retryDelay;

  static Uri _defaultEndpoint() {
    final base = Uri.parse(ApiConfig.exchangeRateBaseUrl);
    return base.replace(
      path: '${base.path}/v6/latest/${ApiConfig.exchangeBaseCurrency}',
    );
  }

  @override
  Future<ExchangeRate> fetchRate() async {
    Object? lastError;
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await _fetchOnce();
      } on ExchangeRateException catch (error) {
        lastError = error;
        final retriable =
            error.reason == ExchangeRateFailureReason.network ||
            error.reason == ExchangeRateFailureReason.timeout ||
            error.reason == ExchangeRateFailureReason.server;
        if (!retriable || attempt == maxRetries) rethrow;
        if (retryDelay > Duration.zero) await Future<void>.delayed(retryDelay);
      }
    }
    throw lastError!;
  }

  Future<ExchangeRate> _fetchOnce() async {
    try {
      final response = await _client
          .get(_endpoint, headers: const {'Accept': 'application/json'})
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _statusError(response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ExchangeRateException(
          ExchangeRateFailureReason.invalidResponse,
          ExchangeRateMessages.invalidResponse,
        );
      }
      return ExchangeRateMapper.fromJson(decoded, target: target);
    } on ExchangeRateException {
      rethrow;
    } on TimeoutException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.timeout,
        ExchangeRateMessages.timeout,
      );
    } on SocketException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.network,
        ExchangeRateMessages.network,
      );
    } on http.ClientException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.network,
        ExchangeRateMessages.network,
      );
    } on FormatException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.invalidResponse,
        ExchangeRateMessages.invalidResponse,
      );
    }
  }

  ExchangeRateException _statusError(int status) {
    if (status == 404) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.notFound,
        ExchangeRateMessages.notFound,
      );
    }
    if (status == 429) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.rateLimited,
        ExchangeRateMessages.rateLimited,
      );
    }
    if (status >= 500) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.server,
        ExchangeRateMessages.server,
      );
    }
    return ExchangeRateException(
      ExchangeRateFailureReason.unknown,
      '${ExchangeRateMessages.unknown} (HTTP $status)',
    );
  }
}
