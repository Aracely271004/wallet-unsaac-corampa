import 'dart:async';

import 'package:wallet_unsaac/features/wallet/domain/entities/month_range.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

/// Implementación de demostración con datos en memoria.
///
/// Simula latencia de red para que la interfaz muestre un estado de carga real.
/// No guarda cambios en disco: los datos se reinician al cerrar la aplicación.
/// Esta clase es la única que conoce el almacenamiento; el bloc solo ve el
/// contrato [WalletRepository].
///
/// Sesión 5: también implementa [watchSummary] con un
/// `StreamController.broadcast`. Es la base del modo local y de las pruebas
/// de reactividad sin Firebase.
class InMemoryWalletRepository implements WalletRepository {
  InMemoryWalletRepository({
    this.latency = const Duration(milliseconds: 350),
    List<Movement>? movements,
  }) : _movements = List<Movement>.of(movements ?? _demoMovements);

  final Duration latency;

  /// Lista propia y mutable. Se copia la semilla para no modificar la lista
  /// de demostración ni la que recibe una prueba.
  final List<Movement> _movements;

  /// Sesión 5: canal de cambios. Es `broadcast` para que varios oyentes (el
  /// bloc y una prueba, por ejemplo) puedan escuchar a la vez.
  final StreamController<WalletSummary> _changes =
      StreamController<WalletSummary>.broadcast();

  @override
  Future<WalletSummary> loadSummary() async {
    await _simulateNetwork();
    return _snapshot();
  }

  /// Sesión 5: primero el estado actual y luego cada cambio.
  @override
  Stream<WalletSummary> watchSummary() async* {
    yield _snapshot();
    yield* _changes.stream;
  }

  /// Reto 1: filtra el mismo stream por el rango del mes y ordena por fecha
  /// descendente, igual que la consulta de Firestore.
  @override
  Stream<WalletSummary> watchMonth(DateTime month) {
    final range = MonthRange.of(month);
    return watchSummary().map((summary) {
      final movements =
          summary.movements
              .where((movement) => range.contains(movement.date))
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
      return WalletSummary(movements: List<Movement>.unmodifiable(movements));
    });
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    await _simulateNetwork();
    _movements.add(movement);
    return _publish();
  }

  @override
  Future<WalletSummary> removeMovement(String movementId) async {
    await _simulateNetwork();
    _movements.removeWhere((movement) => movement.id == movementId);
    return _publish();
  }

  /// Reto 2: marca la fecha de borrado; el movimiento sigue en la lista
  /// interna con el mismo `id`.
  @override
  Future<WalletSummary> softDelete(String movementId) async {
    await _simulateNetwork();
    final index = _movements.indexWhere((item) => item.id == movementId);
    if (index != -1 && !_movements[index].isDeleted) {
      _movements[index] = _movements[index].copyWith(deletedAt: DateTime.now());
    }
    return _publish();
  }

  /// Reto 3 (Sesión 6): el movimiento vuelve a estar activo y el stream lo
  /// avisa, así la billetera lo muestra sin recargar.
  @override
  Future<WalletSummary> restoreMovement(String movementId) async {
    await _simulateNetwork();
    final index = _movements.indexWhere((item) => item.id == movementId);
    if (index != -1 && _movements[index].isDeleted) {
      _movements[index] = _movements[index].restored();
    }
    return _publish();
  }

  @override
  Future<List<Movement>> loadTrash() async {
    await _simulateNetwork();
    return List<Movement>.unmodifiable(
      _movements.where((movement) => movement.isDeleted),
    );
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    await _simulateNetwork();
    final index = _movements.indexWhere((item) => item.id == movement.id);
    if (index != -1) {
      _movements[index] = movement;
    }
    return _publish();
  }

  @override
  Future<WalletSummary> clearMovements() async {
    await _simulateNetwork();
    _movements.clear();
    return _publish();
  }

  /// Sesión 5: cierra el canal de cambios cuando la instancia deja de usarse.
  Future<void> dispose() => _changes.close();

  /// Calcula el resumen, lo avisa a los oyentes y lo devuelve.
  WalletSummary _publish() {
    final summary = _snapshot();
    if (!_changes.isClosed) _changes.add(summary);
    return summary;
  }

  Future<void> _simulateNetwork() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
  }

  /// Entrega una vista inmutable: el bloc y la interfaz no pueden alterar la
  /// lista interna del repositorio. Reto 2: solo los movimientos activos.
  WalletSummary _snapshot() => WalletSummary(
    movements: List<Movement>.unmodifiable(
      _movements.where((movement) => !movement.isDeleted),
    ),
  );

  static final List<Movement> _demoMovements = <Movement>[
    Movement(
      id: 'tx-001',
      title: 'Sueldo de prácticas',
      category: 'Trabajo',
      amount: 1200,
      type: MovementType.income,
      date: DateTime(2026, 11, 2),
    ),
    Movement(
      id: 'tx-002',
      title: 'Beca de comedor',
      category: 'Beca',
      amount: 450,
      type: MovementType.income,
      date: DateTime(2026, 11, 3),
    ),
    Movement(
      id: 'tx-003',
      title: 'Venta de apuntes',
      category: 'Ingreso extra',
      amount: 120,
      type: MovementType.income,
      date: DateTime(2026, 11, 5),
    ),
    Movement(
      id: 'tx-004',
      title: 'Pensión universitaria',
      category: 'Educación',
      amount: 350,
      type: MovementType.expense,
      date: DateTime(2026, 11, 4),
    ),
    Movement(
      id: 'tx-005',
      title: 'Pasajes al campus',
      category: 'Transporte',
      amount: 48,
      type: MovementType.expense,
      date: DateTime(2026, 11, 6),
    ),
    Movement(
      id: 'tx-006',
      title: 'Almuerzo en el comedor',
      category: 'Alimentación',
      amount: 7.50,
      type: MovementType.expense,
      date: DateTime(2026, 11, 6),
    ),
    Movement(
      id: 'tx-007',
      title: 'Plan de internet',
      category: 'Servicios',
      amount: 89.90,
      type: MovementType.expense,
      date: DateTime(2026, 11, 7),
    ),
  ];
}
