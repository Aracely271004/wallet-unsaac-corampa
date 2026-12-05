import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/auth/presentation/utils/auth_validators.dart';

/// Reto 1: diálogo que pide el correo para recuperar la contraseña.
///
/// Devuelve el correo validado y sin espacios, o `null` si se cancela. Usa el
/// mismo validador que el login.
class PasswordResetDialog extends StatefulWidget {
  const PasswordResetDialog({super.key, required this.initialEmail});

  final String initialEmail;

  static Future<String?> show(BuildContext context, String initialEmail) {
    return showDialog<String>(
      context: context,
      builder: (_) => PasswordResetDialog(initialEmail: initialEmail),
    );
  }

  @override
  State<PasswordResetDialog> createState() => _PasswordResetDialogState();
}

class _PasswordResetDialogState extends State<PasswordResetDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(
    text: widget.initialEmail,
  );

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Recuperar contraseña'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escribe tu correo. Si tiene una cuenta, te enviaremos un enlace '
              'para crear una contraseña nueva.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('reset_email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.send,
              onFieldSubmitted: (_) => _submit(),
              validator: AuthValidators.email,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('reset_submit'),
          onPressed: _submit,
          child: const Text('Enviar enlace'),
        ),
      ],
    );
  }
}
