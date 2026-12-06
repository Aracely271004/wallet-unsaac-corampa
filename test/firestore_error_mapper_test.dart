import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/firestore_error_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/failures/wallet_failure.dart';

FirebaseException _error(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

/// Sesión 5: los códigos de Firestore llegan a la interfaz como mensajes.
void main() {
  test('permission-denied no muestra el código crudo', () {
    final failure = FirestoreErrorMapper.map(_error('permission-denied'));

    expect(failure.message, FirestoreErrorMapper.permissionDenied);
    expect(failure.message, isNot(contains('permission-denied')));
  });

  test('los errores de red, índice y sesión tienen su propio mensaje', () {
    expect(
      FirestoreErrorMapper.map(_error('unavailable')).message,
      FirestoreErrorMapper.offline,
    );
    expect(
      FirestoreErrorMapper.map(_error('deadline-exceeded')).message,
      FirestoreErrorMapper.offline,
    );
    expect(
      FirestoreErrorMapper.map(_error('failed-precondition')).message,
      FirestoreErrorMapper.missingIndex,
    );
    expect(
      FirestoreErrorMapper.map(_error('unauthenticated')).message,
      FirestoreErrorMapper.unauthenticated,
    );
  });

  test('un código desconocido o un error ajeno usan el mensaje genérico', () {
    expect(
      FirestoreErrorMapper.map(_error('internal')).message,
      FirestoreErrorMapper.unknown,
    );
    expect(
      FirestoreErrorMapper.map(StateError('x')).message,
      FirestoreErrorMapper.unknown,
    );
    const failure = WalletFailure('ya traducido');
    expect(FirestoreErrorMapper.map(failure), same(failure));
  });
}
