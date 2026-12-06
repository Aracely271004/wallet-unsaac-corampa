/// Sesión 5: error de la capa de datos de la billetera, ya traducido.
///
/// La interfaz muestra [message] tal cual; nunca ve el código crudo de
/// Firestore (`permission-denied`, `unavailable`…).
class WalletFailure implements Exception {
  const WalletFailure(this.message);

  final String message;

  @override
  String toString() => 'WalletFailure: $message';
}
