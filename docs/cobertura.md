# Cobertura de pruebas (Sesión 9 · D5)

## Cómo se genera

```powershell
flutter test --coverage
dart run tool/coverage_summary.dart
```

`flutter test --coverage` deja `coverage/lcov.info` (la carpeta está en
`.gitignore`). `tool/coverage_summary.dart` lo resume sin instalar `lcov`:
total, desglose por capa y los diez archivos con menor cobertura, en tablas
Markdown listas para pegar aquí.

## Resultado

Fecha: 27 de diciembre de 2026 · Rama `sesion-09` (commit `9f96b9b`) ·
`flutter test --coverage`: «02:29 +256: All tests passed!»

La medición se hizo antes de las correcciones de rendimiento `d7fe783` y
`9735a64`, que cambian pocas líneas y agregan dos pruebas (258 en total).

**Total: 2 622 / 3 051 líneas = 85,9 % (84 archivos)**

| Capa | Líneas cubiertas | Cobertura |
|---|---|---|
| Presentación | 1 865 / 2 028 | 92,0 % |
| Dominio | 236 / 266 | 88,7 % |
| Datos | 283 / 507 | 55,8 % |
| Núcleo | 151 / 159 | 95,0 % |
| Otros | 87 / 91 | 95,6 % |

**Los diez archivos con menor cobertura**

| Archivo | Líneas | Cobertura | Por qué |
|---|---|---|---|
| `lib/features/auth/data/repositories/firebase_auth_repository.dart` | 0 / 41 | 0,0 % | SDK real de Firebase (exclusión justificada). |
| `lib/features/auth/data/repositories/in_memory_auth_repository.dart` | 0 / 41 | 0,0 % | Lo usa la app en modo local; lo recorre la prueba de integración, que no suma a `lcov.info`. Las pruebas de widget usan su propio repositorio falso. |
| `lib/features/wallet/data/repositories/firestore_wallet_repository.dart` | 0 / 105 | 0,0 % | SDK real de Firestore (exclusión justificada). |
| `lib/features/wallet/domain/failures/wallet_failure.dart` | 1 / 3 | 33,3 % | `toString` y constructor sin uso directo en pruebas. |
| `lib/features/wallet/data/repositories/flaky_wallet_repository.dart` | 10 / 28 | 35,7 % | Repositorio de demostración que falla a propósito; solo se prueba el camino de error que usa la app. |
| `lib/features/auth/presentation/blocs/auth/auth_event.dart` | 7 / 16 | 43,8 % | `props` de `Equatable` de eventos que se comparan poco. |
| `lib/core/config/firebase_status.dart` | 7 / 14 | 50,0 % | Ramas del estado «configurado», que solo se dan con Firebase real. |
| `lib/features/wallet/presentation/blocs/movements/movements_event.dart` | 15 / 26 | 57,7 % | `props` de `Equatable`, igual que `auth_event`. |
| `lib/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_event.dart` | 2 / 3 | 66,7 % | Ídem. |
| `lib/features/auth/presentation/pages/register_page.dart` | 45 / 62 | 72,6 % | Errores de registro que solo devuelve Firebase (correo ya usado, contraseña débil). |

**Lectura.** Dominio y presentación, donde está la lógica de la app, superan
el 88 %. La capa de datos baja al 55,8 % por los dos repositorios de Firebase
(146 líneas sin cubrir a propósito) y por el repositorio de autenticación en
memoria, que ejercita la prueba de integración. Sin esos tres archivos, la
capa de datos queda en 283 / 320 = 88,4 %. Lo que no se cubre son
implementaciones contra servicios externos y `props` de eventos, no caminos
de error de la app: esos sí tienen pruebas (tabla siguiente).

## Cómo leerlo

La cobertura mide **líneas ejecutadas, no comportamientos**. Se usa como
termómetro: la pregunta no es «¿llegamos al 100 %?» sino «¿los caminos de
error y de sesión están representados?».

| Capa | Qué debe estar cubierto | Dónde se prueba |
|---|---|---|
| Dominio | Cálculos del panel, series, comparación, CSV, mapeadores, mensajes. | `dashboard_calculator_test`, `dashboard_edge_test`, `s08_reto*`, `movement_firestore_mapper_test`, `weather_failure_messages_test`. |
| Blocs | Éxito, error, sesión restaurada, cierre de sesión, optimismo con reversión. | `mocktail_auth_bloc_test`, `mocktail_weather_bloc_test`, `movements_bloc*_test`, `weather_bloc_test`. |
| Repositorios HTTP | 200, 401, 404, 5xx con reintento, JSON inválido, tiempo agotado, red. | `weather_repository_test`, `s07_reto1_*`, `s07_reto3_*` (con `MockClient`). |
| Pantallas | Estados de carga, vacío, error y datos; formularios; filtros. | Pruebas de widget de cada sesión. |

## Exclusiones justificadas

Estas líneas quedan sin cubrir a propósito:

| Archivo o parte | Por qué no se persigue |
|---|---|
| `lib/main.dart` | Arranca Firebase y la app real; lo recorre la prueba de integración en el emulador, que no suma a `lcov.info`. |
| `lib/firebase_options.dart` | Configuración generada por FlutterFire, sin lógica. |
| `firestore_wallet_repository.dart`, `firebase_auth_repository.dart` | Hablan con el SDK real de Firebase. Su contrato se prueba con las implementaciones en memoria y las reglas con el emulador (Reto 1); simular todo el SDK solo probaría el mock. |
| Detalles visuales de las gráficas (`fl_chart`) | Píxeles de una librería externa: se prueban los datos que reciben, no cómo los dibuja. |
| Ramas `on Exception` genéricas | Defensas ante errores no previstos; los errores previstos sí tienen pruebas. |
