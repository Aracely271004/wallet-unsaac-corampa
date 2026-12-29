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

## Evidencia (29 de diciembre de 2026)

| Intento | Resultado | Causa |
|---|---|---|
| #1 a #3 | «Análisis y pruebas» en verde (2 min 14 s); «App Bundle de release» falló a los 33 s | Faltaba el secreto `GOOGLE_SERVICES_JSON_BASE64`: el flujo se detuvo con el mensaje previsto. |
| #4 | **Success** (5 min 46 s), los dos trabajos en verde | Secreto creado; AAB compilado en 5 min 37 s. |
| CI #2 (commit `fe42f94`) | **Success** (8 min 37 s): análisis y pruebas 2 min 28 s, AAB 5 min 56 s, 3 artefactos | Acciones actualizadas a Node.js 24: solo queda la advertencia esperada de la firma. |

Artefactos del intento #4: `app-release-debug-1` (51,4 MB, firmado con la clave
de depuración del runner, modo sin keystore) y `symbols-1` (3,05 MB), además
de `cobertura`.

![Resumen de la ejecución](img/s10-reto2-actions-resumen.png)
![Anotaciones y artefactos](img/s10-reto2-anotaciones-artefactos.png)
![Pasos del trabajo App Bundle de release](img/s10-reto2-pasos.png)
![CI #2 en verde con una sola advertencia](img/s10-reto2-ci2-verde.png)

**Advertencias del intento #4 y qué se hizo:**

| Advertencia | Acción |
|---|---|
| *Sin secretos de firma: el AAB se firma con la clave de depuración y no sirve para Play.* | Esperada: es el modo elegido para el curso. |
| *Node.js 20 is deprecated…* (`actions/checkout@v4`, `actions/setup-java@v4`, `actions/upload-artifact@v4`) | Corregida: el flujo usa `actions/checkout@v6`, `actions/setup-java@v5` y `actions/upload-artifact@v6`, que corren en Node.js 24. |
| *setup-java v4 is deprecated… migrate to actions/setup-java@v5* | Corregida con el mismo cambio. |
