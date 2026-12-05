import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';

/// Usuario de prueba compartido.
const AuthUser testUser = AuthUser(
  uid: 'uid-001',
  email: 'estudiante@unsaac.edu.pe',
  displayName: 'Estudiante UNSAAC',
);

/// Repositorio falso: controla el stream, los resultados y los errores sin
/// inicializar Firebase. Los campos `...Error` se asignan después de crearlo
/// para simular un fallo concreto.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.user,
    Stream<AuthUser?>? stream,
    this.signInResult,
    this.registerResult,
  }) : _stream = stream;

  AuthUser? user;
  final Stream<AuthUser?>? _stream;
  final AuthUser? signInResult;
  final AuthUser? registerResult;

  AuthException? signInError;
  AuthException? registerError;
  AuthException? signOutError;

  int signOutCalls = 0;

  /// Reto 1: correos para los que se pidió recuperación, y error opcional.
  final List<String> resetEmails = <String>[];
  AuthException? resetError;

  /// Reto 2: nombres recibidos y error opcional.
  final List<String> displayNameCalls = <String>[];
  AuthException? displayNameError;

  @override
  AuthUser? get currentUser => user;

  /// Si no se indica un stream, emite el usuario actual una vez.
  @override
  Stream<AuthUser?> authStateChanges() =>
      _stream ?? Stream<AuthUser?>.value(user);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    final result = signInResult ?? user;
    if (result == null) {
      throw const AuthException(
        AuthFailureReason.invalidCredentials,
        AuthMessages.invalidCredentials,
      );
    }
    user = result;
    return result;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    if (registerError != null) throw registerError!;
    final result = registerResult ?? AuthUser(uid: 'uid-new', email: email);
    user = result;
    return result;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutError != null) throw signOutError!;
    user = null;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetEmails.add(email);
    if (resetError != null) throw resetError!;
  }

  @override
  Future<AuthUser> updateDisplayName(String name) async {
    displayNameCalls.add(name);
    if (displayNameError != null) throw displayNameError!;
    final current = user ?? testUser;
    final updated = current.copyWith(displayName: name);
    user = updated;
    return updated;
  }
}

/// Repositorio con la sesión ya iniciada. Las pruebas de la billetera lo usan
/// porque, desde la Sesión 3, el AuthGate muestra el login si no hay sesión.
FakeAuthRepository signedInAuthRepository() => FakeAuthRepository(
  user: testUser,
  stream: Stream<AuthUser?>.value(testUser),
);
