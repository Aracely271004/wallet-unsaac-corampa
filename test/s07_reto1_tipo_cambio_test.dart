import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/features/exchange_rate/data/repositories/http_exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/failures/exchange_rate_failure.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/repositories/exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_bloc.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_event.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_state.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/widgets/exchange_rate_card.dart';

/// Respuesta del acceso abierto de ExchangeRate-API reducida a lo que usa el
/// mapper (`open.er-api.com/v6/latest/USD`).
const _json = {
  'result': 'success',
  'base_code': 'USD',
  'time_last_update_unix': 1796601600, // 2026-12-07 00:00 UTC
  'rates': {'USD': 1, 'PEN': 3.4839, 'EUR': 0.9343},
};

final ExchangeRate _rate = ExchangeRate(
  base: 'USD',
  target: 'PEN',
  rate: 3.4839,
  updatedAt: DateTime.utc(2026, 12, 7),
);

HttpExchangeRateRepository _repository(MockClient client) =>
    HttpExchangeRateRepository(
      client: client,
      endpoint: Uri.parse('https://example.test/v6/latest/USD'),
      timeout: const Duration(milliseconds: 120),
      retryDelay: Duration.zero,
    );

Matcher _failsWith(ExchangeRateFailureReason reason) => throwsA(
  isA<ExchangeRateException>().having((e) => e.reason, 'reason', reason),
);

class _FakeExchangeRateRepository implements ExchangeRateRepository {
  ExchangeRate? result;
  ExchangeRateException? error;
  int calls = 0;

  @override
  Future<ExchangeRate> fetchRate() async {
    calls++;
    final failure = error;
    if (failure != null) throw failure;
    return result!;
  }
}

void main() {
  group('Reto 1 · HttpExchangeRateRepository', () {
    test('decodifica el tipo de cambio USD → PEN', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode(_json), 200),
      );
      final rate = await _repository(client).fetchRate();

      expect(rate, _rate);
      expect(rate.updatedAt.isUtc, isTrue);
    });

    test('acepta conversion_rates del endpoint con clave', () async {
      final keyed = {
        ...(Map<String, dynamic>.of(_json)..remove('rates')),
        'conversion_rates': {'PEN': 3.5},
      };
      final client = MockClient(
        (_) async => http.Response(jsonEncode(keyed), 200),
      );
      final rate = await _repository(client).fetchRate();
      expect(rate.rate, 3.5);
    });

    test('reintenta un 503 y luego falla con error de servidor', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('caído', 503);
      });

      await expectLater(
        _repository(client).fetchRate(),
        _failsWith(ExchangeRateFailureReason.server),
      );
      expect(calls, 2);
    });

    test('no reintenta un 429 (límite de consultas)', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('too many', 429);
      });

      await expectLater(
        _repository(client).fetchRate(),
        _failsWith(ExchangeRateFailureReason.rateLimited),
      );
      expect(calls, 1);
    });

    test('traduce "result": "error" del proveedor', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'result': 'error', 'error-type': 'unsupported-code'}),
          200,
        ),
      );
      await expectLater(
        _repository(client).fetchRate(),
        _failsWith(ExchangeRateFailureReason.notFound),
      );
    });

    test('traduce un JSON sin tasas como respuesta inválida', () async {
      final client = MockClient(
        (_) async => http.Response('{"result": "success"}', 200),
      );
      await expectLater(
        _repository(client).fetchRate(),
        _failsWith(ExchangeRateFailureReason.invalidResponse),
      );
    });
  });

  group('Reto 1 · ExchangeRateBloc', () {
    blocTest<ExchangeRateBloc, ExchangeRateState>(
      'consulta y emite carga y tipo de cambio',
      build: () => ExchangeRateBloc(
        repository: _FakeExchangeRateRepository()..result = _rate,
      ),
      act: (bloc) => bloc.add(const ExchangeRateRequested()),
      expect: () => [const ExchangeRateLoading(), ExchangeRateReady(_rate)],
    );

    blocTest<ExchangeRateBloc, ExchangeRateState>(
      'emite el error traducido',
      build: () => ExchangeRateBloc(
        repository: _FakeExchangeRateRepository()
          ..error = const ExchangeRateException(
            ExchangeRateFailureReason.network,
            ExchangeRateMessages.network,
          ),
      ),
      act: (bloc) => bloc.add(const ExchangeRateRequested()),
      expect: () => [
        const ExchangeRateLoading(),
        const ExchangeRateFailure(
          ExchangeRateMessages.network,
          ExchangeRateFailureReason.network,
        ),
      ],
    );
  });

  testWidgets('Reto 1 · la tarjeta muestra el error, reintenta y atribuye', (
    tester,
  ) async {
    final repository = _FakeExchangeRateRepository()
      ..error = const ExchangeRateException(
        ExchangeRateFailureReason.network,
        ExchangeRateMessages.network,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ExchangeRateBloc>(
          create: (_) => ExchangeRateBloc(repository: repository),
          child: const Scaffold(body: ExchangeRateCard()),
        ),
      ),
    );

    expect(find.textContaining('Rates By Exchange Rate API'), findsOneWidget);
    await tester.tap(find.byKey(const Key('exchange_refresh')));
    await tester.pumpAndSettle();
    expect(find.text(ExchangeRateMessages.network), findsOneWidget);

    repository
      ..error = null
      ..result = _rate;
    await tester.tap(find.byKey(const Key('exchange_retry')));
    await tester.pumpAndSettle();
    expect(find.text('S/ 3.484'), findsOneWidget);
    expect(find.textContaining('por 1 USD'), findsOneWidget);
    expect(repository.calls, 2);
  });
}
