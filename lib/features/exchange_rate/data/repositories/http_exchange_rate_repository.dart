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
///
/// Reto 3: si hay una clave (`--dart-define=EXCHANGE_RATE_API_KEY=...`), usa
/// el endpoint autenticado y envía `Authorization: Bearer <clave>`. La clave
/// no va en la URL (quedaría en registros de proxies y servidores) ni en los
/// mensajes de error.
class HttpExchangeRateRepository implements ExchangeRateRepository {
  HttpExchangeRateRepository({
    http.Client? client,
    Uri? endpoint,
    String? apiKey,
    this.target = ApiConfig.exchangeTargetCurrency,
    this.timeout = const Duration(seconds: 8),
    this.maxRetries = 1,
    this.retryDelay = const Duration(milliseconds: 400),
  }) : _client = client ?? http.Client(),
       _apiKey = apiKey ?? ApiConfig.exchangeRateApiKey,
       _endpoint =
           endpoint ??
           _defaultEndpoint(
             authenticated: (apiKey ?? ApiConfig.exchangeRateApiKey)
                 .isNotEmpty,
           );

  final http.Client _client;
  final String _apiKey;
  final Uri _endpoint;
  final String target;
  final Duration timeout;
  final int maxRetries;
  final Duration retryDelay;

  /// Reto 3: `true` si las consultas se envían con clave.
  bool get isAuthenticated => _apiKey.isNotEmpty;

  static Uri _defaultEndpoint({required bool authenticated}) {
    final base = Uri.parse(
      authenticated
          ? ApiConfig.exchangeRateKeyedBaseUrl
          : ApiConfig.exchangeRateBaseUrl,
    );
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
          .get(
            _endpoint,
            headers: {
              'Accept': 'application/json',
              if (_apiKey.isNotEmpty) 'Authorization': 'Bearer $_apiKey',
            },
          )
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        // Reto 3: el proveedor explica el motivo en el cuerpo
        // (`invalid-key`, `inactive-account`); si no lo hace, se usa el
        // código HTTP.
        throw _bodyError(response.body) ?? _statusError(response.statusCode);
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

  ExchangeRateException? _bodyError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;
      return ExchangeRateMapper.errorFromBody(decoded);
    } on FormatException {
      return null;
    }
  }

  ExchangeRateException _statusError(int status) {
    if (status == 401) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.unauthorized,
        ExchangeRateMessages.unauthorized,
      );
    }
    if (status == 403) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.forbidden,
        ExchangeRateMessages.forbidden,
      );
    }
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
