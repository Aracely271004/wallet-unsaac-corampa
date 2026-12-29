# Manual de usuario · Wallet UNSAAC 10.0.0

Wallet UNSAAC es una billetera personal para estudiantes. Registra ingresos y
egresos en soles, muestra el saldo, consulta el clima de Cusco y el tipo de
cambio del dólar, y resume los movimientos en un panel con gráficas.

Requisitos: un teléfono Android y conexión a internet para iniciar sesión,
consultar el clima y el tipo de cambio. Los
movimientos se guardan en la nube y se ven desde cualquier teléfono con la
misma cuenta.

## 1. Acceso

![Pantalla de acceso](img/s10-7-login.png)

| Acción | Cómo |
|---|---|
| Crear una cuenta | Toca **Crear cuenta**, escribe tu correo, una contraseña y su confirmación, y toca **Crear cuenta**. |
| Iniciar sesión | Escribe tu correo y tu contraseña, y toca **Entrar**. El ícono del ojo muestra u oculta la contraseña. |
| Recuperar la contraseña | Toca **¿Olvidaste tu contraseña?**, escribe tu correo y toca **Enviar enlace**. Si el correo tiene cuenta, te llega un enlace para elegir otra contraseña. |
| Cerrar sesión | En **Perfil**, toca **Cerrar sesión**; también desde el menú **⋮** de la billetera. |

La app no guarda tu contraseña: la sesión la administra Firebase
Authentication. Cada cuenta solo ve sus propios movimientos.

## 2. Billetera

![Billetera con la versión al pie](img/s10-1-billetera-version.png)

La pestaña **Billetera** reúne, de arriba hacia abajo:

1. **Saldo:** ingresos, egresos y saldo del período. El ícono del ojo oculta
   los importes (útil en lugares públicos); también se activa en **Ajustes ›
   Privacidad**.
2. **Filtro y búsqueda:** **Todos**, **Ingresos** o **Egresos**, y el campo
   **Buscar por título o categoría**.
3. **Lista de movimientos**, del más reciente al más antiguo. Tocar uno abre
   su detalle.
4. **Clima en Cusco**, **Tipo de cambio** y el estado de la conexión con
   Firebase.

### Registrar un movimiento

1. Toca **Nueva transacción**.
2. Completa **Título** (hasta 120 caracteres), **Categoría** (hasta 60) y
   **Monto** (mayor que 0 y hasta S/ 1,000,000.00).
3. Elige **Ingreso** o **Egreso** y la **Fecha**.
4. Toca **Registrar**. Mientras se guarda aparece «Guardando…».

Si falta un dato, el formulario lo señala debajo del campo y no se envía.

### Editar o eliminar

![Edición de un movimiento](img/s10-3-editar-movimiento.png)

- **Editar:** toca el lápiz del movimiento, cambia los datos y toca **Guardar
  cambios**.
- **Eliminar:** toca la papelera del movimiento y confirma. El movimiento va
  a la **Papelera** y deja de contar en el saldo.
- **Restaurar:** menú **⋮ › Papelera › Restaurar**.
- **Vaciar historial:** menú **⋮ › Vaciar historial** (pide confirmación).

## 3. Clima y tipo de cambio

![Clima y tipo de cambio](img/s10-2-clima-tipo-cambio.png)

- **Consultar clima** muestra la temperatura, el estado del cielo y el viento
  en Cusco (Open-Meteo). La flecha circular actualiza.
- **Consultar tipo de cambio** muestra cuántos soles vale 1 dólar (Exchange
  Rate API) y la fecha de la tasa.
- Sin internet, la tarjeta del clima muestra el último dato guardado con un
  aviso de que no está actualizado, y ambas ofrecen **Reintentar**.

## 4. Panel

![Panel con resumen y distribución](img/s10-4-panel.png)
![Gráficas por mes y saldo acumulado](img/s10-5-panel-graficas.png)

La pestaña **Panel** resume los movimientos:

| Elemento | Qué muestra |
|---|---|
| Filtros **Todos**, **Ingresos**, **Egresos** | Qué movimientos entran en el resumen. |
| **Todo el período** | Toca para elegir un rango de fechas; la equis lo quita. |
| Ingresos, egresos y saldo | Totales del filtro y el período. |
| Egresos del mes | Comparación con el mes anterior, en porcentaje. |
| Distribución por categoría | Gráfico circular; las categorías pequeñas se agrupan en «Otras». |
| Ingresos y egresos por mes | Barras por mes. |
| Saldo acumulado por día | Línea con el saldo al cierre de cada día. |

**Copiar CSV** copia el resumen por categoría al portapapeles para pegarlo en
una hoja de cálculo.

![Resumen copiado como CSV](img/s10-6-csv.png)

## 5. Perfil y ajustes

- **Perfil:** nombre, correo e identificador de la cuenta, y **Cerrar
  sesión**.
- **Ajustes › Apariencia:** tema claro, oscuro o del sistema, y el color de la
  app. Los íconos de la paleta y del sol en la barra superior hacen lo mismo.
- **Ajustes › Privacidad:** ocultar los importes.
- **Ajustes › Acerca de:** versión de la app y datos del curso.

## 6. Problemas frecuentes

| Problema | Qué hacer |
|---|---|
| «Correo o contraseña incorrectos» | Revisa mayúsculas y espacios; si no la recuerdas, usa **¿Olvidaste tu contraseña?**. |
| El clima o el tipo de cambio muestran un error | Comprueba la conexión y toca **Reintentar**. |
| Un movimiento no aparece | Revisa el filtro, la búsqueda y el rango de fechas del panel; puede estar en la **Papelera**. |
| No veo los importes | La privacidad está activa: toca el ojo del saldo o desactívala en **Ajustes › Privacidad**. |
| El formulario no se envía | Corrige el campo marcado en rojo (monto mayor que 0, título y categoría obligatorios). |
