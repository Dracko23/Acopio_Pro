# Estrategia de Persistencia Local SQLite/Drift y Preparación Offline-First — LactoRuta Tarija

**Responsable (Paquete 4):** Bismark Delgado (`delgadooropezabismark-bot`)  
**Rama personal:** `feat/bismark-delgado-etapa-1`  
**Rama destino (Pull Request):** `develop`  
**Referencia base:** `etapas/etapa-1/05_persistencia/README.md` y diagrama `etapas/etapa-1/03_modelado/diagramas/04_esquema_fisico_sqlite.png` (rama `etapas`).

---

## 1. Arquitectura Física de Persistencia Local

En la Etapa 1 (Actividad 5), **LactoRuta Tarija** opera 100 % *offline-first* sin servidor remoto ni scripts de sincronización en la nube. Toda la persistencia transaccional reside en el dispositivo móvil mediante **SQLite + Drift**:

- **Archivo físico:** `lactoruta_tarija.sqlite`, almacenado en el directorio privado de aplicación obtenido con `getApplicationSupportDirectory()` y abierto con `NativeDatabase.createInBackground` (`mobile_app/lib/data/local/app_database.dart`).
- **Versión de esquema:** `schemaVersion = 1`.
- **Integridad referencial activa:** en `MigrationStrategy.beforeOpen` se ejecuta obligatoriamente `PRAGMA foreign_keys = ON;`, asegurando que SQLite haga cumplir todas las restricciones `RESTRICT` y `CASCADE` en cada conexión (tanto en la app real como en `AppDatabase.forTesting(...)`).
- **Transacciones ACID:** las operaciones compuestas (como crear/editar una entrega junto con su control de calidad, registrar un control adicional actualizando el estado de la entrega o registrar una autoevaluación de Active Recall actualizando dominio + historial) se ejecutan dentro de `_db.transaction(...)`.
- **Datos iniciales idempotentes (`DatabaseSeeder.seedIfNeeded`):** al abrir por primera vez una base vacía se insertan centros, rutas, recolectores, jornadas, productores, entregas de demostración etiquetadas con `[DEMO]` y 8 tarjetas de Active Recall usando `InsertMode.insertOrIgnore`. Todos los registros operativos sembrados nacen con `estado_sync = 'PENDIENTE'`.

---

## 2. Diccionario de Datos Completo (10 Tablas SQLite)

### 2.1 `centros_acopio` (Maestra — Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único del centro de acopio. |
| `nombre_centro` | `TEXT` | `NOT NULL` | Nombre oficial o de demostración del centro. |
| `ubicacion` | `TEXT` | `NOT NULL` | Municipio o zona en Tarija. |
| `capacidad_litros` | `REAL` | `NOT NULL` | Capacidad instalada en litros. |
| `temperatura_objetivo_c` | `REAL` | `DEFAULT 4.0` | Temperatura objetivo de almacenamiento en °C. |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de replicación local (`PENDIENTE`). |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.2 `rutas_acopio` (Maestra — Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único de la ruta. |
| `centro_acopio_id` | `TEXT` | `FK -> centros_acopio(id) ON DELETE RESTRICT` | Centro receptor al que tributa la ruta. |
| `nombre_ruta` | `TEXT` | `NOT NULL` | Nombre operativo de la ruta. |
| `zona_cobertura` | `TEXT` | `NOT NULL` | Comunidades cubiertas por el recorrido. |
| `dia_recoleccion` | `TEXT` | `NOT NULL` | Frecuencia y horario de recolección. |
| `activa` | `INTEGER (BOOL)` | `DEFAULT 1 (true)` | Indica si la ruta está habilitada. |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de sincronización local. |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.3 `recolectores` (Maestra — Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único del recolector. |
| `nombre_completo` | `TEXT` | `NOT NULL` | Nombre del operario responsable. |
| `documento_identidad` | `TEXT` | `UNIQUE NOT NULL` | Cédula de identidad sin duplicados. |
| `codigo_vehiculo_ruta` | `TEXT` | `NOT NULL` | Código de unidad o cisterna asignada. |
| `rol` | `TEXT` | `DEFAULT 'Recolector'` | Rol operativo en ruta o centro. |
| `activo` | `INTEGER (BOOL)` | `DEFAULT 1 (true)` | Estado de habilitación del recolector. |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de sincronización local. |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.4 `jornadas` (Ampliación Etapa 1 sobre Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único de la jornada de acopio. |
| `ruta_acopio_id` | `TEXT` | `FK -> rutas_acopio(id) ON DELETE RESTRICT` | Ruta recorrida en la jornada. |
| `centro_acopio_id` | `TEXT` | `FK -> centros_acopio(id) ON DELETE RESTRICT` | Centro destino de la jornada. |
| `recolector_id` | `TEXT` | `FK -> recolectores(id) ON DELETE RESTRICT` | Recolector responsable de la jornada. |
| `fecha_jornada` | `DATETIME` | `NOT NULL` | Fecha operativa de recolección (UTC). |
| `turno` | `TEXT` | `DEFAULT 'Madrugada'` | Turno de recolección (`Madrugada`, etc.). |
| `estado_jornada` | `TEXT` | `DEFAULT 'ABIERTA'` | Estado operativo de la jornada. |
| `observaciones` | `TEXT` | `DEFAULT ''` | Notas operativas de la jornada. |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de sincronización local. |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.5 `productores` (Padrón — Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único del productor. |
| `ruta_acopio_id` | `TEXT` | `FK -> rutas_acopio(id) ON DELETE RESTRICT` | Ruta a la que pertenece (Agregación). |
| `codigo_productor` | `TEXT` | `UNIQUE NOT NULL` | Código legible único (`PROD-LR-NNN`). |
| `nombre_completo` | `TEXT` | `NOT NULL` | Nombre completo del productor. |
| `documento_identidad` | `TEXT` | `NOT NULL` | Documento de identidad de referencia. |
| `telefono` | `TEXT` | `DEFAULT ''` | Teléfono de contacto (opcional). |
| `comunidad` | `TEXT` | `NOT NULL` | Comunidad rural del productor. |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de sincronización local. |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.6 `entregas_leche` (Núcleo CRUD y Clase Asociativa `N:M` — Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único de la entrega. |
| `jornada_id` | `TEXT` | `FK -> jornadas(id) ON DELETE RESTRICT` | Jornada en la que ocurre la entrega. |
| `productor_id` | `TEXT` | `FK -> productores(id) ON DELETE RESTRICT` | Productor que entrega la leche. |
| `recolector_id` | `TEXT` | `FK -> recolectores(id) ON DELETE RESTRICT` | Recolector que registra el lote. |
| `codigo_lote_trazabilidad` | `TEXT` | `UNIQUE NOT NULL` | Código de lote `LR-TJ-AAAAMMDD-NNN`. |
| `fecha_hora_entrega` | `DATETIME` | `NOT NULL` | Fecha y hora de recepción en campo (UTC). |
| `cantidad_litros` | `REAL` | `NOT NULL` | Volumen recolectado en litros. |
| `tipo_envase` | `TEXT` | `NOT NULL` | Material sanitario del bidón o recipiente. |
| `estado_operativo` | `TEXT` | `DEFAULT 'REGISTRADA'` | Decisión sanitaria: `REGISTRADA`, `PENDIENTE_REVISION`, `ACEPTADA`, `OBSERVADA`, `RECHAZADA`. |
| `observaciones` | `TEXT` | `DEFAULT ''` | Observaciones de recepción en campo. |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de cola local: `PENDIENTE` (separado de `estado_operativo`). |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.7 `controles_calidad` (Composición `ON DELETE CASCADE` — Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único del control de calidad. |
| `entrega_leche_id` | `TEXT` | `FK -> entregas_leche(id) ON DELETE CASCADE` | Entrega evaluada; si se elimina, se borran sus controles. |
| `temperatura_celsius` | `REAL` | `NOT NULL` | Temperatura medida en °C. |
| `prueba_alcohol_aprobada` | `INTEGER (BOOL)` | `NOT NULL` | Resultado de estabilidad al alcohol (`1` aprobada, `0` cortada). |
| `densidad` | `REAL` | `NOT NULL` | Densidad en g/mL (referencia demo `1.028–1.033`). |
| `motivo_rechazo` | `TEXT` | `NULLABLE` | Motivo obligatorio cuando la entrega es rechazada. |
| `observaciones` | `TEXT` | `DEFAULT ''` | Notas técnicas de la medición. |
| `fecha_evaluacion` | `DATETIME` | `NOT NULL` | Marca temporal de la evaluación (UTC). |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de sincronización local. |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.8 `detalles_recepcion_planta` (Clase Asociativa `N:M` — Actividad 3)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único del detalle de recepción. |
| `entrega_leche_id` | `TEXT` | `FK -> entregas_leche(id) ON DELETE CASCADE` | Entrega ingresada a planta. |
| `centro_acopio_id` | `TEXT` | `FK -> centros_acopio(id) ON DELETE RESTRICT` | Centro receptor final. |
| `fecha_recepcion` | `DATETIME` | `NOT NULL` | Fecha y hora de descarga en planta (UTC). |
| `litros_confirmados` | `REAL` | `NOT NULL` | Volumen verificado en báscula/medidor del centro. |
| `temperatura_recepcion_c` | `REAL` | `NOT NULL` | Temperatura de llegada al centro en °C. |
| `numero_tanque_destino` | `TEXT` | `NOT NULL` | Tanque de enfriamiento asignado. |
| `estado_recepcion` | `TEXT` | `DEFAULT 'Recibido'` | Estado de ingreso en planta. |
| `estado_sync` | `TEXT` | `DEFAULT 'PENDIENTE'` | Estado de sincronización local. |
| `fecha_creacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de creación (UTC). |
| `fecha_actualizacion` | `DATETIME` | `DEFAULT CURRENT_TIMESTAMP` | Última actualización (UTC). |

### 2.9 `tarjetas_verificacion_calidad` (Active Recall — Actividad 5)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único de la tarjeta de protocolo. |
| `categoria` | `TEXT` | `NOT NULL` | Tema agroindustrial de calidad/inocuidad. |
| `pregunta` | `TEXT` | `NOT NULL` | Reto o pregunta operativa presentada al recolector. |
| `pista` | `TEXT` | `NOT NULL` | Ayuda breve opcional antes de revelar respuesta. |
| `respuesta_oficial` | `TEXT` | `NOT NULL` | Criterio técnico esperado. |
| `explicacion_campo` | `TEXT` | `NOT NULL` | Justificación práctica en ruta. |
| `fuente` | `TEXT` | `DEFAULT 'Ejemplo de demostración configurable...'` | Origen o advertencia de validación con protocolo real. |
| `es_ejemplo_demostracion` | `INTEGER (BOOL)` | `DEFAULT 1 (true)` | Distingue parámetros de ejemplo de diseño fijo. |
| `nivel_dominio` | `INTEGER` | `DEFAULT 0` | Nivel progresivo (`0` a `5`; `>= 3` se considera dominada). |
| `veces_repasada` | `INTEGER` | `DEFAULT 0` | Contador acumulado de repasos. |
| `veces_olvidada` | `INTEGER` | `DEFAULT 0` | Contador acumulado de respuestas marcadas como `Olvidado`. |
| `ultimo_repaso_utc` | `DATETIME` | `NULLABLE` | Última fecha de autoevaluación (UTC). |

### 2.10 `historial_verificacion_calidad` (Composición Active Recall — Actividad 5)
| Columna SQLite | Tipo | Restricción / Default | Descripción |
|---|---|---|---|
| `id` | `TEXT` | `PK` (`UUID v4`) | Identificador único del evento de repaso. |
| `tarjeta_id` | `TEXT` | `FK -> tarjetas_verificacion_calidad(id) ON DELETE CASCADE` | Tarjeta evaluada. |
| `respuesta_usuario` | `TEXT` | `NOT NULL` | Respuesta escrita libremente por el operario antes de revelar. |
| `autoevaluacion` | `TEXT` | `NOT NULL` | Resultado elegido: `Olvidado`, `Bien` o `Fácil`. |
| `fecha_utc` | `DATETIME` | `NOT NULL` | Marca temporal de la práctica (UTC). |

---

## 3. Índices SQLite Implementados (6 Índices)

En `AppDatabase.migration.onCreate` se crean explícitamente 6 índices para acelerar las búsquedas por código de lote, filtros por estado operativo, consultas de cola de sincronización, agrupaciones por jornada, búsquedas de productor y lectura de controles por entrega:

| # | Nombre del Índice | Tabla | Columna Indexada | Consulta Principal Acelerada |
|---|---|---|---|---|
| 1 | `idx_entregas_lote` | `entregas_leche` | `codigo_lote_trazabilidad` | Búsqueda exacta/parcial por lote `LR-TJ-AAAAMMDD-NNN`. |
| 2 | `idx_entregas_sync` | `entregas_leche` | `estado_sync` | Conteo e inspección de registros `PENDIENTE` sin enviar. |
| 3 | `idx_entregas_estado_op` | `entregas_leche` | `estado_operativo` | Filtro de pantalla por `Aceptada`, `Observada` o `Rechazada`. |
| 4 | `idx_entregas_jornada` | `entregas_leche` | `jornada_id` | Agrupación de entregas y cálculo de litros por jornada. |
| 5 | `idx_productores_codigo` | `productores` | `codigo_productor` | Búsqueda rápida en el padrón de productores (`PROD-LR-NNN`). |
| 6 | `idx_controles_entrega` | `controles_calidad` | `entrega_leche_id` | Recuperación ordenada del historial de controles por entrega. |

---

## 4. Separación Estricta: `estado_operativo` vs. `estado_sync = 'PENDIENTE'`

Un principio central de la arquitectura offline-first de **LactoRuta Tarija** es **no sobrecargar un único campo de estado**:

1. **`estado_operativo` (Dominio agroindustrial):**
   - Refleja la decisión técnica sobre la calidad e inocuidad del lote de leche en campo o centro de acopio: `REGISTRADA`, `PENDIENTE_REVISION`, `ACEPTADA`, `OBSERVADA` o `RECHAZADA`.
   - Depende exclusivamente de los parámetros sanitarios (temperatura, prueba de alcohol, densidad, envase higiénico).
2. **`estado_sync` (Infraestructura de replicación):**
   - Refleja si el registro local ya fue replicado a un servidor central (`PENDIENTE`, `SINCRONIZADO`, `CONFLICTO`).
   - En **Etapa 1** toda creación y toda edición local en `AcopioRepository` (`crearProductorLocal`, `crearEntrega`, `actualizarEntrega`, `registrarControlCalidadAdicional`) asigna explícitamente `estadoSync = 'PENDIENTE'`.
   - De este modo, una entrega puede estar **`ACEPTADA`** operativamente en el camión recolector sin cobertura 4G y simultáneamente permanecer **`PENDIENTE`** de sincronización en SQLite hasta que en etapas posteriores exista conectividad y backend.

---

## 5. Preparación para Etapa 3 (Sin Implementar Backend ni Scripts Cloud)

Aunque en Etapa 1 **no se diseñan endpoints ni scripts de sincronización remota**, el esquema local incorpora desde el inicio las dos invariantes estructurales necesarias para la futura Etapa 3:
1. **Claves primarias globales `UUID v4` generadas en el cliente (`uuid` package):** permiten crear productores, entregas y controles de calidad en múltiples teléfonos desconectados sin colisiones de IDs autoincrementales al consolidarse posteriormente en PostgreSQL.
2. **Marcas temporales en UTC (`DateTime.now().toUtc()`, `fecha_creacion`, `fecha_actualizacion`, `fecha_evaluacion`, `fecha_utc`):** permiten establecer orden cronológico inequívoco y detección determinista de conflictos (`CONFLICTO`) cuando se implemente la sincronización diferida idempotente.

---

## 6. Procedimiento Verificable de Persistencia Tras Cierre y Reinicio

La persistencia real en archivo `.sqlite` tras el cierre completo del proceso se verifica de dos formas:

### 6.1 Prueba Automatizada en Archivo Físico (`mobile_app/test/crud_local_test.dart`)
El caso de prueba `persiste datos reales en archivo SQLite tras cerrar y reabrir la BD` ejecuta el ciclo completo sin mocks:
1. Crea un archivo temporal físico `lactoruta_persist_test.sqlite` y abre la instancia `db1 = AppDatabase.forTesting(NativeDatabase(dbFile))`.
2. Registra una nueva entrega (`LR-TJ-20261209-123`, `95.0 L`, `estadoOperativo = ACEPTADA`) mediante `AcopioRepository.crearEntrega(...)` y una autoevaluación de Active Recall mediante `RecallRepository.registrarAutoevaluacion(...)`.
3. Ejecuta `await db1.close()`, cerrando por completo la conexión SQLite (equivalente al cierre total de la aplicación en Android).
4. Abre una nueva instancia independiente `db2 = AppDatabase.forTesting(NativeDatabase(dbFile))` sobre el mismo archivo físico.
5. Consulta `repo2.getEntregasConCalidad()` y `recallRepo2.getHistorialReciente()`, verificando que el lote `LR-TJ-20261209-123` (`95.0 L`, `estadoSync = PENDIENTE`) y el historial de autoevaluación (`Fácil`) permanecen intactos.

### 6.2 Verificación Manual en Dispositivo / Emulador Android
1. Abrir la app **LactoRuta Tarija** en modo avión (sin Wi-Fi ni datos móviles).
2. Registrar una entrega nueva en el formulario de campo y completar una tarjeta en la pestaña *Capacitación*.
3. Cerrar completamente la aplicación desde la vista de aplicaciones recientes del sistema operativo (*force-close / swipe away*).
4. Volver a abrir la aplicación sin conexión y comprobar en *Registros* y en el historial de *Capacitación* que tanto la entrega (con etiqueta `Sin enviar` / `PENDIENTE`) como el avance de Active Recall siguen almacenados en `lactoruta_tarija.sqlite`.
