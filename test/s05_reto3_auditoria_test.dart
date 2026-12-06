import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Sesión 5 · Reto 3 — Auditoría de escrituras.
void main() {
  final document = <String, dynamic>{
    'title': 'Sueldo de prácticas',
    'category': 'Trabajo',
    'amount': 1200,
    'type': 'income',
    'date': Timestamp.fromDate(DateTime(2026, 11, 2)),
    'createdAt': Timestamp.fromDate(DateTime(2026, 11, 2, 9, 15)),
    'updatedAt': Timestamp.fromDate(DateTime(2026, 11, 5, 18, 40)),
    'createdBy': 'uid-aracely',
  };

  test('el mapeador conserva las fechas y el autor', () {
    final movement = MovementFirestoreMapper.fromMap('tx-001', document);

    expect(movement.createdAt, DateTime(2026, 11, 2, 9, 15));
    expect(movement.updatedAt, DateTime(2026, 11, 5, 18, 40));
    expect(movement.createdBy, 'uid-aracely');
  });

  test('toMap no escribe la auditoría: la fija el servidor', () {
    final movement = MovementFirestoreMapper.fromMap('tx-001', document);

    final data = MovementFirestoreMapper.toMap(movement);

    expect(data.keys, unorderedEquals([
      'title',
      'category',
      'amount',
      'type',
      'date',
    ]));
  });

  test('editar conserva la auditoría y el id', () {
    final movement = MovementFirestoreMapper.fromMap('tx-001', document);

    final edited = movement.copyWith(title: 'Sueldo de noviembre', amount: 1300);

    expect(edited.id, 'tx-001');
    expect(edited.createdAt, movement.createdAt);
    expect(edited.updatedAt, movement.updatedAt);
    expect(edited.createdBy, movement.createdBy);
  });

  test('sin auditoría (pendiente o documento antiguo) los campos son nulos', () {
    final movement = MovementFirestoreMapper.fromMap('tx-002', {
      ...document,
      'createdAt': null,
      'updatedAt': null,
      'createdBy': 7,
    });

    expect(movement.createdAt, isNull);
    expect(movement.updatedAt, isNull);
    expect(movement.createdBy, isNull);
    expect(movement.type, MovementType.income);
  });
}
