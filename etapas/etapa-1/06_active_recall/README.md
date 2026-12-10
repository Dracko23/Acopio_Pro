# 06. Active Recall Aplicado al Dominio Lechero (*Verificación Operativa de Calidad*)

**Responsable de especificación detallada (Paquete 5):** **Vladimir Sanchez Alcoba (`@vladimir865`)** — archivo exclusivo a crear en su rama `feat/vladimir-sanchez-etapa-1`: `etapas/etapa-1/06_active_recall/01_verificacion_operativa_calidad.md`.

---

## 1. Trazabilidad 1:1 con Código y Pruebas (`feat/carlos-aramayo-etapa-1`)

- **Modelos y tablas:** `TarjetasVerificacionCalidad` e `HistorialVerificacionCalidad` (`mobile_app/lib/data/local/app_database.dart`) ↔ `TarjetaRecallModel` e `HistorialVerificacionModel` (`mobile_app/lib/domain/models/tarjeta_recall_model.dart`).
- **Repositorio:** `RecallRepository` y enum `ResultadoAutoevaluacionRecall` (`olvidado`, `bien`, `facil`) en `mobile_app/lib/data/repositories/recall_repository.dart`.
- **BLoC UDF:** `ActiveRecallBloc` (`mobile_app/lib/presentation/bloc/active_recall/active_recall_bloc.dart`) con eventos `CargarTarjetasRecallEvent`, `ActualizarRespuestaUsuarioEvent`, `AlternarPistaRecallEvent`, `RevelarRespuestaRecallEvent`, `AutoevaluarTarjetaEvent` y `ReiniciarSesionRecallEvent`.
- **Interfaz declarativa:** pestaña `Calidad` en `mobile_app/lib/presentation/screens/capacitacion_screen.dart`, tarjeta de progreso `mobile_app/lib/presentation/widgets/recall_progreso_card.dart` y diálogo contextual `mobile_app/lib/presentation/widgets/active_quality_check_dialog.dart`.
- **Pruebas automatizadas:** `mobile_app/test/presentation/active_recall_bloc_test.dart` y `mobile_app/test/widget/app_ui_test.dart`.

## 2. Ciclo Obligatorio Verificable (Actividad 5)

1. **Situación real de recepción lechera** (8 tarjetas iniciales en `DatabaseSeeder`: cadena de frío, alerta térmica, prueba de alcohol, densidad, envases sanitarios, higiene, operación sin señal y separación de estados).
2. **Criterio oculto y bloqueo de revelación:** `LactoValidators.validarRespuestaRecall` y `ActiveRecallBloc` impiden pasar a `FaseRecall.respuestaRevelada` si el operario no escribió primero su criterio.
3. **Revelación y contraste:** muestra la respuesta escrita junto al criterio de referencia configurable.
4. **Autoevaluación persistente:** los botones `Olvidado` / `Bien` / `Fácil` actualizan `nivel_dominio`, `veces_repasada`, `veces_olvidada` y guardan un registro en `historial_verificacion_calidad`.

> **Transparencia normativa:** Los valores numéricos iniciales (`<= 6,0 °C`, `> 8,0 °C`, `> 10,0 °C`, densidad `1,028–1,033 g/mL`) están marcados con `esEjemploDemostracion = true` como ejemplos configurables sujetos a validación con cada centro de acopio y normativa SENASAG/IBNORCA.
