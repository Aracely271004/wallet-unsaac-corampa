# Escaneo de secretos (Reto 3, Sesión 9)

## Herramienta

[gitleaks](https://github.com/gitleaks/gitleaks) 8.30.1, con las reglas por
defecto y las excepciones justificadas de `.gitleaks.toml`.

Instalación en Windows: `winget` no estaba disponible en la PC, así que se
descargó `gitleaks_8.30.1_windows_x64.zip` desde la página de *Releases* del
repositorio de gitleaks y se descomprimió en `%USERPROFILE%\tools\gitleaks`.
Si `winget` está disponible, también sirve
`winget install --id Gitleaks.Gitleaks -e`.

## Comandos

Desde la raíz del repositorio:

```powershell
# Todo el historial de Git (todas las ramas alcanzables)
& "$env:USERPROFILE\tools\gitleaks\gitleaks.exe" git --config .gitleaks.toml --redact -v

# Solo el árbol actual (incluye archivos no versionados)
& "$env:USERPROFILE\tools\gitleaks\gitleaks.exe" dir . --config .gitleaks.toml --redact -v
```

Si gitleaks está en el `PATH` (por ejemplo, instalado con `winget`), basta con
`gitleaks git …` y `gitleaks dir …`.

`--redact` oculta el valor encontrado en la salida, así el reporte se puede
pegar en el informe sin volver a exponer nada. Con versiones anteriores a
8.19 el comando equivalente es `gitleaks detect --config .gitleaks.toml
--redact -v`.

## Revisión previa

Antes de configurar gitleaks se buscaron patrones de credenciales en todo el
historial (`git log --all -p`):

| Patrón | Resultado |
|---|---|
| Claves de Google (`AIza…`) | Solo en `lib/firebase_options.dart`. |
| `google-services.json`, `key.properties`, `*.jks`, `*.keystore`, `.env`, cuentas de servicio | Nunca se versionaron. |
| Claves privadas (`BEGIN … PRIVATE KEY`), tokens de GitHub, `client_secret` | Ninguna coincidencia. |
| `apiKey`, `password`, `token` con valores literales | Solo el marcador `REEMPLAZAR_API_KEY` de la plantilla y la cuenta de demostración del modo local (`DemoCredentials`), que no es una credencial real. |

## Las excepciones y por qué

### 1. La clave de API de Firebase

La regla `gcp-api-key` de gitleaks detecta la clave de API de Firebase en
`lib/firebase_options.dart` y en `android/app/google-services.json`. **No es
un secreto**:

- identifica el proyecto ante los servicios de Google y viaja dentro de
  cualquier APK; esconderla no protege nada;
- los datos los protege la autenticación y las reglas de Firestore
  (`firestore.rules`, probadas en el Reto 1);
- la mitigación correcta es **restringir la clave** en Google Cloud Console →
  *APIs y servicios* → *Credenciales*: limitarla a la app Android
  (`pe.edu.unsaac.wallet_unsaac` y la huella SHA-1 del certificado) y a las
  APIs de Firebase que usa la app.

`google-services.json` además está en `.gitignore` y nunca se versionó: solo
aparece en el escaneo del árbol porque existe en la copia local.

**Acotada a las reglas de claves de API** (revisión por pares, hallazgo 2). La
primera versión exceptuaba esos dos archivos para todas las reglas: un token
ficticio de GitHub escrito en `firebase_options.dart` no se detectaba. Ahora la
excepción es un `[[allowlists]]` con `targetRules = ["gcp-api-key",
"generic-api-key"]` (gitleaks 8.25 o superior): cualquier otro tipo de secreto
en esos archivos sí se reporta.

### 2. Compilados generados (`build/`, `.dart_tool/`)

El escaneo del árbol encontró la misma clave dentro de archivos `.dill` de
`build/` y `.dart_tool/`: son compilados de Flutter que copian
`firebase_options.dart`. Están en `.gitignore`, no se versionan y se regeneran
en cada compilación. Por la misma razón se exceptúa
`firestore-tests/node_modules/` (dependencias de npm descargadas).

### 3. La clave ficticia de las pruebas de la Sesión 7

El escaneo del historial encontró `clave-de-prueba-123` en
`test/s07_reto3_servicio_autenticado_test.dart`. Es una clave inventada para
comprobar que el repositorio envía la cabecera `Authorization: Bearer`; no
abre ningún servicio. Se exceptúa **ese valor exacto** (`regexes`), no el
archivo: si alguien pega una clave real en esa prueba, gitleaks la reporta.

Cualquier otra coincidencia sí se reporta.

## Resultado

| Ejecución | Fecha | Resultado |
|---|---|---|
| `gitleaks git`, primera corrida, sin excepciones propias | 27/12/2026 | 1 coincidencia: `clave-de-prueba-123` en la prueba de la Sesión 7 (excepción 3). |
| `gitleaks dir .`, primera corrida | 27/12/2026 | 10 coincidencias: `google-services.json` local y compilados `.dill` de `build/` y `.dart_tool/` (excepciones 1 y 2). |
| `gitleaks git`, con `.gitleaks.toml` | 27/12/2026 | 96 commits revisados, **no leaks found**. |
| `gitleaks dir .`, con `.gitleaks.toml` | 27/12/2026 | ~946 KB revisados, **no leaks found**. |
| `gitleaks git`, rama `sesion-10` | 29/12/2026 | 108 commits revisados, **no leaks found**. |
| `gitleaks dir .`, rama `sesion-10` (con `android/key.properties` y el keystore en la PC) | 29/12/2026 | ~1 MB revisado, **no leaks found**. |

Ninguna coincidencia fue un secreto real, así que no hubo nada que rotar.

## Si aparece un secreto real

1. **Rotarlo primero**: revocar la clave o el token en el servicio que lo
   emitió y generar uno nuevo. Borrarlo del repositorio no basta: el valor ya
   está en el historial y en cualquier copia.
2. Quitarlo del código y pasarlo con `--dart-define` o una variable de entorno
   de la integración continua.
3. Agregar el archivo a `.gitignore` si corresponde.
4. Si el repositorio es público, reescribir el historial (por ejemplo, con
   `git filter-repo`) solo después de rotar, y avisar a quien tenga copias.
5. Volver a ejecutar gitleaks y anotar el resultado aquí.
