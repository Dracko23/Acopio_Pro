# Guía completa de instalación en Windows 10 y Windows 11

Paso a paso para clonar, ejecutar y probar **LactoRuta Tarija** sin depender del keystore privado ni de Linux.

> **Importante:** Para usar las funciones locales (finca, ganado, ordeño, entregas, calidad, liquidaciones, quesería, Active Recall y mapas locales) **no necesitas instalar PostgreSQL ni .NET**.

## 1. Herramientas recomendadas (enlaces oficiales)

| Herramienta | Propósito | Enlace oficial |
|---|---|---|
| Git para Windows | Clonar y actualizar el repositorio | https://git-scm.com/download/win |
| Visual Studio Code | Editor recomendado | https://code.visualstudio.com/ |
| Flutter SDK (estable, Dart `>=3.5.0`) | Ejecutar y compilar la app | https://docs.flutter.dev/get-started/install/windows |
| Android Studio + Android SDK + `cmdline-tools` | Emulador, compilación APK y `adb` | https://developer.android.com/studio |
| JDK 17 (incluido con Android Studio) | Compilación Gradle y `keytool` | https://adoptium.net/ |
| Extensiones VS Code | `Flutter`, `Dart`, `GitLens` (opcional) | Marketplace VS Code |
| .NET 9 SDK *(opcional)* | Solo para ejecutar la API central | https://dotnet.microsoft.com/download/dotnet/9.0 |
| PostgreSQL 16/18 + pgAdmin *(opcional)* | Solo para base central | https://www.postgresql.org/download/windows/ |

## 2. Verificar tu entorno

Abre **PowerShell** dentro de la carpeta clonada y ejecuta:

```powershell
.\scripts\windows\verificar_entorno.ps1
```

## 3. Clonar y ejecutar la aplicación desde GitHub

```powershell
git clone --branch develop https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
cd mobile_app
flutter pub get
flutter doctor -v
flutter devices
flutter run
```

También puedes usar el asistente:

```powershell
.\scripts\windows\iniciar_app.ps1
```

- **Compilar APK Debug (no requiere keystore privado):**
  ```powershell
  cd mobile_app
  flutter build apk --debug
  ```
  El archivo queda en `mobile_app\build\app\outputs\flutter-apk\app-debug.apk`.

## 4. Actualizar tu copia sin perder cambios locales

```powershell
cd Acopio_Pro
git status
git stash push -m "respaldo-local"
git pull origin develop
git stash pop
```

## 5. Pruebas rápidas en Windows

```powershell
cd mobile_app
flutter analyze
flutter test --timeout 30s -r compact
```

Para problemas frecuentes (`PATH`, licencias Android, Gradle o puertos), consulta [SOLUCION_PROBLEMAS.md](SOLUCION_PROBLEMAS.md).
