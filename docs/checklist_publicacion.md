# Checklist de publicación (Sesión 10 · E4)

Se marca cada punto solo con su evidencia. Las capturas de Play Console y del
teléfono no muestran correos personales ni contraseñas.

| N.º | Verificación | Evidencia | Cumple |
|---|---|---|---|
| 1 | versionCode incrementado (`10.0.0+10`). | `pubspec.yaml`; `test/s10_version_test.dart`. | ✔ |
| 2 | Keystore generado y respaldado. | `android/keystore/wallet-unsaac.jks` solo local; respaldo fuera del equipo. | ☐ |
| 3 | `key.properties` fuera de Git. | `.gitignore`; `git status` limpio en `android/`. | ✔ |
| 4 | Firma release configurada en Gradle. | `android/app/build.gradle.kts`. | ✔ |
| 5 | AAB compilado. | `app-release.aab` (tamaño y fecha). | ☐ |
| 6 | Firma del AAB verificada (no `CN=Android Debug`). | Salida de `keytool -printcert -jarfile`. | ☐ |
| 7 | AAB verificado con bundletool (APK universal instalado; targetSdk ≥ 36). | Salida de `dump manifest` e `install-apks`; prueba manual del flujo. | ☐ |
| 8 | Reglas de Firestore publicadas (incluye S-1). | Salida de `firebase deploy --only firestore:rules`. | ☐ |
| 9 | App creada en Play Console. | Captura. | ☐ |
| 10 | Ficha completa. | Captura. | ☐ |
| 11 | Seguridad de datos y clasificación de contenido. | Capturas; tabla de `docs/publicacion.md`. | ☐ |
| 12 | AAB en la pista de prueba interna. | Captura de la versión. | ☐ |
| 13 | Instalación desde Play verificada. | Captura del teléfono. | ☐ |
| 14 | Manuales, guion del video y póster. | `docs/manual_usuario.md`, `docs/manual_tecnico.md`, `docs/guion_video.md`, `docs/poster.md`. | ☐ |
| 15 | `flutter analyze` y pruebas en verde. | Salida de ambos comandos. | ☐ |
| 16 | Sin secretos en el repositorio. | gitleaks sobre el historial: `no leaks found`. | ☐ |

Los puntos 1, 3 y 4 se cumplen con el código de la rama `sesion-10`; el resto
se marca al obtener su evidencia.
