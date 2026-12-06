import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Sesión 5: traduce entre la entidad de dominio y el documento de Firestore.
///
/// Es el único lugar que conoce `Timestamp`: el dominio sigue sin importar
/// `cloud_firestore`. El `id` no se guarda como campo; es el identificador del
/// documento (`users/{uid}/transactions/{txId}`).
abstract final class MovementFirestoreMapper {
  /// Escribe los cinco campos con el tipo que exigen las reglas.
  ///
  /// Reto 2: `deletedAt` no se escribe aquí. Un documento nuevo nace activo y
  /// el borrado lógico lo marca el repositorio con la hora del servidor.
  ///
  /// Reto 3: tampoco se escriben `createdAt`, `updatedAt` ni `createdBy`. Los
  /// agrega el repositorio con `FieldValue.serverTimestamp()` y el `uid` de la
  /// sesión, y las reglas los verifican. El mapeador no puede fijar la autoría.
  static Map<String, Object?> toMap(Movement movement) {
    return <String, Object?>{
      'title': movement.title,
      'category': movement.category,
      'amount': movement.amount,
      'type': movement.type.name,
      'date': Timestamp.fromDate(movement.date),
    };
  }

  /// Reconstruye el movimiento. Es tolerante: un documento incompleto o
  /// antiguo usa valores seguros en lugar de romper toda la lista.
  static Movement fromMap(String id, Map<String, dynamic> data) {
    final title = data['title'];
    final category = data['category'];
    final amount = data['amount'];
    return Movement(
      id: id,
      title: title is String && title.trim().isNotEmpty
          ? title.trim()
          : 'Sin título',
      category: category is String && category.trim().isNotEmpty
          ? category.trim()
          : 'Sin categoría',
      amount: amount is num ? amount.toDouble() : 0,
      type: data['type'] == MovementType.income.name
          ? MovementType.income
          : MovementType.expense,
      date: _dateOf(data['date']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      // Reto 2: si falta (documentos anteriores al reto), está activo.
      deletedAt: _dateOf(data['deletedAt']),
      // Reto 3: se conservan tal como los guardó el servidor. Mientras una
      // escritura está pendiente, el `serverTimestamp` local llega nulo.
      createdAt: _dateOf(data['createdAt']),
      updatedAt: _dateOf(data['updatedAt']),
      createdBy: data['createdBy'] is String ? data['createdBy'] as String : null,
    );
  }

  /// El `id` sale del documento, no de un campo: siempre coincide con la ruta.
  static Movement fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw StateError('El documento ${snapshot.id} no tiene datos.');
    }
    return fromMap(snapshot.id, data);
  }

  static DateTime? _dateOf(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
