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

/// Sesión 3 · Reto 2 — Perfil con nombre para mostrar.
void main() {
  group('AuthUser', () {
    test('copyWith cambia el nombre y conserva uid y correo', () {
      final updated = testUser.copyWith(displayName: 'Aracely');
      expect(updated.uid, testUser.uid);
      expect(updated.email, testUser.email);
      expect(updated.displayName, 'Aracely');
    });

    test('sin nombre usa la parte del correo y su inicial', () {
      const user = AuthUser(uid: 'u', email: 'aracely@unsaac.edu.pe');
      expect(user.visibleName, 'aracely');
      expect(user.initial, 'A');
    });
  });

  group('AuthBloc · AuthDisplayNameChanged', () {
    late FakeAuthRepository repository;

    setUp(() => repository = FakeAuthRepository(user: testUser));

    blocTest<AuthBloc, AuthState>(
      'actualiza el nombre sin perder el uid',
      build: () => AuthBloc(repository: repository),
      seed: () => const AuthAuthenticated(testUser),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('  Aracely  ')),
      expect: () => [
        AuthAuthenticated(
          testUser.copyWith(displayName: 'Aracely'),
          message: AuthMessages.displayNameUpdated,
        ),
      ],
      verify: (bloc) {
        final user = (bloc.state as AuthAuthenticated).user;
        expect(user.uid, testUser.uid);
        expect(repository.displayNameCalls, ['Aracely']);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'un nombre vacío no llama al repositorio y conserva el anterior',
      build: () => AuthBloc(repository: repository),
      seed: () => const AuthAuthenticated(testUser),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('   ')),
      expect: () => [
        const AuthAuthenticated(
          testUser,
          message: AuthMessages.emptyDisplayName,
        ),
      ],
      verify: (_) => expect(repository.displayNameCalls, isEmpty),
    );

    blocTest<AuthBloc, AuthState>(
      'si el repositorio falla, conserva el usuario y avisa',
      build: () {
        repository.displayNameError = const AuthException(
          AuthFailureReason.network,
          AuthMessages.network,
        );
        return AuthBloc(repository: repository);
      },
      seed: () => const AuthAuthenticated(testUser),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('Aracely')),
      expect: () => [
        const AuthAuthenticated(testUser, message: AuthMessages.network),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'sin sesión el evento se ignora',
      build: () => AuthBloc(repository: repository),
      seed: () => const AuthUnauthenticated(),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('Aracely')),
      expect: () => <AuthState>[],
    );
  });

  testWidgets('la barra muestra la inicial y el nombre, y se puede editar', (
    tester,
  ) async {
    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: signedInAuthRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile_name')), findsOneWidget);
    expect(find.text('Estudiante UNSAAC'), findsOneWidget);
    expect(find.text('E'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_avatar')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile_name_field')),
      'Aracely Corampa',
    );
    await tester.tap(find.byKey(const Key('profile_save')));
    await tester.pumpAndSettle();

    expect(find.text('Aracely Corampa'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text(AuthMessages.displayNameUpdated), findsOneWidget);
  });
}
