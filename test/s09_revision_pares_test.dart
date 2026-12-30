import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Sesión 9 · Correcciones de la revisión por pares (docs/revision_pares.md).
///
/// Se leen los archivos de configuración como texto: `flutter test` corre
/// desde la raíz del proyecto.
void main() {
  test('hallazgo 3: sin copia ni transferencia de datos de la app', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );

    final rules = File(
      'android/app/src/main/res/xml/data_extraction_rules.xml',
    ).readAsStringSync();
    for (final section in ['cloud-backup', 'device-transfer']) {
      final start = rules.indexOf('<$section>');
      final end = rules.indexOf('</$section>');
      expect(start, isNonNegative, reason: 'Falta <$section>');
      final body = rules.substring(start, end);
      for (final domain in ['root', 'file', 'database', 'sharedpref']) {
        expect(
          body,
          contains('<exclude domain="$domain" path="." />'),
          reason: '$section debe excluir $domain',
        );
      }
    }
  });

  test('hallazgo 2: firebase_options.dart solo se exceptúa para claves de API',
      () {
    final config = File('.gitleaks.toml').readAsStringSync();
    final blocks = config.split('\n[[allowlists]]').skip(1).toList();
    final withFirebase =
        blocks.where((block) => block.contains('firebase_options')).toList();

    expect(withFirebase, hasLength(1));
    expect(
      withFirebase.single,
      contains('targetRules = ["gcp-api-key", "generic-api-key"]'),
    );
    // La tabla global antigua exceptuaba el archivo para todas las reglas.
    expect(config, isNot(contains('\n[allowlist]')));
  });
}
