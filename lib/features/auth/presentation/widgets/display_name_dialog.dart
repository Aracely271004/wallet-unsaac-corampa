import 'package:flutter/material.dart';

/// Reto 2: formulario mínimo para el nombre para mostrar.
///
/// Devuelve el nombre sin espacios alrededor, o `null` si se cancela. El
/// validador evita enviar un nombre vacío; el bloc también lo rechaza por si
/// llega desde otro lugar.
class DisplayNameDialog extends StatefulWidget {
  const DisplayNameDialog({super.key, required this.initialName});

  final String initialName;

  static const int maxLength = 40;

  static Future<String?> show(BuildContext context, String initialName) {
    return showDialog<String>(
      context: context,
      builder: (_) => DisplayNameDialog(initialName: initialName),
    );
  }

  @override
  State<DisplayNameDialog> createState() => _DisplayNameDialogState();
}

class _DisplayNameDialogState extends State<DisplayNameDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tu nombre'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('profile_name_field'),
          controller: _name,
          autofocus: true,
          maxLength: DisplayNameDialog.maxLength,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'Escribe un nombre.'
              : null,
          decoration: const InputDecoration(
            labelText: 'Nombre para mostrar',
            prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('profile_save'),
          onPressed: _submit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
