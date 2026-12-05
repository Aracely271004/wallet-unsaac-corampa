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

  @override
  List<Object?> get props => [uid, email, displayName];
}
