# Escaneo de secretos (Reto 3, Sesión 9)

## Herramienta

[gitleaks](https://github.com/gitleaks/gitleaks), versión 8.19 o superior, con
las reglas por defecto y una sola excepción justificada en `.gitleaks.toml`.

Instalación en Windows (una de las dos):

```powershell
winget install --id Gitleaks.Gitleaks -e
```

o descargar `gitleaks_<versión>_windows_x64.zip` desde la página de
*Releases* del repositorio de gitleaks y descomprimir `gitleaks.exe`.

## Comandos

Desde la raíz del repositorio:

```powershell
# Todo el historial de Git (todas las ramas alcanzables)
gitleaks git --config .gitleaks.toml --redact -v

# Solo el árbol actual (incluye archivos no versionados)
gitleaks dir . --config .gitleaks.toml --redact -v
```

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

## La excepción y por qué

La regla `gcp-api-key` de gitleaks detecta la clave de API de Firebase en
`lib/firebase_options.dart`. **No es un secreto**:

- identifica el proyecto ante los servicios de Google y viaja dentro de
  cualquier APK; esconderla no protege nada;
- los datos los protege la autenticación y las reglas de Firestore
  (`firestore.rules`, probadas en el Reto 1);
- la mitigación correcta es **restringir la clave** en Google Cloud Console →
  *APIs y servicios* → *Credenciales*: limitarla a la app Android
  (`pe.edu.unsaac.wallet_unsaac` y la huella SHA-1 del certificado) y a las
  APIs de Firebase que usa la app.

Por eso `.gitleaks.toml` exceptúa solo ese archivo. Cualquier coincidencia en
otro archivo sí se reporta.

## Resultado

| Ejecución | Fecha | Resultado |
|---|---|---|
| `gitleaks git` (historial) | _Anotar_ | _Anotar, por ejemplo: «no leaks found»_ |
| `gitleaks dir .` (árbol) | _Anotar_ | _Anotar_ |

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
