import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Sesión 5, paso 13: el mapeador se prueba sin Firebase.
void main() {
  group('MovementFirestoreMapper', () {
    test('toMap convierte la fecha en Timestamp', () {
      final movement = Movement(
        id: 'tx-001',
        title: 'Sueldo',
        category: 'Trabajo',
        amount: 1200,
        type: MovementType.income,
        date: DateTime(2026, 11, 2),
      );

      final data = MovementFirestoreMapper.toMap(movement);

      expect(data['title'], 'Sueldo');
      expect(data['type'], 'income');
      expect(data['amount'], 1200);
      expect(data['date'], isA<Timestamp>());
      expect((data['date'] as Timestamp).toDate(), DateTime(2026, 11, 2));
      // El id no se guarda como campo: es el identificador del documento.
      expect(data.containsKey('id'), isFalse);
    });

    test('fromMap reconstruye el movimiento y el id del documento', () {
      final data = <String, dynamic>{
        'title': '  Pasajes  ',
        'category': 'Transporte',
        'amount': 48,
        'type': 'expense',
        'date': Timestamp.fromDate(DateTime(2026, 11, 6)),
      };

      final movement = MovementFirestoreMapper.fromMap('tx-005', data);

      expect(movement.id, 'tx-005');
      expect(movement.title, 'Pasajes');
      expect(movement.amount, 48);
      expect(movement.type, MovementType.expense);
      expect(movement.date, DateTime(2026, 11, 6));
    });

    test('fromMap usa valores seguros si faltan campos', () {
      final movement = MovementFirestoreMapper.fromMap(
        'tx-x',
        <String, dynamic>{},
      );

      expect(movement.title, 'Sin título');
      expect(movement.category, 'Sin categoría');
      expect(movement.amount, 0);
      expect(movement.type, MovementType.expense);
    });

    test('fromMap tolera tipos incorrectos sin romper la lista', () {
      final movement = MovementFirestoreMapper.fromMap('tx-y', <String, dynamic>{
        'title': 42,
        'amount': '1200',
        'type': 'otro',
        'date': 'no-es-fecha',
      });

      expect(movement.title, 'Sin título');
      expect(movement.amount, 0);
      expect(movement.type, MovementType.expense);
      expect(movement.date, DateTime.fromMillisecondsSinceEpoch(0));
    });
  });
}
