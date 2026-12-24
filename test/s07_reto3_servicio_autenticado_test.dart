import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/features/exchange_rate/data/repositories/http_exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/failures/exchange_rate_failure.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_bloc.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/widgets/exchange_rate_card.dart';

/// Clave ficticia: las pruebas nunca usan una clave real.
const _testKey = 'clave-de-prueba-123';

/// Respuesta del endpoint con clave (`conversion_rates`).
const _keyedJson = {
  'result': 'success',
  'base_code': 'USD',
  'time_last_update_unix': 1796601600,
  'conversion_rates': {'PEN': 3.4839},
};

HttpExchangeRateRepository _repository(
  MockClient client, {
  String apiKey = _testKey,
}) => HttpExchangeRateRepository(
  client: client,
  apiKey: apiKey,
  timeout: const Duration(milliseconds: 120),
  retryDelay: Duration.zero,
);

Matcher _failsWith(ExchangeRateFailureReason reason, String message) =>
    throwsA(
      isA<ExchangeRateException>()
          .having((e) => e.reason, 'reason', reason)
          .having((e) => e.message, 'message', message),
    );

void main() {
  group('Reto 3 · servicio autenticado', () {
    test('envía la clave en Authorization: Bearer y nunca en la URL', () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return http.Response(jsonEncode(_keyedJson), 200);
      });
      final repository = _repository(client);

      final rate = await repository.fetchRate();

      expect(rate.rate, 3.4839);
      expect(repository.isAuthenticated, isTrue);
      expect(sent.headers['Authorization'], 'Bearer $_testKey');
      expect(sent.url.host, 'v6.exchangerate-api.com');
      expect(sent.url.path, '/v6/latest/USD');
      expect(sent.url.toString(), isNot(contains(_testKey)));
    });

    test('sin clave usa el acceso abierto y no envía Authorization', () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({..._keyedJson, 'rates': {'PEN': 3.4839}}),
          200,
        );
      });
      final repository = _repository(client, apiKey: '');

      await repository.fetchRate();

      expect(repository.isAuthenticated, isFalse);
      expect(sent.url.host, 'open.er-api.com');
      expect(sent.headers.containsKey('Authorization'), isFalse);
    });

    test('un 401 se traduce a credencial inválida y no se reintenta',
        () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('unauthorized', 401);
      });

      await expectLater(
        _repository(client).fetchRate(),
        _failsWith(
          ExchangeRateFailureReason.unauthorized,
          ExchangeRateMessages.unauthorized,
        ),
      );
      expect(calls, 1);
    });

    test('un 403 se traduce a permiso denegado y no se reintenta', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('forbidden', 403);
      });

      await expectLater(
        _repository(client).fetchRate(),
        _failsWith(
          ExchangeRateFailureReason.forbidden,
          ExchangeRateMessages.forbidden,
        ),
      );
      expect(calls, 1);
    });

    test('lee invalid-key e inactive-account del cuerpo del proveedor',
        () async {
      MockClient bodyError(String type, int status) => MockClient(
        (_) async => http.Response(
          jsonEncode({'result': 'error', 'error-type': type}),
          status,
        ),
      );

      await expectLater(
        _repository(bodyError('invalid-key', 403)).fetchRate(),
        _failsWith(
          ExchangeRateFailureReason.unauthorized,
          ExchangeRateMessages.unauthorized,
        ),
      );
      await expectLater(
        _repository(bodyError('inactive-account', 200)).fetchRate(),
        _failsWith(
          ExchangeRateFailureReason.forbidden,
          ExchangeRateMessages.forbidden,
        ),
      );
    });

    test('el mensaje de error no revela la clave', () async {
      final client = MockClient((_) async => http.Response('', 401));
      try {
        await _repository(client).fetchRate();
        fail('debía lanzar ExchangeRateException');
      } on ExchangeRateException catch (error) {
        expect(error.toString(), isNot(contains(_testKey)));
      }
    });
  });

  testWidgets('Reto 3 · la tarjeta muestra el error de credencial', (
    tester,
  ) async {
    final client = MockClient((_) async => http.Response('', 401));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ExchangeRateBloc>(
          create: (_) => ExchangeRateBloc(repository: _repository(client)),
          child: const Scaffold(body: ExchangeRateCard()),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('exchange_refresh')));
    await tester.pumpAndSettle();

    expect(find.text(ExchangeRateMessages.unauthorized), findsOneWidget);
    expect(find.byKey(const Key('exchange_retry')), findsOneWidget);
  });
}
