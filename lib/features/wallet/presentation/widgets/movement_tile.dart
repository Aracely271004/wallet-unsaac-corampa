import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Fila de un movimiento financiero.
///
/// Reto 2: [hideAmount] enmascara el importe. El título, la categoría y la
/// fecha siguen visibles porque no revelan cuánto dinero hay.
///
/// Sesión 2: [onDelete] y [onEdit] (Reto 1) no saben nada del bloc. La
/// pantalla decide qué evento enviar; el tile solo avisa qué pulsó el usuario.
class MovementTile extends StatelessWidget {
  const MovementTile({
    super.key,
    required this.movement,
    this.hideAmount = false,
    this.onDelete,
    this.onEdit,
    this.onTap,
  });

  final Movement movement;
  final bool hideAmount;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  /// Sesión 4: abre el detalle. El tile no conoce las rutas; la pantalla
  /// decide a dónde navegar.
  final VoidCallback? onTap;

  static const String mask = '••••';

  static const Color _incomeLight = Color(0xFF2E7D32);
  static const Color _incomeDark = Color(0xFF81C784);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = movement.isIncome
        ? (isDark ? _incomeDark : _incomeLight)
        : scheme.error;

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.12),
          child: Icon(
            movement.isIncome
                ? Icons.south_west_rounded
                : Icons.north_east_rounded,
            color: accent,
            size: 20,
          ),
        ),
        title: Text(
          movement.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${movement.category} · ${formatShortDate(movement.date)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hideAmount
                  ? mask
                  : '${movement.isIncome ? '+' : '-'} '
                        '${MoneyFormat.soles(movement.amount)}',
              semanticsLabel: hideAmount ? 'Importe oculto' : null,
              style: TextStyle(color: accent, fontWeight: FontWeight.w600),
            ),
            if (onEdit != null)
              IconButton(
                tooltip: 'Editar movimiento',
                onPressed: onEdit,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
            if (onDelete != null)
              IconButton(
                tooltip: 'Eliminar movimiento',
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
          ],
        ),
      ),
    );
  }
}
