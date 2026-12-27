# Informe de rendimiento (Sesión 9 · D5)

## 1. Entorno y modo

| Dato | Valor |
|---|---|
| Dispositivo | _Anotar: emulador (modelo, API, RAM) o teléfono_ |
| PC | _Anotar: procesador y RAM_ |
| Modo | `flutter run --profile` (el modo debug no sirve para medir: no compila AOT y agrega verificaciones) |
| Herramienta | DevTools → Performance |
| Rama / commit | `sesion-09` · _Anotar_ |

> En un emulador los tiempos absolutos son peores que en un teléfono real y
> varían con la carga de la PC (en la Sesión 5 y la Sesión 8 apareció el
> aviso «Process system isn't responding»). Por eso se comparan **antes y
> después en el mismo entorno**, no contra el presupuesto absoluto.

## 2. Flujo medido

1. Abrir la app con sesión iniciada (Billetera).
2. Tocar la pestaña **Panel**.
3. Cambiar el filtro a **Egresos** y volver a **Todos**.
4. Volver a **Billetera** y escribir en la búsqueda (el panel no debería
   reconstruirse).

## 3. Capturas de DevTools

| Figura | Qué muestra |
|---|---|
| _captura 1_ | Línea de tiempo de cuadros al abrir el panel. |
| _captura 2_ | Cuadros al cambiar el filtro. |
| _captura 3_ | Detalle del cuadro más lento (barra de UI y de raster). |
| _captura 4_ | «Rebuild stats» o «Track widget rebuilds» al buscar en la billetera. |

## 4. Números

| Medición | Valor | Fuente |
|---|---|---|
| Cuadros lentos (> 16 ms) al abrir el panel | _Anotar_ | Captura 1 |
| Cuadro más lento al abrir (UI / raster) | _Anotar_ ms / _Anotar_ ms | Captura 3 |
| Cuadros lentos al cambiar el filtro | _Anotar_ | Captura 2 |
| `DashboardCalculator.build`, 1 000 movimientos (mediana) | _Anotar_ ms | `dart run tool/benchmark_dashboard.dart` |
| `DashboardCalculator.build`, 10 000 movimientos (mediana) | _Anotar_ ms | Ídem |
| Mismo cálculo con `Isolate.run` (como `compute`), 10 000 | _Anotar_ ms | Ídem |

## 5. Hallazgos

_Anotar lo que muestran las capturas. Guía para interpretarlas:_

- Si el primer cuadro al abrir el panel es lento y los siguientes no, el costo
  es la construcción inicial de las gráficas (una vez), no el cálculo.
- Si los cuadros lentos aparecen en **raster** y no en **UI**, el costo está
  en dibujar (sombras, recortes), no en Dart.
- Si al buscar en la billetera el panel aparece en las reconstrucciones, el
  `buildWhen` no está funcionando.

## 6. Cambios aplicados y comparación

| Cambio | Cuándo | Justificación | Efecto medido |
|---|---|---|---|
| El panel memoriza el último `DashboardData` y solo recalcula si cambia el resumen o el filtro. | S8, paso 12 | Evitar recalcular en cada `build`. | _Anotar_ |
| `buildWhen` en el `BlocBuilder` del panel: ignora estados de la billetera con el mismo resumen (búsqueda, «Guardando…»). | S8, paso 12 | Evitar reconstrucciones ajenas al panel. | _Anotar: reconstrucciones del panel al buscar_ |
| `RepaintBoundary` alrededor de cada gráfica. | S8, paso 12 | Aislar el repintado de las gráficas del resto de la lista. | _Anotar_ |
| `ListView.builder` con `ValueKey` en la lista de movimientos. | S6 | Construir solo las filas visibles y conservar el estado correcto. | — |
| **No** se usa `compute`. | S9, Reto 2 | _Completar con los números del benchmark: si 10 000 movimientos tardan bastante menos que un cuadro en el mismo hilo, mover el cálculo a otro isolate solo agrega el costo de copiar los datos._ | Tabla de la sección 4 |

## 7. Limitaciones

- Medición en emulador, con la PC ocupada por el IDE y el emulador.
- Volumen real pequeño (decenas de movimientos); el Reto 2 cubre 1 000 y
  10 000 con datos sintéticos.
- El benchmark mide solo el cálculo, no el dibujo de las gráficas.
- Una sola corrida por escenario en DevTools; los cuadros varían entre
  corridas.
