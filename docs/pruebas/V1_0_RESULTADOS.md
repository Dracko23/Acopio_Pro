# Resultados de Pruebas — LactoRuta Tarija V1.0 (`v1.0.0-rc.1`)

**Fecha de ejecución:** 21 de diciembre de 2026  
**Entorno:** Ubuntu 26.04.1 LTS (`7,1 GiB` RAM, Gradle `max=2` workers / `Xmx1400m`), Flutter `3.50.1`, Dart `3.14.0`, DevTools `2.61.0`, Android SDK `36.0.0`, Java `21`, .NET `9`, PostgreSQL `18` aislado (socket Unix).  
**Rama:** `local/v9-lactoruta` (base `origin/develop` `f29a60f`, `origin/main` intacto en `4d226a6`).

## Resumen de resultados reales medidos

- **`flutter doctor -v`:** Sin errores bloqueantes. Dos avisos menores: (1) doble binario `adb` (`Android/Sdk/platform-tools/adb` y `/usr/lib/android-sdk/platform-tools/adb`), (2) `eglinfo` ausente en Linux. `0` dispositivos Android conectados.
- **`flutter analyze`:** `No issues found! (ran in 4.2s)`.
- **`flutter test --coverage --timeout 30s -r compact`:** **`105 / 105 All tests passed!`**
- **Cobertura LCOV:** **`12 347 / 23 607 líneas (52,3 %)`**.
- **Integración escritorio Linux (`integration_test/jornada_test.dart -d linux`):** **`+1: All tests passed!`**.
- **Migraciones SQLite sobre copias temporales (`tool/migracion_copia_test.dart`):** **`3 / 3 aprobadas`** (`lacto62-a81o_pbx/antes.sqlite`, `lacto8-pzmlSs/original/antes.sqlite`, `actividad09-AILWTX/original/copia.sqlite`). Nunca se abrieron bases originales.
- **Backend .NET Release (`dotnet build -c Release`):** **`Build succeeded. 0 Warning(s), 0 Error(s)`** (`2,30 s`).
- **Laboratorio aislado PostgreSQL 18 + API Release (`tool/api_lab.py`):** **`+1: All tests passed!`** (`Hosting environment: Production`, Swagger/CORS abierto/LegacyLab desactivados, 4 SQLite, fotos, `401/403/409`, conflictos y reintentos). Directorio `/tmp/lacto62-v10-lab` eliminado al finalizar.
- **PG_BACKUP_RESUMEN:** PG 18 aislado + API Release (`+1`), `pg_dump -Fc` verificado (`239 988 bytes` sobre base `postgres`); `pg_restore` sobre servidor externo documentado y pendiente de ensayo en despliegue.
- **APK_DEBUG_RESUMEN:** `app-debug.apk` (`251 809 001 bytes` / `251,809 MB`) · SHA-256 `3a7e661ded2723d1f75e4f3332a270771b1adb2f6f8aad83e16fa94c20dd84f6` · cert SHA-256 `547a511d9de01f88cc13f3c377b3ccbb54bcef87efb3f7cbd5f3e1439cfc1375` · Firma v2 verificada · `bo.upds.agroacopio.agroacopio_tarija · LactoRuta Tarija · 1.0.0+1 · ic_lactoruta`.
- **Firma Release (`distribucion09.py --censurado`):** `Falta android/key.properties. La plantilla no acredita una firma.` (sin simulación Debug).
- **Dispositivos físicos (`adb devices -l`):** `0` conectados.

## Incidencias detectadas y corregidas en esta corrida

1. **Pantallas V9 sin ruta de navegación:** `LactoIAScreen`, `CentroAvisos`, `PanelV9` y `SimuladorCampo` existían y pasaban pruebas unitarias/captura, pero no estaban cableadas en `MainShellScreen`. Se conectaron en `MainShellScreen` con denegación por defecto (`_ambitoAutorizado`) y confirmación humana obligatoria en `LactoIA`.
2. **Error de compilación inicial en el cableado (`task-3425`):** `gan.registrosOrdeno` → `gan.ordenos` y `_sync.pendientes` → `!_connected || _sync.estado.toLowerCase().contains('enviar')`. Re-verificado con `flutter analyze` (`0 issues`) y `105/105` pruebas.
3. **Aserción de nombre en `api_lab.py` (`task-3438`):** el script exige prefijo `lacto62-` en el directorio temporal de laboratorio. Re-ejecutado con `/tmp/lacto62-v10-lab` (`+1` aprobado).

## Pendientes honestos (requieren intervención humana o hardware)

- Keystore Release privado (`>= 25 años`) y `mobile_app/android/key.properties` para compilar `app-release.apk` con R8 + `apksigner` + `mapping.txt` privado.
- Dos teléfonos Android físicos en modo avión (CRUD, persistencia, Active Recall, LactoIA STT/TTS, cámara, GPS, permisos denegados, reconexión).
- Flutter DevTools (`Profile`) sobre dispositivo físico compatible.
- Despliegue público HTTPS, ensayo de `pg_restore` en servidor destino y piloto de campo de 7 días.
