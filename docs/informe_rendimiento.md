# Informe de rendimiento (Sesión 9 · D5)

## 1. Entorno y modo

| Dato | Valor |
|---|---|
| Dispositivo | Teléfono TECNO SPARK 20 (modelo TECNO KJ5), HiOS 13.5 sobre Android 13, MediaTek Helio G85, 8 GB de RAM, pantalla de 720 × 1612 |
| Por qué un teléfono | DevTools no permite el modo profile en el emulador, y el emulador se congelaba con la PC ocupada («Process system isn't responding»). |
| PC (benchmark) | Windows, 8 núcleos lógicos, Dart 3.13.4 |
| Modo | `flutter run --profile` para los tiempos de cuadro; `flutter run` (debug) solo para contar reconstrucciones (*Rebuild Stats*) |
| Herramienta | DevTools → Performance (motor Impeller) |
| Fecha | 27 de diciembre de 2026 |
| Rama | `sesion-09` (commits `d7fe783` del benchmark y `9735a64` de la corrección del saldo) |

El modo debug no sirve para medir tiempos: no compila AOT y agrega
verificaciones. DevTools lo advierte con una franja amarilla, y en debug el
mismo flujo baja a 15–35 FPS de promedio. Por eso los tiempos de las figuras 1
a 3 son en modo profile, y en debug solo se cuentan reconstrucciones.

## 2. Flujo medido

1. Abrir la app con sesión iniciada (Billetera).
2. Tocar la pestaña **Panel**.
3. Cambiar el filtro a **Egresos** y volver a **Todos**, tres veces.
4. Volver a **Billetera**, limpiar el conteo, escribir **«alm»** en la búsqueda
   y borrarlo. El panel no debería reconstruirse.

## 3. Capturas de DevTools

| Figura | Modo | Qué muestra |
|---|---|---|
| [1](img/devtools-1-abrir-panel.png) | profile | Cuadros al abrir el panel. |
| [2](img/devtools-2-filtro.png) | profile | Cuadros al cambiar el filtro. |
| [3](img/devtools-3-cuadro-1998.png) | profile | Detalle del cuadro más lento (1998): fases de UI y de raster. |
| [4a](img/devtools-4-lista.png), [4b](img/devtools-4-saldo-antes.png) | debug | *Rebuild Stats* al buscar, **antes** de la corrección: lista y tarjeta de saldo. |
| [5](img/devtools-5-panel.png) | debug | *Rebuild Stats* al buscar: filas de `dashboard_page.dart`. |
| [6](img/devtools-6-saldo-despues.png) | debug | *Rebuild Stats* al buscar, **después** de la corrección: tarjeta de saldo. |

## 4. Números

**Tiempos de cuadro (teléfono, modo profile; presupuesto de 16,7 ms a 60 Hz)**

| Medición | Valor | Fuente |
|---|---|---|
| Ventana con raster alto al abrir el panel | ~26 cuadros (1984–2010, menos de medio segundo), raster cerca de 16 ms | Figura 1 |
| Cuadros lentos (> 16 ms) al abrir el panel | 7, todos por raster | Figura 1 |
| Hilo UI al abrir el panel | menos de 2 ms por cuadro | Figura 1 |
| Cuadro más lento (1998) | Layout 0,4 ms · Paint 0,5 ms · **Raster 17,9 ms** | Figura 3 |
| Cuadros lentos al cambiar el filtro | 0 (UI de 1 a unos 10 ms, raster 7–10 ms) | Figura 2 |
| Promedio de la sesión | 60 FPS | Figuras 1 y 2 |

**Reconstrucciones al escribir y borrar «alm» (modo debug)**

| Widget | Antes | Después | Fuente |
|---|---|---|---|
| Filas de la lista (`MovementTile`) | 28 | 28 | Figura 4a (esperado: la lista se filtra) |
| `ListView`, `SegmentedButton` de la billetera | 7 | 7 | Figura 4a |
| Tarjeta de saldo (`BalanceCard`) | **7** | **1** | Figuras 4b y 6 |
| Panel (`_DashboardView` y sus hijos) | 1 | 1 | Figura 5 |

El 1 que queda en la tarjeta de saldo y en el panel es la misma reconstrucción
única que muestran la raíz (`app.dart`, `main.dart`) y los widgets `const`. No
viene de la búsqueda.

**Benchmark de `DashboardCalculator.build` (Reto 2, `dart run
tool/benchmark_dashboard.dart`, mediana / p95 de 50 corridas, en ms)**

| Caso | Antes (`2fb2571`) | Después (`d7fe783`) |
|---|---|---|
| 1 000 movimientos, Todos | 9,203 / 16,677 | 3,163 / 3,458 |
| 1 000, Solo egresos | 6,078 / 9,023 | 4,061 / 6,200 |
| 1 000, con `Isolate.run` | 9,688 / 12,099 | 4,053 / 5,352 |
| 10 000 movimientos, Todos | 89,890 / 105,587 | 5,006 / 5,934 |
| 10 000, Solo egresos | 60,081 / 66,227 | 4,460 / 5,615 |
| 10 000, con `Isolate.run` | 94,032 / 111,329 | 7,901 / 9,729 |

## 5. Hallazgos

| ID | Hallazgo | Evidencia | Decisión |
|---|---|---|---|
| R-1 | Con 10 000 movimientos el cálculo del panel tardaba ~90 ms, más de 5 cuadros. Causa: por cada movimiento se creaba un `DateTime` local (en Windows consulta la zona horaria) y una clave de texto para agrupar por día y mes. | Benchmark, columna «Antes». | **Corregido** (`d7fe783`): claves enteras `año·10000 + mes·100 + día` y `año·100 + mes`. Mediana de 89,9 a 5,0 ms (18 veces menos). |
| R-2 | ¿Hace falta `compute`? Con el cálculo corregido, 10 000 movimientos tardan 5 ms en el mismo hilo y 7,9 ms con `Isolate.run`: crear el isolate y copiar los datos cuesta más que el cálculo. | Benchmark, columna «Después». | **No se usa `compute`.** Se reconsideraría si el volumen real superara las decenas de miles de movimientos. |
| R-3 | Al abrir el panel hay menos de medio segundo de cuadros con raster cerca del límite y 7 que lo pasan por 1–2 ms. El hilo UI casi no trabaja, así que el costo es la GPU dibujando las gráficas en su animación de entrada, no el código Dart. Después no se repite: cambiar el filtro no tiene jank. | Figuras 1, 2 y 3. | **Documentado.** Es un pico breve, en un teléfono de gama media, que no se repite al usar el panel. Si hiciera falta: acortar o quitar la animación inicial de las gráficas. |
| R-4 | La tarjeta de saldo se reconstruía con cada letra de la búsqueda (7 de 7), aunque el saldo no cambia. El `BlocSelector` de la Sesión 6 vivía dentro de `_MovementsView`, que el `BlocConsumer` de la página reconstruye con cada estado; al reconstruirse el padre, creaba un `BalanceCard` nuevo. | Figura 4b. | **Corregido** (`9735a64`): `const _BalanceSection()` escucha sola el resumen (`buildWhen` con `identical`) y la privacidad (`BlocSelector` sobre `hidden`). De 7 a 1 (figura 6). Prueba de regresión: `test/s09_balance_rebuild_test.dart`. |
| R-5 | El panel no se reconstruye al buscar en la billetera: el `buildWhen` que compara el resumen con `identical` funciona. | Figura 5. | Confirmado; sin cambios. |

## 6. Cambios aplicados y comparación

| Cambio | Cuándo | Justificación | Efecto medido |
|---|---|---|---|
| El panel memoriza el último `DashboardData` y solo recalcula si cambia el resumen o el filtro. | S8, paso 12 | Evitar recalcular en cada `build`. | Cambiar el filtro: 0 cuadros lentos, UI de 1 a unos 10 ms (figura 2). |
| `buildWhen` en el `BlocBuilder` del panel: ignora estados con el mismo resumen (búsqueda, «Guardando…»). | S8, paso 12 | Evitar reconstrucciones ajenas al panel. | 0 reconstrucciones del panel por la búsqueda (figura 5). |
| `RepaintBoundary` alrededor de cada gráfica. | S8, paso 12 | Aislar el repintado de las gráficas del resto de la lista. | El raster alto solo aparece al entrar (figura 1), no al filtrar (figura 2). |
| `ListView.builder` con `ValueKey` en la lista de movimientos. | S6 | Construir solo las filas visibles y conservar el estado correcto. | Solo las filas visibles se reconstruyen (28 = 7 pasadas × filas visibles, figura 4a). |
| Claves enteras por día y mes en el cálculo del panel. | S9 (R-1) | El `DateTime` local y las claves de texto dominaban el costo. | 10 000 movimientos: de 89,9 a 5,0 ms de mediana. |
| Tarjeta de saldo en una sección `const` que escucha sola. | S9 (R-4) | El selector no evitaba la reconstrucción que provoca el padre. | De 7 a 1 reconstrucción al buscar. |
| **No** se usa `compute`. | S9, Reto 2 (R-2) | Con 10 000 movimientos, el cálculo en el mismo hilo (5 ms) es más barato que con `Isolate.run` (7,9 ms). | Tabla del benchmark. |

## 7. Limitaciones

- Un solo teléfono, de gama media. Las cifras cambian en otros equipos; se
  comparan antes y después en el mismo equipo.
- Volumen real pequeño (decenas de movimientos). El Reto 2 cubre 1 000 y
  10 000 con datos sintéticos.
- El benchmark corre en la PC (Windows), no en el teléfono, y mide solo el
  cálculo, no el dibujo de las gráficas.
- Una sola corrida por escenario en DevTools; los cuadros varían entre
  corridas.
- Las reconstrucciones se cuentan en modo debug, que es el único que las
  registra. Cuentan qué widgets se construyen, no cuánto tardan.
