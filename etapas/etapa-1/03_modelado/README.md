# 03. Modelado de Datos, Multiplicidades, Clases POCO y Diagramas (Trazabilidad 1:1)

**Responsable de ampliación documental (Paquete 4):** **Bismark Delgado (`delgadooropezabismark-bot`)** — archivo exclusivo a crear en su rama `feat/bismark-delgado-etapa-1`: `etapas/etapa-1/03_modelado/01_modelo_dominio_y_clases_poco.md`.

---

## 1. Continuidad con Actividad 3 y Ampliaciones Justificadas

- **7 entidades oficiales conservadas íntegramente desde Actividad 3:** `CentroAcopio`, `RutaAcopio`, `Recolector`, `Productor`, `EntregaLeche`, `ControlCalidad` y `DetalleRecepcionPlanta`.
- **Ampliación justificada en Etapa 1 (`Jornada`):** agrupa las entregas diarias por fecha, turno, ruta, centro de acopio y recolector, formalizando la relación N:M entre `Jornada` y `Productor` a través de `EntregaLeche`.
- **Soporte de Active Recall exigido por Actividad 5:** `TarjetasVerificacionCalidad` e `HistorialVerificacionCalidad`.

---

## 2. Relaciones UML Obligatorias (Actividad 3 + Actividad 5)

1. **Agregación (`◇` — ciclo de vida independiente, `ON DELETE RESTRICT`):**
   - `RutaAcopio (1) ◇── (0..*) Productor`: un productor está asignado a una ruta de recolección, pero su padrón histórico no debe eliminarse en cascada si una ruta se reorganiza (`FK productores.ruta_acopio_id -> rutas_acopio.id ON DELETE RESTRICT`).
   - `CentroAcopio (1) ◇── (1..*) RutaAcopio`: las rutas operan para un centro receptor con restricción de integridad (`ON DELETE RESTRICT`).
2. **Composición (`◆` — dependencia existencial estricta, `ON DELETE CASCADE`):**
   - `EntregaLeche (1) ◆── (0..*) ControlCalidad`: un control sanitario no tiene existencia autónoma fuera de la entrega evaluada; al eliminar una entrega se eliminan automáticamente sus controles asociados (`FK controles_calidad.entrega_leche_id -> entregas_leche.id ON DELETE CASCADE`).
   - `TarjetasVerificacionCalidad (1) ◆── (0..*) HistorialVerificacionCalidad`: la bitácora de autoevaluaciones depende existencialmente de su tarjeta (`FK historial_verificacion_calidad.tarjeta_id -> tarjetas_verificacion_calidad.id ON DELETE CASCADE`).
3. **Clases de Asociación para Relaciones Muchos a Muchos (`N:M`):**
   - **`DetalleRecepcionPlanta` (conservada de Actividad 3):** resuelve la relación `N:M` entre `EntregaLeche (1) ── (0..*) DetalleRecepcionPlanta (0..*) ── (1) CentroAcopio`, registrando `litros_confirmados`, `temperatura_recepcion_c`, `numero_tanque_destino` y `estado_recepcion`.
   - **`EntregaLeche` (núcleo operativo CRUD):** actúa como clase asociativa `N:M` entre `Jornada (1) ── (0..*) EntregaLeche (0..*) ── (1) Productor`, permitiendo que en una jornada participen múltiples productores y un productor registre entregas en distintas jornadas, con trazabilidad por `codigo_lote_trazabilidad` (`LR-TJ-AAAAMMDD-NNN`).

---

## 3. Matriz 1:1: Tablas SQLite (`app_database.dart`) ↔ Clases POCO Dart

Archivos reales verificados en `feat/carlos-aramayo-etapa-1`:
- Esquema físico Drift/SQLite: `mobile_app/lib/data/local/app_database.dart` (`lactoruta_tarija.sqlite`, `schemaVersion = 1`, `PRAGMA foreign_keys = ON`).
- Clases POCO y modelos de dominio: `mobile_app/lib/domain/models/entidades_poco.dart`, `tarjeta_recall_model.dart`, `entrega_con_calidad.dart`, `estado_operativo.dart` y `estado_sincronizacion.dart`.

| # | Tabla SQLite (`tableName`) | Clase Drift / POCO Dart | PK / UNIQUE / Índices | Claves Foráneas y Regla | Multiplicidad | `estado_sync` por defecto |
|---|---|---|---|---|---|---|
| 1 | `centros_acopio` | `CentrosAcopio` / `CentroAcopioPoco` | `PK id (UUID)` | — | `1 : 1..*` hacia `rutas_acopio` | `'PENDIENTE'` |
| 2 | `rutas_acopio` | `RutasAcopio` / `RutaAcopioPoco` | `PK id (UUID)` | `FK centro_acopio_id -> centros_acopio(id) RESTRICT` | `N : 1` con Centro; `1 : 0..*` con Productor/Jornada | `'PENDIENTE'` |
| 3 | `recolectores` | `Recolectores` / `RecolectorPoco` | `PK id (UUID)`, `UQ documento_identidad` | — | `1 : 0..*` hacia `jornadas` y `entregas_leche` | `'PENDIENTE'` |
| 4 | `jornadas` *(Etapa 1)* | `Jornadas` / `JornadaPoco` | `PK id (UUID)` | `FK ruta_acopio_id`, `centro_acopio_id`, `recolector_id` (`RESTRICT`) | `1 : 0..*` hacia `entregas_leche` | `'PENDIENTE'` |
| 5 | `productores` | `Productores` / `ProductorPoco` | `PK id (UUID)`, `UQ codigo_productor`, `idx_productores_codigo` | `FK ruta_acopio_id -> rutas_acopio(id) RESTRICT` | `N : 1` (Agregación) con Ruta; `1 : 0..*` con Entrega | `'PENDIENTE'` |
| 6 | `entregas_leche` *(CRUD)* | `EntregasLeche` / `EntregaLechePoco` | `PK id (UUID)`, `UQ codigo_lote_trazabilidad`, `idx_entregas_lote`, `idx_entregas_sync`, `idx_entregas_estado_op`, `idx_entregas_jornada` | `FK jornada_id`, `productor_id`, `recolector_id` (`RESTRICT`) | Clase asociativa `N:M` (`Jornada <-> Productor`) | `'PENDIENTE'` *(separado de `estado_operativo`)* |
| 7 | `controles_calidad` | `ControlesCalidad` / `ControlCalidadPoco` | `PK id (UUID)`, `idx_controles_entrega` | `FK entrega_leche_id -> entregas_leche(id) ON DELETE CASCADE` | Composición `1 ◆── 0..*` desde `entregas_leche` | `'PENDIENTE'` |
| 8 | `detalles_recepcion_planta` | `DetallesRecepcionPlanta` / `DetalleRecepcionPlantaPoco` | `PK id (UUID)` | `FK entrega_leche_id (CASCADE)`, `FK centro_acopio_id (RESTRICT)` | Clase asociativa `N:M` (`EntregaLeche <-> CentroAcopio`) | `'PENDIENTE'` |
| 9 | `tarjetas_verificacion_calidad` | `TarjetasVerificacionCalidad` / `TarjetaRecallModel` | `PK id (UUID)` | — | `1 ◆── 0..*` hacia `historial_verificacion_calidad` | Persistente local |
| 10 | `historial_verificacion_calidad` | `HistorialVerificacionCalidad` / `HistorialVerificacionModel` | `PK id (UUID)` | `FK tarjeta_id -> tarjetas_verificacion_calidad(id) ON DELETE CASCADE` | Composición `0..* : 1` con Tarjeta | Persistente local |

---

## 4. Diagramas Verificados Disponibles (`diagramas/`)

| Archivo | Contenido |
|---|---|
| [01_modelo_conceptual_er.png](./diagramas/01_modelo_conceptual_er.png) | Modelo conceptual entidad-relación completo |
| [02_diagrama_clases_uml.png](./diagramas/02_diagrama_clases_uml.png) | Diagrama de clases UML 1:1 con POCOs Dart |
| [03_modelo_logico_relacional.png](./diagramas/03_modelo_logico_relacional.png) | Modelo lógico relacional 3FN con `RESTRICT` / `CASCADE` |
| [04_esquema_fisico_sqlite.png](./diagramas/04_esquema_fisico_sqlite.png) | Esquema físico SQLite (`lactoruta_tarija.sqlite`, 10 tablas, 6 índices) |
| [05_arquitectura_udf_offline.png](./diagramas/05_arquitectura_udf_offline.png) | Arquitectura UI Declarativa + UDF + Offline-First vs. Etapas 2–5 |
| [Diagramas_LactoRuta_Tarija.drawio](./diagramas/Diagramas_LactoRuta_Tarija.drawio) | Fuente editable de los 5 diagramas |
