import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/dashboard_csv.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

DashboardData _data(List<CategoryTotal> categories) => DashboardData(
  income: 0,
  expenses: 0,
  balance: 0,
  byCategory: categories,
  byMonth: const [],
  movementCount: categories.fold(0, (sum, item) => sum + item.count),
);

void main() {
  group('Reto 3 · DashboardCsv', () {
    test('genera la cabecera y una línea por categoría', () {
      final csv = DashboardCsv.categories(
        _data(const [
          CategoryTotal(category: 'Educación', total: 350, count: 1),
          CategoryTotal(category: 'Transporte', total: 48.5, count: 2),
        ]),
      );

      expect(
        csv,
        'categoria,total,movimientos\n'
        'Educación,350.00,1\n'
        'Transporte,48.50,2\n',
      );
    });

    test('escapa comas y comillas según RFC 4180', () {
      expect(DashboardCsv.field('Comida, bebidas'), '"Comida, bebidas"');
      expect(DashboardCsv.field('Libro "Dart"'), '"Libro ""Dart"""');
      expect(DashboardCsv.field('Servicios'), 'Servicios');
    });

    test('neutraliza fórmulas al inicio de un campo', () {
      expect(DashboardCsv.field('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
      expect(DashboardCsv.field('+51 999'), "'+51 999");
      expect(DashboardCsv.field('@suma'), "'@suma");
    });

    test('solo exporta agregados: sin títulos ni identificadores', () {
      final csv = DashboardCsv.categories(
        _data(const [CategoryTotal(category: 'Beca', total: 450, count: 1)]),
      );

      expect(csv.split('\n').first, DashboardCsv.header);
      expect(csv, isNot(contains('tx-')));
      expect(csv, isNot(contains('Beca de comedor')));
    });
  });

  testWidgets('Reto 3 · «Copiar CSV» lleva el resumen al portapapeles', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<MovementsBloc>(
          create: (_) => MovementsBloc(
            repository: InMemoryWalletRepository(latency: Duration.zero),
          )..add(const MovementsStarted()),
          child: const DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dashboard_export_csv')));
    await tester.pumpAndSettle();

    expect(copied, startsWith('${DashboardCsv.header}\nTrabajo,1200.00,1\n'));
    expect(find.text('Resumen copiado como CSV (7 categorías).'), findsOneWidget);
  });
}
