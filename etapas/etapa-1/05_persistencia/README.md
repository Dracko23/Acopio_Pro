# 05. Estrategia de Persistencia Local SQLite / Drift (Trazabilidad 1:1)

**Responsable de especificación detallada (Paquete 4):** **Bismark Delgado (`delgadooropezabismark-bot`)** — archivo exclusivo a crear en su rama `feat/bismark-delgado-etapa-1`: `etapas/etapa-1/05_persistencia/01_estrategia_sqlite_y_sync.md`.

---

## 1. Implementación Real de Referencia (`mobile_app/lib/data/local/`)

- **Archivo de base de datos:** `lactoruta_tarija.sqlite` creado con `NativeDatabase.createInBackground` en el directorio privado `getApplicationSupportDirectory()` (`mobile_app/lib/data/local/app_database.dart`).
- **Integridad referencial activa:** `PRAGMA foreign_keys = ON;` ejecutado en `MigrationStrategy.beforeOpen`, junto con carga inicial idempotente en `DatabaseSeeder.seedIfNeeded` (`mobile_app/lib/data/local/database_seeder.dart`) etiquetada con `[DEMO]`.
- **6 índices SQLite creados en `onCreate`:** `idx_entregas_lote`, `idx_entregas_sync`, `idx_entregas_estado_op`, `idx_entregas_jornada`, `idx_productores_codigo` e `idx_controles_entrega`.
- **Separación estricta de estados:**
  - `estado_operativo` (`EstadoOperativoEntrega`: `REGISTRADA`, `PENDIENTE_REVISION`, `ACEPTADA`, `OBSERVADA`, `RECHAZADA`) en `mobile_app/lib/domain/models/estado_operativo.dart`.
  - `estado_sync` (`EstadoSincronizacion`: valor `'PENDIENTE'` por defecto en las 8 tablas operativas; `SINCRONIZADO` y `CONFLICTO` reservados para Etapa 3+) en `mobile_app/lib/domain/models/estado_sincronizacion.dart`.
- **Verificación de persistencia tras reinicio:** comprobada en `mobile_app/test/crud_local_test.dart` cerrando la instancia `db1.close()` sobre archivo físico y reabriendo una nueva conexión `db2` sobre el mismo archivo `.sqlite`.

Ver diagrama físico: [04_esquema_fisico_sqlite.png](../03_modelado/diagramas/04_esquema_fisico_sqlite.png).
