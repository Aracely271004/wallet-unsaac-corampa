import 'dart:async';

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

/// Repositorio cuyo stream se controla desde la prueba. `signOut` entrega
/// `null` por el stream, como hace Firebase al cerrar sesión.
class _StreamAuthRepository extends FakeAuthRepository {
  _StreamAuthRepository(this.controller)
    : super(user: testUser, stream: controller.stream);

  final StreamController<AuthUser?> controller;

  @override
  Future<void> signOut() async {
    await super.signOut();
    controller.add(null);
  }
}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

/// Sesión 3 · Reto 3 — Mensajes de sesión y expiración.
void main() {
  group('AuthBloc · expiración frente a cierre voluntario', () {
    late StreamController<AuthUser?> controller;

    setUp(() => controller = StreamController<AuthUser?>());
    tearDown(() => controller.close());

    blocTest<AuthBloc, AuthState>(
      'si la sesión termina sin pedirlo, emite el mensaje de expiración',
      build: () => AuthBloc(repository: _StreamAuthRepository(controller)),
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await _tick();
        controller.add(testUser);
        await _tick();
        controller.add(null);
      },
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(testUser),
        const AuthUnauthenticated(message: AuthMessages.sessionExpired),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'el cierre voluntario no se confunde con una expiración',
      build: () => AuthBloc(repository: _StreamAuthRepository(controller)),
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await _tick();
        controller.add(testUser);
        await _tick();
        bloc.add(const AuthLogoutRequested());
      },
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(testUser),
        const AuthLoading(),
        const AuthUnauthenticated(),
      ],
    );
  });

  testWidgets('la expiración vuelve al login con un SnackBar y su acción', (
    tester,
  ) async {
    final controller = StreamController<AuthUser?>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: _StreamAuthRepository(controller),
      ),
    );
    controller.add(testUser);
    await tester.pumpAndSettle();
    expect(find.text('Saldo disponible'), findsOneWidget);

    // El token deja de ser válido: el SDK entrega null sin que nadie cerrara.
    controller.add(null);
    await tester.pumpAndSettle();

    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(find.text(AuthMessages.sessionExpired), findsOneWidget);
    expect(
      find.widgetWithText(SnackBarAction, 'Volver a iniciar sesión'),
      findsOneWidget,
    );

    await tester.tap(
      find.widgetWithText(SnackBarAction, 'Volver a iniciar sesión'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Inicia sesión'), findsOneWidget);
  });

  testWidgets('el cierre voluntario vuelve al login sin aviso de expiración', (
    tester,
  ) async {
    final controller = StreamController<AuthUser?>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: _StreamAuthRepository(controller),
      ),
    );
    controller.add(testUser);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('wallet_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wallet_logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(find.text(AuthMessages.sessionExpired), findsNothing);
  });
}
