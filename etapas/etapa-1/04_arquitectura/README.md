# 04. Arquitectura Offline-First, UI Declarativa y Ciclo UDF (Trazabilidad 1:1)

**Responsable de especificación detallada (Paquete 5):** **Vladimir Sanchez Alcoba (`@vladimir865`)** — archivo exclusivo a crear en su rama `feat/vladimir-sanchez-etapa-1`: `etapas/etapa-1/04_arquitectura/01_arquitectura_offline_udf.md`.

---

## 1. Correspondencia 1:1 con `mobile_app/` (`feat/carlos-aramayo-etapa-1`)

1. **Capa de Presentación — UI Declarativa Material 3 (`UI = f(Estado)`, cero SQL en widgets):**
   - Entrada y navegación: `mobile_app/lib/main.dart`, `mobile_app/lib/presentation/screens/main_shell_screen.dart`.
   - Pantallas operativas: `inicio_screen.dart`, `registros_screen.dart`, `productores_screen.dart`, `entrega_form_screen.dart`, `entrega_detail_screen.dart`, `control_calidad_form_screen.dart` y `capacitacion_screen.dart`.
   - Componentes reutilizables: `mobile_app/lib/presentation/widgets/{active_quality_check_dialog.dart, entrega_card.dart, estado_badge.dart, kpi_card.dart, recall_progreso_card.dart}`.
2. **Capa de Gestión de Estado Unidireccional — Ciclo Cerrado UDF (`flutter_bloc` + `Equatable`):**
   - **Flujo Acopio (`mobile_app/lib/presentation/bloc/acopio/`):**
     - Eventos (`acopio_event.dart`): `CargarAcopioEvent`, `BuscarEntregasEvent`, `BuscarProductoresEvent`, `CambiarFiltroAcopioEvent`, `CambiarFiltroFechaEvent`, `CrearEntregaEvent`, `ActualizarEntregaEvent`, `RegistrarControlCalidadEvent`, `EliminarEntregaEvent`, `CrearProductorRapidoEvent`, `LimpiarMensajeAcopioEvent`.
     - Estado inmutable (`acopio_state.dart`): `AcopioState` (con `FiltroAcopio` y `FiltroFecha`).
     - BLoC (`acopio_bloc.dart`): recibe eventos, invoca `AcopioRepository` y emite nuevos estados inmutables.
   - **Flujo Active Recall (`mobile_app/lib/presentation/bloc/active_recall/`):**
     - Eventos (`active_recall_event.dart`): `CargarTarjetasRecallEvent`, `ActualizarRespuestaUsuarioEvent`, `AlternarPistaRecallEvent`, `RevelarRespuestaRecallEvent`, `AutoevaluarTarjetaEvent`, `ReiniciarSesionRecallEvent`.
     - Estado inmutable (`active_recall_state.dart`): `ActiveRecallState` (`FaseRecall.preguntaOculta`, `respuestaRevelada`, `sesionCompletada`).
     - BLoC (`active_recall_bloc.dart`): bloquea la revelación si la respuesta está vacía y persiste la autoevaluación mediante `RecallRepository`.
3. **Capa de Dominio y Repositorios:**
   - Dominio y validadores: `mobile_app/lib/domain/models/{entidades_poco.dart, entrega_con_calidad.dart, estado_operativo.dart, estado_sincronizacion.dart, tarjeta_recall_model.dart}` y `mobile_app/lib/core/utils/{validators.dart, lote_generator.dart}`.
   - Repositorios: `mobile_app/lib/data/repositories/{acopio_repository.dart, recall_repository.dart}`.
4. **Capa de Persistencia Local:**
   - `mobile_app/lib/data/local/{app_database.dart, app_database.g.dart, database_seeder.dart}` sobre `lactoruta_tarija.sqlite`.

---

## 2. Comportamiento Sin Internet vs. Con Internet (Evolución Incremental)

- **Sin internet (Etapa 1):** CRUD completo, validaciones, Active Recall y almacenamiento ACID en SQLite con `estadoSync = PENDIENTE`.
- **Con internet (planificado Etapas 3–5 — NO implementado en Etapa 1):** sincronización diferida idempotente por `UUID`, envío de pendientes, recuperación de actualizaciones y respaldos.
- **Cámara y funciones futuras (planificado Etapas 4–5 — NO implementado en Etapa 1):** evidencia fotográfica, lectura QR y evaluación de sensores compatibles.

Ver diagrama: [05_arquitectura_udf_offline.png](../03_modelado/diagramas/05_arquitectura_udf_offline.png).
