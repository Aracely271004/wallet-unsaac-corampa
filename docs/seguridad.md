# Revisión de seguridad (Sesión 9 · D5)

Revisión hecha sobre la rama `sesion-09` antes de preparar el release de la
Sesión 10. Se contrastó con la *Firebase security checklist* (Google, 2026) y
con el OWASP MASVS (OWASP Foundation, 2026).

## Checklist

| N.º | Verificación | Estado | Evidencia |
|---|---|---|---|
| 1 | Reglas publicadas, no en modo de prueba. | ✔ | `firestore.rules` no tiene `allow read, write: if true` ni fecha de expiración. Publicadas en `wallet-unsaac-corampa`: `firebase deploy --only firestore:rules` el 29/12/2026 respondió «latest version of firestore.rules already up to date» y «Deploy complete!», es decir, la versión con S-1 ya era la publicada; la consola de Firebase la muestra publicada el 27/12/2026 a las 4:59 p. m. ([captura](img/s09-reglas-publicadas.png); revisión por pares, hallazgo 1). |
| 2 | Lectura y escritura exigen sesión. | ✔ | `owns(uid)` incluye `request.auth != null`. |
| 3 | Aislamiento por `uid`. | ✔ | `request.auth.uid == uid` en toda la ruta `users/{uid}/…`. Prueba con dos usuarios (S5) y prueba automática (Reto 1). |
| 4 | Validación de campos y tipos. | ✔ | `validTransaction`: campos permitidos (`hasOnly`), obligatorios (`hasAll`), tipos, longitudes, monto entre 0 y 1 000 000, `type in ['income','expense']`. |
| 5 | Autoría y fechas no falsificables. | ✔ | `createdBy == request.auth.uid`; `createdAt`/`updatedAt == request.time`; `createdBy` y `createdAt` no cambian al actualizar. |
| 6 | El documento del usuario no acepta datos arbitrarios. | ✔ (corregido) | Hallazgo S-1. |
| 7 | Claves solo con `--dart-define`. | ✔ | `ApiConfig` usa `String.fromEnvironment`; no hay claves en el código. |
| 8 | Sin tokens ni contraseñas en registros. | ✔ | No hay `print`/`debugPrint`/`log` en `lib/`. La app no guarda el token: lo administra Firebase Auth (S3, Reto 3). |
| 9 | Sin credenciales en capturas ni en el README. | ✔ | Las capturas de D4 usaron `clave-invalida`; el README no tiene claves. |
| 10 | `.gitignore` cubre credenciales. | ✔ | `google-services.json`, `GoogleService-Info.plist`, `key.properties`, `*.jks`, `*.keystore`, `serviceAccountKey.json`, símbolos de depuración. |
| 11 | Historial sin secretos. | ✔ | Reto 3 (`docs/escaneo_secretos.md`). |
| 12 | Comunicación cifrada. | ✔ | Firebase y las APIs REST usan HTTPS; no hay `usesCleartextTraffic`. |
| 13 | Copia de seguridad del sistema. | ✔ (corregido) | Hallazgo S-2: `allowBackup="false"` y, para Android 12 o superior, `dataExtractionRules` que excluye la copia en la nube y la transferencia entre teléfonos. |
| 14 | Ofuscación documentada. | ✔ | Sección «Ofuscación». |
| 15 | Firma de release propia. | ✔ (S10) | Hallazgo S-3: `build.gradle.kts` firma con el keystore de `android/key.properties`; ver `docs/publicacion.md`. |
| 16 | App Check. | ☐ | Hallazgo S-5, fuera del alcance del curso. |
| 17 | Dependencias de desarrollo revisadas. | ✔ (documentado) | Hallazgo S-7: avisos de `npm audit` solo en `firestore-tests/`, fuera del APK. |

## Hallazgos y correcciones

Priorizados según la guía: seguridad y crashes primero, luego pruebas
inestables, luego rendimiento.

| ID | Prioridad | Hallazgo | Corrección | Estado |
|---|---|---|---|---|
| S-1 | Alta | `users/{uid}` permitía `create, update` a la dueña **sin validar campos ni tamaño**. La app nunca escribe ese documento (solo su subcolección), así que la regla solo servía para guardar datos arbitrarios. | `allow create, update: if false;` en `users/{uid}`. La subcolección `transactions` no cambia. Cubierto por la prueba «no se escribe el documento del usuario» (Reto 1). Requiere `firebase deploy --only firestore:rules`. | ✔ |
| S-2 | Media | `android:allowBackup` no estaba declarado (Android lo activa por defecto): la copia automática podía llevar la sesión de Firebase y las preferencias a otro dispositivo. | `android:allowBackup="false"` en `AndroidManifest.xml`. En Android 12 o superior eso no impide la transferencia directa entre teléfonos (revisión por pares, hallazgo 3), así que además `android:dataExtractionRules="@xml/data_extraction_rules"` excluye todos los datos de la app en `cloud-backup` y `device-transfer`. Prueba: `test/s09_revision_pares_test.dart`. | ✔ |
| S-3 | Media | El `release` se firma con la clave de depuración (plantilla de Flutter). | Crear un keystore propio, `key.properties` fuera del repositorio (ya en `.gitignore`) y `signingConfig` de release. | ✔ Sesión 10 |
| S-4 | Baja | La clave de API de Firebase está en `firebase_options.dart`. No es un secreto, pero sin restricciones podría usarse con otras APIs del proyecto. | Restringirla en Google Cloud Console a la app Android (paquete y SHA-1) y a las APIs de Firebase. | Recomendado |
| S-5 | Baja | Sin App Check: un cliente modificado con la clave del proyecto puede llamar a Firestore (las reglas siguen aplicando). | Evaluar Firebase App Check con Play Integrity al publicar. | Pendiente |
| S-6 | Baja | `category` acepta cadena vacía en las reglas (el formulario sí la exige). | Agregar `data.category.size() > 0` si se abre otro cliente. | Documentado |
| S-7 | Baja | `npm install` en `firestore-tests/` reporta 5 vulnerabilidades altas en dependencias transitivas de `@firebase/rules-unit-testing` y `firebase`. Son dependencias **de desarrollo**: solo corren en la PC contra el emulador y no van en el APK. | No ejecutar `npm audit fix --force`: cambia versiones mayores y puede romper las pruebas de reglas. Actualizar `@firebase/rules-unit-testing` y `firebase` cuando publiquen versiones corregidas y volver a correr el Reto 1. | Documentado |

## Ofuscación

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

- `--obfuscate` reemplaza los nombres de clases y funciones de Dart en el
  binario: dificulta la ingeniería inversa del cliente.
- `--split-debug-info=build/symbols` saca los símbolos del APK y los guarda
  aparte. **Hay que conservarlos** (fuera del repositorio; `/build/` y
  `app.*.symbols` ya están en `.gitignore`) para traducir los stack traces:

  ```bash
  flutter symbolize -i stacktrace.txt -d build/symbols/app.android-arm64.symbols
  ```

- La ofuscación **no protege las reglas ni los datos**: las reglas viven en el
  servidor y la clave de Firebase sigue en el binario. Es una capa más, no un
  reemplazo de la seguridad del backend.

## Qué no se guarda en el dispositivo

| Dato | Dónde | Por qué es aceptable |
|---|---|---|
| Tema y color | `shared_preferences` | No es sensible. |
| Último clima válido (S7, Reto 2) | `shared_preferences` | Datos públicos de Open-Meteo; no incluye claves. |
| Sesión | Firebase Auth (almacenamiento de la plataforma) | La app no copia el token. |
| Movimientos | Caché local de Firestore | Protegida por el sandbox de la app; sin copia de seguridad (S-2). |
