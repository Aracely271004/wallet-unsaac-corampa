import 'package:equatable/equatable.dart';

/// Identidad mínima que la aplicación necesita del usuario autenticado.
///
/// No contiene objetos del SDK de Firebase: el `User` de `firebase_auth` se
/// traduce a esta entidad en la capa de datos. Así la interfaz y las pruebas no
/// dependen de Firebase, y la entidad se compara por valor.
class AuthUser extends Equatable {
  const AuthUser({required this.uid, required this.email, this.displayName});

  /// Identificador estable del usuario. Nunca cambia.
  final String uid;
  final String email;

  /// Nombre para mostrar; puede ser nulo si el usuario no lo configuró.
  final String? displayName;

  /// Reto 2: copia con otro nombre. No recibe `uid` ni `email`: la identidad
  /// del usuario no cambia al editar su perfil.
  AuthUser copyWith({String? displayName}) {
    return AuthUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
    );
  }

  /// Reto 2: nombre que se muestra en la billetera. Si no hay nombre, se usa
  /// la parte del correo antes de la arroba.
  String get visibleName {
    final name = displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }

  /// Reto 2: inicial en mayúscula para el avatar.
  String get initial {
    final name = visibleName;
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }

  @override
  List<Object?> get props => [uid, email, displayName];
}
