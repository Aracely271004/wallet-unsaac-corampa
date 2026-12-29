import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/config/app_info.dart';

/// Sesión 10: versionado y archivos de firma.
///
/// `flutter test` corre desde la raíz del proyecto, así que los archivos se
/// leen con rutas relativas.
void main() {
  final version = RegExp(
    r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$',
    multiLine: true,
  ).firstMatch(File('pubspec.yaml').readAsStringSync());

  test('pubspec.yaml declara versionName y versionCode', () {
    expect(version, isNotNull, reason: 'Formato esperado: version: X.Y.Z+N');
    expect(int.parse(version!.group(2)!), greaterThanOrEqualTo(10));
  });

  test('la versión visible coincide con el versionName de pubspec.yaml', () {
    expect(AppInfo.version, version!.group(1));
  });

  test('ninguna pantalla escribe la versión a mano', () {
    // La versión se toma de AppInfo; antes el pie decía 2.0.0 y «Acerca de»,
    // 4.0.0 (hallazgo de la prueba en el teléfono, Sesión 10).
    final semver = RegExp(r"['\s]\d+\.\d+\.\d+['\s·]");
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.endsWith('app_info.dart'))
        .where((file) => !file.path.endsWith('firebase_options.dart'))
        .where((file) => semver.hasMatch(file.readAsStringSync()))
        .map((file) => file.path)
        .toList();
    expect(offenders, isEmpty);
  });

  test('el keystore y key.properties no se versionan; la plantilla sí', () {
    final ignore = File('.gitignore').readAsStringSync();
    expect(ignore, contains('**/key.properties'));
    expect(ignore, contains('*.jks'));
    expect(ignore, contains('/android/keystore/'));

    final example = File('android/key.properties.example');
    expect(example.existsSync(), isTrue);
    // La plantilla solo trae marcadores, nunca contraseñas reales.
    expect(
      example.readAsStringSync(),
      contains('storePassword=cambia-esta-contrasena'),
    );
  });
}
