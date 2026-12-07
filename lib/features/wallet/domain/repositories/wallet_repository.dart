import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Contrato de la capa de datos.
///
/// La presentación y el dominio dependen de esta abstracción, nunca de una
/// implementación concreta. En la Sesión 2 la implementación sigue siendo en
/// memoria; en la Sesión 5 se sustituirá por Firestore sin tocar la interfaz.
///
/// Cada operación devuelve el resumen actualizado. Esa decisión mantiene al
/// bloc libre de cálculos y permite probar el repositorio por separado.
///
/// Sesión 5: el contrato expone además [watchSummary], un
/// `Stream<WalletSummary>`. Con Firestore se alimenta de `snapshots()`; en
/// memoria, de un `StreamController`. El bloc lo consume en un solo punto.
abstract interface class WalletRepository {
  /// Lee el resumen completo de la billetera (lectura puntual).
  Future<WalletSummary> loadSummary();

  /// Sesión 5: emite el resumen actual y luego uno nuevo después de cada
  /// cambio, venga de esta app o de otro dispositivo.
  ///
  /// Si falla, el error llega como `WalletFailure` con un mensaje apto para
  /// mostrarse.
  Stream<WalletSummary> watchSummary();

  /// Reto 1 (Sesión 5): como [watchSummary], pero solo con los movimientos
  /// del mes de [month], del más reciente al más antiguo.
  Stream<WalletSummary> watchMonth(DateTime month);

  /// Registra un movimiento y devuelve el resumen resultante.
  Future<WalletSummary> addMovement(Movement movement);

  /// Elimina el movimiento indicado y devuelve el resumen resultante.
  ///
  /// Sesión 5: es un borrado físico; la interfaz usa [softDelete].
  ///
  /// Si el identificador no existe, la operación no falla: es idempotente.
  Future<WalletSummary> removeMovement(String movementId);

  /// Reto 2 (Sesión 5): borrado lógico. Marca `deletedAt` y devuelve el
  /// resumen sin ese movimiento, que sigue guardado con el mismo `id` y se
  /// puede recuperar con [loadTrash]. Es lo que usa la interfaz al eliminar.
  ///
  /// Si el identificador no existe, la operación no falla.
  Future<WalletSummary> softDelete(String movementId);

  /// Reto 2 (Sesión 5): movimientos con borrado lógico (la papelera).
  Future<List<Movement>> loadTrash();

  /// Reto 3 (Sesión 6): saca un movimiento de la papelera (borra `deletedAt`)
  /// y devuelve el resumen, que vuelve a incluirlo con el mismo `id`.
  ///
  /// Si el movimiento no existe o ya está activo, la operación no falla.
  Future<WalletSummary> restoreMovement(String movementId);

  /// Reto 1: reemplaza el movimiento que tiene el mismo `id` y devuelve el
  /// resumen resultante. El movimiento conserva su posición en la lista.
  ///
  /// Si el identificador no existe, no se agrega nada: la operación es
  /// idempotente, igual que [removeMovement].
  Future<WalletSummary> updateMovement(Movement movement);

  /// Vacía el historial y devuelve el resumen resultante.
  Future<WalletSummary> clearMovements();
}
