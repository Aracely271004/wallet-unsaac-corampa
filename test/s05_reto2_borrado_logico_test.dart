import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'support/movements_fixtures.dart';

/// Sesión 5 · Reto 2 — Borrado lógico.
void main() {
  test('softDelete quita el movimiento de la lista pero no lo borra', () async {
    final repository = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: seed,
    );

    final summary = await repository.softDelete(income.id);
    final trash = await repository.loadTrash();

    expect(summary.movements, [expense]);
    expect(summary.balance, -48);
    // Sigue guardado, con el mismo id y los mismos datos.
    expect(trash, hasLength(1));
    expect(trash.single.id, income.id);
    expect(trash.single.title, income.title);
    expect(trash.single.isDeleted, isTrue);
  });

  test('softDelete es idempotente y no toca un id inexistente', () async {
    final repository = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: seed,
    );

    await repository.softDelete(income.id);
    final firstTrash = await repository.loadTrash();
    await repository.softDelete(income.id);
    final summary = await repository.softDelete('no-existe');

    expect(summary.movements, [expense]);
    // La fecha del primer borrado no cambia.
    expect(await repository.loadTrash(), firstTrash);
  });

  test('al eliminar desde la interfaz, el bloc usa el borrado lógico', () async {
    final repository = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: seed,
    );
    final bloc = MovementsBloc(repository: repository)
      ..add(const MovementsStarted());
    addTearDown(bloc.close);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    bloc.add(MovementRemoved(income.id));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect((bloc.state as MovementsReady).summary.movements, [expense]);
    expect((await repository.loadTrash()).single.id, income.id);
  });

  test('el mapeador lee deletedAt y sin el campo el movimiento está activo', () {
    final base = <String, dynamic>{
      'title': 'Pasajes',
      'category': 'Transporte',
      'amount': 48,
      'type': 'expense',
      'date': Timestamp.fromDate(DateTime(2026, 11, 6)),
    };

    final active = MovementFirestoreMapper.fromMap('tx-1', base);
    final deleted = MovementFirestoreMapper.fromMap('tx-1', {
      ...base,
      'deletedAt': Timestamp.fromDate(DateTime(2026, 11, 30)),
    });

    expect(active.isDeleted, isFalse);
    expect(deleted.isDeleted, isTrue);
    expect(deleted.deletedAt, DateTime(2026, 11, 30));
    expect(MovementFirestoreMapper.toMap(deleted).containsKey('deletedAt'), isFalse);
  });
}
