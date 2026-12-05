import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';

/// Bloc que gobierna la sesión del usuario.
///
/// Escucha el stream del repositorio para reflejar la sesión persistida y
/// traduce las operaciones de acceso a estados que la interfaz puede mostrar.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this._repository}) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthPasswordResetRequested>(_onPasswordReset);
    on<AuthDisplayNameChanged>(_onDisplayNameChanged);
  }

  final AuthRepository _repository;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      // emit.forEach mantiene la suscripción mientras el bloc esté abierto
      // y la cancela al cerrarse. Nunca se guarda el Emitter en un campo.
      await emit.forEach<AuthUser?>(
        _repository.authStateChanges(),
        onData: _stateForUser,
      );
    } on AuthException catch (error) {
      if (emit.isDone) return;
      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.network));
    }
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final user = await _repository.signIn(
        email: event.email,
        password: event.password,
      );
      if (emit.isDone) return;
      emit(AuthAuthenticated(user));
    } on AuthException catch (error) {
      if (emit.isDone) return;
      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final user = await _repository.register(
        email: event.email,
        password: event.password,
      );
      if (emit.isDone) return;
      emit(AuthAuthenticated(user));
    } on AuthException catch (error) {
      if (emit.isDone) return;
      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;
    final previous = state;
    emit(const AuthLoading());
    try {
      await _repository.signOut();
      if (emit.isDone) return;
      emit(const AuthUnauthenticated());
    } on AuthException catch (error) {
      _restoreAfterLogoutFailure(emit, previous, error.message);
    } on Exception {
      _restoreAfterLogoutFailure(emit, previous, AuthMessages.unknown);
    }
  }

  /// Reto 1: solo tiene sentido sin sesión (desde el login). El resultado se
  /// informa con un mensaje genérico en `AuthUnauthenticated`; el AuthGate lo
  /// muestra en un SnackBar. `AuthLoading` antes del resultado hace que dos
  /// pedidos seguidos muestren el mensaje dos veces.
  Future<void> _onPasswordReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading || state is AuthAuthenticated) return;
    emit(const AuthLoading());
    try {
      await _repository.sendPasswordResetEmail(event.email);
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.passwordResetSent));
    } on AuthException catch (error) {
      if (emit.isDone) return;
      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  /// Reto 2: solo con sesión. No emite `AuthLoading`: la billetera sigue
  /// visible y el estado nuevo llega por valor (otro `AuthUser`, mismo `uid`).
  ///
  /// Nombre vacío: no se llama al repositorio, se conserva el nombre anterior
  /// y se informa con un mensaje. Así un error de digitación no borra el
  /// nombre que el usuario ya tenía.
  Future<void> _onDisplayNameChanged(
    AuthDisplayNameChanged event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    final name = event.name.trim();
    if (name.isEmpty) {
      emit(
        AuthAuthenticated(current.user, message: AuthMessages.emptyDisplayName),
      );
      return;
    }
    try {
      final updated = await _repository.updateDisplayName(name);
      if (emit.isDone) return;
      emit(AuthAuthenticated(updated, message: AuthMessages.displayNameUpdated));
    } on AuthException catch (error) {
      if (emit.isDone) return;
      emit(AuthAuthenticated(current.user, message: error.message));
    } on Exception {
      if (emit.isDone) return;
      emit(AuthAuthenticated(current.user, message: AuthMessages.unknown));
    }
  }

  AuthState _stateForUser(AuthUser? user) {
    return user == null ? const AuthUnauthenticated() : AuthAuthenticated(user);
  }

  /// Si el cierre falla, el usuario sigue autenticado: mostrar el acceso sería
  /// mentir sobre el estado. Se conserva el usuario y se informa el error.
  void _restoreAfterLogoutFailure(
    Emitter<AuthState> emit,
    AuthState previous,
    String message,
  ) {
    if (emit.isDone) return;
    if (previous is AuthAuthenticated) {
      emit(AuthAuthenticated(previous.user, message: message));
    } else {
      emit(AuthUnauthenticated(message: message));
    }
  }
}
