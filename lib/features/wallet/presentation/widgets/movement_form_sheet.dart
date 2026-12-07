import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Sesión 6: formulario de alta y edición de un movimiento.
///
/// Se abre en una hoja modal y devuelve un [Movement] con `Navigator.pop`, o
/// `null` si el usuario cierra. No conoce el bloc: la pantalla decide si envía
/// `MovementAdded` o `MovementUpdated`. Las mismas validaciones sirven para
/// los dos casos, y las reglas de Firestore vuelven a validar en el servidor.
class MovementFormSheet extends StatefulWidget {
  const MovementFormSheet({super.key, this.movement});

  /// Movimiento a editar; nulo para una transacción nueva.
  final Movement? movement;

  /// Abre la hoja. `isScrollControlled` deja que suba con el teclado.
  static Future<Movement?> show(BuildContext context, {Movement? movement}) {
    return showModalBottomSheet<Movement>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MovementFormSheet(movement: movement),
    );
  }

  /// Acepta coma o punto decimal: «25,50» y «25.50» valen lo mismo.
  static double? parseAmount(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  /// Mismos límites que `firestore.rules`.
  static const int maxTitleLength = 120;
  static const int maxCategoryLength = 60;
  static const double maxAmount = 1000000;

  @override
  State<MovementFormSheet> createState() => _MovementFormSheetState();
}

class _MovementFormSheetState extends State<MovementFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _category;
  late final TextEditingController _amount;
  late MovementType _type;
  late DateTime _date;

  bool get _isEditing => widget.movement != null;

  @override
  void initState() {
    super.initState();
    final movement = widget.movement;
    _title = TextEditingController(text: movement?.title ?? '');
    _category = TextEditingController(text: movement?.category ?? '');
    _amount = TextEditingController(
      text: movement == null ? '' : movement.amount.toStringAsFixed(2),
    );
    _type = movement?.type ?? MovementType.expense;
    _date = movement?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = MovementFormSheet.parseAmount(_amount.text)!;
    final original = widget.movement;
    // Al editar se usa copyWith: se conservan el id, la auditoría y el
    // borrado lógico, que el formulario no muestra.
    final movement = original == null
        ? Movement(
            id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
            title: _title.text.trim(),
            category: _category.text.trim(),
            amount: amount,
            type: _type,
            date: _date,
          )
        : original.copyWith(
            title: _title.text.trim(),
            category: _category.text.trim(),
            amount: amount,
            type: _type,
            date: _date,
          );
    Navigator.of(context).pop(movement);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // El formulario sube con el teclado abierto.
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Editar movimiento' : 'Nueva transacción',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('movement_title'),
                controller: _title,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Escribe un título.';
                  if (text.length > MovementFormSheet.maxTitleLength) {
                    return 'Máximo ${MovementFormSheet.maxTitleLength} '
                        'caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('movement_category'),
                controller: _category,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Escribe una categoría.';
                  if (text.length > MovementFormSheet.maxCategoryLength) {
                    return 'Máximo ${MovementFormSheet.maxCategoryLength} '
                        'caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('movement_amount'),
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  prefixText: 'S/ ',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                // El dominio exige montos positivos: el signo sale del tipo.
                validator: (value) {
                  final amount = MovementFormSheet.parseAmount(value ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Ingresa un monto mayor que 0.';
                  }
                  if (amount > MovementFormSheet.maxAmount) {
                    return 'El monto máximo es S/ 1,000,000.00.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SegmentedButton<MovementType>(
                key: const Key('movement_type'),
                segments: const [
                  ButtonSegment(
                    value: MovementType.income,
                    label: Text('Ingreso'),
                    icon: Icon(Icons.south_west_rounded),
                  ),
                  ButtonSegment(
                    value: MovementType.expense,
                    label: Text('Egreso'),
                    icon: Icon(Icons.north_east_rounded),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) =>
                    setState(() => _type = selection.first),
              ),
              const SizedBox(height: 8),
              ListTile(
                key: const Key('movement_date'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Fecha'),
                subtitle: Text(formatShortDate(_date)),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('movement_save'),
                onPressed: _submit,
                icon: const Icon(Icons.save_rounded),
                label: Text(_isEditing ? 'Guardar cambios' : 'Registrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
