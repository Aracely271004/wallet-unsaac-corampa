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

Fecha: _Anotar_ · Rama `sesion-09` · `flutter test`: _Anotar «+N: All tests
passed!»_

_Pegar aquí la salida de `dart run tool/coverage_summary.dart`._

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
