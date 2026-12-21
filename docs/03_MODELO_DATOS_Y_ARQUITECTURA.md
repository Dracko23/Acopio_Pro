# 03. Modelo de Datos y Arquitectura — LactoRuta Tarija (V6.1)

**Proyecto:** LactoRuta Tarija (V1) · **Grupo:** `PPG — Power One`  
**Código fuente verificado:** `mobile_app/lib/data/local/app_database.dart` y `mobile_app/lib/domain/models/`

## Estado vigente de la jornada del productor

La base Drift está en schema v4. V6.1 añade `entregas_declaradas` para separar lo declarado por el productor de `entregas_leche` (recepción del centro) y `liquidaciones_entregas` (obligación comercial confirmada). Su precio es opcional y no genera deuda. El vínculo opcional a un ordeño se valida en una transacción del repositorio, pero aún no es FK SQL ni está en el contrato remoto. El diagrama vigente de esta ruta está en [06_vertical_productor_v6.md](./diagramas/06_vertical_productor_v6.md).

---

## 1. Continuidad con Actividad 3 y Entidades POCO Dart

El esquema Drift conserva las entidades de acopio (`CentroAcopio`, `RutaAcopio`, `Recolector`, `Productor`, `EntregaLeche`, `ControlCalidad`, `DetalleRecepcionPlanta`), incorpora `Jornada` para la operación diaria, `TarjetasVerificacionCalidad` e `HistorialVerificacionCalidad` para Active Recall, y `EntregasDeclaradas` para declaraciones del productor. El resto de tablas auxiliares se crea mediante SQL en `beforeOpen`.

### Matriz de tablas Drift ↔ modelos

| # | Tabla SQLite (`app_database.dart`) | Clase POCO / Modelo Dart | PK / UNIQUE / Índices | Claves Foráneas y Regla Referencial | Relación UML y Multiplicidad |
|---|---|---|---|---|---|
| 1 | `centros_acopio` | `CentroAcopioPoco` | `PK id (UUID v4)` | — | Agregación `1 ◇── 1..*` hacia `rutas_acopio` |
| 2 | `rutas_acopio` | `RutaAcopioPoco` | `PK id (UUID v4)` | `FK centro_acopio_id -> centros_acopio(id) RESTRICT` | `N : 1` con Centro; Agregación `1 ◇── 0..*` con Productor |
| 3 | `recolectores` | `RecolectorPoco` | `PK id (UUID v4)`, `UQ documento_identidad` | — | Asociación `1 ── 0..*` hacia `jornadas` y `entregas_leche` |
| 4 | `jornadas` *(Ampliación V1)* | `JornadaPoco` | `PK id (UUID v4)` | `FK ruta_acopio_id`, `centro_acopio_id`, `recolector_id` (`RESTRICT`) | `1 ── 0..*` hacia `entregas_leche` |
| 5 | `productores` | `ProductorPoco` | `PK id (UUID v4)`, `UQ codigo_productor`, `idx_productores_codigo` | `FK ruta_acopio_id -> rutas_acopio(id) RESTRICT` | Agregación `0..* ──◇ 1` desde `rutas_acopio` |
| 6 | `entregas_leche` *(Núcleo CRUD)* | `EntregaLechePoco` | `PK id (UUID v4)`, `UQ codigo_lote_trazabilidad`, `idx_entregas_lote`, `idx_entregas_sync`, `idx_entregas_estado_op`, `idx_entregas_jornada` | `FK jornada_id`, `productor_id`, `recolector_id` (`RESTRICT`) | **Clase de asociación `N:M`** (`Jornada <-> Productor`) |
| 7 | `controles_calidad` | `ControlCalidadPoco` | `PK id (UUID v4)`, `idx_controles_entrega` | `FK entrega_leche_id -> entregas_leche(id) ON DELETE CASCADE` | **Composición `1 ◆── 0..*`** desde `entregas_leche` |
| 8 | `detalles_recepcion_planta` | `DetalleRecepcionPlantaPoco` | `PK id (UUID v4)` | `FK entrega_leche_id (CASCADE)`, `FK centro_acopio_id (RESTRICT)` | **Clase de asociación `N:M`** (`EntregaLeche <-> CentroAcopio`) |
| 9 | `tarjetas_verificacion_calidad` | `TarjetaRecallModel` | `PK id (UUID v4)` | — | **Composición `1 ◆── 0..*`** hacia historial |
| 10 | `historial_verificacion_calidad` | `HistorialVerificacionModel` | `PK id (UUID v4)` | `FK tarjeta_id -> tarjetas_verificacion_calidad(id) ON DELETE CASCADE` | Composición `0..* ──◆ 1` con Tarjeta |
| 11 | `entregas_declaradas` *(V6.1)* | `DeclaracionEntregaModel` | `PK id`; índices por productor/fecha y ordeño | `FK productor_id -> productores(id) RESTRICT`; `origen_ordeno_id` nullable sin FK | Una finca declara muchas entregas; el ordeño asociado es opcional y se valida en el repositorio |

> **Separación de registros:** `entregas_declaradas` no es una recepción de centro, y un precio anotado no es una liquidación. `estado_operativo` de `entregas_leche` representa el estado de recepción; `sync_status` y `is_deleted` son metadatos locales. La declaración aún no está integrada al contrato remoto.

---

## 2. Clean Architecture, Ciclo UDF, Concurrencia Real y Contratos de Actividad 7

### Separación por Capas (`presentation -> domain <- data`)
1. **`domain/` (Núcleo puro de negocio):** Contiene entidades POCO, contratos abstractos (`AcopioRepository`, `RecallRepository`, `ImportacionRepository`, `SincronizacionRepository`, `AsistenteCalidadLocalService`) y casos de uso (`ObtenerEntregasUseCase` con `Future.wait`, `RegistrarEntregaUseCase`, `ImportarPlanillaRutaUseCase` con `Isolate.run()`, `SincronizarPendientesUseCase`, `EvaluarRecuerdoUseCase`), con **0 dependencias de Flutter UI, Drift/SQLite o HTTP**.
2. **`data/` (Infraestructura local y contratos remotos):** Aloja `AppDatabase` (schema Drift v4), las tablas auxiliares SQLite, `AcopioRepositoryImpl`, `GestionGanaderaRepositoryImpl` y los servicios existentes de importación, clima, RSS y sincronización. La declaración nueva se persiste localmente; su DTO/API remoto está pendiente.
3. **`presentation/` (UI declarativa + BLoC UDF):** cuatro destinos estables (`Hoy`, `Actividad`, `Mi negocio`, `Explorar`) y acceso `Registrar`. El flujo de declaración utiliza `GestionGanaderaBloc`; la recepción del centro conserva el `AcopioBloc` y su formulario separado.

### Flujo Active Recall (*Verificación Operativa de Calidad*)
1. `ActiveRecallBloc` carga desde SQLite las 8 situaciones sanitarias (`CargarTarjetasRecallEvent`) en fase `RecallFase.oculta`.
2. El botón **Revelar criterio de referencia** permanece bloqueado mientras el operario no escriba su respuesta (`ActualizarRespuestaUsuarioEvent` → `LactoValidators.puedeRevelarRecall`).
3. Al despachar `RevelarRespuestaRecallEvent`, la UI pasa a `RecallFase.revelada` mostrando la respuesta escrita frente al criterio de referencia configurable.
4. Al seleccionar `Olvidado`, `Bien` o `Fácil` (`AutoevaluarTarjetaEvent`), `EvaluarRecuerdoUseCase` calcula el nuevo nivel de dominio y `RecallRepositoryImpl` actualiza `nivel_dominio`, `veces_repasada`, `veces_olvidada` y guarda el intento en `historial_verificacion_calidad` dentro de una transacción SQLite.

---

## 3. Diagramas Oficiales del Sistema (`docs/diagramas/`)

| # | Diagrama | Archivo |
|---|---|---|
| 1 | Modelo Conceptual Entidad-Relación | [01_modelo_conceptual_er.png](./diagramas/01_modelo_conceptual_er.png) |
| 2 | Diagrama de Clases UML (POCO Dart) | [02_diagrama_clases_uml.png](./diagramas/02_diagrama_clases_uml.png) |
| 3 | Modelo Lógico Relacional (3FN) | [03_modelo_logico_relacional.png](./diagramas/03_modelo_logico_relacional.png) |
| 4 | Esquema Físico SQLite / Drift | [04_esquema_fisico_sqlite.png](./diagramas/04_esquema_fisico_sqlite.png) |
| 5 | Arquitectura UI Declarativa + UDF + Offline-First | [05_arquitectura_udf_offline.png](./diagramas/05_arquitectura_udf_offline.png) |
| 6 | Vertical local del productor V6.1 (Mermaid editable) | [06_vertical_productor_v6.md](./diagramas/06_vertical_productor_v6.md) |
| — | Fuente editable `.drawio` (5 pestañas) | [Diagramas_LactoRuta_Tarija.drawio](./diagramas/Diagramas_LactoRuta_Tarija.drawio) |

Los diagramas PNG y el `.drawio` son el material académico anterior; no se regeneraron como evidencia de V6.1. Para el flujo implementado actualmente, consulta el diagrama Mermaid número 6.
