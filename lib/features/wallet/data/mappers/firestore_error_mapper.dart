import 'package:firebase_core/firebase_core.dart';
import 'package:wallet_unsaac/features/wallet/domain/failures/wallet_failure.dart';

/// Sesión 5: traduce los errores de Firestore a mensajes comprensibles.
///
/// Igual que el mapeador de Auth de la Sesión 3, vive en la capa de datos: el
/// bloc y la interfaz reciben un [WalletFailure] y no conocen Firebase.
abstract final class FirestoreErrorMapper {
  static const String permissionDenied =
      'No tienes permiso para acceder a estos datos.';
  static const String offline =
      'Sin conexión con el servidor. Se muestran los datos guardados en el '
      'dispositivo.';
  static const String missingIndex =
      'La consulta necesita un índice que aún no está publicado.';
  static const String unauthenticated =
      'Tu sesión no es válida. Vuelve a iniciar sesión.';
  static const String unknown = 'No se pudieron sincronizar los movimientos.';

  static WalletFailure map(Object error) {
    if (error is WalletFailure) return error;
    if (error is! FirebaseException) return const WalletFailure(unknown);
    return WalletFailure(switch (error.code) {
      'permission-denied' => permissionDenied,
      'unavailable' || 'deadline-exceeded' => offline,
      'failed-precondition' => missingIndex,
      'unauthenticated' => unauthenticated,
      _ => unknown,
    });
  }
}
