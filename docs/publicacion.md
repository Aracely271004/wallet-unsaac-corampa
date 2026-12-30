# Publicación en Google Play (Sesión 10)

Cómo se firma, se compila, se verifica y se sube Wallet UNSAAC. Los comandos
son para **PowerShell en Windows**, desde la raíz del repositorio, uno a la
vez.

## 0. Lo que nunca va al repositorio

| Archivo | Dónde vive | Por qué |
|---|---|---|
| `android/keystore/wallet-unsaac.jks` | Solo en la PC, con copia de respaldo fuera del equipo | Es la identidad de la app: quien lo tenga puede firmar actualizaciones. |
| `android/key.properties` | Solo en la PC | Contiene las contraseñas del keystore. |
| `android/app/google-services.json` | Solo en la PC | Configuración de Firebase para Android (Sesión 5). |
| `build/symbols/` | Fuera del repositorio, guardado por versión | Sirve para leer los stack traces de la app ofuscada. |

Los cuatro están en `.gitignore`. En el repositorio solo va la plantilla
`android/key.properties.example`, con marcadores y sin contraseñas reales.

## 1. Versión

`pubspec.yaml` declara `version: 10.0.0+10`:

- `10.0.0` es el **versionName**, lo que ve el usuario. La app lo muestra al pie
  de la billetera desde `AppInfo.version`.
- `10` es el **versionCode**, el entero con el que Play ordena las versiones.
  Cada subida necesita uno mayor: si Play rechaza un AAB y se vuelve a subir,
  pasa a `10.0.0+11`. Nunca se repite ni se reduce.

`test/s10_version_test.dart` falla si el versionName de `pubspec.yaml` y
`AppInfo.version` no coinciden.

## 2. Generar el keystore (una sola vez)

`keytool` viene con el JDK. En esta PC se usa el de Android Studio:

```powershell
New-Item -ItemType Directory -Force android\keystore
```

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore android\keystore\wallet-unsaac.jks -keyalg RSA -keysize 2048 -validity 10000 -alias wallet-unsaac
```

- Pide una contraseña (dos veces) y datos del certificado: nombre, unidad,
  organización, ciudad, región y código de país (`PE`). Al final se confirma
  con `sí` o `yes`.
- El almacén se crea en formato PKCS12: la contraseña de la clave es la misma
  que la del almacén. En `key.properties`, `storePassword` y `keyPassword`
  llevan el mismo valor.
- **Respaldo:** guarda una copia del `.jks` y la contraseña en un lugar seguro
  fuera de la PC (por ejemplo, un gestor de contraseñas y una memoria USB). Si
  se pierde, no se pueden publicar actualizaciones con la misma firma.
- Nunca se envían por chat, correo ni capturas.

## 3. Crear `key.properties`

```powershell
Copy-Item android\key.properties.example android\key.properties
```

```powershell
notepad android\key.properties
```

Reemplaza los dos `cambia-esta-contrasena` por la contraseña real y guarda.
`keyAlias=wallet-unsaac` y `storeFile=../keystore/wallet-unsaac.jks` no
cambian: la ruta se resuelve desde `android/app/`, no desde la raíz.

Comprueba que Git ignora ambos archivos:

```powershell
git status --short android
```

No debe aparecer `key.properties` ni `keystore/`.

## 4. Cómo firma Gradle

`android/app/build.gradle.kts` lee `android/key.properties`:

- si existe, el `release` se firma con el keystore propio;
- si no existe, usa la firma de depuración para no bloquear el desarrollo y
  Gradle muestra la advertencia «android/key.properties no existe: el release
  se firma con la clave de depuración. No subas ese AAB a Play Console.»

## 5. Compilar el AAB

```powershell
flutter clean
```

```powershell
flutter pub get
```

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Resultado: `build/app/outputs/bundle/release/app-release.aab`. Copia
`build/symbols` a una carpeta fuera del repositorio con el nombre de la
versión (por ejemplo, `wallet-symbols-10.0.0+10`).

## 6. Verificar la firma

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
```

El campo **Propietario** (*Owner*) debe mostrar los datos que escribiste al
crear el keystore. Si dice `CN=Android Debug`, el AAB está firmado con la clave
de depuración: **no se sube**. Revisa la ruta y el contenido de
`key.properties`.

## 7. Verificar el AAB con bundletool

Descarga `bundletool-all-<versión>.jar` de
[github.com/google/bundletool/releases](https://github.com/google/bundletool/releases)
y guárdalo como `$env:USERPROFILE\tools\bundletool.jar`. Usa Java 11 o
superior.

**Nivel de API objetivo** (Play exige API 36 para apps nuevas desde el 31 de
agosto de 2026):

```powershell
java -jar "$env:USERPROFILE\tools\bundletool.jar" dump manifest --bundle build\app\outputs\bundle\release\app-release.aab --xpath /manifest/uses-sdk/@android:targetSdkVersion
```

**APK universal para probar en el teléfono:**

```powershell
java -jar "$env:USERPROFILE\tools\bundletool.jar" build-apks --bundle build\app\outputs\bundle\release\app-release.aab --output build\wallet.apks --mode universal
```

```powershell
java -jar "$env:USERPROFILE\tools\bundletool.jar" install-apks --apks build\wallet.apks --adb "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
```

Sin `--ks`, bundletool firma el APK universal con la clave de depuración de la
PC. Sirve para probar que el paquete se instala y funciona; el AAB que se sube
a Play sigue firmado con el keystore propio. Si ya hay una versión de
desarrollo instalada en el teléfono, desinstálala primero (firmas distintas).

**Prueba manual del APK:** iniciar sesión, crear y editar un movimiento,
consultar clima y tipo de cambio, abrir el panel, exportar el CSV y cerrar
sesión.

## 8. Publicar las reglas de Firestore

La corrección S-1 de la Sesión 9 (`users/{uid}` sin escrituras) solo protege
cuando se publica:

```powershell
firebase deploy --only firestore:rules
```

## 9. Play Console

Requiere una cuenta de desarrollador (tiene costo). Para el curso se usa la
cuenta del docente o del grupo; la publicación pública es opcional.

1. **Crear app:** nombre «Wallet UNSAAC», idioma español (Latinoamérica), tipo
   app, gratuita; aceptar las declaraciones.
2. **Ficha:** descripción corta y larga, ícono de 512 × 512, gráfico destacado
   de 1024 × 500, capturas reales sin datos personales, correo de contacto.
3. **Seguridad de los datos:**

   | Dato | Uso | ¿Compartido? |
   |---|---|---|
   | Correo electrónico | Autenticación (Firebase Auth). | No |
   | Movimientos financieros | Funcionalidad de la app (Firestore). | No |
   | Ubicación aproximada | Clima de Cusco. La app usa coordenadas fijas de Cusco y no pide permiso de ubicación al teléfono. | No |

4. **Clasificación de contenido:** responder el cuestionario con veracidad.
5. **Prueba interna:** Pruebas → Prueba interna → Crear versión → subir
   `app-release.aab` → agregar testers por correo → copiar el enlace de
   participación → instalar desde Play con una cuenta tester.

## 10. Resultado de la publicación (29 de diciembre de 2026)

| Verificación | Resultado |
|---|---|
| Keystore | `CN=Aracely Corampa Palacios, OU=EPIIS, O=UNSAAC, L=Cusco, ST=Cusco, C=PE` · RSA 2048 · SHA384withRSA · válido del 27/12/2026 al 14/05/2054 |
| AAB | `app-release.aab`, 52,3 MB, ofuscado; Gradle `bundleRelease` en 27,7 s con la caché caliente |
| Firma del AAB | SHA-256 `A1:DD:C1:4F:34:BE:7B:44:11:49:A6:76:72:0A:9E:14:65:29:81:09:90:EF:FB:09:CD:67:89:E8:4E:0D:AC:76`, igual a la del keystore |
| `targetSdkVersion` | 36 (bundletool 1.18.3) |
| Reglas | Publicadas en `wallet-unsaac-corampa` |
| Instalación | APK universal en un TECNO KJ5 (Android 13); flujo completo correcto |
| Recompilación tras la revisión por pares | AAB de `e23c675` con `android:dataExtractionRules="@xml/data_extraction_rules"` (verificado con `bundletool dump manifest`), misma firma; reinstalado en el teléfono |

**Hallazgo de la prueba en el teléfono:** «Acerca de» mostraba «Versión 4.0.0»
([antes](img/s10-acerca-de-antes.png), [después](img/s10-acerca-de-despues.png)) y el pie de la billetera había dicho
«2.0.0»: eran textos escritos a mano. Ambos usan ahora `AppInfo.version`, y
`test/s10_version_test.dart` falla si alguna pantalla vuelve a escribir una
versión a mano.

**Advertencias de la compilación que no impiden publicar:**

| Advertencia | Qué significa | Acción |
|---|---|---|
| *Your app uses the following plugins that apply Kotlin Gradle Plugin (KGP): firebase_core* | El plugin `firebase_core` todavía no usa el Kotlin integrado de Flutter; futuras versiones de Flutter dejarán de compilarlo. | Riesgo para actualizaciones futuras: actualizar `firebase_core` cuando publique una versión compatible. |
| *The generated ELF library contains unobfuscated DWARF debugging information* | La librería nativa conserva información de depuración. | Sin acción: el código Dart está ofuscado, los símbolos se guardan aparte y Play la recorta al generar los APK por dispositivo. |
| *SDK XML versions up to 3 but an SDK XML file of version 4* | Las herramientas de línea de comandos del SDK son más antiguas que Android Studio. | Opcional: actualizar *Android SDK Command-line Tools* en el SDK Manager. |
| Primera compilación: *keystore password was incorrect* | `key.properties` todavía no tenía guardada la contraseña final. | Se comprobó la contraseña del archivo contra el keystore con `keytool -list -storepass` y se volvió a compilar. |

## 11. Errores frecuentes

| Error | Causa | Solución |
|---|---|---|
| `Keystore file not found` | Ruta de `storeFile` mal escrita. | Debe ser `../keystore/wallet-unsaac.jks`, relativa a `android/app/`. |
| `Keystore was tampered with, or password was incorrect` | Contraseña de `key.properties` distinta de la del keystore. | Corrige `storePassword` y `keyPassword` (mismo valor en PKCS12). |
| `keytool` no se reconoce | El JDK no está en el `PATH`. | Usa la ruta completa de Android Studio (paso 2). |
| Play: «Your APK or Android App Bundle needs to have a version code higher…» | versionCode repetido. | Sube el número después de `+` en `pubspec.yaml`. |
| Play: «You uploaded an APK or Android App Bundle that was signed in debug mode» | Faltaba `key.properties` al compilar. | Créalo y vuelve a compilar; verifica con el paso 6. |
| Play: nivel de API objetivo demasiado bajo | `targetSdkVersion` menor que 36. | Actualiza Flutter o fija `targetSdk = 36` en `build.gradle.kts`. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Hay otra versión instalada con otra firma. | Desinstala la app del teléfono y repite `install-apks`. |
