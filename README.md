# Wallet UNSAAC — Sesión 2: primer flujo BLoC y pruebas unitarias (D1)

Aplicativo de finanzas personales del curso **Desarrollo de Software II
(IF616AIN)** de la Escuela Profesional de Ingeniería Informática y de Sistemas
de la UNSAAC.

Autora: **Aracely Fiorela Corampa Palacios** (código 222067).
Repositorio: `wallet-unsaac-corampa` · rama de trabajo `sesion-02` · una rama
por reto (`reto-1` … `reto-4`).

Esta versión parte del proyecto de la **Sesión 1** (arquitectura por capas,
`ThemeCubit`, Firebase preparado y los cuatro retos de esa sesión) y agrega el
**flujo BLoC completo de movimientos** de la **Sesión 2 (miércoles 11 de
noviembre de 2026)**: alta, baja, edición, vaciado y filtro, con pruebas
unitarias y de widget. Los datos siguen siendo de demostración en memoria;
Firestore se incorpora en la Sesión 5.

## Estado verificado

| Verificación | Resultado |
|---|---|
| `flutter --version` | _Anotar la versión usada_ (el curso verificó Flutter 3.41.1 · Dart 3.11.0) |
| `flutter analyze` | _Anotar: «No issues found!»_ |
| `flutter test` | _Anotar: «+N: All tests passed!»_ (según el conteo por archivo, 78 pruebas) |
| Plataforma | Android (`applicationId` `pe.edu.unsaac.wallet_unsaac`) |

Punto de partida (paso 1 del taller): la Sesión 1 terminó con
`flutter analyze` sin observaciones y 45 pruebas aprobadas (13 del proyecto
base y 32 de los retos de la Sesión 1).

> El proyecto no incluye credenciales reales de Firebase. Mientras
> `lib/firebase_options.dart` conserve los marcadores `REEMPLAZAR_...`, la app
> arranca en **modo local** y muestra el estado «Firebase: no configurado».
> Esto es intencional: permite trabajar la sesión sin depender de una cuenta de
> Firebase y evita subir credenciales al repositorio.

## Requisitos

- Flutter 3.44.9 o superior (canal estable) y Dart 3.12.2 o superior.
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

La app abre con datos de demostración: saldo `S/ 1,274.60` y siete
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
│   ├── config/
│   │   ├── firebase_bootstrap.dart
│   │   └── firebase_status.dart
│   ├── theme/
│   │   ├── app_theme.dart         # ColorScheme.fromSeed (claro/oscuro)
│   │   ├── theme_cubit.dart       # lógica del tema
│   │   └── theme_state.dart       # estado inmutable con Equatable
│   └── utils/
│       └── money.dart             # formato de soles y fechas
└── features/
    └── wallet/
        ├── domain/
        │   ├── entities/
        │   │   ├── movement.dart
        │   │   └── wallet_summary.dart
        │   └── repositories/
        │       └── wallet_repository.dart
        ├── data/
        │   └── repositories/
        │       └── in_memory_wallet_repository.dart
        └── presentation/
            ├── blocs/movements/
            │   ├── movement_filter.dart   # Reto 4: all · income · expense
            │   ├── movements_event.dart   # jerarquía sellada de intenciones
            │   ├── movements_state.dart   # jerarquía sellada de estados
            │   └── movements_bloc.dart    # un manejador por evento
            ├── cubit/                     # PrivacyCubit (Reto 2, Sesión 1)
            ├── pages/
            │   └── wallet_home_page.dart  # BlocListener + BlocBuilder + switch
            └── widgets/
                ├── balance_card.dart
                ├── edit_movement_dialog.dart  # Reto 1
                ├── firebase_status_card.dart
                ├── movement_tile.dart         # acciones editar y eliminar
                └── seed_color_sheet.dart
test/
├── support/movements_fixtures.dart   # semilla determinista compartida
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
| 1 · Edición | `Movement.copyWith` **no** recibe `id`, así el movimiento no se convierte en otro. `updateMovement` reemplaza por índice (conserva la posición) y, si el `id` no existe, no agrega nada: es idempotente como `removeMovement`. El formulario solo devuelve la copia; la pantalla envía `MovementUpdated`. | `movement.dart`, `wallet_repository.dart`, `in_memory_wallet_repository.dart`, `movements_event.dart`, `movements_bloc.dart`, `edit_movement_dialog.dart`, `movement_tile.dart` | `test/reto1_edicion_test.dart` (7) |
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
- Dart Team. (s. f.). *Class modifiers*. https://dart.dev/language/class-modifiers
- Flutter Team. (2026). *Testing Flutter apps*. https://docs.flutter.dev/testing/overview
- Google. (2026). *Flutter documentation*. https://docs.flutter.dev/
- Google. (2026). *Firebase documentation*. https://firebase.google.com/docs
- Google. (2026). *Build and release an Android app*. https://docs.flutter.dev/deployment/android
- Jiménez, A. (s. f.). *Curso de Flutter con Firebase*. Platzi. https://platzi.com/cursos/flutter-firebase/

## Licencia y uso académico

Material elaborado para el curso IF616AIN de la UNSAAC. El código puede usarse
libremente con fines académicos; se agradece citar la fuente.
