import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/firestore_error_mapper.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/month_range.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

/// Sesión 5: repositorio de movimientos sobre Cloud Firestore.
///
/// La ruta es `users/{uid}/transactions/{txId}`. El `uid` se obtiene del
/// usuario autenticado, nunca de un parámetro que la interfaz pueda
/// falsificar. Los errores de Firestore salen como `WalletFailure`.
///
/// Reto 3: cada escritura agrega la auditoría (`createdAt`, `updatedAt`,
/// `createdBy`) con la hora del servidor; las reglas rechazan valores
/// falsificados.
class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    this.waitForSession = true,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Si es `true`, las operaciones esperan a que exista una sesión.
  ///
  /// La app crea el repositorio antes de que Firebase Auth termine de
  /// restaurar la sesión; esperar evita leer con un `uid` nulo.
  final bool waitForSession;

  Future<String> _uid() async {
    final current = _auth.currentUser;
    if (current != null) return current.uid;
    if (!waitForSession) {
      throw StateError('No hay una sesión activa para leer Firestore.');
    }
    final user = await _auth.authStateChanges().firstWhere(
      (candidate) => candidate != null,
    );
    return user!.uid;
  }

  CollectionReference<Map<String, dynamic>> _transactions(String uid) {
    return _firestore.collection('users').doc(uid).collection('transactions');
  }

  Query<Map<String, dynamic>> _ordered(String uid) {
    return _transactions(uid).orderBy('date', descending: true);
  }

  List<Movement> _movementsOf(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map(MovementFirestoreMapper.fromSnapshot)
        .toList(growable: false);
  }

  /// Reto 2: el resumen solo incluye los movimientos activos. El filtro se
  /// hace en el cliente porque los documentos anteriores al reto no tienen
  /// `deletedAt`, y Firestore no encuentra un campo ausente con
  /// `isNull: true`.
  WalletSummary _summary(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return WalletSummary(
      movements: _movementsOf(
        snapshot,
      ).where((movement) => !movement.isDeleted).toList(growable: false),
    );
  }

  /// Ejecuta una operación y traduce cualquier error de Firestore.
  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseException catch (error) {
      throw FirestoreErrorMapper.map(error);
    }
  }

  @override
  Future<WalletSummary> loadSummary() => _guard(() async {
    final uid = await _uid();
    final snapshot = await _ordered(uid).get();
    return _summary(snapshot);
  });

  @override
  Stream<WalletSummary> watchSummary() async* {
    final uid = await _uid();
    yield* _ordered(uid).snapshots().map(_summary).transform(_errorsFor(uid));
  }

  /// Reto 1: movimientos del mes, con el rango resuelto en el servidor.
  ///
  /// El filtro de rango y el orden usan el mismo campo (`date`), así que basta
  /// el índice simple que Firestore crea solo. Si además se filtrara por
  /// `type`, haría falta el índice compuesto (`type` ASC, `date` DESC)
  /// declarado en `firestore.indexes.json`.
  @override
  Stream<WalletSummary> watchMonth(DateTime month) async* {
    final uid = await _uid();
    final range = MonthRange.of(month);
    yield* _transactions(uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(range.start))
        .where('date', isLessThan: Timestamp.fromDate(range.end))
        .orderBy('date', descending: true)
        .snapshots()
        .map(_summary)
        .transform(_errorsFor(uid));
  }

  /// Traduce los errores del stream. Si la sesión de ese `uid` ya terminó
  /// (cierre de sesión o cambio de usuario), el `permission-denied` es
  /// esperado y se descarta: no se avisa al usuario de un error que no es suyo.
  StreamTransformer<WalletSummary, WalletSummary> _errorsFor(String uid) {
    return StreamTransformer<WalletSummary, WalletSummary>.fromHandlers(
      handleError: (error, stackTrace, sink) {
        if (_auth.currentUser?.uid != uid) return;
        sink.addError(FirestoreErrorMapper.map(error), stackTrace);
      },
    );
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) => _guard(() async {
    final uid = await _uid();
    await _transactions(uid).doc(movement.id).set(<String, Object?>{
      ...MovementFirestoreMapper.toMap(movement),
      // Reto 3: las reglas exigen createdAt == updatedAt == request.time y
      // createdBy == request.auth.uid.
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'createdBy': uid,
    });
    return loadSummary();
  });

  @override
  Future<WalletSummary> removeMovement(String movementId) => _guard(() async {
    final uid = await _uid();
    await _transactions(uid).doc(movementId).delete();
    return loadSummary();
  });

  /// Reto 2: borrado lógico con la hora del servidor. El documento se
  /// conserva con el mismo `id`.
  @override
  Future<WalletSummary> softDelete(String movementId) => _guard(() async {
    final uid = await _uid();
    try {
      await _transactions(uid).doc(movementId).update(<String, Object?>{
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      if (error.code != 'not-found') rethrow;
    }
    return loadSummary();
  });

  /// Reto 3 (Sesión 6): restaurar es volver `deletedAt` a nulo. Las reglas lo
  /// permiten (`deletedAt == null`) y exigen `updatedAt == request.time`.
  @override
  Future<WalletSummary> restoreMovement(String movementId) => _guard(() async {
    final uid = await _uid();
    try {
      await _transactions(uid).doc(movementId).update(<String, Object?>{
        'deletedAt': null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      if (error.code != 'not-found') rethrow;
    }
    return loadSummary();
  });

  /// Reto 2: la papelera se reconstruye desde los mismos documentos.
  @override
  Future<List<Movement>> loadTrash() => _guard(() async {
    final uid = await _uid();
    final snapshot = await _ordered(uid).get();
    return _movementsOf(
      snapshot,
    ).where((movement) => movement.isDeleted).toList(growable: false);
  });

  /// Reemplaza los campos del movimiento. Si el documento no existe, no se
  /// crea: la operación es idempotente, como en el repositorio en memoria.
  @override
  Future<WalletSummary> updateMovement(Movement movement) => _guard(() async {
    final uid = await _uid();
    try {
      // `update` cambia solo estos campos: createdAt y createdBy se conservan,
      // como exigen las reglas del Reto 3.
      await _transactions(uid).doc(movement.id).update(<String, Object?>{
        ...MovementFirestoreMapper.toMap(movement),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      if (error.code != 'not-found') rethrow;
    }
    return loadSummary();
  });

  @override
  Future<WalletSummary> clearMovements() => _guard(() async {
    final uid = await _uid();
    final snapshot = await _transactions(uid).get();
    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.delete(document.reference);
    }
    await batch.commit();
    return loadSummary();
  });
}
