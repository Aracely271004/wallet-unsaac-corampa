# Guion del video E4 · Wallet UNSAAC

Duración objetivo: **4 minutos** (la consigna pide de 3 a 5). Se graba la app
de release instalada en el teléfono, sin edición elaborada: se evalúa que el
producto funcione y que se expliquen las decisiones. Se sube a YouTube como
**no listado** y el enlace va en el README.

## Antes de grabar

- [ ] Instalar el APK de release (`docs/publicacion.md`, paso 7) y comprobar
      que «Acerca de» diga **Versión 10.0.0**.
- [ ] Usar una **cuenta de prueba** con movimientos de ejemplo, no la cuenta
      personal: el Perfil muestra el correo y el identificador.
- [ ] Activar «No molestar» para que no aparezcan notificaciones.
- [ ] Grabar la pantalla con la grabadora del teléfono, o desde la PC con
      `scrcpy --record video.mp4`, y la voz con el micrófono de la PC.
- [ ] Tener abiertos en la PC el README, `docs/informe_rendimiento.md` y la
      salida de `flutter test` para la parte técnica.

## Escenas

| N.º | Tiempo | Qué se muestra | Qué se dice (idea, en tus palabras) |
|---|---|---|---|
| 1 | 0:00–0:25 | Pantalla de acceso; título y nombre. | Problema: los estudiantes no saben en qué se va su dinero. Usuario: estudiante de la UNSAAC que registra gastos desde el celular. Solución: Wallet UNSAAC. |
| 2 | 0:25–0:50 | Iniciar sesión; «Firebase: conectado». | La sesión la administra Firebase Authentication; la app no guarda la contraseña. Cada usuario solo ve sus datos porque las reglas de Firestore lo exigen. |
| 3 | 0:50–1:40 | Crear un egreso con un monto inválido (aparece el error), corregirlo y registrar; editarlo; eliminarlo y restaurarlo desde la Papelera; buscar «alm». | CRUD reactivo: el bloc escucha Firestore y la lista se actualiza sola. La validación está en el formulario y también en las reglas. El borrado es lógico (papelera). |
| 4 | 1:40–2:10 | Consultar clima y tipo de cambio; activar modo avión y reintentar (clima guardado con aviso). | Dos servicios REST con tiempo límite, un reintento acotado y mensajes por tipo de error. Sin internet se muestra el último dato con aviso. |
| 5 | 2:10–2:50 | Panel: filtros, rango de fechas, gráficas y **Copiar CSV**. | El cálculo vive en el dominio (`DashboardCalculator`). Con DevTools medí el panel: no se reconstruye al buscar, y con 10 000 movimientos el cálculo bajó de 90 a 5 ms. |
| 6 | 2:50–3:35 | PC: carpetas `domain`, `data`, `presentation`; salida de `flutter test` (+262); una prueba con `bloc_test`; `keytool -printcert` del AAB. | Arquitectura por capas: el dominio no depende de Firebase. 262 pruebas, 85,9 % de cobertura, integración en emulador y reglas probadas con el emulador. El AAB está firmado con mi keystore, que no está en el repositorio. |
| 7 | 3:35–4:00 | README con la sección de brechas. | Brechas: no se publicó en Play por falta de cuenta de desarrollador; falta App Check y restringir la clave de API. Con más tiempo: presupuestos por categoría y notificaciones. Cierre. |

## Qué no debe aparecer

- Contraseñas, el contenido de `android/key.properties` ni el keystore.
- El correo personal o institucional y el identificador de Firebase (pestaña
  Perfil con la cuenta real).
- Claves de API ni la URL de DevTools.
- Datos financieros reales: usar montos de ejemplo.

## Después de grabar

1. Revisar que dure entre 3 y 5 minutos y que se escuche bien.
2. Subir a YouTube como **No listado**.
3. Agregar el enlace en la sección de la Sesión 10 del README y en el póster
   (código QR).
