# Checklist de publicación (Sesión 10 · E4)

Se marca cada punto solo con su evidencia. Las capturas de Play Console y del
teléfono no muestran correos personales ni contraseñas.

| N.º | Verificación | Evidencia | Cumple |
|---|---|---|---|
| 1 | versionCode incrementado (`10.0.0+10`). | `pubspec.yaml`; `test/s10_version_test.dart`. | ✔ |
| 2 | Keystore generado y respaldado. | Generado el 27/12/2026: `CN=Aracely Corampa Palacios, OU=EPIIS, O=UNSAAC, L=Cusco, ST=Cusco, C=PE`, RSA 2048, válido hasta 2054. Solo local; respaldo fuera del equipo. | ✔ |
| 3 | `key.properties` fuera de Git. | `.gitignore`; `git status` limpio en `android/`. | ✔ |
| 4 | Firma release configurada en Gradle. | `android/app/build.gradle.kts`. | ✔ |
| 5 | AAB compilado. | `build/app/outputs/bundle/release/app-release.aab`, 52,3 MB, ofuscado; símbolos guardados fuera del repositorio. Recompilado el 29/12/2026 sobre `e23c675`, tras la revisión por pares: incluye `dataExtractionRules` (`bundletool dump manifest` → `@xml/data_extraction_rules`) y conserva la misma firma (SHA-256 `A1:DD:C1:4F…`). | ✔ |
| 6 | Firma del AAB verificada (no `CN=Android Debug`). | `keytool -printcert -jarfile`: propietario y emisor `CN=Aracely Corampa Palacios … C=PE`; SHA-256 `A1:DD:C1:4F:34:BE:7B:44:11:49:A6:76:72:0A:9E:14:65:29:81:09:90:EF:FB:09:CD:67:89:E8:4E:0D:AC:76`, igual a la del keystore. | ✔ |
| 7 | AAB verificado con bundletool (APK universal instalado; targetSdk ≥ 36). | bundletool 1.18.3: `targetSdkVersion` 36; APK universal instalado en el TECNO KJ5. Flujo probado: inicio de sesión, editar movimiento, clima, tipo de cambio, panel, CSV y cierre de sesión (`docs/img/s10-*.png`). | ✔ |
| 8 | Reglas de Firestore publicadas (incluye S-1). | `firebase deploy --only firestore:rules` el 29/12/2026: «Deploy complete!» en `wallet-unsaac-corampa`. | ✔ |
| 9 | App creada en Play Console. | No aplica: ningún integrante del grupo tiene cuenta de desarrollador (la guía de teoría, p. 2, indica que la publicación no forma parte de la calificación). | — |
| 10 | Ficha completa. | No aplica (punto 9). Textos y capturas de la ficha preparados: `docs/manual_usuario.md` y `docs/img/s10-*.png`. | — |
| 11 | Seguridad de datos y clasificación de contenido. | No aplica (punto 9). Declaración de seguridad de datos preparada en `docs/publicacion.md`, sección 9. | — |
| 12 | AAB en la pista de prueba interna. | No aplica (punto 9). Sustituto aceptado por la guía: AAB firmado (puntos 5 y 6). | — |
| 13 | Instalación desde Play verificada. | No aplica (punto 9). Sustituto: APK universal del mismo AAB instalado con bundletool (punto 7). | — |
| 14 | Manuales, video y póster. | `docs/manual_usuario.md`, `docs/manual_tecnico.md`; video en [youtu.be/BsP6tNEiwPc](https://youtu.be/BsP6tNEiwPc) (no listado); póster A3 con los QR del repositorio y del video. Pendiente: exportar el póster como `docs/poster.pdf`. | ✔ |
| 15 | `flutter analyze` y pruebas en verde. | 29/12/2026: «No issues found!» y «02:29 +262: All tests passed!». | ✔ |
| 16 | Sin secretos en el repositorio. | gitleaks 8.30.1 el 29/12/2026 en `sesion-10`: historial (108 commits) y carpeta (~1 MB, con `key.properties` y el keystore locales presentes), «no leaks found» en ambos. | ✔ |

Los puntos 9 a 13 no aplican porque el grupo no tiene cuenta de
desarrollador. La evidencia de publicación es el AAB firmado y el APK
universal instalado (puntos 5 a 7), que la guía acepta como «AAB firmado o
APK release» (lista de E4, punto 2).
