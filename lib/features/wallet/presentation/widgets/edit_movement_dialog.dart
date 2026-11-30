import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Formulario mínimo para corregir el título y el monto de un movimiento
/// (Reto 1).
///
/// Devuelve el movimiento editado con `Navigator.pop`, o `null` si el usuario
/// cancela. No conoce el bloc: la pantalla decide qué evento enviar. Usa
/// `copyWith`, así el identificador nunca cambia.
class EditMovementDialog extends StatefulWidget {
  const EditMovementDialog({super.key, required this.movement});

  final Movement movement;

  static Future<Movement?> show(BuildContext context, Movement movement) {
    return showDialog<Movement>(
      context: context,
      builder: (_) => EditMovementDialog(movement: movement),
    );
  }

  /// Acepta coma o punto decimal: «25,50» y «25.50» valen lo mismo.
  static double? parseAmount(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  @override
  State<EditMovementDialog> createState() => _EditMovementDialogState();
}

class _EditMovementDialogState extends State<EditMovementDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(
    text: widget.movement.title,
  );
  late final TextEditingController _amount = TextEditingController(
    text: widget.movement.amount.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      widget.movement.copyWith(
        title: _title.text.trim(),
        amount: EditMovementDialog.parseAmount(_amount.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar movimiento'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Título'),
              textInputAction: TextInputAction.next,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Escribe un título.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              decoration: const InputDecoration(
                labelText: 'Monto',
                prefixText: 'S/ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              // El dominio exige montos positivos: el signo sale del tipo.
              validator: (value) {
                final amount = EditMovementDialog.parseAmount(value ?? '');
                if (amount == null || amount <= 0) {
                  return 'Ingresa un monto mayor que cero.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }
}
