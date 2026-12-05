import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/data/mappers/firebase_auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';

AuthException _map(String code) =>
    mapFirebaseAuthException(FirebaseAuthException(code: code));

void main() {
  group('mapFirebaseAuthException', () {
    test('user-not-found, wrong-password e invalid-credential comparten '
        'el mismo mensaje genérico', () {
      for (final code in [
        'user-not-found',
        'wrong-password',
        'invalid-credential',
      ]) {
        final error = _map(code);
        expect(error.reason, AuthFailureReason.invalidCredentials);
        expect(error.message, AuthMessages.invalidCredentials);
      }
    });

    test('email-already-in-use y weak-password tienen mensajes propios', () {
      expect(_map('email-already-in-use').message,
          AuthMessages.emailAlreadyInUse);
      expect(_map('weak-password').message, AuthMessages.weakPassword);
    });

    test('operation-not-allowed explica que falta habilitar el proveedor', () {
      final error = _map('operation-not-allowed');
      expect(error.reason, AuthFailureReason.operationNotAllowed);
      expect(error.message, AuthMessages.operationNotAllowed);
    });

    test('un código con prefijo o desconocido termina en unknown', () {
      expect(_map('auth/wrong-password').reason, AuthFailureReason.unknown);
      expect(_map('algo-nuevo').message, AuthMessages.unknown);
    });
  });
}
