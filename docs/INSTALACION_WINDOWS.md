# Instalación y Ejecución en Windows 10 / 11 — LactoRuta Tarija V1.0

> **No necesitas instalar PostgreSQL ni .NET** para probar las funciones offline del producto (finca, ganado, ordeño, recepción, calidad, liquidación, cobros, quesería, Active Recall, LactoIA, mapas locales y clima en caché).

## Opción A — Instalación rápida para probar el producto (Android)

1. Obtén el archivo APK desde la carpeta de entrega externa (`03_APK_Distribucion/`):
   - **`app-release.apk`** cuando el equipo firme con su keystore privado *(preferida para demostración)*.
   - **`app-debug.apk`** únicamente para pruebas internas si aún no se emitió la firma Release.
2. Verifica su integridad en **PowerShell**:
   ```powershell
   Get-FileHash .\app-debug.apk -Algorithm SHA256
   ```
   Compara el resultado con `SHA256SUMS.txt`.
3. Transfiere el APK al teléfono Android (USB, cable o red local confiable).
4. Abre el archivo desde el administrador de archivos y autoriza **"Instalar apps desconocidas"** solo para esa aplicación.
5. Abre **LactoRuta Tarija**, configura una finca de prueba (ej. *Finca Laboratorio*, *San Lorenzo*), activa **modo avión** (Wi-Fi y datos apagados) y prueba un ordeño, una declaración y una tarjeta de **Active Recall**.
6. Consulta [GUIA_RAPIDA_ANDROID.md](GUIA_RAPIDA_ANDROID.md) para pruebas completas en modo avión.

---

## Opción B — Instalación completa para desarrolladores (Windows)

### 1. Prerrequisitos oficiales
| Herramienta | Enlace oficial | Uso |
|---|---|---|
| Git for Windows | https://git-scm.com/download/win | Clonar y gestionar ramas |
| Flutter SDK (estable, Dart `>=3.5.0`) | https://docs.flutter.dev/get-started/install/windows | App móvil/escritorio |
| Android Studio + Android SDK + `cmdline-tools` | https://developer.android.com/studio | SDK Android, `adb`, JDK 17/21 |
| Visual Studio Code (`Flutter`, `Dart`) | https://code.visualstudio.com/ | Editor recomendado |
| .NET 9 SDK *(opcional)* | https://dotnet.microsoft.com/download/dotnet/9.0 | API `LactoRuta.SyncApi` |
| PostgreSQL 16/18 *(opcional)* | https://www.postgresql.org/download/windows/ | Base de datos central |

### 2. Clonar y preparar entorno en PowerShell
```powershell
git clone --branch develop https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
.\scripts\windows\verificar_entorno.ps1
```
*(Los scripts PowerShell incluidos en `scripts\windows\` no descargan instaladores externos ni modifican la configuración global del sistema.)*

### 3. Instalar dependencias y ejecutar la app
```powershell
cd mobile_app
flutter pub get
flutter doctor -v
flutter devices
flutter run
```
O ejecuta `.\scripts\windows\iniciar_app.ps1`.

### 4. Ejecutar pruebas y compilar APK Debug
```powershell
cd mobile_app
flutter analyze
flutter test --timeout 30s -r compact
flutter build apk --debug
```
APK generado en: `mobile_app\build\app\outputs\flutter-apk\app-debug.apk`.

### 5. Backend opcional (.NET + PostgreSQL)
Solo para sincronización multi-dispositivo (`/api/v62`). Sigue [GUIA_BACKEND_WINDOWS.md](GUIA_BACKEND_WINDOWS.md) y `.\scripts\windows\iniciar_backend.ps1`.

### 6. Problemas comunes
- **`flutter` o `adb` no reconocido:** agrega `C:\src\flutter\bin` y `%LOCALAPPDATA%\Android\Sdk\platform-tools` al `PATH` del usuario y reinicia PowerShell.
- **Múltiples binarios `adb`:** usa siempre el de `Android\Sdk\platform-tools` para evitar conflictos de detección.
- **Gradle pide mucha memoria:** define `$env:GRADLE_OPTS="-Dorg.gradle.workers.max=2 -Dorg.gradle.jvmargs=-Xmx1400m"` antes de compilar.
- **Error de firma Release:** es intencional cuando falta `mobile_app\android\key.properties`; usa `flutter build apk --debug` para pruebas o crea tu keystore privado fuera del repositorio.
- Más detalles: [SOLUCION_PROBLEMAS.md](SOLUCION_PROBLEMAS.md).
