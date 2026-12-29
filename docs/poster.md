# Estructura del póster E4 · Wallet UNSAAC

Formato sugerido: A3 vertical (297 × 420 mm), legible a 1,5 m. Títulos de 48
pt o más y texto de 20 pt o más. Color principal: el granate UNSAAC de la app (`#7A1F2B`, `AppTheme.seed`),
sobre fondo claro. Las capturas son las de `docs/img/s10-*.png`, sin datos
personales.

## Distribución

```text
┌──────────────────────────────────────────────┐
│ 1. Encabezado                                │
├──────────────────────┬───────────────────────┤
│ 2. Problema          │ 3. Usuario            │
├──────────────────────┴───────────────────────┤
│ 4. Solución: 3 capturas del teléfono         │
├──────────────────────┬───────────────────────┤
│ 5. Arquitectura      │ 6. Evidencias         │
├──────────────────────┴───────────────────────┤
│ 7. Aprendizajes y brechas    │ 8. QR         │
└──────────────────────────────────────────────┘
```

## Contenido de cada bloque

**1. Encabezado.** «Wallet UNSAAC: finanzas personales para estudiantes».
Aracely Fiorela Corampa Palacios · 222067 · Desarrollo de Software II
(IF616BIN) · EPIIS · UNSAAC · 2026-II · Docente: Mtro. Ing. Yover Collantes
Valer.

**2. Problema.** Una o dos frases: los estudiantes registran sus gastos en
papel o no los registran, y no saben en qué categoría se va su dinero.

**3. Usuario.** Estudiante universitario de Cusco, con celular Android, que
quiere anotar un gasto en segundos y ver su saldo del mes.

**4. Solución.** Tres capturas con un pie de una línea cada una:

| Captura | Pie |
|---|---|
| `s10-1-billetera-version.png` | Registro de ingresos y egresos, sincronizado en la nube. |
| `s10-2-clima-tipo-cambio.png` | Clima de Cusco y tipo de cambio en tiempo real. |
| `s10-4-panel.png` | Panel con distribución por categoría y comparación mensual. |

**5. Arquitectura.** Diagrama de tres capas (presentación → dominio ← datos)
con los blocs, los contratos de repositorio y sus implementaciones: Firebase
Auth, Cloud Firestore, Open-Meteo y ExchangeRate-API. Tomarlo de
`docs/manual_tecnico.md`, sección 2.

**6. Evidencias.** Cifras grandes, una por línea:

| Cifra | Evidencia |
|---|---|
| 262 pruebas en verde | `flutter test` |
| 85,9 % de cobertura | `docs/cobertura.md` |
| 12/12 reglas aprobadas | Emulador de Firestore |
| De 89,9 a 5,0 ms | Cálculo del panel con 10 000 movimientos |
| De 7 a 1 reconstrucción | Tarjeta de saldo al buscar (DevTools) |
| 0 secretos | gitleaks: historial y árbol |
| AAB firmado · API 36 | `keytool -printcert` y bundletool |

**7. Aprendizajes y brechas.** Tres aprendizajes (por ejemplo: medir antes de
optimizar, probar las reglas con el emulador, firmar sin exponer el keystore)
y dos brechas (publicación en Play sin cuenta de desarrollador; App Check y
restricción de la clave de API).

**8. QR.** Dos códigos: repositorio
(`https://github.com/Aracely271004/wallet-unsaac-corampa/tree/sesion-10`) y
video no listado. Cada uno con su texto debajo.

## Qué no va en el póster

Contraseñas, claves, el contenido de `key.properties`, correos, el
identificador de Firebase ni montos reales.
