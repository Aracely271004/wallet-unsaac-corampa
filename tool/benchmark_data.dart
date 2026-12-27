// Reto 2 (Sesión 9): datos sintéticos para medir DashboardCalculator.
//
// Genera movimientos deterministas (siempre los mismos para la misma
// cantidad) repartidos en doce meses, ocho categorías y los dos tipos.
// Lo usan tool/benchmark_dashboard.dart y su prueba.
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

const List<String> benchmarkCategories = [
  'Alimentación',
  'Transporte',
  'Educación',
  'Servicios',
  'Salud',
  'Ocio',
  'Trabajo',
  'Beca',
];

WalletSummary benchmarkSummary(int count) {
  final start = DateTime(2026, 1, 1);
  return WalletSummary(
    movements: [
      for (var i = 0; i < count; i++)
        Movement(
          id: 'bench-$i',
          title: 'Movimiento $i',
          category: benchmarkCategories[i % benchmarkCategories.length],
          // Montos entre 1.00 y 500.99, sin aleatoriedad.
          amount: 1 + (i * 37 % 500) + (i % 100) / 100,
          type: i % 3 == 0 ? MovementType.income : MovementType.expense,
          // Repartidos de forma pareja a lo largo de 2026.
          date: start.add(Duration(minutes: i * 525600 ~/ count)),
        ),
    ],
  );
}
