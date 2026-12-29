# Integración continua (Sesión 10 · Reto 2)

`.github/workflows/ci.yml` corre en GitHub Actions con cada push a
`sesion-10` o `s10-reto-2`, con cada pull request y a mano desde la pestaña
**Actions** (*Run workflow*).

| Trabajo | Pasos | Artefactos |
|---|---|---|
| **Análisis y pruebas** | `flutter pub get`, `flutter analyze`, `flutter test --coverage`, resumen de cobertura | `cobertura` (`lcov.info` y resumen), 14 días |
| **App Bundle de release** | Solo si el anterior pasa: restaura `google-services.json` y, si hay secretos, la firma; compila el AAB ofuscado; verifica la firma; borra las credenciales | `app-release-<modo>-<n>` (14 días) y `symbols-<n>` (30 días) |

Cada ejecución empieza en una máquina Ubuntu limpia, con Flutter 3.44.9 y
Java 21: si compila ahí, no depende de nada que solo exista en la PC.

## Secretos

Se guardan en **Settings › Secrets and variables › Actions › New repository
secret**. GitHub los oculta en los registros (`***`) y no se pasan a pull
requests de forks.

| Secreto | Obligatorio | Contenido |
|---|---|---|
| `GOOGLE_SERVICES_JSON_BASE64` | Sí | `android/app/google-services.json` en base64. |
| `ANDROID_KEYSTORE_BASE64` | No | `android/keystore/wallet-unsaac.jks` en base64. |
| `ANDROID_KEYSTORE_PASSWORD` | No | Contraseña del keystore (es la misma de la clave). |
| `ANDROID_KEY_ALIAS` | No | `wallet-unsaac` |

**Dos modos:**

- **Sin los secretos de firma (recomendado para el curso).** El AAB se firma
  con la clave de depuración del runner y se llama `app-release-debug-<n>`.
  Demuestra que el proyecto compila en un entorno limpio, sin exponer el
  keystore. No se sube a Play.
- **Con los secretos de firma.** El AAB se firma con el keystore propio
  (`app-release-release-<n>`) y el paso «Verificar la firma» falla si quedó
  firmado con la clave de depuración. Implica confiar el keystore a GitHub:
  en un proyecto real se usaría Play App Signing, de modo que el keystore del
  CI sea solo la clave de subida y pueda reemplazarse si se filtra.

### Convertir un archivo a base64 (PowerShell)

Copia el resultado al portapapeles, sin mostrarlo en pantalla:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\app\google-services.json")) | Set-Clipboard
```

Pégalo como valor de `GOOGLE_SERVICES_JSON_BASE64`. Para el keystore (solo en
el segundo modo):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\keystore\wallet-unsaac.jks")) | Set-Clipboard
```

La contraseña se escribe directamente en el valor del secreto. Después de
crear los secretos, vacía el portapapeles copiando cualquier otro texto.

## Qué no hace el flujo

- No sube el AAB a Play Console (el grupo no tiene cuenta de desarrollador).
- No ejecuta la prueba de integración ni las pruebas de reglas: necesitan un
  emulador de Android y el de Firestore, y se documentan en el README de la
  Sesión 9.
- No cambia el `versionCode`: usa el de `pubspec.yaml`, igual que la
  compilación local.

## Evidencia

- Captura de **Actions** con la ejecución en verde y los dos trabajos.
- Captura de la sección **Artifacts** de esa ejecución.
- Registro del paso «Verificar la firma».
