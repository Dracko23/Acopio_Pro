# Guía del Backend ASP.NET Core 9 + PostgreSQL en Windows

Solo necesaria para pruebas de sincronización multi-dispositivo (`/api/v62/*`). Las funciones locales de la app no dependen de este backend.

## 1. Crear base de datos en PostgreSQL
Desde **pgAdmin 4** o `psql`, crea una base separada llamada `lactoruta_sync` y un usuario con permisos sobre esa base (no publiques contraseñas en archivos del repositorio).

Al iniciar `LactoRuta.SyncApi`, `Program.cs` verifica/crea el esquema base (`entregas_leche_sync`, `productores_sync`) y los endpoints `/api/v62/*` crean `jornadas_v62` y `fotos_v62` automáticamente de forma idempotente.

## 2. Configurar variables de entorno (PowerShell)

Reemplaza los valores de ejemplo por tus credenciales y tokens aleatorios locales (mínimo 32 caracteres). El campo `Sha256` contiene el hash SHA-256 hexadecimal de la clave del usuario:

```powershell
$env:DatabaseProvider = "PostgreSql"
$env:ConnectionStrings__PostgreSql = "Host=localhost;Port=5432;Database=lactoruta_sync;Username=TU_USUARIO;Password=TU_CLAVE"
$env:ASPNETCORE_URLS = "http://0.0.0.0:5050"

# Ejemplo para generar hash SHA-256 en PowerShell (sin guardar la clave en archivos):
$token = "TU_CLAVE_ALEATORIA_MINIMO_32_CARACTERES"
$sha = ([System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash([System.Text.Encoding]::UTF8.GetBytes($token)))).Replace("-","").ToLower()

$env:Accounts__0__User = "productor1"
$env:Accounts__0__Org = "asoc_sur"
$env:Accounts__0__Farm = "finca_01"
$env:Accounts__0__Role = "productor"
$env:Accounts__0__Sha256 = $sha
```

## 3. Ejecutar la API

```powershell
.\scripts\windows\iniciar_backend.ps1
```

O manualmente:
```powershell
cd backend_net\LactoRuta.SyncApi
dotnet run --no-launch-profile
```

## 4. Conectividad desde emulador y teléfono físico

| Cliente | URL de acceso en modo **Debug** |
|---|---|
| Mismo equipo Linux/Windows | `http://127.0.0.1:5050` |
| Emulador Android | `http://10.0.2.2:5050` |
| Teléfono físico en la misma red Wi-Fi | `http://<IP_LOCAL_DE_TU_PC>:5050` (solo compilación **Debug**; en **Release** se exige **HTTPS**) |

Obtén tu IP local en Windows con `ipconfig` (adaptador Wi-Fi → *Dirección IPv4*).

## 5. Firewall de Windows y Swagger
- Permite el puerto TCP `5050` solo en red **Privada** desde *Firewall de Windows Defender → Reglas de entrada*.
- Swagger UI está habilitado únicamente cuando `ASPNETCORE_ENVIRONMENT=Development` en `/swagger`.
- El controlador legado sin autenticación solo se activa en `Development` con `LegacyLab=true`.

## 6. Comprobar respuesta
```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:5050/api/v62/sesion" -Headers @{ Authorization = "Bearer $token" }
```
