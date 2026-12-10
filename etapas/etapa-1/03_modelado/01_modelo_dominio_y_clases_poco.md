# Modelo de Dominio, Relaciones UML y Clases POCO — LactoRuta Tarija

**Responsable (Paquete 4):** Bismark Delgado (`delgadooropezabismark-bot`)  
**Rama personal:** `feat/bismark-delgado-etapa-1`  
**Rama destino (Pull Request):** `develop`  
**Referencia base:** `etapas/etapa-1/03_modelado/README.md` y diagramas en `etapas/etapa-1/03_modelado/diagramas/` (rama `etapas`).

---

## 1. Propósito y Problemática que Aborda

Este documento formaliza el modelo conceptual, lógico-relacional y orientado a objetos (clases POCO en Dart) de **LactoRuta Tarija** (*«Control y trazabilidad de la leche desde el productor hasta el centro de acopio»*).

El diseño resuelve dos riesgos críticos detectados en campo rural:
1. **Pérdida de trazabilidad operativa:** asegura una cadena verificable desde el productor y su ruta de recolección hasta la jornada, la entrega individual (`codigo_lote_trazabilidad`), sus controles sanitarios de calidad y la recepción final en planta.
2. **Inconsistencia estructural al operar sin internet:** evita referencias circulares, eliminaciones accidentales en cascada sobre padrones históricos de productores o centros de acopio y mezcla de conceptos entre decisión sanitaria (`estadoOperativo`) y cola de envío diferido (`estadoSync`).

---

## 2. Tabla de Trazabilidad: Actividad 3 → Etapa 1 (Actividad 5)

Se conservan íntegramente las **7 entidades oficiales definidas en la Actividad 3**, añadiendo únicamente **1 entidad operativa justificada (`Jornada`)** y **2 entidades locales de soporte para Active Recall** exigidas por la Actividad 5. No se introducen entidades ajenas al alcance de la Etapa 1.

| # | Entidad | Origen | Justificación en Etapa 1 | Tabla SQLite (`app_database.dart`) | Clase POCO / Modelo Dart |
|---|---|---|---|---|---|
| 1 | `CentroAcopio` | Actividad 3 (oficial) | Planta o centro comunitario receptor con capacidad y temperatura objetivo (`4.0 °C` por defecto). | `centros_acopio` | `CentroAcopioPoco` / `CentroAcopioModel` |
| 2 | `RutaAcopio` | Actividad 3 (oficial) | Trayecto diario de recolección rural asociado a un centro receptor. | `rutas_acopio` | `RutaAcopioPoco` / `RutaAcopioModel` |
| 3 | `Recolector` | Actividad 3 (oficial) | Operario responsable del vehículo recolector y la captura en campo (`documento_identidad` único). | `recolectores` | `RecolectorPoco` / `RecolectorModel` |
| 4 | `Productor` | Actividad 3 (oficial) | Padrón de productores asignados a una ruta (`codigo_productor` único, comunidad y documento). | `productores` | `ProductorPoco` / `ProductorModel` |
| 5 | `EntregaLeche` | Actividad 3 (oficial) | Núcleo CRUD de Etapa 1; materializa la entrega por lote (`LR-TJ-AAAAMMDD-NNN`) con `estadoOperativo` y `estadoSync`. | `entregas_leche` | `EntregaLechePoco` / `EntregaConCalidad` |
| 6 | `ControlCalidad` | Actividad 3 (oficial) | Evaluación sanitaria vinculada a una entrega (temperatura, prueba de alcohol, densidad y motivo de rechazo). | `controles_calidad` | `ControlCalidadPoco` / `ControlCalidadModel` |
| 7 | `DetalleRecepcionPlanta` | Actividad 3 (oficial) | Clase asociativa `N:M` que confirma litros, temperatura y tanque destino en planta por entrega y centro. | `detalles_recepcion_planta` | `DetalleRecepcionPlantaPoco` |
| 8 | `Jornada` | Ampliación Etapa 1 | Agrupa las entregas diarias por fecha, turno (`Madrugada`), ruta, centro y recolector; evita sobrecargar `EntregaLeche` con datos repetidos de cabecera y formaliza la relación `N:M` entre `Jornada` y `Productor`. | `jornadas` | `JornadaPoco` / `JornadaModel` |
| 9 | `TarjetasVerificacionCalidad` | Soporte Active Recall (Act. 5) | Banco de tarjetas para el módulo *Verificación Operativa de Calidad* (nivel de dominio, repasos y olvidos). | `tarjetas_verificacion_calidad` | `TarjetaRecallModel` |
| 10 | `HistorialVerificacionCalidad` | Soporte Active Recall (Act. 5) | Bitácora persistente de autoevaluaciones (`Olvidado`, `Bien`, `Fácil`) con marca temporal UTC. | `historial_verificacion_calidad` | `HistorialVerificacionModel` |

---

## 3. Especificación Formal de Relaciones UML e Integridad Referencial

Todos los vínculos se ejecutan con `PRAGMA foreign_keys = ON` en SQLite (`AppDatabase.migration.beforeOpen`), garantizando coherencia 1:1 con los diagramas `01_modelo_conceptual_er.png`, `02_diagrama_clases_uml.png` y `03_modelo_logico_relacional.png`.

### 3.1 Agregación (`◇` — Ciclo de vida independiente, `ON DELETE RESTRICT`)
En una relación de agregación el «todo» agrupa al «elemento», pero el elemento conserva valor histórico independiente y **no debe borrarse** si se intenta eliminar el contenedor:
- **`CentroAcopio (1) ◇── (1..*) RutaAcopio`** (`rutas_acopio.centro_acopio_id -> centros_acopio.id ON DELETE RESTRICT`): un centro de acopio agrupa una o más rutas; si tiene rutas configuradas, SQLite impide eliminar el centro para proteger la trazabilidad.
- **`RutaAcopio (1) ◇── (0..*) Productor`** (`productores.ruta_acopio_id -> rutas_acopio.id ON DELETE RESTRICT`): los productores están asignados a una ruta de recolección, pero su padrón histórico permanece intacto ante reorganizaciones operativas de rutas.
- **`RutaAcopio / CentroAcopio / Recolector (1) ── (0..*) Jornada`** (`ON DELETE RESTRICT`): ninguna jornada operativa ni entrega histórica puede quedar huérfana por eliminación de maestros.

### 3.2 Composición (`◆` — Dependencia existencial estricta, `ON DELETE CASCADE`)
En una composición el componente hijo **carece de existencia autónoma** fuera de la entidad padre; su ciclo de vida nace y muere con ella:
- **`EntregaLeche (1) ◆── (0..*) ControlCalidad`** (`controles_calidad.entrega_leche_id -> entregas_leche.id ON DELETE CASCADE`): todo registro de temperatura, densidad o prueba de alcohol pertenece estrictamente a una entrega concreta. Al eliminar una entrega (`AcopioRepository.eliminarEntrega`), SQLite elimina automáticamente en cascada sus controles de calidad asociados.
- **`TarjetasVerificacionCalidad (1) ◆── (0..*) HistorialVerificacionCalidad`** (`historial_verificacion_calidad.tarjeta_id -> tarjetas_verificacion_calidad.id ON DELETE CASCADE`): cada intento de autoevaluación en Active Recall depende existencialmente de su tarjeta maestra.

### 3.3 Clases Asociativas para Relaciones Muchos a Muchos (`N:M`)
Las relaciones `N:M` se resuelven explícitamente mediante entidades intermedias con clave primaria propia (`UUID v4`) y atributos propios del evento:
1. **`EntregaLeche` como clase asociativa `N:M` entre `Jornada` y `Productor`:**
   - **Cardinalidad:** `Jornada (1) ── (0..*) EntregaLeche (0..*) ── (1) Productor` (con participación de `Recolector (1) ── (0..*) EntregaLeche`).
   - **Justificación:** en una misma jornada de ruta entregan leche múltiples productores, y un mismo productor realiza entregas a lo largo de distintas jornadas. Como entidad asociativa, `EntregaLeche` incorpora atributos propios de la transacción: `codigo_lote_trazabilidad` (`UNIQUE`), `fecha_hora_entrega`, `cantidad_litros`, `tipo_envase`, `estado_operativo` y `estado_sync`.
2. **`DetalleRecepcionPlanta` como clase asociativa `N:M` entre `EntregaLeche` y `CentroAcopio` (conservada de Actividad 3):**
   - **Cardinalidad:** `EntregaLeche (1) ── (0..*) DetalleRecepcionPlanta (0..*) ── (1) CentroAcopio`.
   - **Regla referencial:** `entrega_leche_id` con `ON DELETE CASCADE` (pertenece a la entrega) y `centro_acopio_id` con `ON DELETE RESTRICT` (el centro receptor es catálogo maestro protegido).
   - **Atributos propios:** `fecha_recepcion`, `litros_confirmados`, `temperatura_recepcion_c`, `numero_tanque_destino` y `estado_recepcion` (valor por defecto `'Recibido'`).

---

## 4. Clases POCO en Dart (`mobile_app/lib/domain/models/`)

Las clases POCO (*Plain Old CLR/Dart Objects*) puras de dominio definidas en `entidades_poco.dart` son inmutables (`const`, campos `final`) y desacoplan las reglas de negocio de Drift/SQLite. Los enumerados de estado se definen en `estado_operativo.dart` y `estado_sincronizacion.dart`, y las clases de Active Recall en `tarjeta_recall_model.dart`.

### 4.1 Enumerados de Dominio (Separación de Estados)

| Enumerado | Archivo | Valores válidos | Semántica |
|---|---|---|---|
| `EstadoOperativoEntrega` | `estado_operativo.dart` | `REGISTRADA`, `PENDIENTE_REVISION`, `ACEPTADA`, `OBSERVADA`, `RECHAZADA` | Clasificación sanitaria/operativa de la leche en ruta o centro de acopio. |
| `EstadoSincronizacion` | `estado_sincronizacion.dart` | `PENDIENTE` *(Sin enviar)*, `SINCRONIZADO` *(Enviado)*, `CONFLICTO` *(Con conflicto)* | Estado técnico de replicación offline-first; en Etapa 1 todo registro permanece en `PENDIENTE`. |

### 4.2 Catálogo de Clases POCO y Contratos de Atributos

| Clase POCO | Clave Primaria / Únicas | Claves Foráneas | Atributos de Dominio y Auditoría |
|---|---|---|---|
| `CentroAcopioPoco` | `id` (`String` UUID) | — | `nombreCentro`, `ubicacion`, `capacidadLitros`, `temperaturaObjetivoC` (`4.0`), `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `RutaAcopioPoco` | `id` (`String` UUID) | `centroAcopioId` | `nombreRuta`, `zonaCobertura`, `diaRecoleccion`, `activa` (`true`), `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `RecolectorPoco` | `id` (`String` UUID), `UQ documentoIdentidad` | — | `nombreCompleto`, `codigoVehiculoRuta`, `rol` (`'Recolector'`), `activo` (`true`), `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `JornadaPoco` | `id` (`String` UUID) | `rutaAcopioId`, `centroAcopioId`, `recolectorId` | `fechaJornada`, `turno` (`'Madrugada'`), `estadoJornada` (`'ABIERTA'`), `observaciones`, `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `ProductorPoco` | `id` (`String` UUID), `UQ codigoProductor` | `rutaAcopioId` | `nombreCompleto`, `documentoIdentidad`, `telefono`, `comunidad`, `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `EntregaLechePoco` | `id` (`String` UUID), `UQ codigoLoteTrazabilidad` | `jornadaId`, `productorId`, `recolectorId` | `fechaHoraEntrega`, `cantidadLitros`, `tipoEnvase`, `estadoOperativo` (`registrada`), `observaciones`, `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `ControlCalidadPoco` | `id` (`String` UUID) | `entregaLecheId` (`CASCADE`) | `temperaturaCelsius`, `pruebaAlcoholAprobada`, `densidad`, `motivoRechazo` (`String?`), `observaciones`, `fechaEvaluacion`, `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `DetalleRecepcionPlantaPoco` | `id` (`String` UUID) | `entregaLecheId` (`CASCADE`), `centroAcopioId` (`RESTRICT`) | `fechaRecepcion`, `litrosConfirmados`, `temperaturaRecepcionC`, `numeroTanqueDestino`, `estadoRecepcion` (`'Recibido'`), `estadoSync`, `fechaCreacion`, `fechaActualizacion` |
| `TarjetaRecallModel` | `id` (`String` UUID) | — | `categoria`, `pregunta`, `pista`, `respuestaOficial`, `explicacionCampo`, `fuente`, `esEjemploDemostracion`, `nivelDominio`, `vecesRepasada`, `vecesOlvidada`, `ultimoRepasoUtc` |
| `HistorialVerificacionModel` | `id` (`String` UUID) | `tarjetaId` (`CASCADE`) | `categoria`, `respuestaUsuario`, `autoevaluacion`, `fechaUtc` |

> **Nota sobre modelos de vista compuestos (`entrega_con_calidad.dart`):** además de los POCOs de tabla 1:1, la capa de dominio incluye `EntregaConCalidad`, que agrega a la entrega los datos resueltos de `Productor`, `RutaAcopio`, `CentroAcopio`, `Jornada`, `Recolector` y la lista `controlesCalidad` para alimentar de forma inmutable al `AcopioBloc` bajo el patrón UDF (*Unidirectional Data Flow*).

---

## 5. Matriz de Coherencia 1:1 con los 5 Diagramas (`03_modelado/diagramas/`)

| Diagrama en `03_modelado/diagramas/` | Elementos Representados | Correspondencia Verificada con Código y Esquema |
|---|---|---|
| `01_modelo_conceptual_er.png` | Las 7 entidades de Act. 3 + `JORNADA (Etapa 1)` + `VERIFICACION_CALIDAD (Active Recall)`, con cardinalidades `1:N`, `1:0..*` y `N:M`. | Corresponde 1:1 con las 10 tablas de `app_database.dart` y las relaciones documentadas en la sección 3. |
| `02_diagrama_clases_uml.png` | `CentroAcopioPoco`, `RutaAcopioPoco`, `JornadaPoco`, `ProductorPoco`, `EntregaLechePoco` (`+ estadoOperativo`, `+ estadoSync`), `ControlCalidadPoco` (`Comp. CASCADE`) y `DetalleRecepcionPlantaPoco` (`N:M`). | Corresponde 1:1 con los nombres de clase, atributos y tipos definidos en `entidades_poco.dart`. |
| `03_modelo_logico_relacional.png` | Claves `PK id`, claves foráneas con reglas explícitas `RESTRICT` (entre tablas maestras, jornadas y entregas) y `CASCADE` (`entregas_leche -> controles_calidad`). | Corresponde 1:1 con `KeyAction.restrict` y `KeyAction.cascade` en `app_database.dart`. |
| `04_esquema_fisico_sqlite.png` | Archivo `lactoruta_tarija.sqlite`, `PRAGMA foreign_keys = ON`, 10 tablas Drift, `UUID v4`, `UQ codigo_lote`, índices de `estado_operativo` y `estado_sync`, y tablas Active Recall en cascada. | Corresponde 1:1 con `AppDatabase` (`schemaVersion = 1`) y los 6 índices creados en `onCreate`. |
| `05_arquitectura_udf_offline.png` | 4 capas locales (`Presentación Material 3` → `BLoC UDF` → `Dominio/Repositorios` → `SQLite/Drift PENDIENTE`) separadas de la frontera futura (`Etapas 3–5: API REST + Sincronización UUID`). | Corresponde 1:1 con `AcopioBloc`, `ActiveRecallBloc`, `AcopioRepository`, `RecallRepository` y ausencia deliberada de backend remoto en Etapa 1. |
