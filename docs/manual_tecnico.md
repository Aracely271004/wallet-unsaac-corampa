# Manual técnico · Wallet UNSAAC 10.0.0

Aplicación Flutter para Android, con arquitectura por capas, estado con BLoC,
persistencia en Cloud Firestore y dos servicios REST. Rama de referencia:
`sesion-10`.

## 1. Tecnologías

| Componente | Versión | Uso |
|---|---|---|
| Flutter / Dart | 3.44.9 / 3.13.4 | Framework y lenguaje |
| `flutter_bloc` | ^9.1.1 | Estado (Bloc y Cubit) |
| `go_router` | ^18.1.3 | Navegación con guardián de sesión |
| `firebase_core`, `firebase_auth`, `cloud_firestore` | ^5.1.0, ^7.0.1, ^7.1.0 | Autenticación y persistencia |
| `http` | ^1.6.0 | Open-Meteo y ExchangeRate-API |
| `shared_preferences` | ^2.5.6 | Último clima en caché |
| `fl_chart` | ^1.3.0 | Gráficas del panel |
| `equatable` | ^3.0.0 | Igualdad por valor de estados y entidades |
| `bloc_test`, `mocktail`, `integration_test` | ^10.0.0, ^1.0.5, SDK | Pruebas |

## 2. Arquitectura

```mermaid
flowchart LR
    subgraph P["Presentación"]
        UI["Páginas y widgets"]
        BL["AuthBloc · MovementsBloc · WeatherBloc<br/>ExchangeRateBloc · TrashCubit<br/>PrivacyCubit · ThemeCubit"]
    end
    subgraph D["Dominio (Dart puro)"]
        E["Entidades: Movement, WalletSummary,<br/>Weather, ExchangeRate, DashboardData"]
        R["Contratos: AuthRepository, WalletRepository,<br/>WeatherRepository, ExchangeRateRepository"]
    end
    subgraph DA["Datos"]
        FA["FirebaseAuthRepository"]
        FW["FirestoreWalletRepository"]
        OM["OpenMeteoWeatherRepository"]
        EX["HttpExchangeRateRepository"]
        LOC["Repositorios en memoria (modo local y pruebas)"]
    end
    UI --> BL --> R
    BL --> E
    FA -.implementa.-> R
    FW -.implementa.-> R
    OM -.implementa.-> R
    EX -.implementa.-> R
    LOC -.implementa.-> R
```

**Regla de dependencia:** `presentación → dominio ← datos`. El dominio no
importa Flutter, Firebase ni `http`; los repositorios se inyectan en
`app.dart`, lo que permite cambiar Firebase por implementaciones en memoria en
las pruebas y en el modo local.

**Módulos (`lib/features/`):**

| Módulo | Responsabilidad |
|---|---|
| `auth` | Acceso, registro, recuperación de contraseña, `AuthBloc` y traducción de errores de Firebase. |
| `wallet` | Movimientos: CRUD, filtro, búsqueda, papelera, privacidad y resumen. |
| `weather` | Clima de Cusco con reintento acotado, taxonomía de errores y caché. |
| `exchange_rate` | Tipo de cambio USD → PEN, con y sin clave de API. |
| `dashboard` | `DashboardCalculator` (dominio) y la página de gráficas. |
| `navigation`, `settings` | Shell de cuatro pestañas, perfil y ajustes. |

`lib/core/` contiene configuración (`api_config.dart`, `app_info.dart`,
Firebase), rutas, tema y utilidades de formato.

## 3. Estado y navegación

- Cada pantalla emite **eventos** y dibuja **estados** sellados (`Initial`,
  `Loading`, `Ready`, `Failure`…). La lógica vive en el bloc, no en `setState`,
  y se prueba sin interfaz con `bloc_test`.
- `MovementsBloc` se suscribe al stream de Firestore (`snapshots()`); cada
  cambio llega como un estado nuevo con su `WalletSummary`.
- `go_router` con `StatefulShellRoute.indexedStack`: Billetera, Panel, Perfil y
  Ajustes conservan su estado al cambiar de pestaña. El guardián redirige al
  acceso si no hay sesión.
- Optimizaciones medidas en la Sesión 9: el panel memoriza su cálculo y usa
  `buildWhen`; la tarjeta de saldo es una sección `const` que no se reconstruye
  al buscar (`docs/informe_rendimiento.md`).

## 4. Datos

**Firestore:** `users/{uid}/transactions/{id}`

| Campo | Tipo | Notas |
|---|---|---|
| `title` | string | 1 a 120 caracteres |
| `category` | string | Hasta 60 caracteres |
| `amount` | number | Mayor que 0 y hasta 1 000 000 |
| `type` | string | `income` o `expense` |
| `date` | timestamp | Fecha del movimiento |
| `createdAt`, `updatedAt` | timestamp | Del servidor |
| `createdBy` | string | `uid` de la sesión |
| `deletedAt` | timestamp o ausente | Papelera (borrado lógico) |

Las reglas (`firestore.rules`) permiten leer y escribir solo al dueño
(`request.auth.uid == uid`), validan campos, tipos y montos, y prohíben
escribir el documento `users/{uid}`. Se prueban con el emulador
(`firestore-tests/rules.test.mjs`, 12 pruebas).

**Servicios REST** (`lib/core/config/api_config.dart`):

| Servicio | URL base | Clave |
|---|---|---|
| Open-Meteo | `https://api.open-meteo.com` | No |
| ExchangeRate-API abierto | `https://open.er-api.com` | No |
| ExchangeRate-API con clave | `https://v6.exchangerate-api.com` | Opcional, en `Authorization: Bearer` |

Tiempo límite de 8 s, un reintento solo para fallos transitorios y mensajes
traducidos por tipo de error.

## 5. Configuración

1. Instalar Flutter 3.44.9 o superior y Android Studio con el SDK de Android.
2. Clonar el repositorio y ejecutar `flutter pub get`.
3. Firebase: `lib/firebase_options.dart` ya apunta al proyecto
   `wallet-unsaac-corampa`. Para compilar Android hace falta
   `android/app/google-services.json`, que **no se versiona**: se descarga
   desde la consola de Firebase (Configuración del proyecto › Tus apps).
4. Publicar las reglas: `firebase deploy --only firestore:rules`.
5. Claves opcionales por compilación, nunca en el código:

   ```powershell
   flutter run --dart-define=EXCHANGE_RATE_API_KEY=<clave>
   ```

Sin Firebase configurado, la app arranca en **modo local** con una cuenta de
demostración y datos en memoria (`lib/core/config/demo_credentials.dart`).

## 6. Pruebas

| Nivel | Cantidad | Comando |
|---|---|---|
| Unitarias y de widget | 262 | `flutter test` |
| Integración (acceso → billetera → panel) | 1 | `flutter test integration_test/app_test.dart -d <dispositivo>` |
| Reglas de Firestore | 12 | `firebase emulators:exec --only firestore --project demo-wallet-unsaac "node --test firestore-tests/rules.test.mjs"` |
| Análisis estático | — | `flutter analyze` |

Cobertura: 85,9 % de líneas (dominio 88,7 %, presentación 92,0 %), detalle en
`docs/cobertura.md`.

## 7. Compilación y publicación

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

- Firma de release con el keystore de `android/key.properties` (fuera del
  repositorio); sin ese archivo se firma con la clave de depuración y Gradle lo
  advierte.
- Versión en `pubspec.yaml` (`10.0.0+10`); la versión visible sale de
  `AppInfo.version` y una prueba exige que coincidan.
- `targetSdkVersion` 36.
- Paso a paso, verificación con `keytool` y bundletool, y errores frecuentes:
  `docs/publicacion.md`.

## 8. Seguridad

Checklist de 17 puntos y hallazgos S-1 a S-7 en `docs/seguridad.md`;
escaneo de secretos con gitleaks en `docs/escaneo_secretos.md`. Resumen: sin
contraseñas ni tokens en la app, `allowBackup="false"`, reglas por usuario,
claves de API solo por `--dart-define`, keystore y `key.properties` fuera de
Git.

## 9. Limitaciones conocidas

- Sin publicación en Google Play: el grupo no tiene cuenta de desarrollador;
  la evidencia es el AAB firmado y el APK instalado con bundletool.
- Solo Android; no se configuró iOS.
- La clave de API de Firebase no está restringida en Google Cloud ni se usa
  App Check (hallazgos S-4 y S-5).
- El plugin `firebase_core` usa el Kotlin Gradle Plugin, que futuras versiones
  de Flutter dejarán de admitir.
- Moneda única (soles) y una sola ciudad para el clima (Cusco).
