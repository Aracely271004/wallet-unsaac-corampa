import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Decide qué pantalla corresponde según la sesión.
///
/// El estado [AuthLoading] no cambia la pantalla: la interfaz de acceso sigue
/// montada y su botón refleja la carga. El gate solo cambia cuando la sesión
/// queda resuelta: autenticada o no autenticada. No crea dependencias ni
/// conoce Firebase.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.firebaseStatus});

  final FirebaseStatus firebaseStatus;

  static String? _messageOf(AuthState state) => switch (state) {
    AuthAuthenticated(:final message) => message,
    AuthUnauthenticated(:final message) => message,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      // Reto 2: se compara el estado completo, no solo el mensaje. Dos
      // cambios de nombre seguidos traen el mismo texto («Nombre
      // actualizado.») con usuarios distintos y ambos deben avisarse. Un
      // estado repetido no llega aquí porque el bloc no emite estados iguales.
      listenWhen: (previous, current) =>
          _messageOf(current) != null && previous != current,
      listener: (context, state) {
        final message = _messageOf(state);
        if (message == null) return;
        // Reto 3: la expiración lleva una acción. El gate ya muestra el
        // login; la acción cierra lo que haya quedado abierto encima
        // (diálogos o pantallas de la billetera) para volver al formulario.
        final expired = message == AuthMessages.sessionExpired;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              action: expired
                  ? SnackBarAction(
                      label: 'Volver a iniciar sesión',
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                    )
                  : null,
            ),
          );
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (previous, current) => current is! AuthLoading,
        builder: (context, state) {
          return switch (state) {
            AuthInitial() || AuthLoading() => const _AuthSplash(),
            AuthAuthenticated() => WalletHomePage(
              firebaseStatus: firebaseStatus,
            ),
            AuthUnauthenticated() => LoginPage(
              showDemoHint: !firebaseStatus.isReady,
            ),
          };
        },
      ),
    );
  }
}

/// Pantalla de espera mientras el SDK recupera la sesión guardada.
class _AuthSplash extends StatelessWidget {
  const _AuthSplash();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 34,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Wallet UNSAAC',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Recuperando sesión…',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
