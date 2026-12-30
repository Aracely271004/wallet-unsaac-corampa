# Guía para la revisión por pares (Sesión 9, paso 14)

Gracias por revisar **Wallet UNSAAC** de Aracely Corampa. La revisión toma
entre 45 y 60 minutos: ejecutar las verificaciones, leer los documentos de D5
y devolver **tres hallazgos priorizados**. No hace falta cambiar código: solo
observar y anotar.

## 1. Obtener el proyecto

```powershell
git clone https://github.com/Aracely271004/wallet-unsaac-corampa.git
cd wallet-unsaac-corampa
git switch sesion-09
git log --oneline -1
```

Anota el hash que muestra el último comando: es el commit que revisas. Al
preparar esta guía era `4c5f22f` o uno posterior.

## 2. Requisitos

| Para | Necesitas |
|---|---|
| Verificaciones obligatorias (sección 3) | Flutter 3.44.9 (versión verificada; con versiones posteriores pueden aparecer avisos *info* de APIs obsoletas). No hace falta Firebase, emulador ni teléfono. |
| Reglas de Firestore (opcional) | Node 20 o superior, Firebase CLI y Java 21. |
| Escaneo de secretos (opcional) | gitleaks 8.19 o superior. |

**La app Android no se puede compilar con solo clonar el repositorio:** falta
`android/app/google-services.json`, que está en `.gitignore` a propósito. Por
eso la prueba de integración y la ejecución en el emulador no forman parte de
esta revisión. Sus resultados están en la tabla «Estado verificado» del
README; si quieres verlos funcionar, pídele a Aracely que los ejecute frente
a ti.

## 3. Verificaciones obligatorias

Desde la carpeta del proyecto, un comando a la vez:

```powershell
flutter pub get
```
```powershell
flutter analyze
```
```powershell
flutter test
```

| Comando | Resultado esperado |
|---|---|
| `flutter analyze` | `No issues found!` |
| `flutter test` | `+258: All tests passed!`, en unos 3 a 4 minutos |

Si una prueba falla, **ese es un hallazgo de prioridad alta**. Copia el nombre
de la prueba y el mensaje de error. Si falla solo a veces, ejecuta
`flutter test` una segunda vez y anota si el resultado cambia (prueba
inestable).

## 4. Verificaciones opcionales

Hazlas si tienes las herramientas. Suman evidencia, pero no son obligatorias.

**Benchmark del panel** (solo Dart, sin dependencias):

```powershell
dart run tool/benchmark_dashboard.dart
```

Compara tus números con la tabla «Después» de `docs/informe_rendimiento.md`.
Serán distintos según tu PC; lo importante es el orden: 10 000 movimientos en
pocos milisegundos y `Isolate.run` más lento que el cálculo directo.

**Cobertura:**

```powershell
flutter test --coverage
```
```powershell
dart run tool/coverage_summary.dart
```

Debería dar alrededor del 86 % (ver `docs/cobertura.md`).

**Reglas de Firestore** (corren contra el emulador, nunca contra
producción):

```powershell
cd firestore-tests
npm install
cd ..
firebase emulators:exec --only firestore --project demo-wallet-unsaac "node --test firestore-tests/rules.test.mjs"
```

Esperado: `pass 12`, `fail 0`. Los mensajes `PERMISSION_DENIED` en la salida
son normales: son las escrituras que las reglas deben rechazar. Si tu
`java -version` es anterior a 21, mira la nota de Java en el README.

**Escaneo de secretos:**

```powershell
gitleaks git --config .gitleaks.toml --redact -v
```

Esperado: `no leaks found`. Si gitleaks no está en tu `PATH`, usa la ruta
completa a `gitleaks.exe`.

## 5. Qué leer y qué preguntarte

| Archivo | Preguntas para buscar hallazgos |
|---|---|
| `docs/seguridad.md` | ¿Cada punto del checklist tiene evidencia que puedas comprobar? ¿Algún hallazgo marcado como pendiente debería tener más prioridad? |
| `firestore.rules` | ¿Alguna ruta permite leer o escribir sin sesión, o datos de otro usuario? ¿Se validan tipos, montos y campos? ¿El documento `users/{uid}` rechaza escrituras (hallazgo S-1)? |
| `.gitignore` y el historial | Ejecuta `git ls-files` y busca `google-services.json`, `key.properties`, `*.jks` o `.env`: no debería aparecer ninguno. ¿Hay claves o contraseñas escritas en `lib/`? |
| `android/app/src/main/AndroidManifest.xml` | ¿`android:allowBackup="false"` está presente (hallazgo S-2)? |
| `docs/informe_rendimiento.md` y `docs/img/` | ¿Tiene capturas y números, no solo opiniones? ¿Cada cambio dice qué efecto se midió? ¿La decisión de no usar `compute` está justificada con datos? |
| `docs/cobertura.md` | ¿Se explican los archivos con poca cobertura? ¿Te parece razonable alguna exclusión, o alguna debería tener pruebas? |
| `docs/escaneo_secretos.md` y `.gitleaks.toml` | ¿Cada excepción está justificada? ¿Alguna es más amplia de lo necesario? |
| `test/` | Elige dos o tres archivos de prueba. ¿Su nombre dice qué verifican? ¿Prueban casos de error, no solo el caso feliz? |
| `README.md` | ¿Podrías ejecutar el proyecto solo con lo que dice? ¿Algún comando no te funcionó tal como está escrito? |

Un hallazgo puede ser un error, un riesgo, algo que no pudiste comprobar con
lo que está escrito o una explicación confusa. También vale señalar algo que
está bien si encontraste una forma de hacerlo mejor.

## 6. Cómo priorizar

Ordena tus tres hallazgos así:

1. **Seguridad y crashes:** datos expuestos, reglas permisivas, secretos, la
   app se cae.
2. **Pruebas que fallan o son inestables.**
3. **Rendimiento:** cuadros lentos, reconstrucciones innecesarias.
4. **Estilo y documentación:** nombres, comentarios, instrucciones confusas.

Si no encuentras nada en las categorías altas, está bien que tus tres
hallazgos sean de documentación o estilo. Lo importante es que cada uno sea
concreto: archivo, línea o comando, qué pasa y qué propones.

## 7. Qué devolver

Copia esta plantilla, complétala y envíasela a Aracely por mensaje. Ella la
pasa a `docs/revision_pares.md` y responde cada hallazgo.

```text
Revisor(a): 
Fecha: 
Commit revisado: 

flutter analyze: 
flutter test: 
Opcionales que ejecuté (benchmark, cobertura, reglas, gitleaks) y su resultado: 

Checklist de seguridad (qué puntos comprobé y observaciones): 
Informe de rendimiento (¿tiene capturas y números?): 

Hallazgo 1 (prioridad más alta)
- Dónde (archivo, línea o comando): 
- Qué pasa: 
- Qué propongo: 

Hallazgo 2
- Dónde: 
- Qué pasa: 
- Qué propongo: 

Hallazgo 3
- Dónde: 
- Qué pasa: 
- Qué propongo: 
```
