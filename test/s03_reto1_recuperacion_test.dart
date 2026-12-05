import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';

import 'helpers/fake_auth_repository.dart';

/// Sesión 3 · Reto 1 — Recuperación de contraseña. No usa Firebase.
void main() {
  group('AuthBloc · AuthPasswordResetRequested', () {
    late FakeAuthRepository repository;

    setUp(() => repository = FakeAuthRepository());

    blocTest<AuthBloc, AuthState>(
      'el envío correcto muestra el mensaje genérico',
      build: () => AuthBloc(repository: repository),
      seed: () => const AuthUnauthenticated(),
      act: (bloc) => bloc.add(
        const AuthPasswordResetRequested(email: 'estudiante@unsaac.edu.pe'),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(message: AuthMessages.passwordResetSent),
      ],
      verify: (_) =>
          expect(repository.resetEmails, ['estudiante@unsaac.edu.pe']),
    );

    blocTest<AuthBloc, AuthState>(
      'un correo sin cuenta recibe el mismo mensaje (no se revela)',
      build: () => AuthBloc(repository: repository),
      seed: () => const AuthUnauthenticated(),
      act: (bloc) => bloc.add(
        const AuthPasswordResetRequested(email: 'nadie@unsaac.edu.pe'),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(message: AuthMessages.passwordResetSent),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'un error de red muestra el mensaje del dominio',
      build: () {
        repository.resetError = const AuthException(
          AuthFailureReason.network,
          AuthMessages.network,
        );
        return AuthBloc(repository: repository);
      },
      seed: () => const AuthUnauthenticated(),
      act: (bloc) => bloc.add(
        const AuthPasswordResetRequested(email: 'estudiante@unsaac.edu.pe'),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(message: AuthMessages.network),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'con sesión iniciada el pedido se ignora',
      build: () => AuthBloc(repository: repository),
      seed: () => const AuthAuthenticated(testUser),
      act: (bloc) => bloc.add(
        const AuthPasswordResetRequested(email: 'estudiante@unsaac.edu.pe'),
      ),
      expect: () => <AuthState>[],
      verify: (_) => expect(repository.resetEmails, isEmpty),
    );
  });

  testWidgets('«¿Olvidaste tu contraseña?» envía el correo y confirma', (
    tester,
  ) async {
    final repository = FakeAuthRepository(
      stream: Stream<AuthUser?>.value(null),
    );
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: repository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'estudiante@unsaac.edu.pe',
    );
    await tester.ensureVisible(find.byKey(const Key('login_forgot')));
    await tester.tap(find.byKey(const Key('login_forgot')));
    await tester.pumpAndSettle();

    // El diálogo trae precargado el correo del formulario.
    expect(find.text('Recuperar contraseña'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reset_submit')));
    await tester.pumpAndSettle();

    expect(repository.resetEmails, ['estudiante@unsaac.edu.pe']);
    expect(find.text(AuthMessages.passwordResetSent), findsOneWidget);
    // Sigue en el login.
    expect(find.text('Inicia sesión'), findsOneWidget);
  });
}
