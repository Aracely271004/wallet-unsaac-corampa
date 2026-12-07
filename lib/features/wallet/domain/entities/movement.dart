import 'package:equatable/equatable.dart';

/// Tipo de movimiento financiero.
enum MovementType { income, expense }

/// Movimiento individual de la billetera.
///
/// `amount` siempre es positivo; el signo se deriva del [type]. Esta decisión
/// evita inconsistencias al sumar y simplifica el cálculo del saldo.
///
/// La entidad implementa `Equatable` porque viaja dentro del estado del bloc.
/// Dos movimientos con los mismos valores deben compararse como iguales para
/// que el estado pueda compararse por valor y el bloc no emita de más.
class Movement extends Equatable {
  const Movement({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final MovementType type;
  final DateTime date;

  /// Reto 2 (Sesión 5): fecha del borrado lógico. Si es nula, el movimiento
  /// está activo. Un movimiento borrado conserva su `id` y sus datos: va a la
  /// papelera, no desaparece.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  /// Reto 3 (Sesión 6): copia activa del movimiento, con el mismo `id`.
  /// `copyWith` no puede volver `deletedAt` a nulo; por eso existe este
  /// método explícito.
  Movement restored() => Movement(
    id: id,
    title: title,
    category: category,
    amount: amount,
    type: type,
    date: date,
    createdAt: createdAt,
    updatedAt: updatedAt,
    createdBy: createdBy,
  );

  /// Reto 3 (Sesión 5): auditoría. Los tres campos los fija el servidor
  /// (Firestore y sus reglas), no la app; por eso son nulos en un movimiento
  /// recién creado en el dispositivo y en el modo local.
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Reto 3: `uid` de quien creó el movimiento.
  final String? createdBy;

  bool get isIncome => type == MovementType.income;

  double get signedAmount => isIncome ? amount : -amount;

  /// Reto 1: copia con cambios. No recibe `id` a propósito: si el
  /// identificador cambiara, el movimiento se convertiría en otro y la
  /// edición o eliminación posterior fallaría.
  Movement copyWith({
    String? title,
    String? category,
    double? amount,
    MovementType? type,
    DateTime? date,
    DateTime? deletedAt,
  }) {
    return Movement(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
      deletedAt: deletedAt ?? this.deletedAt,
      // Reto 3: la auditoría no se edita; la copia la conserva.
      createdAt: createdAt,
      updatedAt: updatedAt,
      createdBy: createdBy,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    amount,
    type,
    date,
    deletedAt,
    createdAt,
    updatedAt,
    createdBy,
  ];
}
