# Pruebas Offline-First y Migraciones — LactoRuta Tarija V8.3

Registro reproducible de escenarios de desconexión, conflictos, migraciones e idempotencia.

## 1. Matriz de escenarios Offline-First

| # | Escenario | Comportamiento verificado | Evidencia / Test | Estado |
|---|---|---|---|---|
| 1 | App sin internet | Guarda de inmediato en SQLite; mensaje `"Guardado en el teléfono · Sin conexión, se enviará cuando vuelva la conexión."` | `recuperacion_v62_test.dart`, `sincronizacion_stream_test.dart` | **OK (lab)** |
| 2 | Servidor apagado / API caída | Captura `ClientException`/`TimeoutException`, conserva cola y activa backoff (`30→60→120→240→300 s`) | `v82_estabilizacion_test.dart` | **OK (lab)** |
| 3 | Wi-Fi sin acceso a API | No deduce recepción por haber red; solo cambia a `"Recibido por el centro"` tras HTTP `200` y ACK | `estado_badge.dart`, `jornada_sync.dart` | **OK (lab)** |
| 4 | Cierre durante un envío | Registro y estado pendiente persisten juntos en SQLite | `recuperacion_v62_test.dart` | **OK (lab)** |
| 5 | Reinicio de la base / app | Al reabrir SQLite se conservan declaraciones, fotos y `revisiones_jornada` | `recuperacion_v62_test.dart`, `ciclo_lechero_test.dart` | **OK (lab)** |
| 6 | Recuperación de conexión | Reintento automático restaura envíos y reinicia `_fallosConsecutivos = 0` | `v82_estabilizacion_test.dart`, `recuperacion_v62_test.dart` | **OK (lab)** |
| 7 | Servidor guarda pero pierde respuesta | Reenvío con mismo UUID no duplica registros; pasa a `"Recibido por el centro"` | `v83_cierre_test.dart` | **OK (lab)** |
| 8 | Reenvío repetido | Revisión e ID global impiden duplicación de recepciones/liquidaciones/pagos | `jornada_api_test.dart`, `v83_cierre_test.dart` | **OK (lab)** |
| 9 | Conflicto entre 2 dispositivos (`409`) | Archiva ambas versiones en `decisiones_entrega`; mensaje `"Hay una diferencia que revisar"` | `jornada_api_test.dart`, `v83_cierre_test.dart` | **OK (lab)** |
| 10 | Conexión intermitente | Reintento progresivo sin bloquear UI ni requerir botones técnicos (`Pull/Push`) | `v82_estabilizacion_test.dart` | **OK (lab)** |

## 2. Límites reales de Android en segundo plano

- `JornadaSync` ejecuta un `Timer` mientras la aplicación está abierta y reintenta al volver de suspensión (`resumed`) o recuperar red.
- **No se promete ejecución inmediata si Android detiene el proceso** (Doze / optimización de batería). Para sincronización diferida garantizada con app cerrada se requeriría integrar `WorkManager` en una evolución futura.

## 3. Migraciones SQLite verificadas (copias temporales)

Nunca se abren bases originales del usuario con código nuevo.

| Salto / archivo respaldado | Pruebas ejecutadas | Verificación |
|---|---|---|
| `v2 → v5` (fixture) | `v83_cierre_test.dart` + `app_database_migration_test.dart` | `user_version = 5`, `integrity_check = ok`, `foreign_key_check = []` |
| `v3 → v5` (`backups/lacto62-a81o_pbx/antes.sqlite`) | `tool/migracion_copia_test.dart` | Conteos preservados, `user_version = 5`, integridad `ok` |
| `v4 → v5` (fixture) | `v83_cierre_test.dart` | `user_version = 5`, `integrity_check = ok`, IDs intactos |
| `v5 → v5` (`antes.sqlite`, `copia.sqlite`, `corte20.sqlite`) | `tool/migracion_copia_test.dart` | Apertura repetida idempotente, integridad `ok` |
| Fallo transaccional simulado | `v83_cierre_test.dart` | `ROLLBACK` conserva `user_version = 3` y registros sin recrear BD |

## 4. Prueba pendiente de actualización Release Android

Con firma legítima y dos dispositivos Android físicos:
1. Instalar `app-release.apk` (`1.0.0+1`), registrar ordeño `18 L` + `11 L → 12 L` en modo avión, guardar foto/audio.
2. Compilar una segunda Release compatible (`1.0.1+2`) con **el mismo `applicationId` y el mismo keystore**.
3. Ejecutar `adb install -r app-release.apk` (sin desinstalar) y confirmar conservación íntegra de datos y archivos.
