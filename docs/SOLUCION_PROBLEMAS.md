# Solución de problemas frecuentes

| Síntoma | Causa habitual | Solución |
|---|---|---|
| `flutter` no se reconoce en PowerShell | `flutter\bin` falta en `PATH` | Agrega `<ruta>\flutter\bin` al `PATH` de usuario y abre una terminal nueva. |
| `Android licenses not accepted` | Faltan aceptar licencias SDK | Ejecuta `flutter doctor --android-licenses` y responde `y`. |
| `cmdline-tools component is missing` | SDK instalado sin herramientas CLI | En Android Studio → *SDK Manager → SDK Tools* marca **Android SDK Command-line Tools (latest)**. |
| `Firma Release no configurada` al ejecutar `build apk --release` | Falta `mobile_app/android/key.properties` | Es intencional: **Debug** (`flutter build apk --debug`) no requiere llave. Para Release usa `scripts/android/crear_keystore_interactivo.sh`. |
| Error `CLEARTEXT communication not permitted` en APK **Release** | `networkSecurityConfig` exige HTTPS fuera de `localhost`/`10.0.2.2` | Usa HTTPS con certificado válido en producción o instala la compilación **Debug** para laboratorio HTTP local. |
| Teléfono no aparece en `adb devices` | Depuración USB apagada o cable solo de carga | Activa *Opciones de desarrollador → Depuración USB*, cambia a modo transferencia de archivos y acepta la huella RSA en pantalla. |
| `Multiple adb binaries found` en `flutter doctor` | Coexisten `Android/Sdk/platform-tools/adb` y `/usr/lib/android-sdk/platform-tools/adb` | Prioriza `$ANDROID_HOME/platform-tools` al inicio de `PATH` antes de usar `adb` o `scrcpy`. |
| `Connection refused` al conectar desde Android a la API en PC | URL `localhost` o firewall bloqueando `5050` | Usa `10.0.2.2` (emulador) o la IP LAN `192.168.x.x` (Debug en Wi-Fi) y abre TCP `5050` en red Privada. |
| `Esta finca ya está vinculada a otra cuenta` | Protección de `vinculo_jornada` | No mezcles dos cuentas en la misma finca local; usa un dispositivo/base separada por cuenta. |
| Clima muestra lectura vencida | Caché offline >= 6 horas | Normal sin señal; se actualizará al recuperar internet. |
| `mobile_app/12.2.3` aparece sin rastrear | Salida accidental local de `npm notice` | No lo incluyas en commits ni en el ZIP de entrega. |
