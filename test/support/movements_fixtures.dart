import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';

/// Datos compartidos por las pruebas de los retos. Es la misma semilla
/// determinista del taller: un ingreso de 1200 y un egreso de 48 (saldo 1152).
final Movement income = Movement(
  id: 'tx-001',
  title: 'Sueldo de prácticas',
  category: 'Trabajo',
  amount: 1200,
  type: MovementType.income,
  date: DateTime(2026, 11, 2),
);

final Movement expense = Movement(
  id: 'tx-002',
  title: 'Pasajes al campus',
  category: 'Transporte',
  amount: 48,
  type: MovementType.expense,
  date: DateTime(2026, 11, 6),
);

final List<Movement> seed = <Movement>[income, expense];

final Movement newMovement = Movement(
  id: 'tx-003',
  title: 'Almuerzo en el comedor',
  category: 'Alimentación',
  amount: 7.50,
  type: MovementType.expense,
  date: DateTime(2026, 11, 7),
);

WalletSummary summaryOf(List<Movement> movements) =>
    WalletSummary(movements: movements);

MovementsBloc buildBloc() => MovementsBloc(
  repository: InMemoryWalletRepository(latency: Duration.zero, movements: seed),
);

/// Repositorio que falla en todas las operaciones.
class FailingRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async =>
      throw Exception('Servicio no disponible');

  /// Sesión 5: nunca emite; los fallos se prueban con las operaciones.
  @override
  Stream<WalletSummary> watchSummary() => const Stream<WalletSummary>.empty();

  @override
  Stream<WalletSummary> watchMonth(DateTime month) =>
      const Stream<WalletSummary>.empty();

  @override
  Future<WalletSummary> addMovement(Movement movement) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> removeMovement(String movementId) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> softDelete(String movementId) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<List<Movement>> loadTrash() async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> restoreMovement(String movementId) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> updateMovement(Movement movement) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> clearMovements() async =>
      throw Exception('Servicio no disponible');
}
