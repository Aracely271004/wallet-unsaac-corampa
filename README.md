# Wallet UNSAAC — Sesión 10: publicación en Google Play y cierre (E4)

Aplicativo de finanzas personales del curso **Desarrollo de Software II
(IF616BIN)** de la Escuela Profesional de Ingeniería Informática y de Sistemas
de la UNSAAC.

Autora: **Aracely Fiorela Corampa Palacios** (código 222067).
Repositorio: `wallet-unsaac-corampa` · rama de trabajo `sesion-10` · ramas
de los retos de la Sesión 9: `s09-reto-1` … `s09-reto-3` (Sesión 8:
`s08-reto-N`; Sesión 7: `s07-reto-N`; Sesión 6: `s06-reto-N`; Sesión 5: `s05-reto-N`; Sesión 4:
`s04-reto-N`; Sesión 3: `s03-reto-N`; Sesión 2: `reto-1` … `reto-4`).

**Sesión 10 (miércoles 16 de diciembre de 2026):** la app se prepara para
Google Play. Versión `10.0.0+10`, firma de release con un keystore propio
leído desde `android/key.properties` (ninguno de los dos se versiona), App
Bundle ofuscado y verificado con bundletool, y la configuración de Play
Console para la pista de prueba interna. Se cierra el hallazgo S-3 de la
Sesión 9. Ver [Publicación (Sesión 10 · E4)](#publicación-sesión-10--e4).

**Sesión 9 (lunes 14 de diciembre de 2026):** la sesión no agrega una
pantalla: agrega calidad. Pruebas con dependencias simuladas por `mocktail`
(AuthBloc y WeatherBloc), casos límite, una prueba de integración en el
emulador (acceso → billetera → panel), reporte de cobertura, informe de
rendimiento con DevTools y una revisión de seguridad que corrigió dos
hallazgos: las reglas ya no permiten escribir el documento `users/{uid}` y la
app desactiva la copia de seguridad automática. Los retos automatizan las
pruebas de las reglas con el emulador de Firestore, miden el cálculo del panel
con 10 000 movimientos y escanean el historial en busca de secretos. Es
**D5**.

**Sesión 8 (miércoles 2 de diciembre de 2026):** una pestaña nueva, «Panel»,
convierte los movimientos en indicadores y gráficas. `DashboardCalculator`
filtra por tipo y fechas y luego agrega en el dominio (ingresos, egresos,
saldo, totales por categoría y por mes); la pantalla solo pinta los
resultados con `fl_chart`: un gráfico circular por categoría y un gráfico de
barras por mes. Los retos agregan el saldo acumulado por día, la comparación
de egresos con el mes anterior y la exportación del resumen a CSV. Cierra
**D4** y prepara la demostración de **E3**.

**Sesión 7 (lunes 30 de noviembre de 2026):** el panel consume una API REST
pública, Open-Meteo, para mostrar el clima de Cusco. El repositorio HTTP
construye la `Uri`, aplica un tiempo de espera, revisa el código HTTP antes de
decodificar, traduce cada error a un motivo y un mensaje, y reintenta una vez
solo los fallos transitorios. La tarjeta distingue carga, éxito y error con
«Reintentar». Firestore y el servicio externo están desacoplados: si el clima
falla, la billetera sigue operativa. Es la base de **D4**.

**Sesión 6 (miércoles 25 de noviembre de 2026):** la billetera tiene CRUD
completo. «Nueva transacción» y el lápiz de cada fila abren el mismo
formulario validado; eliminar pide confirmación; la pantalla usa
`BlocConsumer` y `BlocSelector`, una lista con `ListView.builder` y claves
estables, y estados de carga, vacío, datos y error que se distinguen. Los
botones de demostración desaparecen. Con esto se cierra **D3**.

**Sesión 5 (lunes 23 de noviembre de 2026):** los movimientos dejan la memoria
y pasan a Cloud Firestore, en una subcolección por usuario
(`users/{uid}/transactions/{txId}`) protegida con reglas que aíslan a cada
usuario y validan los datos. Un mapeador traduce la entidad al documento
(`DateTime` ↔ `Timestamp`) y el repositorio expone `watchSummary()` con
`snapshots()`; el `MovementsBloc` lo escucha. Es la base de **D3**.

**Sesión 4 (miércoles 18 de noviembre de 2026):** la navegación pasa a ser
declarativa con GoRouter. Un guardián de sesión (`redirect`) protege las
rutas privadas, `refreshListenable` lo reevalúa cuando cambia el `AuthBloc`,
una barra inferior con `StatefulShellRoute` organiza billetera, perfil y
ajustes, el detalle se abre con `/movement/:id` y una página de error atiende
las rutas inexistentes. El `AuthGate` de la Sesión 3 se retira: su trabajo lo
hace el guardián. Con esto se cierra **D2**.

**Sesión 3 (lunes 16 de noviembre de 2026):** la billetera ahora sabe quién la
usa. Agrega registro, inicio y cierre de sesión con Firebase Authentication
(correo y contraseña), sesión persistente con `authStateChanges`, un `AuthBloc`
probado sin Firebase y un `AuthGate` que decide entre el acceso y la billetera.
Es el avance de **D2**, que se completa en la Sesión 4 con GoRouter.

Esta versión parte del proyecto de la **Sesión 1** (arquitectura por capas,
`ThemeCubit`, Firebase preparado y los cuatro retos de esa sesión) y agrega el
**flujo BLoC completo de movimientos** de la **Sesión 2 (miércoles 11 de
noviembre de 2026)**: alta, baja, edición, vaciado y filtro, con pruebas
unitarias y de widget. Los datos siguen siendo de demostración en memoria;
Firestore se incorpora en la Sesión 5.

## Estado verificado

| Verificación | Resultado |
|---|---|
| `flutter --version` | Flutter 3.44.9 · Dart 3.13.4 (canal estable) |
| `flutter analyze` | No issues found! |
| `flutter test` | +264 (244 de las Sesiones 1–8, 16 de la Sesión 9 y 4 de la Sesión 10). Última corrida verificada: 02:29 +262, antes de las correcciones de la revisión por pares |
| Prueba de integración | 01:17 +1: All tests passed! (emulador Pixel 7) |
| Reglas de Firestore (Reto 1) | 12 aprobadas, 0 fallidas (emulador) |
| Plataforma | Android (`applicationId` `pe.edu.unsaac.wallet_unsaac`) |
| AAB de release (Sesión 10) | `app-release.aab` de 52,3 MB, firmado con el keystore propio (SHA-256 `A1:DD:C1:4F:…:0D:AC:76`), `targetSdkVersion` 36 |
| Instalación del APK universal | TECNO KJ5 (Android 13): flujo completo verificado el 29/12/2026 |

Punto de partida (paso 1 del taller de la Sesión 3): la Sesión 2 terminó con
`flutter analyze` sin observaciones y **78** pruebas aprobadas (la guía espera
27 porque el proyecto de referencia no tiene los retos de las Sesiones 1 y 2).

> El proyecto no incluye credenciales reales de Firebase. Mientras
> `lib/firebase_options.dart` conserve los marcadores `REEMPLAZAR_...`, la app
> arranca en **modo local** y muestra el estado «Firebase: no configurado».
> Esto es intencional: permite trabajar la sesión sin depender de una cuenta de
> Firebase y evita subir credenciales al repositorio.

## Requisitos

- Flutter 3.44.9 (canal estable, versión verificada) y Dart 3.12.2 o superior.
  Con Flutter 3.50 el proyecto compila y pasa las pruebas, pero `flutter
  analyze` muestra avisos *info* de APIs de Material marcadas como obsoletas y
  `flutter pub get` regenera algunos archivos (revisión por pares).
- Android Studio con SDK de Android y un emulador con Google Play, o un
  dispositivo físico con depuración USB.
- Git.
- Para conectar Firebase: una cuenta de Google y FlutterFire CLI.

## Puesta en marcha

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

La app abre en la pantalla **Inicia sesión**. En modo local (sin Firebase) la
cuenta de demostración es `estudiante@unsaac.edu.pe` / `wallet123`; también se
puede crear una cuenta nueva con **Crear cuenta**. Después del acceso aparece
la billetera con datos de demostración: saldo `S/ 1,274.60` y siete
movimientos. Los botones **Ingreso** y **Egreso** registran movimientos de
demostración, cada fila tiene acciones de **editar** y **eliminar**, el menú
**⋮ → Vaciar historial** pide confirmación y el selector **Todos / Ingresos /
Egresos** filtra la lista sin cambiar el saldo.

### Conectar Firebase (paso de la sesión)

1. Crear el proyecto en <https://console.firebase.google.com/>.
2. Registrar una aplicación **Android** con el `applicationId`
   `pe.edu.unsaac.wallet_unsaac`.
3. Instalar y ejecutar FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

4. Seleccionar el proyecto, la plataforma `android` y confirmar. El comando
   sobrescribe `lib/firebase_options.dart` con las credenciales reales.
5. Volver a ejecutar `flutter run`. La tarjeta inferior debe mostrar
   «Firebase: conectado».

El `applicationId` se cambia en `android/app/build.gradle.kts`. Si se modifica,
hay que registrar de nuevo la app en Firebase Console y repetir
`flutterfire configure`.

## Estructura del proyecto

```text
lib/
├── main.dart                      # ensureInitialized → Firebase → runApp
├── app.dart                       # providers, MaterialApp y tema
├── firebase_options.dart          # plantilla que genera flutterfire configure
├── core/
│   ├── router/                    # Sesión 4: rutas, guardián y adaptador
│   │   ├── app_routes.dart
│   │   ├── app_router.dart
│   │   └── go_router_refresh_stream.dart
│   ├── config/
│   │   ├── demo_credentials.dart  # cuenta del modo local (Sesión 3)
│   │   ├── firebase_bootstrap.dart
│   │   └── firebase_status.dart
│   ├── theme/
│   │   ├── app_theme.dart         # ColorScheme.fromSeed (claro/oscuro)
│   │   ├── theme_cubit.dart       # lógica del tema
│   │   └── theme_state.dart       # estado inmutable con Equatable
│   └── utils/
│       └── money.dart             # formato de soles y fechas
firestore.rules                    # Sesión 5: aislamiento por uid y validación
firestore.indexes.json             # Sesión 5: índice compuesto (type, date)
firebase.json · .firebaserc        # despliegue con firebase deploy
└── features/
    ├── navigation/                # Sesión 4: shell y perfil
    ├── settings/                  # Sesión 4 · Reto 3
    ├── auth/                      # Sesión 3
    │   ├── domain/                # AuthUser, AuthException, AuthRepository
    │   ├── data/                  # mapper de errores, Firebase y modo local
    │   └── presentation/          # AuthBloc, AuthGate, login, registro,
    │                              # validadores y diálogos de los retos
    └── wallet/
        ├── domain/
        │   ├── entities/
        │   │   ├── movement.dart        # S5: deletedAt y auditoría
        │   │   ├── month_range.dart     # S5 · Reto 1
        │   │   └── wallet_summary.dart
        │   ├── failures/
        │   │   └── wallet_failure.dart  # S5: error ya traducido
        │   └── repositories/
        │       └── wallet_repository.dart  # S5: watchSummary, watchMonth…
        ├── data/
        │   ├── mappers/                 # S5: entidad ↔ documento y errores
        │   │   ├── movement_firestore_mapper.dart
        │   │   └── firestore_error_mapper.dart
        │   └── repositories/
        │       ├── firestore_wallet_repository.dart  # S5: snapshots()
        │       └── in_memory_wallet_repository.dart  # S5: stream local
        └── presentation/
            ├── blocs/movements/
            │   ├── movement_filter.dart   # Reto 4: all · income · expense
            │   ├── movement_search.dart   # S6 · Reto 2: búsqueda
            │   ├── movements_event.dart   # jerarquía sellada de intenciones
            │   ├── movements_state.dart   # jerarquía sellada de estados
            │   └── movements_bloc.dart    # un manejador por evento
            ├── cubit/                     # PrivacyCubit (Reto 2, Sesión 1)
            │                              # TrashCubit (S6 · Reto 3)
            ├── pages/
            │   ├── wallet_home_page.dart  # S6: BlocConsumer + BlocSelector
            │   ├── movement_detail_page.dart
            │   └── trash_page.dart        # S6 · Reto 3: papelera
            └── widgets/
                ├── balance_card.dart
                ├── movement_form_sheet.dart   # S6: alta y edición
                ├── firebase_status_card.dart
                ├── movement_tile.dart         # acciones editar y eliminar
                └── seed_color_sheet.dart
test/
├── support/movements_fixtures.dart   # semilla determinista compartida
├── support/movement_form_helpers.dart # S6: formulario y confirmación
├── movements_bloc_test.dart          # 9 pruebas del taller
├── movements_state_test.dart         # 5 pruebas de igualdad
└── reto1_… reto4_….dart              # pruebas de cada reto
```

La regla de dependencia es unidireccional:

```text
presentation → domain ← data
```

- `presentation` conoce `domain`, nunca `data`.
- `data` implementa las interfaces de `domain`.
- `domain` no importa Flutter, Firebase ni HTTP.

El diagrama editable está en [`docs/arquitectura.md`](docs/arquitectura.md).

## Publicación (Sesión 10 · E4)

| Archivo | Cambio |
|---|---|
| `pubspec.yaml` | `version: 10.0.0+10` (versionName 10.0.0, versionCode 10). |
| `lib/core/config/app_info.dart` | Versión visible al pie de la billetera; antes decía «2.0.0» escrito a mano. |
| `android/key.properties.example` | Plantilla de credenciales de firma, sin contraseñas reales. |
| `android/app/build.gradle.kts` | Firma de release si existe `android/key.properties`; si no, firma de depuración y una advertencia de Gradle. |
| `.gitignore` | Agrega `/android/keystore/` (ya cubría `key.properties`, `*.jks` y `*.keystore`). |
| `test/s10_version_test.dart` | 4 pruebas: formato de la versión, versión visible igual a `pubspec.yaml`, ninguna pantalla con la versión escrita a mano, archivos de firma ignorados y plantilla presente. |
| [`docs/publicacion.md`](docs/publicacion.md) | Paso a paso en PowerShell: keystore, `key.properties`, AAB, verificación de firma, bundletool, reglas, Play Console y errores frecuentes. |
| [`docs/checklist_publicacion.md`](docs/checklist_publicacion.md) | Checklist con la evidencia de cada punto. |
| `lib/features/settings/presentation/pages/settings_section_page.dart` | «Acerca de» decía «Versión 4.0.0» escrito a mano; ahora usa `AppInfo.version` (hallazgo de la prueba en el teléfono). |
| `docs/img/s10-*.png` | Capturas de la app de release instalada en el teléfono. |
| [`docs/manual_usuario.md`](docs/manual_usuario.md) | Manual de usuario: acceso, billetera, clima, panel, ajustes y problemas frecuentes. |
| [`docs/manual_tecnico.md`](docs/manual_tecnico.md) | Manual técnico: tecnologías, arquitectura, datos, configuración, pruebas, build y limitaciones. |
| [`docs/guion_video.md`](docs/guion_video.md) | Guion del video de 4 minutos, escena por escena. |
| [`docs/poster.md`](docs/poster.md) | Estructura y contenido del póster. |

**Compilar el AAB firmado** (con `android/key.properties` creado):

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Sin `key.properties` el comando funciona igual, pero firma con la clave de
depuración: ese AAB no se sube a Play. La firma se verifica con
`keytool -printcert -jarfile` (paso 6 de `docs/publicacion.md`).

### Entrega de E4

| Evidencia | Estado |
|---|---|
| Producto en dispositivo | APK de release instalado en un TECNO KJ5 (Android 13); flujo completo verificado. |
| AAB firmado | `app-release.aab` (52,3 MB, `targetSdkVersion` 36), firmado con el keystore propio; no se versiona. |
| Pista interna de Play | No aplica: el grupo no tiene cuenta de desarrollador. La guía acepta «AAB firmado o APK release». |
| Repositorio | Rama `sesion-10`, README y commits por sesión. |
| Manuales | `docs/manual_usuario.md` y `docs/manual_tecnico.md`. |
| Video | [youtu.be/BsP6tNEiwPc](https://youtu.be/BsP6tNEiwPc) (YouTube, no listado), grabado con la app de release en el teléfono; guion en `docs/guion_video.md`. |
| Póster | Diseño A3 con los QR del repositorio y del video (estructura en `docs/poster.md`); falta exportarlo como `docs/poster.pdf`. |
| Checklist de publicación | [`docs/checklist_publicacion.md`](docs/checklist_publicacion.md). |

**Verificar el AAB** (comandos completos en `docs/publicacion.md`):

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
java -jar "$env:USERPROFILE\tools\bundletool.jar" dump manifest --bundle build\app\outputs\bundle\release\app-release.aab --xpath /manifest/uses-sdk/@android:targetSdkVersion
java -jar "$env:USERPROFILE\tools\bundletool.jar" build-apks --bundle build\app\outputs\bundle\release\app-release.aab --output build\wallet.apks --mode universal --overwrite
java -jar "$env:USERPROFILE\tools\bundletool.jar" install-apks --apks build\wallet.apks --adb "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
```

**Capturas de la app de release**

| Billetera | Clima y tipo de cambio | Panel | Gráficas |
|---|---|---|---|
| ![Billetera](docs/img/s10-1-billetera-version.png) | ![Clima y tipo de cambio](docs/img/s10-2-clima-tipo-cambio.png) | ![Panel](docs/img/s10-4-panel.png) | ![Gráficas](docs/img/s10-5-panel-graficas.png) |

### Aprendizajes y brechas

**Aprendizajes**

- Medir antes de optimizar: DevTools mostró que la tarjeta de saldo se
  reconstruía con cada letra de la búsqueda, algo que el código parecía
  evitar.
- Las reglas de Firestore se prueban como código, con el emulador, antes de
  publicarlas.
- La firma se separa del repositorio: el keystore y sus contraseñas viven solo
  en la PC y en un respaldo; Gradle los lee de `key.properties`.
- Probar el paquete de release en un teléfono real encontró dos versiones
  escritas a mano («2.0.0» y «4.0.0») que ninguna prueba cubría; ahora una
  prueba lo impide.

**Brechas**

- Sin publicación en Google Play ni pista interna, por falta de cuenta de
  desarrollador.
- La clave de API de Firebase no está restringida en Google Cloud y no se usa
  App Check (hallazgos S-4 y S-5).
- `firebase_core` usa el Kotlin Gradle Plugin, que futuras versiones de
  Flutter no admitirán.
- Solo Android, una moneda y una ciudad para el clima.

### Declaración de uso de IA

Declaro que utilicé Claude (Anthropic), un asistente de inteligencia
artificial, durante todo el proyecto: generó la mayor parte del código de la
app y de las pruebas, los retos, la configuración de firma y de integración
continua, los documentos de `docs/` (manuales, guion del video, informes de
rendimiento, cobertura y seguridad) y el diseño del póster, y me guio paso a
paso en la terminal y en DevTools.

Fueron mías estas partes: ejecutar y verificar cada entrega (`flutter
analyze`, `flutter test`, la prueba de integración, las pruebas de reglas con
el emulador, el benchmark y gitleaks); generar y resguardar el keystore, cuya
contraseña solo conozco yo; compilar y firmar el AAB e instalar la app en mi
teléfono; medir con DevTools y tomar las capturas; probar la app y reportar
los errores que encontré (por ejemplo, las versiones escritas a mano en
«Acerca de»); coordinar la revisión por pares; publicar las reglas; y grabar y
narrar el video. Revisé el código para poder explicar y defender cualquier
línea del repositorio.

## Pruebas, rendimiento y seguridad (Sesión 9 · D5)

### La suite por niveles

| Nivel | Cantidad | Qué cubre | Dependencias |
|---|---|---|---|
| Unitarias (dominio, blocs, repositorios) | La mayoría de las 260 | Cálculos, mapeadores, mensajes, blocs con `bloc_test`, repositorios HTTP con `MockClient`. | Simuladas: repositorios falsos o `mocktail`. |
| Widget | Una o varias por pantalla | Estados de carga, vacío, error y datos; formularios; filtros; navegación. | Repositorios en memoria. |
| Integración | 1 | Acceso → billetera → panel, en el emulador. | App real en modo local. |
| Reglas (Reto 1) | 12 (Node) | `firestore.rules` contra el emulador de Firestore. | Emulador, nunca producción. |

**Pruebas nuevas de la Sesión 9**

| Archivo | N.º | Qué verifica |
|---|---|---|
| `test/mocktail_auth_bloc_test.dart` | 4 | Login correcto (y que `signIn` se llamó una vez con esos datos), credenciales inválidas, sesión restaurada por el stream y cierre de sesión. |
| `test/mocktail_weather_bloc_test.dart` | 2 | Clima obtenido (con verificación de la llamada) y tiempo agotado. |
| `test/dashboard_edge_test.dart` | 2 | Filtro sin coincidencias y saldo negativo. |
| `test/weather_failure_messages_test.dart` | 2 | Todo motivo de error tiene mensaje; el de red conserva el suyo. |
| `test/s09_reto2_benchmark_data_test.dart` | 2 | Reto 2: datos deterministas y cálculo correcto con 10 000 movimientos. |
| `test/s09_balance_rebuild_test.dart` | 2 | Hallazgo R-4: buscar no reconstruye la tarjeta de saldo; ocultar el saldo sí. |
| `test/s09_revision_pares_test.dart` | 2 | Revisión por pares: `dataExtractionRules` excluye la copia y la transferencia entre teléfonos; la excepción de gitleaks para `firebase_options.dart` solo aplica a claves de API. |
| `integration_test/app_test.dart` | 1 | Flujo crítico en el emulador. |
| `firestore-tests/rules.test.mjs` | 12 | Reto 1. |

**Por qué `mocktail`.** El repositorio falso de las sesiones anteriores
devuelve datos fijos; el mock permite declarar la respuesta de cada llamada
(`when(...).thenAnswer/thenThrow`) y comprobar cuántas veces y con qué
argumentos se llamó (`verify(...).called(1)`). No necesita generar código.
Simular la dependencia no demuestra que la implementación real funcione: ese
hueco lo cubren la prueba de integración y las pruebas de reglas.

### Comandos

```powershell
# Unitarias y de widget
flutter test

# Integración (con el emulador encendido)
flutter test integration_test/app_test.dart

# Cobertura
flutter test --coverage
dart run tool/coverage_summary.dart

# Reglas (Reto 1): instalar las dependencias una vez
cd firestore-tests; npm install; cd ..
# y correrlas contra el emulador (puerto 8085, ver firebase.json)
firebase emulators:exec --only firestore --project demo-wallet-unsaac "node --test firestore-tests/rules.test.mjs"

# Benchmark del panel (Reto 2)
dart run tool/benchmark_dashboard.dart

# Escaneo de secretos (Reto 3), con gitleaks descomprimido en tools\gitleaks
& "$env:USERPROFILE\tools\gitleaks\gitleaks.exe" git --config .gitleaks.toml --redact -v
& "$env:USERPROFILE\tools\gitleaks\gitleaks.exe" dir . --config .gitleaks.toml --redact -v
```

**Notas para Windows**

- El emulador de Firestore necesita **Java 21**. Si `java -version` muestra
  una versión anterior, se puede usar el JDK que trae Android Studio solo en
  esa terminal:

  ```powershell
  $env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
  $env:Path = "$env:JAVA_HOME\bin;$env:Path"
  ```

- `npm --prefix firestore-tests …` no funcionó en PowerShell; por eso se entra
  a la carpeta para instalar y se llama a `node --test` con la ruta completa.
- El puerto 8080 estaba ocupado en la PC; el emulador usa el **8085**.
- No ejecutar `npm audit fix --force` en `firestore-tests/` (hallazgo S-7 de
  `docs/seguridad.md`).
- La medición con DevTools se hizo en un teléfono (TECNO KJ5) con depuración
  USB: el modo profile no funciona en el emulador.

La prueba de integración usa el modo local (`FirebaseStatus.notConfigured()`):
la cuenta de demostración y datos en memoria. No depende de la red ni toca los
datos de Firestore. Si no hay emulador o dispositivo conectado, falla con «No
supported devices connected»: no se reemplaza por una prueba de widget.

### Documentos de D5

| Documento | Contenido |
|---|---|
| [`docs/cobertura.md`](docs/cobertura.md) | Resumen de cobertura por capa, archivos menos cubiertos y exclusiones justificadas. |
| [`docs/informe_rendimiento.md`](docs/informe_rendimiento.md) | Entorno, flujo medido, capturas de DevTools, números, cambios y limitaciones. |
| [`docs/seguridad.md`](docs/seguridad.md) | Checklist, hallazgos priorizados, ofuscación y qué se guarda en el dispositivo. |
| [`docs/escaneo_secretos.md`](docs/escaneo_secretos.md) | Reto 3. |
| [`docs/revision_pares.md`](docs/revision_pares.md) | Revisión por pares y tres hallazgos. |
| [`docs/guia_revision_pares.md`](docs/guia_revision_pares.md) | Instrucciones para quien revisa: comandos, qué leer y plantilla de respuesta. |
| [`docs/img/`](docs/img) | Capturas de DevTools citadas en el informe de rendimiento. |

### Hallazgos de seguridad corregidos

| ID | Hallazgo | Corrección |
|---|---|---|
| S-1 | `users/{uid}` aceptaba escrituras de la dueña sin validar campos ni tamaño, aunque la app nunca escribe ese documento. | `allow create, update: if false;`. Cubierto por el Reto 1. Publicado: `firebase deploy --only firestore:rules` el 29/12/2026 confirmó que esa versión ya estaba en la base real. |
| S-2 | `allowBackup` activo por defecto. | `android:allowBackup="false"` y `dataExtractionRules` para la transferencia entre teléfonos de Android 12 o superior (revisión por pares). |

Pendientes con plan: firma de release propia (S10), restringir la clave de
API en Google Cloud Console y evaluar App Check (ver `docs/seguridad.md`).

### Hallazgos de rendimiento corregidos

| ID | Hallazgo | Corrección | Efecto |
|---|---|---|---|
| R-1 | Con 10 000 movimientos, el cálculo del panel tardaba ~90 ms: un `DateTime` local y una clave de texto por movimiento. | Claves enteras por día y mes. | Mediana de 89,9 a 5,0 ms. |
| R-4 | La tarjeta de saldo se reconstruía con cada letra de la búsqueda (DevTools, *Rebuild Stats*). | `const _BalanceSection()` que escucha sola el resumen y la privacidad. | De 7 a 1 reconstrucción. |

Con el cálculo corregido no se usa `compute`: en el mismo hilo tarda 5 ms con
10 000 movimientos y con `Isolate.run`, 7,9 ms. Detalle y capturas en
`docs/informe_rendimiento.md`.

### Ofuscación

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

Se guardan los símbolos de `build/symbols` (fuera del repositorio) para
interpretar los stack traces con `flutter symbolize`. La ofuscación dificulta
la ingeniería inversa del cliente, pero no reemplaza las reglas del servidor.

### Retos de la Sesión 9

| Reto | Decisión principal | Evidencia |
|---|---|---|
| 1 · Reglas automatizadas | Carpeta `firestore-tests/` con `@firebase/rules-unit-testing` 5 y el corredor de pruebas de Node (`node --test`), sin otras dependencias. Proyecto `demo-wallet-unsaac`: el emulador lo trata como local y nunca toca producción. 12 casos: lectura propia, ajena y sin sesión; alta válida, en ruta ajena, con tipo desconocido, monto no positivo, campo extra o autoría falsa; borrado lógico válido; cambio de autoría rechazado; documento del usuario no escribible (S-1). Requisitos: Node 20+, Firebase CLI y Java 21 (el JDK de Android Studio sirve con `JAVA_HOME`). Frente a la prueba manual de la Sesión 5 (simulador de reglas con dos usuarios): se repite en segundos, cubre más casos y detecta una regresión antes de publicar. | `firestore-tests/rules.test.mjs` |
| 2 · Benchmark del panel | `tool/benchmark_dashboard.dart` genera 1 000 y 10 000 movimientos deterministas (`tool/benchmark_data.dart`), mide `DashboardCalculator.build` (mediana y p95 de 50 corridas tras calentar) y lo compara con `Isolate.run`, que es lo que hace `compute` (crear el isolate y copiar los datos). El benchmark reveló el hallazgo R-1 (de 89,9 a 5,0 ms con 10 000 movimientos tras corregirlo). Decisión: **sin `compute`**, porque `Isolate.run` (7,9 ms) cuesta más que calcular en el mismo hilo (5,0 ms). | `docs/informe_rendimiento.md` |
| 3 · Escaneo de secretos | gitleaks 8.30.1 con las reglas por defecto y tres excepciones revisadas: la clave de API de Firebase (no es un secreto; se mitiga restringiéndola), los compilados de `build/` y `.dart_tool/`, y la clave ficticia de las pruebas de la Sesión 7. Resultado final: historial (96 commits) y árbol sin secretos. Nunca se versionaron `google-services.json`, keystores ni `.env`. | `docs/escaneo_secretos.md`, `.gitleaks.toml` |

### Lista de D5

| N.º | Verificación | Cumple |
|---|---|---|
| 1 | Suite de pruebas unitarias y de widget (260). | ✔ |
| 2 | Una prueba de integración. | ✔ |
| 3 | Cobertura generada y explicada (85,9 %). | ✔ |
| 4 | Informe de rendimiento con capturas. | ✔ |
| 5 | Checklist de seguridad. | ✔ |
| 6 | Secretos y reglas revisados. | ✔ |
| 7 | Ofuscación documentada. | ✔ |
| 8 | Revisión por pares (Timoteo Quispe Merma; tres hallazgos corregidos, ver `docs/revision_pares.md`). | ✔ |
| 9 | Hallazgos priorizados. | ✔ |
| 10 | `flutter analyze` y pruebas en verde. | ✔ |

## Panel y gráficas (Sesión 8 · cierre de D4 y E3)

### Del dato al indicador

```text
MovementsBloc (mismo de la billetera)
   │ MovementsReady(summary)
   ▼
DashboardPage ── filtro (tipo, desde, hasta) en su propio estado
   │ DashboardCalculator.build(summary, type, from, to)   ← dominio
   ▼
DashboardData: ingresos · egresos · saldo · byCategory · byMonth
               · dailyBalance (Reto 1) · expenseComparison (Reto 2)
   │
   ▼
Indicadores · PieChart · BarChart · LineChart · tarjeta de comparación
```

1. **Filtrar antes de agregar.** Si el filtro es «Egresos», los ingresos son
   0 y las categorías solo tienen egresos: los indicadores y las gráficas
   cuentan los mismos movimientos.
2. **Agregar en el dominio.** `DashboardCalculator` no importa widgets,
   Firestore ni `fl_chart`; se prueba con pruebas unitarias.
3. **Pintar en la interfaz.** Los gráficos reciben `DashboardData`, no la
   lista de movimientos.

El saldo del panel es el del **conjunto filtrado**, no necesariamente el
histórico; el botón de fechas muestra el período activo («Todo el período» o
«dd/mm/aaaa – dd/mm/aaaa») y el contador dice cuántos movimientos entran.

### Archivos

| Ruta | Responsabilidad |
|---|---|
| `lib/features/dashboard/domain/entities/dashboard_data.dart` | `CategoryTotal`, `MonthlyTotal`, `DashboardData`, `DashboardFilter` y `DashboardCalculator`. |
| `lib/features/dashboard/presentation/pages/dashboard_page.dart` | Estados, filtros, indicadores, gráfico circular y de barras. |
| `lib/core/router/app_routes.dart` · `app_router.dart` | Ruta `/dashboard`, segunda rama del `StatefulShellRoute`. |
| `lib/features/navigation/presentation/widgets/shell_scaffold.dart` | Pestaña «Panel» (`nav_dashboard`). |
| `domain/entities/balance_point.dart` · `widgets/balance_line_chart.dart` | Reto 1. |
| `domain/entities/expense_comparison.dart` · `widgets/expense_comparison_card.dart` | Reto 2. |
| `domain/dashboard_csv.dart` | Reto 3. |

La barra inferior queda **Billetera · Panel · Perfil · Ajustes**. El panel
observa el mismo `MovementsBloc`: no crea una segunda fuente de datos. No
cambian el modelo de datos, las reglas de Firestore, el CRUD, el clima ni la
autenticación.

### Decisiones de las gráficas

| Gráfica | Decisiones |
|---|---|
| Circular por categoría | Categorías de mayor a menor; porcentaje dentro del sector solo si es ≥ 8 % (evita solapamientos); leyenda con nombre y monto; como máximo seis sectores: si hay más categorías, las menores se agrupan en «Otras» (`DashboardData.topCategories`). |
| Barras por mes | Dos barras por mes (ingresos y egresos) con los colores del tema; eje Y desde cero; `maxY` con 25 % de margen; etiquetas «nov 26»; grilla horizontal suave; leyenda. |
| Líneas del saldo (Reto 1) | Eje X en días reales desde el primer movimiento (no por índice); eje Y siempre incluye el cero, con la línea del cero marcada; color de error si el saldo final es negativo. |
| Todas | Estado vacío propio: un filtro sin datos no es un error. |

### Estados

| Estado de `MovementsBloc` | Panel |
|---|---|
| `Initial` / `Loading` | Indicador de carga. |
| `Failure` | Mensaje y «Reintentar» (`dashboard_retry`), que vuelve a enviar `MovementsStarted`. |
| `Ready` sin movimientos en el filtro | Indicadores en S/ 0.00, «0 movimientos…» y «No hay datos para estos filtros.» en las gráficas. |
| `Ready` con datos | Indicadores, comparación y tres gráficas. |

### Rendimiento (paso 12)

Decisión documentada, sin optimizaciones a ciegas:

- **Recalcular solo si cambia algo.** `_DashboardPageState` guarda el último
  resultado y solo llama a `DashboardCalculator` si cambió el resumen (otro
  objeto) o el filtro.
- **No reconstruir por estados ajenos.** El `BlocBuilder` usa `buildWhen`:
  la búsqueda de la billetera, «Guardando…» o un mensaje emiten un
  `MovementsReady` con el mismo resumen y el panel no se reconstruye.
- **Datos agregados.** Las gráficas reciben `DashboardData`; con 7 categorías
  y 2 meses, el gráfico pinta 7 sectores y 4 barras, aunque haya cientos de
  movimientos.
- **Repintado aislado.** Cada gráfica está en un `RepaintBoundary`.
- **Medición.** El cálculo es lineal en el número de movimientos (una sola
  pasada más dos ordenamientos pequeños). Para medir:
  `flutter run --profile` y, en DevTools, la vista *Performance* al cambiar de
  filtro. No se agregaron isolates ni cachés persistentes: con los volúmenes
  del curso no hay evidencia de que hagan falta.

### Retos de la Sesión 8

| Reto | Decisión principal | Pruebas |
|---|---|---|
| 1 · Saldo acumulado | `BalanceSeries.build` en el dominio: suma por día (ingresos positivos, egresos negativos), ordena y acumula. La calculadora la construye con los mismos movimientos filtrados (`dailyBalance`). `BalanceLineChart` la pinta con estado vacío propio y el texto «Cierre: S/ … al dd/mm/aaaa». | `s08_reto1_saldo_acumulado_test.dart` (5) |
| 2 · Mes anterior | `ExpenseComparison.fromMonths` compara el último mes de la serie con el mes calendario anterior (enero → diciembre del año previo), aunque ese mes no tenga movimientos. Si el mes anterior no tuvo egresos, `changePercent` es `null`: no se divide entre cero y la tarjeta explica que no hay base. Más gasto = flecha hacia arriba en color de error; menos gasto = flecha hacia abajo. | `s08_reto2_mes_anterior_test.dart` (7) |
| 3 · Exportar a CSV | «Copiar CSV» copia al portapapeles `categoria,total,movimientos` y una línea por categoría (montos con punto y dos decimales). Campos escapados según RFC 4180 y protección contra **inyección de fórmulas** (un campo que empieza con `=`, `+`, `-` o `@` se antepone con `'`). Se usa el portapapeles de Flutter: sin dependencias nuevas ni archivos en el dispositivo. **No se exportan** identificadores, uid, correo, títulos (texto libre que puede tener datos personales) ni marcas de auditoría: solo agregados. | `s08_reto3_csv_test.dart` (5) |

### Pruebas de la Sesión 8

| Archivo | N.º | Qué verifica |
|---|---|---|
| `dashboard_calculator_test.dart` | 6 | Totales y saldo, orden de categorías, meses cronológicos, filtro por tipo, filtro por rango y resumen vacío. |
| `dashboard_page_test.dart` | 5 | Indicadores y gráficas visibles, filtro «Egresos» (7 → 4 movimientos), estado vacío, estado de error con «Reintentar» y la pestaña Panel desde la app. |
| `s08_reto1_…` · `s08_reto2_…` · `s08_reto3_…` | 17 | Retos. |

Las 216 pruebas de las Sesiones 1 a 7 no cambian. Total: 244.

### E3: demostración de 5 minutos

| Tiempo | Contenido |
|---|---|
| 30 s | Problema y usuario: estudiantes que necesitan controlar ingresos y gastos del mes. |
| 2 min | Flujo en vivo: iniciar sesión → registrar un egreso → verlo en la billetera → abrir «Panel» y filtrar «Egresos». |
| 1 min | Arquitectura y datos: capas, Firestore por usuario con reglas, Open-Meteo, cálculo en el dominio. |
| 45 s | Pruebas: `flutter test` en verde y capturas. |
| 45 s | Brechas y plan. |

**Brechas conocidas y plan de cierre**

| Brecha | Plan |
|---|---|
| El selector de fechas usa el idioma del sistema; la app no declara `flutter_localizations`. | Agregar localización en español (S9). |
| El panel agrega en memoria todo el resumen del usuario. | Medir con `--profile`; si crece, filtrar por rango en la consulta de Firestore (`watchMonth`). |
| Sin pruebas de integración en dispositivo. | Agregar `integration_test` en la Sesión 9. |
| Endurecimiento de seguridad (App Check, reglas con límites de tamaño). | Sesión 9. |

### Lista de D4

| N.º | Verificación | Cumple |
|---|---|---|
| 1 | Servicio externo integrado (S7). | ✔ |
| 2 | Panel con indicadores. | ✔ |
| 3 | Gráficas de categoría y mes. | ✔ |
| 4 | Filtros por tipo y fecha. | ✔ |
| 5 | Estado vacío y de error. | ✔ |
| 6 | Pruebas de cálculo y widget. | ✔ |
| 7 | `flutter analyze` y pruebas en verde. | ✔ |
| 8 | README y evidencias. | ✔ |

### Lista de E3

| N.º | Verificación | Cumple |
|---|---|---|
| 1 | Demo funcional de 5 minutos. | ☐ |
| 2 | Problema, usuario y ODS claros. | ☐ |
| 3 | Arquitectura explicada. | ✔ |
| 4 | Datos y reglas explicadas. | ✔ |
| 5 | Pruebas y evidencias. | ☐ |
| 6 | Brechas y plan de cierre. | ✔ |

## Servicio externo y manejo de errores (Sesión 7 · base de D4)

### Origen de los datos

| Fuente | URL | Clave | Uso en el panel |
|---|---|---|---|
| Open-Meteo (taller) | `https://api.open-meteo.com/v1/forecast?latitude=-13.5318&longitude=-71.9675&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code&timezone=America/Lima` | No | Tarjeta «Clima en Cusco». |
| ExchangeRate-API, acceso abierto (Reto 1) | `https://open.er-api.com/v6/latest/USD` | No | Tarjeta «Tipo de cambio» USD → PEN. |
| ExchangeRate-API con clave (Reto 3) | `https://v6.exchangerate-api.com/v6/latest/USD` | Sí, en `Authorization: Bearer` | La misma tarjeta, si se compila con `EXCHANGE_RATE_API_KEY`. |

**Licencias.** Open-Meteo ofrece su API gratuita para uso no comercial y sus
datos bajo CC BY 4.0 (https://open-meteo.com/en/terms); un producto real
debe revisar sus condiciones. El acceso abierto de ExchangeRate-API exige la
atribución «Rates By Exchange Rate API», que la tarjeta muestra, y limita las
consultas por IP (responde 429); sus condiciones están en
https://www.exchangerate-api.com/terms. Ningún servicio externo es fuente de
verdad financiera: el saldo y los movimientos siguen viniendo de Firestore.

### Capas

```text
WeatherCard ── WeatherBloc ── WeatherRepository (dominio)
                                   ▲
                    OpenMeteoWeatherRepository (data: http, timeout, reintentos)
                                   │
                            OpenMeteoMapper (JSON → Weather)

BalanceCard / lista ── MovementsBloc ── WalletRepository ── Firestore (S5–S6)
```

El bloc no conoce `http`, `SocketException` ni códigos HTTP: solo
`WeatherRepository`, `Weather` y `WeatherException`. El JSON no sale de
`data`: la interfaz nunca ve `current`, `weather_code` ni `temperature_2m`.
El clima no se mezcla en `WalletRepository`: cada fuente tiene su contrato, su
bloc y su tarjeta, y el panel las compone.

### Errores y mensajes

| Causa | Se detecta como | Motivo | ¿Reintento automático? | Mensaje |
|---|---|---|---|---|
| Sin red | `SocketException`, `http.ClientException` | `network` | Sí, uno | Sin conexión. Revisa tu red e inténtalo de nuevo. |
| Tiempo agotado (8 s) | `TimeoutException` | `timeout` | Sí, uno | El servicio tardó demasiado. Inténtalo de nuevo. |
| No autorizado | 401 / 403 | `unauthorized` | No | El servicio rechazó la credencial de acceso. |
| No encontrado | 404 | `notFound` | No | No se encontró el recurso solicitado. |
| Servidor | 500+ | `server` | Sí, uno | El servicio externo no está disponible en este momento. |
| JSON inválido | `FormatException` o estructura distinta | `invalidResponse` | No | La respuesta del servicio no tiene el formato esperado. |
| Otro código | 4xx restante | `unknown` | No | Ocurrió un error inesperado. (HTTP n) |

### Política de reintentos

- **Acotada:** un intento más un reintento automático (`maxRetries: 1`).
- **Selectiva:** solo `network`, `timeout` y `server`. Un 401 o un JSON
  inválido no se arreglan reintentando.
- **Con espera:** 400 ms entre intentos.
- **Observable:** después del error final, la tarjeta ofrece «Reintentar»
  (`WeatherRetryRequested`).

La consulta empieza con «Consultar clima»: el panel no depende de la red al
construirse, y un segundo toque mientras carga no lanza otra petición.

### Configuración con `--dart-define`

```bash
# URL por defecto (https://api.open-meteo.com)
flutter run

# Servidor apagado: host inválido para la evidencia de D4
flutter run --dart-define=OPEN_METEO_BASE_URL=https://host-invalido.example

# Reto 3: servicio con clave (la clave nunca se escribe en el código)
flutter run --dart-define=EXCHANGE_RATE_API_KEY=<tu-clave>
```

`ApiConfig` lee los valores con `String.fromEnvironment` en la compilación;
no hay archivo `.env` ni claves en el repositorio. Open-Meteo no requiere
clave; el mecanismo (`OPEN_METEO_API_KEY` → `Authorization: Bearer`) queda
listo para un servicio que sí la pida.

### Servidor apagado (paso 13)

Procedimiento: ejecutar con la URL inválida (o en modo avión), pulsar
«Consultar clima», ver el mensaje y «Reintentar», comprobar que el saldo, la
lista y el CRUD siguen funcionando, y volver a la URL correcta para que
«Reintentar» muestre el clima. Las capturas del error y del reintento exitoso
están en el informe de D4.

**Por qué la billetera no se bloquea:** el clima vive en su propio
`WeatherBloc`, con su repositorio y su tarjeta. Un fallo de Open-Meteo se
convierte en `WeatherFailure` dentro de esa tarjeta; `MovementsBloc` y
Firestore no se enteran. Además, el tiempo de espera de 8 s garantiza que la
tarjeta nunca quede cargando para siempre.

### Retos de la Sesión 7

| Reto | Decisión principal | Pruebas |
|---|---|---|
| 1 · Segunda fuente REST | Tipo de cambio USD → PEN de ExchangeRate-API (sin clave) en `features/exchange_rate/`, con entidad, contrato, mapper, repositorio HTTP, bloc y tarjeta propios. Misma política de timeout y reintentos; un 429 (límite de consultas) no se reintenta. Atribución visible en la tarjeta. No toca el clima ni el CRUD. | `s07_reto1_tipo_cambio_test.dart` (9) |
| 2 · Caché de la última respuesta | `WeatherCache` con dos implementaciones: en memoria y `shared_preferences` (la de la app, sobrevive a un reinicio). El bloc guarda cada respuesta válida y, si la consulta falla, emite `WeatherStale`: el último clima atenuado, la marca «Desactualizado · guardado el dd/mm a las hh:mm», el motivo y «Reintentar». El dato actual muestra «Actual · observado a las hh:mm». **La API key no se guarda** porque `shared_preferences` es texto plano en el dispositivo (y entra en las copias de seguridad); la clave ya vive en la compilación y no hace falta para mostrar un dato guardado. Solo se guardan los campos de `Weather` y la hora. | `s07_reto2_cache_test.dart` (6) |
| 3 · Servicio autenticado | Con `--dart-define=EXCHANGE_RATE_API_KEY=...` el repositorio del tipo de cambio usa el endpoint con clave y envía `Authorization: Bearer <clave>`; la clave no va en la URL (quedaría en registros) ni en los mensajes de error. 401 o `invalid-key` → «La clave del tipo de cambio no es válida o no se envió…»; 403 o `inactive-account` → «La clave fue reconocida, pero no tiene permiso…». Ninguno se reintenta. Sin clave, vuelve al acceso abierto del Reto 1. | `s07_reto3_servicio_autenticado_test.dart` (7) |

**Restringir y rotar la clave (Reto 3).** La clave se crea en el panel de
ExchangeRate-API y se pasa solo por `--dart-define` (o por una variable de
entorno de la integración continua). Si se filtra —en un commit, una captura
o un registro— se genera una nueva en el panel, se compila con la nueva y la
anterior deja de usarse. Cualquier valor embebido en una app móvil puede
extraerse del binario: para una clave de alto privilegio, la app debería
llamar a un backend propio que guarde la clave y aplique límites. Por eso
tampoco se registran las cabeceras de autorización ni aparecen claves en
capturas o en este README.

### Pruebas de la Sesión 7

| Archivo | N.º | Qué verifica |
|---|---|---|
| `weather_repository_test.dart` | 6 | Con `MockClient`: 200 con JSON válido, 500 con reintento (2 llamadas), 401 sin reintento (1 llamada), JSON inválido, tiempo agotado y falla de red. |
| `weather_bloc_test.dart` | 2 | `WeatherRequested` emite carga y clima; un error emite carga y `WeatherFailure` con el motivo. |
| `weather_card_test.dart` | 2 | El botón consulta y muestra la temperatura; el error muestra el mensaje y «Reintentar» vuelve a llamar al repositorio. |
| `s07_reto1_…` · `s07_reto2_…` · `s07_reto3_…` | 22 | Retos. |

Las 184 pruebas de las Sesiones 1 a 6 no cambian. Total: 216.

### Lista de D4

| N.º | Verificación | Cumple |
|---|---|---|
| 1 | Servicio externo integrado. | ✔ |
| 2 | JSON transformado a dominio. | ✔ |
| 3 | Estados de carga, éxito y error. | ✔ |
| 4 | Reintento manual y automático acotado. | ✔ |
| 5 | Claves con `--dart-define`. | ✔ |
| 6 | Servidor apagado documentado. | ✔ |
| 7 | Firestore y API desacoplados. | ✔ |
| 8 | Pruebas de repositorio, bloc y tarjeta. | ✔ |
| 9 | `flutter analyze` y pruebas en verde. | ✔ |
| 10 | README y evidencias. | ✔ |

## CRUD reactivo y estados de interfaz (Sesión 6 · cierre de D3)

### Flujo

La pantalla no modifica la lista: envía un evento y escucha el estado.

| Operación | Evento | Repositorio | En la interfaz |
|---|---|---|---|
| Crear | `MovementAdded` | `addMovement` | Botón flotante «Nueva transacción» → formulario. |
| Leer | `MovementsStarted` | `loadSummary` + `watchSummary` | Carga, luego la lista; cambios externos llegan por el stream. |
| Actualizar | `MovementUpdated` | `updateMovement` | Lápiz de la fila → el mismo formulario con los datos. |
| Eliminar | `MovementRemoved` | `softDelete` (borrado lógico, S5) | Tacho → diálogo «¿Eliminar movimiento?» → «Eliminar». |
| Restaurar (Reto 3) | — (`TrashCubit`) | `restoreMovement` | Menú ⋮ › Papelera → «Restaurar». |

`updateMovement` y `MovementUpdated` existen desde el Reto 1 de la Sesión 2, y
el bloc escucha `watchSummary()` desde la Sesión 5 (con una suscripción
propia en lugar de `emit.forEach`, para poder olvidar los datos al cerrar
sesión y no intercalar el stream con una escritura en curso).

### Pantalla

- **`BlocConsumer`**: el `listener` muestra un SnackBar con «Reintentar» cuando
  aparece un `MovementsFailure` nuevo; el `builder` pinta el estado.
  `buildWhen` evita que un fallo de escritura reemplace la lista por la vista
  de error.
- **`BlocSelector`**: la tarjeta de saldo se reconstruye solo cuando cambia el
  `WalletSummary`; también el botón flotante, que solo depende de `isSaving`.
- **Saldo en el dominio**: `WalletSummary.income`, `expenses` y `balance`; la
  pantalla solo los pinta.
- **`ListView.builder`**: las filas de movimientos se construyen con
  `ListView.builder` (clave `movements_list`), cada una con
  `ValueKey('movement_<id>')`. La clave es el id, nunca el índice. Como en la
  guía, va dentro de la lista de la pantalla con `shrinkWrap` y
  `NeverScrollableScrollPhysics`, porque arriba están el saldo, la búsqueda y
  el filtro.

| Estado | Qué muestra |
|---|---|
| `MovementsInitial` / `MovementsLoading` | Indicador de carga (no una lista vacía). |
| `MovementsReady` con movimientos | Saldo, búsqueda, filtro y lista. |
| `MovementsReady` vacío | «Todavía no registraste movimientos.» y «Registrar mi primer movimiento». Vacío no es error. |
| `MovementsFailure` (carga) | Mensaje, «Revisa la conexión…» y «Reintentar». |
| `MovementsFailure` (escritura) | SnackBar; la lista sigue visible. |

### Formulario (`movement_form_sheet.dart`)

Hoja modal (`showModalBottomSheet`, `isScrollControlled`, sube con el
teclado) que devuelve un `Movement` o `null`; no conoce el bloc. Valida título
(1 a 120), categoría (1 a 60), monto (> 0 y ≤ 1 000 000, acepta coma o punto),
tipo (`SegmentedButton`) y fecha (`showDatePicker`). Los límites son los de
`firestore.rules`, que vuelven a validar en el servidor. Al editar usa
`copyWith`: se conservan el id, la auditoría y `deletedAt`.

### Retos de la Sesión 6

| Reto | Decisión principal | Pruebas |
|---|---|---|
| 1 · Actualización optimista | `MovementsBloc(optimistic: true)` en la app: alta, edición y baja cambian la lista al instante con `isSaving: true` («Guardando…») como estado de sincronización. Si el repositorio falla, el bloc emite el error y **vuelve al resumen anterior**: la interfaz nunca se queda con un dato que el servidor no aceptó. Mientras hay una escritura en curso el stream se ignora. Las pruebas de las Sesiones 2–5 usan el modo pesimista (`optimistic: false`, el del taller). | `s06_reto1_optimista_test.dart` (5) |
| 2 · Búsqueda y filtro | Campo de búsqueda por título o categoría (ignora mayúsculas y tildes) combinado con el filtro por tipo de la Sesión 2 (`SegmentedButton`, el equivalente Material 3 de un grupo de `ChoiceChip`). Es un filtro de presentación: no consulta el repositorio ni cambia el saldo. **Índice:** la búsqueda se hace en el cliente, porque Firestore no busca subcadenas; si el filtro por tipo se llevara al servidor, usaría el índice compuesto `type` ASC + `date` DESC ya declarado. El estado vacío de la billetera tiene prioridad: un filtro nunca lo oculta. | `s06_reto2_busqueda_test.dart` (6) |
| 3 · Papelera y restauración | `deletedAt` existe desde el Reto 2 de la Sesión 5. Nueva ruta privada `/trash` (menú ⋮ › Papelera) con un `TrashCubit` que lee `loadTrash()` y llama a `restoreMovement(id)`, que vuelve `deletedAt` a nulo (las reglas lo permiten y exigen `updatedAt == request.time`). La billetera recibe el movimiento por el stream, con su mismo id. | `s06_reto3_papelera_test.dart` (9) |

### Pruebas de la Sesión 6

| Archivo | N.º | Qué verifica |
|---|---|---|
| `movements_bloc_test.dart` | +1 | `MovementUpdated` emite el resumen con el movimiento actualizado. |
| `movement_form_test.dart` | 6 | Estado vacío con acción, alta desde el formulario, validación (título vacío, monto 0, negativo o texto), edición, confirmación de eliminación y claves por id. |
| `s06_reto1_…` · `s06_reto2_…` · `s06_reto3_…` | 20 | Retos. |

Cuatro archivos de pruebas anteriores se adaptaron porque la interfaz cambió a
propósito: `reto1_edicion_test.dart` (el formulario reemplaza al diálogo de
edición), `reto3_error_visible_test.dart` (el alta usa el formulario y la baja
pide confirmación), y `widget_test.dart` y `reto4_filtro_test.dart` (ahora hay
un `ListView` anidado: se desplaza el de la pantalla con
`find.byType(ListView).first`). Los pasos repetidos están en
`test/support/movement_form_helpers.dart`.

### Reglas verificadas (paso 15)

Las reglas no cambiaron en esta sesión; la verificación con dos usuarios de la
Sesión 5 sigue vigente (A lee lo suyo → autorizado; B lee lo de A →
rechazado; monto negativo → rechazado; eliminar lo propio → autorizado; sin
sesión → rechazado). Un tipo desconocido lo rechaza la condición
`data.type in ['income', 'expense']` de `validTransaction`, y el formulario
solo ofrece esos dos valores.

### Lista de D3

| N.º | Verificación | Cumple |
|---|---|---|
| 1 | CRUD por usuario. | ✔ |
| 2 | Reglas verificadas. | ✔ |
| 3 | Estados de carga, vacío y error. | ✔ |
| 4 | Formulario validado. | ✔ |
| 5 | Eliminación con confirmación. | ✔ |
| 6 | Saldo en dominio. | ✔ |
| 7 | Lista con claves. | ✔ |
| 8 | Pruebas de bloc y widget. | ✔ |
| 9 | `flutter analyze` y pruebas en verde. | ✔ |
| 10 | README y evidencias. | ✔ |

## Persistencia en Cloud Firestore (Sesión 5 · base de D3)

### Preparar Firestore (una sola vez)

1. Firebase Console → **Firestore Database** → **Crear base de datos** →
   edición **Standard**, ubicación cercana (por ejemplo
   `southamerica-west1`) y **modo de producción** (todo cerrado hasta
   publicar las reglas).
2. Publicar las reglas y el índice desde la raíz del proyecto:

   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```

   `.firebaserc` apunta al proyecto `wallet-unsaac-corampa`, y `firebase.json`
   a `firestore.rules` y `firestore.indexes.json`.
3. Ejecutar la app con Firebase configurado. Si Firebase no está listo, la app
   usa el repositorio en memoria (modo local), sin cambiar ninguna pantalla.

### Modelo

Ruta: `users/{uid}/transactions/{txId}`. El `uid` sale del token de la sesión;
el `txId` es el identificador del documento y **no** se guarda como campo
(`fromMap` lo recibe de `DocumentSnapshot.id`).

| Campo | Tipo | Restricción (reglas) | Quién lo escribe |
|---|---|---|---|
| `title` | string | 1 a 120 caracteres | app |
| `category` | string | hasta 60 caracteres | app |
| `amount` | number | > 0 y ≤ 1 000 000 | app |
| `type` | string | `income` o `expense` | app |
| `date` | timestamp | fecha del movimiento | app (`Timestamp.fromDate`) |
| `deletedAt` | timestamp o nulo | Reto 2: ausente o nulo = activo | servidor (`serverTimestamp`) |
| `createdAt` | timestamp | Reto 3: igual a `request.time` al crear; no cambia | servidor |
| `updatedAt` | timestamp | Reto 3: igual a `request.time` en cada escritura | servidor |
| `createdBy` | string | Reto 3: igual a `request.auth.uid`; no cambia | repositorio (uid del token) |

**¿Por qué una subcolección y no una colección global con `uid`?** Porque la
ruta ya declara al dueño: la regla compara `request.auth.uid == uid` una sola
vez, las consultas no necesitan filtrar por `uid` (no se puede olvidar el
filtro) y el aislamiento es estructural. Con una colección global, cada
consulta tendría que filtrar y la regla dependería de un campo que el cliente
escribe.

**¿Por qué `Timestamp` y no texto?** Porque ordena y filtra por rango de forma
correcta; un texto depende del formato.

El dominio no importa `cloud_firestore`: toda la conversión vive en
`data/mappers/movement_firestore_mapper.dart`. `fromMap` es tolerante (un
documento incompleto usa valores seguros y no rompe la lista); `toMap` es
estricto y solo escribe los cinco campos de la app.

### Reglas y matriz de acceso

Las reglas están en [`firestore.rules`](firestore.rules): `owns(uid)` exige
sesión y que el `uid` del token sea el de la ruta; `validTransaction` admite
solo los campos de la tabla y valida tipos, longitudes, monto y fecha. El
documento `users/{uid}` no se puede borrar desde el cliente.

| Operación | Dueño | Otro usuario | Sin sesión |
|---|---|---|---|
| Leer sus movimientos | Permitido | Denegado | Denegado |
| Crear movimiento | Permitido si los datos son válidos | Denegado | Denegado |
| Actualizar movimiento | Permitido si es válido y no cambia la autoría | Denegado | Denegado |
| Eliminar movimiento | Permitido | Denegado | Denegado |
| Leer `users/{uid}` | Permitido | Denegado | Denegado |
| Borrar `users/{uid}` | Denegado | Denegado | Denegado |

**Prueba de aislamiento con dos usuarios** (paso 14):

| Caso | Usuario A | Usuario B |
|---|---|---|
| Lee su colección | Permitido | Permitido |
| Lee la colección ajena | Denegado | Denegado |
| Crea datos inválidos (`amount: -5`) | Denegado | Denegado |
| Elimina su movimiento | Permitido | Permitido |

Verificado el 6 de diciembre de 2026 en el simulador de reglas (Zona de
pruebas de reglas): A lee su documento → autorizado; B lee el documento de A
→ rechazado; A crea un movimiento con `amount: -5` → rechazado; A elimina su
movimiento → autorizado; sin sesión → rechazado. En la app, el usuario B entra
con la billetera vacía y su colección queda en otro `users/{uid}`.

Ocultar un botón o validar un formulario no protege los datos: alguien puede
llamar al SDK directamente. La frontera real es la regla, que Firestore evalúa
en el servidor con el token de Auth. La API key de Firebase identifica el
proyecto, no autoriza datos.

### Consulta, índices y caché

- **Consulta principal:** `users/{uid}/transactions` ordenada por
  `date` descendente. Usa el índice simple que Firestore crea solo.
- **Índice compuesto declarado** (`firestore.indexes.json`): `type` ASC +
  `date` DESC, para filtrar por tipo y ordenar por fecha (panel de la
  Sesión 6). Se publica con las reglas.
- **Reto 1** (`watchMonth`): el rango (`date >= inicio` y `date < fin`) y el
  orden usan el mismo campo, así que **no** necesita índice compuesto. Si se
  combinara con `type`, usaría el índice declarado.
- **Caché sin conexión:** el SDK guarda los documentos ya leídos. Sin red, la
  billetera abre con los últimos movimientos y una escritura aparece de
  inmediato (latency compensation) y se confirma al volver la conexión; en ese
  intervalo `createdAt` y `updatedAt` llegan nulos porque los fija el
  servidor. **Índice no es caché:** el índice acelera la consulta en el
  servidor; la caché guarda datos en el dispositivo. La caché tampoco reemplaza
  a las reglas: se evalúan cuando la escritura llega al servidor.

### Repositorio reactivo

- `WalletRepository.watchSummary()` emite el resumen actual y uno nuevo por
  cada cambio. En Firestore sale de `snapshots()`; en memoria, de un
  `StreamController.broadcast` (modo local y pruebas sin Firebase).
- El repositorio espera la sesión antes de leer (`waitForSession`): la app lo
  crea antes de que Auth restaure al usuario y así nunca lee con `uid` nulo.
- **Consumo en la interfaz:** el `MovementsBloc` sigue siendo el dueño del
  estado. Después de la primera carga escucha `watchSummary()`: un cambio
  hecho en otro dispositivo o en la consola llega a la lista sin recargar.
  Mientras hay una operación en curso ignora el stream, porque el resultado
  de la operación ya trae ese cambio.
- **Cambio de usuario:** al cerrar sesión, `MovementsReset` olvida el resumen
  y cancela la escucha; al entrar otra vez, se recarga la colección del nuevo
  `uid`. El usuario B nunca ve, ni por un instante, los datos que quedaron en
  memoria del usuario A.
- **Errores:** `FirestoreErrorMapper` traduce `permission-denied`,
  `unavailable`, `failed-precondition`… a mensajes comprensibles
  (`WalletFailure`). El `permission-denied` que llega justo después de cerrar
  sesión se descarta: no es un error del usuario.
- El tema ya usaba Material 3 con `ColorScheme.fromSeed` y
  `MultiBlocProvider` desde las Sesiones 1–2 (paso 12).

### Pruebas de la capa de datos (sin Firebase)

| Archivo | N.º | Qué verifica |
|---|---|---|
| `movement_firestore_mapper_test.dart` | 4 | `toMap` con `Timestamp` y sin `id`; `fromMap` con el id del documento; valores seguros; tipos incorrectos. |
| `firestore_error_mapper_test.dart` | 3 | Mensajes de `permission-denied`, red, índice, sesión y desconocidos. |
| `in_memory_wallet_repository_test.dart` | +1 | `watchSummary` emite el estado inicial y el cambio. |
| `movements_bloc_stream_test.dart` | 4 | Cambio externo en la lista, reset al cerrar sesión, resultado tardío descartado y error del stream visible. |
| `s05_reto1_rango_fechas_test.dart` | 3 | Rango semiabierto, diciembre → enero y `watchMonth`. |
| `s05_reto2_borrado_logico_test.dart` | 4 | Borrado lógico, papelera, idempotencia, bloc y mapeador. |
| `s05_reto3_auditoria_test.dart` | 4 | El mapeador conserva fechas y autor, `toMap` no escribe la auditoría, la edición la conserva. |

Las reglas y el aislamiento se prueban en el simulador de reglas de la
consola (el emulador de Firestore permitiría automatizarlo más adelante).

### Retos de la Sesión 5

| Reto | Decisión principal | Pruebas |
|---|---|---|
| 1 · Rango de fechas | `watchMonth(month)` con `where('date', isGreaterThanOrEqualTo: inicio)`, `where('date', isLessThan: fin)` y `orderBy('date', descending: true)`. `MonthRange` es semiabierto `[inicio, fin)`: no hay que calcular el último día del mes ni preocuparse por las 23:59. | `s05_reto1_rango_fechas_test.dart` (3) |
| 2 · Borrado lógico | `softDelete(id)` marca `deletedAt` con la hora del servidor; el resumen solo muestra los activos y `loadTrash()` reconstruye la papelera con los mismos `id`. Eliminar desde la billetera usa el borrado lógico. El filtro se hace en el cliente porque los documentos anteriores no tienen `deletedAt` y Firestore no encuentra un campo ausente con `isNull`. | `s05_reto2_borrado_logico_test.dart` (4) |
| 3 · Auditoría | El repositorio agrega `createdAt`, `updatedAt` (`FieldValue.serverTimestamp()`) y `createdBy` (uid del token). Las reglas exigen `createdBy == request.auth.uid` y fechas iguales a `request.time` al crear, y que `createdAt` y `createdBy` no cambien al actualizar. **El cliente no debe poder cambiar `createdBy`** porque entonces la auditoría sería una declaración del propio cliente: cualquiera podría atribuir un movimiento a otra persona o borrar su rastro. Solo el token, verificado por el servidor, prueba quién escribió. | `s05_reto3_auditoria_test.dart` (4) |

### Lista de D3

| N.º | Verificación | Cumple |
|---|---|---|
| 1 | Colección por usuario operativa. | ✔ |
| 2 | Reglas publicadas y probadas. | ✔ |
| 3 | Mapper y modelo documentados. | ✔ |
| 4 | Repositorio con `snapshots()`. | ✔ |
| 5 | Stream consumido por la interfaz (bloc). | ✔ |
| 6 | Caché sin conexión explicada. | ✔ |
| 7 | Índice compuesto declarado. | ✔ |
| 8 | Aislamiento de dos usuarios. | ✔ |
| 9 | Pruebas y analyze en verde. | ✔ |
| 10 | README y matriz de acceso. | ✔ |

## Navegación protegida (Sesión 4 · cierre de D2)

### Tabla de rutas

| Ruta | Nombre | Pantalla | Acceso |
|---|---|---|---|
| `/splash` | `splash` | `SplashPage` | Pública, transitoria |
| `/login` | `login` | `LoginPage` | Pública |
| `/register` | `register` | `RegisterPage` | Pública (se abre con `pushNamed`) |
| `/home` | `home` | `WalletHomePage` (rama 0 del shell) | Privada |
| `/profile` | `profile` | `ProfilePage` (rama 1 del shell) | Privada |
| `/settings` | `settings` | `SettingsPage` (rama 2, Reto 3) | Privada |
| `/settings/:section` | `settingsSection` | `SettingsSectionPage` (Reto 3) | Privada |
| `/movement/:id` | `movementDetail` | `MovementDetailPage` (fuera del shell) | Privada |
| otra | — | `RouteErrorPage` (`errorBuilder`) | Página de error con salida |

Las rutas y los nombres viven en `lib/core/router/app_routes.dart`; las
pantallas no escriben `'/home'` ni `'/login'`. La tabla y el guardián están en
`lib/core/router/app_router.dart`. El enrutador se crea una sola vez en el
`State` de `_WalletView` (no en `build`) y se libera en `dispose`.

### Matriz de accesos (guardián `redirect`)

| Estado | `/login` | `/register` | `/home` | `/profile` | `/movement/tx-001` | Ruta inválida |
|---|---|---|---|---|---|---|
| Sin sesión | Permitido | Permitido | → `/login` | → `/login` | → `/login?from=…` | Error |
| Con sesión | → `/home` | → `/home` | Permitido | Permitido | Permitido | Error |
| Sesión expirada | Permitido + aviso | Permitido | → `/login` | → `/login?from=/profile` | → `/login?from=…` | Error |

- `AuthInitial` → `/splash` (conservando el destino en `?from=`).
- `AuthLoading` → **no redirige**: el formulario no se desmonta y su botón
  muestra la carga.
- `AuthAuthenticated` en `/splash`, `/login` o `/register` → el destino
  pendiente (`from`) o `/home`.
- Nunca se redirige a la misma ruta, así que no hay bucles.

### `refreshListenable`

`redirect` solo se evalúa al navegar. Para que reaccione cuando la sesión
cambia sin navegación (login, logout, sesión restaurada o expirada),
`GoRouterRefreshStream` se suscribe a `authBloc.stream` y llama a
`notifyListeners()` en cada emisión; GoRouter vuelve a evaluar el guardián.
La suscripción se cancela en `dispose`. Por eso ninguna pantalla llama a
`context.go('/home')` después de iniciar sesión.

### `go`, `push` y `pop`

| Método | Efecto | Uso en la app |
|---|---|---|
| `go` / `goNamed` | Reemplaza la ubicación. | Página de error → billetera; secciones de ajustes. |
| `push` / `pushNamed` | Apila una pantalla. | Login → registro; billetera → detalle. |
| `pop` | Vuelve atrás. | Cancelar el registro; volver del detalle. Si no hay pila (enlace directo), se usa `goNamed`. |
| `goBranch` | Cambia de rama del shell. | Barra inferior. |

### Pruebas de navegación

| N.º | Caso (`test/navigation_test.dart`) | Resultado esperado |
|---|---|---|
| 1 | Sin sesión, ir a `/home` | Permanece en el login. |
| 2 | Con sesión, ir a `/login` | Permanece en la billetera. |
| 3 | Cerrar sesión desde el perfil | Vuelve al login. |
| 4 | Abrir `/movement/tx-001` | Detalle con «Sueldo de prácticas» y la ruta. |
| 5 | Abrir una ruta inexistente | Página de error con «Ir a la billetera». |

### Retos de la Sesión 4

| Reto | Decisión principal | Pruebas |
|---|---|---|
| 1 · Enlace profundo | Esquema `wallet://unsaac/movement/<id>` en `AndroidManifest.xml`; Flutter entrega `/movement/<id>` a GoRouter. Como en frío la sesión todavía no está resuelta, el destino viaja en `?from=` por `/splash` y `/login` y se recupera al autenticarse. `from` solo acepta rutas internas (`/…`, no `//host` ni URLs externas) para no crear una redirección abierta. Prueba manual: `adb shell am start -a android.intent.action.VIEW -d "wallet://unsaac/movement/tx-001" pe.edu.unsaac.wallet_unsaac`. | `test/s04_reto1_enlace_profundo_test.dart` (6) |
| 2 · Sesión expirada | El `AuthBloc` (Reto 3 de la Sesión 3) emite `AuthUnauthenticated(message: sessionExpired)` solo si `authStateChanges` entrega `null` sin que se haya pedido cerrar; el guardián lleva al login y el SnackBar ofrece «Volver a iniciar sesión». El cierre voluntario no muestra aviso. Al volver a entrar, `from` devuelve al usuario a `/profile`. El token no se guarda en la app: lo conserva, renueva e invalida el SDK. | `test/s04_reto2_sesion_expirada_test.dart` (3) |
| 3 · Ajustes con parámetros | Tercera rama `/settings` con subruta `/settings/:section`. El parámetro se convierte al enum `SettingsSection`; si no coincide, la ruta muestra la página de error. Las secciones reutilizan `ThemeCubit` y `PrivacyCubit`. `StatefulShellRoute.indexedStack` conserva la subsección al cambiar de pestaña. | `test/s04_reto3_ajustes_test.dart` (4) |

### Lista de D2

| N.º | Verificación | Estado |
|---|---|---|
| 1 | Registro, acceso y cierre funcionan (Firebase real). | ✔ |
| 2 | Sesión persistente al reiniciar. | ✔ |
| 3 | Rutas protegidas con `redirect`. | ✔ |
| 4 | `refreshListenable` conectado. | ✔ |
| 5 | Shell con navegación inferior. | ✔ |
| 6 | Detalle con parámetro. | ✔ |
| 7 | Página de error. | ✔ |
| 8 | Cinco pruebas de navegación. | ✔ |
| 9 | Suite completa y `flutter analyze` en verde. | ✔ |
| 10 | README, matriz de accesos y sin credenciales. | ✔ |

La seguridad real no está en la ruta: el guardián protege pantallas, y en la
Sesión 5 las reglas de Firestore protegerán los datos con el `uid`.

## Autenticación (Sesión 3 · avance de D2)

### Configurar Firebase Authentication

1. Conectar Firebase con `flutterfire configure` (sección anterior). Revisar que
   el `projectId` de `lib/firebase_options.dart` sea el del proyecto en la
   consola.
2. En Firebase Console: **Authentication → Sign-in method → Email/Password →
   Habilitar → Guardar**. No hace falta el enlace por correo ni SHA-1 (SHA-1 es
   para Google Sign-In).
3. Comprobar que la app Android registrada usa el `applicationId`
   `pe.edu.unsaac.wallet_unsaac`.
4. `flutter pub get` (agrega `firebase_auth: ^7.0.1`) y `flutter run`.

Si el proveedor no está habilitado, el registro falla con
`operation-not-allowed` y la app muestra «El acceso con correo y contraseña no
está habilitado en Firebase.».

### Modo local

Si `firebase_options.dart` conserva los marcadores, `WalletApp` usa
`InMemoryAuthRepository` en lugar de `FirebaseAuthRepository` (mismo contrato).
El login muestra la cuenta de demostración. Las contraseñas viven en memoria y
se pierden al cerrar la app: **no es autenticación real** y la sesión no
persiste entre reinicios. La persistencia se verifica con Firebase real.

### Flujo

```text
LoginPage / RegisterPage ──evento──▶ AuthBloc ──▶ AuthRepository ──▶ FirebaseAuth
          ▲                              │
          └──── AuthGate (BlocBuilder) ◀─┘ estado
```

| Eventos (`sealed`) | Estados (`sealed`) |
|---|---|
| `AuthStarted` (observa `authStateChanges` con `emit.forEach`) | `AuthInitial`, `AuthLoading` → pantalla de espera |
| `AuthLoginRequested`, `AuthRegisterRequested` | `AuthAuthenticated(user, message?)` → billetera |
| `AuthLogoutRequested` | `AuthUnauthenticated(message?)` → login |
| Retos: `AuthPasswordResetRequested`, `AuthDisplayNameChanged` | |

Decisiones:

1. **El dominio no importa Firebase.** `AuthUser` tiene `uid`, `email` y
   `displayName`; el repositorio traduce `User` y `FirebaseAuthException`.
2. **`AuthLoading` no cambia la pantalla.** El `AuthGate` usa `buildWhen` para
   ignorarlo: el formulario no se desmonta y el botón muestra la carga.
3. **Un cierre fallido conserva la sesión** y muestra el mensaje: mostrar el
   login sería mentir sobre el estado.
4. **La contraseña no entra al estado** ni se guarda en el cliente.
5. **La app no guarda el token** (Reto 3): el SDK lo conserva, lo renueva y lo
   invalida. Una copia propia (por ejemplo en `SharedPreferences`, sin cifrar)
   sería una segunda fuente de verdad que puede quedar vencida o revocada y una
   credencial expuesta.

### Errores y mensajes

| Código de Firebase | Mensaje |
|---|---|
| `invalid-email` | El correo no tiene un formato válido. |
| `user-not-found`, `wrong-password`, `invalid-credential` | Correo o contraseña incorrectos. (mismo texto: no revela si la cuenta existe) |
| `user-disabled` | Esta cuenta está deshabilitada. Contacta al administrador. |
| `email-already-in-use` | Ya existe una cuenta con este correo. |
| `weak-password` | La contraseña es demasiado débil. Usa al menos 6 caracteres. |
| `operation-not-allowed` | El acceso con correo y contraseña no está habilitado en Firebase. |
| `too-many-requests` | Demasiados intentos. Espera unos minutos y vuelve a intentarlo. |
| `network-request-failed` | No se pudo conectar. Revisa tu conexión a Internet. |
| otro código | Ocurrió un error inesperado. Inténtalo de nuevo. |

### Retos de la Sesión 3

| Reto | Decisión principal | Pruebas |
|---|---|---|
| 1 · Recuperación de contraseña | `sendPasswordResetEmail` en el contrato y las dos implementaciones. En Firebase, `user-not-found` se trata como éxito y el mensaje es siempre el mismo («Si existe una cuenta con ese correo…»): el formulario no sirve para averiguar qué correos están registrados. El diálogo trae precargado el correo del login. | `test/s03_reto1_recuperacion_test.dart` (5) |
| 2 · Perfil con nombre | `updateDisplayName` devuelve un `AuthUser` nuevo con el mismo `uid` (`copyWith` no recibe `uid` ni `email`). La barra muestra la inicial y el nombre (o la parte del correo antes de la arroba). **Nombre vacío:** no se llama al repositorio, se conserva el nombre anterior y se avisa. El `AuthGate` compara estados completos para avisar también dos cambios seguidos. | `test/s03_reto2_perfil_test.dart` (7) |
| 3 · Sesión expirada | Si `authStateChanges` entrega `null` mientras el estado es `AuthAuthenticated`, nadie pidió cerrar: la sesión expiró y se emite un mensaje. En el cierre voluntario el bloc ya emitió `AuthLoading`, así que no hay mensaje. El SnackBar de expiración tiene la acción «Volver a iniciar sesión», que cierra lo que haya quedado abierto sobre el login. | `test/s03_reto3_expiracion_test.dart` (4) |

### Pruebas de autenticación

| Archivo | Pruebas | Qué verifica |
|---|---|---|
| `test/auth_bloc_test.dart` | 9 | Inicial, sesión persistida con y sin usuario, acceso correcto y fallido, registro correcto y con correo existente, cierre y cierre fallido. |
| `test/auth_validators_test.dart` | 5 | Correo vacío, sin formato y válido; contraseña de 6+; confirmación. |
| `test/auth_error_mapper_test.dart` | 4 | Mensaje genérico de credenciales, mensajes propios, proveedor deshabilitado, prefijo `auth/` y códigos desconocidos. |
| `test/auth_widget_test.dart` | 4 | Formulario vacío, acceso que abre la billetera, SnackBar de error y confirmación del registro. |
| Retos (3 archivos) | 16 | Ver la tabla anterior. |

Las pruebas usan `test/helpers/fake_auth_repository.dart` y no inicializan
Firebase. Las pruebas de widget de la billetera ahora inyectan
`signedInAuthRepository()`, porque sin sesión el `AuthGate` muestra el login.

### Lista de D2 parcial

| N.º | Verificación | Estado |
|---|---|---|
| 1 | Registro, acceso y cierre funcionan con Firebase real o modo local. | ✔ (Firebase real, proyecto `wallet-unsaac-corampa`) |
| 2 | La sesión persiste al reiniciar la app (Firebase real). | ✔ |
| 3 | `AuthGate` muestra login o billetera según el estado. | ✔ |
| 4 | Los errores tienen mensajes comprensibles. | ✔ |
| 5 | Pruebas del bloc y de widget. | ✔ |
| 6 | `flutter analyze` y `flutter test` en verde. | ✔ |
| 7 | README con configuración y modo local. | ✔ |
| 8 | Sin contraseñas, tokens ni credenciales en el repositorio. | ✔ |

## Flujo BLoC de movimientos (Sesión 2)

```text
Usuario pulsa «Ingreso», 🗑, ✏, «Vaciar historial» o un filtro
        │
        ▼
context.read<MovementsBloc>().add(evento)        (intención)
        │
        ▼
MovementsBloc → WalletRepository                  (manejador por evento)
        │
        ▼
emit(MovementsReady / MovementsFailure)           (estado inmutable)
        │
        ▼
BlocListener (SnackBar) · BlocBuilder (switch) · BlocSelector (lista)
```

| Eventos (`sealed`) | Cuándo se envían |
|---|---|
| `MovementsStarted` | Al crear el bloc (`lazy: false`) y en cada «Reintentar». |
| `MovementAdded(movement)` | Botones Ingreso / Egreso. |
| `MovementRemoved(id)` | Icono de eliminar del movimiento. |
| `MovementUpdated(movement)` | Reto 1: formulario de edición. |
| `MovementsCleared` | Menú «Vaciar historial», tras confirmar. |
| `MovementsFilterChanged(filter)` | Reto 4: selector Todos / Ingresos / Egresos. |

| Estados (`sealed`) | Vista |
|---|---|
| `MovementsInitial`, `MovementsLoading` | Indicador circular. |
| `MovementsFailure(message)` | Vista de error con «Reintentar» (solo en la carga inicial). |
| `MovementsReady(summary, isSaving, filter)` | Resumen, lista e indicador «Guardando…». |

Decisiones del flujo:

1. **Bloc y no Cubit.** Hay seis intenciones con operaciones asíncronas y
   errores propios; un evento por intención hace explícito el contrato y
   permite una prueba por intención. `ThemeCubit` y `PrivacyCubit` se quedan
   como Cubit porque su flujo es simple.
2. **El repositorio devuelve el resumen actualizado.** El bloc no recalcula
   nada ni hace una segunda lectura; el saldo siempre sale del dominio.
3. **Solo la carga inicial emite `MovementsLoading`.** En alta, baja y edición
   la lista ya está visible y no se reemplaza por un indicador de pantalla
   completa.
4. **`emit.isDone` antes y después de cada `await`.** Evita el `StateError`
   si el bloc se cerró mientras la operación estaba en curso.
5. **`MovementsBloc` reemplaza al `BalanceCubit` de la Sesión 1.** Ambos
   cargaban el mismo resumen; mantener los dos duplicaría la verdad. El
   «deslizar para recargar» del Reto 3 de la Sesión 1 se retiró por la misma
   razón (la recarga es el evento `MovementsStarted`).

### Retos de la Sesión 2

| Reto | Decisión principal | Archivos | Pruebas |
|---|---|---|---|
| 1 · Edición | `Movement.copyWith` **no** recibe `id`, así el movimiento no se convierte en otro. `updateMovement` reemplaza por índice (conserva la posición) y, si el `id` no existe, no agrega nada: es idempotente como `removeMovement`. El formulario solo devuelve la copia; la pantalla envía `MovementUpdated`. | `movement.dart`, `wallet_repository.dart`, `in_memory_wallet_repository.dart`, `movements_event.dart`, `movements_bloc.dart`, `edit_movement_dialog.dart` (reemplazado en la Sesión 6 por `movement_form_sheet.dart`), `movement_tile.dart` | `test/reto1_edicion_test.dart` (7) |
| 2 · Guardado visible | `isSaving` vive dentro de `MovementsReady` (está en `props`), así la lista no desaparece. Tras guardar se emite `copyWith(summary: …, isSaving: false)` leyendo el estado **después** del `await`. Los botones se deshabilitan mientras se guarda para evitar altas duplicadas. Si el alta falla se emite `MovementsFailure` (mismo contrato del taller) y, desde el Reto 3, se vuelve a la lista. | `movements_state.dart`, `movements_bloc.dart`, `wallet_home_page.dart` | `test/reto2_guardado_test.dart` (6) |
| 3 · Error visible | El bloc emite `MovementsFailure` y, si antes había lista, vuelve a `MovementsReady` con `isSaving: false`. El `BlocListener` muestra un `SnackBar` con «Reintentar» (`MovementsStarted`) solo para fallos nuevos que no vienen de la carga inicial; el `BlocBuilder` usa `buildWhen` para no cambiar la lista por la vista de error. `WalletApp` recibe `walletRepository` para probar el fallo sin red ni Firebase. | `movements_bloc.dart`, `wallet_home_page.dart`, `app.dart` | `test/reto3_error_visible_test.dart` (5, con 3 de widget) |
| 4 · Filtro | `MovementFilter` pertenece a la presentación, no a `WalletSummary`. `visibleMovements` aplica el filtro; el saldo no cambia. El filtro se conserva al agregar porque `_execute` copia el estado actual. `buildWhen` evita reconstruir la tarjeta de saldo si solo cambió el filtro y un `BlocSelector` reconstruye solo la lista. | `movement_filter.dart`, `movements_state.dart`, `movements_event.dart`, `movements_bloc.dart`, `wallet_home_page.dart` | `test/reto4_filtro_test.dart` (6, con 1 de widget) |

## Decisiones de diseño

1. **Estado inmutable con `Equatable`.** `ThemeState` implementa `props`, de
   modo que BLoC puede comparar estados por valor y evitar reconstrucciones
   innecesarias.
2. **`ThemeMode` en el estado.** Permite claro, oscuro y «seguir al sistema»
   sin añadir banderas redundantes.
3. **Repositorio abstracto.** `WalletRepository` aísla la fuente de datos. En
   la Sesión 5 se reemplaza `InMemoryWalletRepository` por Firestore sin tocar
   la pantalla.
4. **Firebase defensivo.** `FirebaseBootstrap` distingue credenciales ausentes,
   inicialización correcta y error. La app nunca se queda en pantalla blanca.
5. **Permiso de Internet en el manifiesto principal.** La plantilla de Flutter
   solo lo declara en `debug` y `profile`; sin el permiso en `main`, un APK de
   release no puede hablar con Firebase ni con una API REST.
6. **Sin secretos.** El repositorio incluye una plantilla, no credenciales.
   `google-services.json`, `key.properties` y los almacenes de claves están en
   `.gitignore`.

## Pruebas incluidas

| Archivo | Pruebas | Qué verifica |
|---|---|---|
| `test/movements_bloc_test.dart` | 9 | **Obligatorias:** estado inicial, alta y baja. Además: carga, supresión (no emite si el resumen no cambia), vaciado y errores de lectura, alta y baja. |
| `test/movements_state_test.dart` | 5 | Igualdad por valor de `Movement`, `WalletSummary`, estados y eventos. |
| `test/in_memory_wallet_repository_test.dart` | 3 | Totales de demostración, alta/baja/limpieza idempotente y vistas inmutables. |
| `test/reto1_edicion_test.dart` | 7 | `copyWith`, posición conservada, saldo 1152 → 1140, sin duplicados, error y lectura del monto. |
| `test/reto2_guardado_test.dart` | 6 | Secuencia `[Ready(isSaving: true), Ready(isSaving: false)]`, lista presente durante el guardado e igualdad. |
| `test/reto3_error_visible_test.dart` | 5 | Vuelta a la lista tras un fallo; SnackBar único, lista visible y «Reintentar» que relee el repositorio. |
| `test/reto4_filtro_test.dart` | 6 | Filtros de ingresos, egresos y «todos» con saldo intacto; filtro conservado al agregar; pantalla filtrada. |
| `test/balance_widget_test.dart` | 2 | Carga y vista de error con reintento usando `MovementsBloc`. |
| `test/theme_cubit_test.dart`, `test/theme_preferences_test.dart`, `test/seed_color*_test.dart`, `test/privacy*_test.dart` | 28 | Retos de la Sesión 1 (tema persistente, saldo privado, color semilla). |
| `test/wallet_summary_test.dart`, `test/money_format_test.dart`, `test/widget_test.dart` | 7 | Proyecto base de la Sesión 1. |

## Errores frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| «Firebase: no configurado» | Marcadores `REEMPLAZAR_...` | Ejecutar `flutterfire configure`. |
| `FirebaseException: API key not valid` | `applicationId` distinto al registrado | Registrar la app con el mismo `applicationId` y regenerar opciones. |
| La app funciona en debug pero no en release | Falta `INTERNET` en el manifiesto principal | Verificar `android/app/src/main/AndroidManifest.xml`. |
| `UnsupportedError` de plataforma | Se ejecutó en iOS/escritorio | La plantilla es solo Android (decisión de la unidad). |
| `ProviderNotFoundException` en una prueba de widget | Se construyó la pantalla sin sus providers | Construir `WalletApp`, que ya incluye `RepositoryProvider` y `BlocProvider`. |
| Una prueba espera `[Loading, Ready]` al agregar | El alta no emite `MovementsLoading` | Ajustar la expectativa al diseño (`[Ready]` o la secuencia con `isSaving`). |
| Dos estados «iguales» se comparan como distintos | Falta un campo en `props` | Completar `props` en la entidad o el estado. |
| `The class '_FailingRepository' doesn't implement 'updateMovement'` | Se amplió el contrato (Reto 1) | Implementar la operación nueva en todos los dobles de prueba. |
| Gradle falla por ruta con acentos | Ruta del proyecto con caracteres no ASCII | Mover el proyecto a una ruta ASCII, por ejemplo `~/dev/wallet_unsaac`. |

> Nota de entorno: en algunos equipos con Flutter 3.44.9, `flutter analyze`
> falla si la ruta del proyecto contiene acentos. Es un problema del servidor de
> análisis, no del código. Para verificarlo, copie el proyecto a una ruta ASCII.

## Retos de la Sesión 1

Autora: Aracely Fiorela Corampa Palacios (código 222067). Un commit por reto.

| Reto | Qué agrega | Archivos principales | Pruebas |
|---|---|---|---|
| 1 · Tema persistente | `ThemePreferences` con `shared_preferences`, lectura antes de `runApp`, ciclo claro → oscuro → sistema | `core/theme/theme_preferences.dart`, `theme_cubit.dart`, `main.dart` | `test/theme_preferences_test.dart`, `test/theme_cubit_test.dart` |
| 2 · Saldo privado | `PrivacyCubit` y botón de ojo que enmascara saldo, totales y movimientos | `presentation/cubit/privacy_*.dart`, `balance_card.dart`, `movement_tile.dart` | `test/privacy_cubit_test.dart`, `test/privacy_widget_test.dart` |
| 3 · Estados del saldo | `BalanceCubit` con estados sellados; en la Sesión 2 lo reemplaza `MovementsBloc` | `wallet_home_page.dart`, `app.dart` | `test/balance_widget_test.dart` (adaptada) |
| 4 · Color semilla | `seedColor` en `ThemeState`, `AppTheme` parametrizado y hoja con cinco colores | `core/theme/seed_colors.dart`, `widgets/seed_color_sheet.dart` | `test/seed_color_test.dart`, `test/seed_color_widget_test.dart` |

Para capturar los estados de carga, error y reintento del Reto 3:

```bash
flutter run --dart-define=SIMULAR_ERROR=true
```

La primera carga tarda 2 s y falla; al pulsar **Reintentar** vuelve a cargar y
muestra el resumen.

## Referencias

- Angelov, F. (2025). *bloc_test* (Versión 10.0.0) [Software]. https://pub.dev/packages/bloc_test
- Angelov, F. (2025). *flutter_bloc* (Versión 9.1.1) [Software]. https://pub.dev/packages/flutter_bloc
- Angelov, F. (2026). *equatable* (Versión 3.0.0) [Software]. https://pub.dev/packages/equatable
- Bloc Library. (s. f.). *Modeling state* y *Testing*. https://bloclibrary.dev/
- Firebase. (2026). *Authenticate with Firebase using password-based accounts on Flutter*. https://firebase.google.com/docs/auth/flutter/password-auth
- Firebase. (2026). *Error handling*. https://firebase.google.com/docs/auth/flutter/errors
- Flutter Team. (2026). *go_router* (Versión 18.1.3) [Software]. https://pub.dev/packages/go_router
- Flutter Team. (2026). *Deep linking*. https://docs.flutter.dev/ui/navigation/deep-linking
- Flutter Team. (2026). *Navigation and routing*. https://docs.flutter.dev/ui/navigation
- OWASP Foundation. (2026). *Authentication cheat sheet*. https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html
- Dart Team. (s. f.). *Class modifiers*. https://dart.dev/language/class-modifiers
- Flutter Team. (2026). *Testing Flutter apps*. https://docs.flutter.dev/testing/overview
- Google. (2026). *Flutter documentation*. https://docs.flutter.dev/
- Google. (2026). *Firebase documentation*. https://firebase.google.com/docs
- Google. (2026). *Build and release an Android app*. https://docs.flutter.dev/deployment/android
- Jiménez, A. (s. f.). *Curso de Flutter con Firebase*. Platzi. https://platzi.com/cursos/flutter-firebase/
- Angelov, F. (2026). *mocktail* (Versión 1.0.5) [Software]. https://pub.dev/packages/mocktail
- Dart Team. (2026). *http* (Versión 1.6.0) [Software]. https://pub.dev/packages/http
- Firebase. (2026). *Test your Cloud Firestore Security Rules* y *@firebase/rules-unit-testing*. https://firebase.google.com/docs/firestore/security/test-rules-emulator
- Flutter Team. (2026). *Integration testing*, *DevTools performance view* y *Obfuscate Dart code*. https://docs.flutter.dev/testing/integration-tests
- Gitleaks. (2026). *gitleaks* [Software]. https://github.com/gitleaks/gitleaks
- Google. (2026). *Firebase security checklist*. https://firebase.google.com/support/guides/security-checklist
- Few, S. (2012). *Show me the numbers: Designing tables and graphs to enlighten* (2.ª ed.). Analytics Press.
- Khoshabi, I. (2026). *fl_chart* (Versión 1.3.0) [Software]. https://pub.dev/packages/fl_chart
- Shafranovich, Y. (2005). *Common format and MIME type for comma-separated values (CSV) files* (RFC 4180). IETF. https://www.rfc-editor.org/rfc/rfc4180
- Tufte, E. R. (2001). *The visual display of quantitative information* (2.ª ed.). Graphics Press.
- Dart Team. (s. f.). *Future.timeout*, *String.fromEnvironment* y *Uri class*. https://api.dart.dev/
- ExchangeRate-API. (2026). *Free & open access exchange rate API* y *Authentication*. https://www.exchangerate-api.com/docs/free
- Flutter Team. (2026). *Fetch data from the internet*. https://docs.flutter.dev/cookbook/networking/fetch-data
- MDN Web Docs. (2026). *HTTP response status codes*. https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status
- Open-Meteo. (2026). *Documentation*. https://open-meteo.com/en/docs
- OWASP Foundation. (2026). *Mobile application security verification standard (MASVS)*. https://mas.owasp.org/MASVS/
- OWASP Foundation. (2026). *Secrets management cheat sheet*. https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html

## Licencia y uso académico

Material elaborado para el curso IF616BIN de la UNSAAC. El código puede usarse
libremente con fines académicos; se agradece citar la fuente.
