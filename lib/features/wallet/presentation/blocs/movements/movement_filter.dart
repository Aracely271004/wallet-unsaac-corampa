import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Reto 4: qué movimientos quiere ver el usuario.
///
/// El filtro pertenece al estado de presentación, no al dominio: el
/// `WalletSummary` no sabe qué está mirando el usuario y sus totales siempre
/// se calculan sobre todos los movimientos.
enum MovementFilter {
  all,
  income,
  expense;

  /// Indica si [movement] debe mostrarse con este filtro.
  bool matches(Movement movement) => switch (this) {
    MovementFilter.all => true,
    MovementFilter.income => movement.isIncome,
    MovementFilter.expense => !movement.isIncome,
  };
}
