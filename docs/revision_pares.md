# Revisión por pares (Sesión 9, paso 14)

| Dato | Valor |
|---|---|
| Revisor | Timoteo Quispe Merma |
| Repositorio revisado | `wallet-unsaac-corampa`, rama `sesion-09` |
| Commit revisado | `b4687df` |
| Fecha | 27/12/2026 |
| Entorno del revisor | Flutter 3.50.1, Arch Linux, 8 GB de RAM |

Instrucciones para quien revisa: [`guia_revision_pares.md`](guia_revision_pares.md).

## Lo que se ejecutó

| Verificación | Resultado |
|---|---|
| `flutter analyze` | 65 avisos *info* (APIs de Material marcadas como obsoletas en Flutter 3.50.1), 0 *warnings*, 0 errores. Con Flutter 3.44.9, la versión del proyecto, «No issues found!». |
| `flutter test` | +258, todas pasan (1 min 36 s con `--concurrency=1`). |
| Checklist de `docs/seguridad.md` | 6.1 ningún archivo de credenciales en Git; 6.2 solo las dos coincidencias esperadas (clave de API de Firebase y cuenta de demostración); 6.3 reglas correctas: validan dueño, campos, tipos y monto; 6.4 `allowBackup="false"` en la línea 11 del manifiesto. |
| `docs/informe_rendimiento.md` | Tiene capturas y números; el jank al abrir el panel está explicado (R-3). Dos números no coincidían con las capturas (ver observaciones). |
| Verificaciones opcionales | Benchmark: 10 000 movimientos en 2,7 ms y 5,1 ms con `Isolate.run` (mismo orden que el informe: el isolate cuesta más). gitleaks 8.30.1: 100 commits, «no leaks found». Cobertura y reglas con emulador: no ejecutadas por límite de memoria. |

## Tres hallazgos priorizados

| Prioridad | Hallazgo | Acción | Estado |
|---|---|---|---|
| 1 · Seguridad | Las reglas figuraban como publicadas, pero la evidencia era el archivo local y el README decía que había que publicarlas: no se podía comprobar que S-1 estuviera en la base real (`docs/seguridad.md:11`, README). | Se ejecutó `firebase deploy --only firestore:rules` el 29/12/2026: respondió «latest version of firestore.rules already up to date» y «Deploy complete!», o sea, la versión con S-1 ya era la publicada. `docs/seguridad.md` y el README citan esa evidencia. La consola de Firebase (Firestore › Reglas) muestra la versión publicada el **27/12/2026 a las 4:59 p. m.**, con el S-1 ([captura](img/s09-reglas-publicadas.png)). | ✔ |
| 2 · Seguridad | `.gitleaks.toml` exceptuaba `firebase_options.dart` completo: un token ficticio de GitHub en ese archivo no se detectaba, en otro sí. | La excepción pasó a `[[allowlists]]` con `targetRules = ["gcp-api-key", "generic-api-key"]`: en ese archivo solo se ignora la clave de API de Firebase. Prueba: `test/s09_revision_pares_test.dart`; verificación con gitleaks y un token ficticio, en el registro de abajo. | ✔ |
| 3 · Seguridad | En Android 12 o superior, `allowBackup="false"` no impide la transferencia directa entre teléfonos: S-2 quedaba incompleto. | `android:dataExtractionRules="@xml/data_extraction_rules"` excluye todos los dominios de datos (sesión y preferencias, caché de Firestore, archivos) en `cloud-backup` y en `device-transfer`. Prueba: `test/s09_revision_pares_test.dart`. | ✔ |

Orden de prioridad: seguridad y crashes → pruebas inestables → rendimiento →
estilo.

## Observaciones adicionales

| Observación | Respuesta |
|---|---|
| Con Flutter 3.50.1 aparecen 65 avisos y `pub get` modifica 4 archivos, aunque la guía dice «3.44.9 o superior». | El README y la guía ahora indican 3.44.9 como versión verificada y avisan qué pasa con versiones posteriores. Migrar a las nuevas APIs de Material queda como mejora fuera de esta sesión. |
| La guía pedía leer `firestore.rules` desde la línea 56, pero las validaciones están antes. | Corregido en la guía del revisor: las validaciones están en `validTransaction` (desde la línea 19) y las rutas desde la línea 56. |
| `docs/informe_rendimiento.md:46` decía 6 cuadros lentos, pero la figura 1 muestra 7; en la línea 49, la UI llega a unos 10 ms en la figura 2, no a 5. | Corregido: 7 cuadros lentos y UI de 1 a unos 10 ms, también en R-3 y en la tabla de cambios. La conclusión no cambia: el jank es de raster y no se repite al filtrar. |

## Verificación de las correcciones

| Comando | Resultado |
|---|---|
Verificado el 29/12/2026 sobre `06ae397` (`sesion-09`) y `add9e20` (`sesion-10`):

| Comando | Resultado |
|---|---|
| `flutter analyze` | «No issues found!» |
| `flutter test` | `sesion-09`: 03:05 +260, todas pasan. `sesion-10`: 01:53 +264, todas pasan. |
| gitleaks `dir .` con la configuración nueva | ~983 KB revisados, «no leaks found». |
| gitleaks con un token ficticio de GitHub agregado al final de `lib/firebase_options.dart` | **1 hallazgo:** `RuleID: github-pat`, `lib/firebase_options.dart`, línea 41. Antes de la corrección no se detectaba. El archivo se restauró con `git checkout`. |
