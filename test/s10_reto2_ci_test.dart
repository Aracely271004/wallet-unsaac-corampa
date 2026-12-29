import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Sesión 10 · Reto 2: el flujo de CI hace lo que la guía pide y no contiene
/// credenciales. Se lee como texto para no agregar una dependencia de YAML.
void main() {
  final workflow = File('.github/workflows/ci.yml').readAsStringSync();

  test('analiza, prueba y compila el AAB en una máquina limpia', () {
    expect(workflow, contains('runs-on: ubuntu-latest'));
    expect(workflow, contains('flutter analyze'));
    expect(workflow, contains('flutter test'));
    expect(workflow, contains('needs: analyze-test'));
    expect(
      workflow,
      contains(
        'flutter build appbundle --release --obfuscate '
        '--split-debug-info=build/symbols',
      ),
    );
  });

  test('guarda el AAB y los símbolos como artefactos', () {
    expect(workflow, contains('build/app/outputs/bundle/release/app-release.aab'));
    expect(workflow, contains('path: build/symbols'));
  });

  test('las credenciales solo llegan por secretos y se borran al final', () {
    for (final name in [
      'GOOGLE_SERVICES_JSON_BASE64',
      'ANDROID_KEYSTORE_BASE64',
      'ANDROID_KEYSTORE_PASSWORD',
      'ANDROID_KEY_ALIAS',
    ]) {
      expect(workflow, contains('\${{ secrets.$name }}'));
    }
    expect(workflow, isNot(contains('storePassword=cambia')));
    expect(workflow, contains('if: always()'));
    expect(workflow, contains('rm -f android/key.properties'));
  });
}
