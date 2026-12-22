# Catálogo de Requisitos Funcionales (RF) — LactoRuta Tarija V9.0

Cada requisito está alineado con el código real en `mobile_app/` y `backend_net/LactoRuta.SyncApi/`. No se incluyen funciones ficticias ni infladas.

| Código | Módulo | Nombre | Actor | Prioridad | Archivo / clase principal | Prueba asociada | Estado |
|---|---|---|---|---|---|---|---|
| RF-001 | Finca | Configurar finca e intención de uso | Productor | Alta | `inicio_rapido_screen.dart` | `app_ui_test.dart` | Implementado |
| RF-002 | Finca | Registrar / buscar productor | Centro / Admin | Alta | `acopio_repository_impl.dart` | `crud_local_test.dart` | Implementado |
| RF-003 | Ganado | Gestionar animales (arete, sexo, edad) | Productor | Alta | `productor_hato_screen.dart` | `gestion_v8_test.dart` | Implementado |
| RF-004 | Producción | Registrar ordeño diario (mañana/tarde) | Productor | Alta | `productor_ordeno_screen.dart` | `ciclo_lechero_test.dart` | Implementado |
| RF-005 | Producción | Consultar / corregir ordeño con bitácora | Productor | Alta | `actividad_screen.dart`, `bitacora_ordeno` | `actividad09_test.dart` | Implementado |
| RF-006 | Entrega | Declarar entrega (sin generar saldo) | Productor | Alta | `declarar_entrega_screen.dart` | `declaracion_entrega_test.dart` | Implementado |
| RF-007 | Acopio | Registrar recepción vinculada a declaración | Recolector / Centro | Alta | `entrega_form_screen.dart` | `widget/recepcion_v8_test.dart` | Implementado |
| RF-008 | Calidad | Registrar temperatura, densidad y alcohol | Centro | Alta | `control_calidad_form_screen.dart` | `v83_cierre_test.dart` | Implementado |
| RF-009 | Calidad | Registrar rechazo parcial/total con motivo | Centro | Alta | `entrega_form_screen.dart` | `ciclo_lechero_test.dart`, `v83_cierre_test.dart` | Implementado |
| RF-010 | Finanzas | Generar liquidación solo sobre aceptados | Centro / Productor | Alta | `gestion_ganadera_repository_impl.dart` | `ciclo_lechero_test.dart` | Implementado |
| RF-011 | Finanzas | Registrar cobros parciales sin duplicados | Centro / Productor | Alta | `productor_pagos_screen.dart` | `v83_cierre_test.dart` | Implementado |
| RF-012 | Finanzas | Consultar saldo pendiente con desglose | Productor | Alta | `productor_pagos_screen.dart` | `v82_estabilizacion_test.dart` | Implementado |
| RF-013 | Documentos | Generar comprobantes y estados de cuenta PDF | Productor / Centro | Media | `comprobante_pdf_service.dart` | `agro_features_test.dart`, `cuaderno_test.dart` | Implementado |
| RF-014 | Sync | Sincronizar automáticamente (`/api/v62`) | Todos con cuenta | Alta | `jornada_sync.dart`, `JornadaApi.cs` | `recuperacion_v62_test.dart`, `jornada_api_test.dart` | Implementado |
| RF-015 | Sync | Resolver conflictos `409` con archivo dual | Productor / Centro | Alta | `jornada_sync.dart`, `decisiones_entrega` | `jornada_api_test.dart`, `v83_cierre_test.dart` | Implementado |
| RF-016 | Clima | Pronóstico Open-Meteo + archivo ERA5 offline | Todos | Media | `clima_service.dart`, `historico_clima.dart` | `agro_features_test.dart`, `clima_v9_test.dart` | Implementado |
| RF-017 | Territorio | Mapas locales, parcelas y recorridos GPS | Productor / Recolector | Media | `mapa_campo.dart`, `cartografia.dart` | `cartografia_test.dart`, `trabajo_campo_test.dart` | Implementado |
| RF-018 | Evidencia | Cámara, QR, OCR y notas de voz privadas | Productor / Centro | Media | `CamaraCampo.kt`, `Herramientas.kt` | `campo09_test.dart` | Parcial (falta físico) |
| RF-019 | IA | Consultar **LactoIA** offline (30 intenciones, typos y contexto) | Productor | Alta | `lacto_ia.dart`, `lacto_ia_screen.dart` | `lacto_ia_y_avisos_v9_test.dart`, `rc2_demo_day_test.dart` | Implementado (RC2) |
| RF-020 | IA | Preparar acciones por texto/voz con confirmación | Productor | Alta | `lacto_ia.dart`, `lacto_ia_screen.dart` | `rc2_demo_day_test.dart` | Implementado (STT/TTS físico parcial) |
| RF-021 | Conocimiento | Consultar biblioteca agropecuaria offline | Todos | Media | `bitacora_v9.dart`, `assets/lactoia/biblioteca.json` | Suite V9 | Implementado |
| RF-022 | Automatización | Motor de reglas y centro de avisos locales | Todos | Media | `bitacora_v9.dart`, `avisos_v9.dart` | Suite V9 | Implementado |
| RF-023 | Negocio | Panel de indicadores y precio ponderado | Productor / Admin | Media | `panel_v9.dart` (`PanelV9`) | `widget/panel_v9_test.dart` | Implementado |
| RF-024 | Emprendimiento | Simulador de escenarios A vs B aislado | Emprendedor | Baja | `panel_v9.dart` (`SimuladorCampo`) | `widget/panel_v9_test.dart` | Implementado |
| RF-025 | Quesería | Transformación de leche libre y venta lote | Quesería | Alta | `planta_queseria_screen.dart` | `ciclo_lechero_test.dart`, `queseria_costos_test.dart` | Implementado |
| RF-026 | Territorio | Registro de suelo y recursos por origen | Productor | Baja | `suelo_campo.dart` | Suite V9 | Implementado |
| RF-027 | Capacitación | Active Recall offline con autoevaluación | Todos | Media | `active_recall_bloc.dart` | `active_recall_bloc_test.dart`, `actividad09_test.dart` | Implementado |
| RF-028 | Seguridad | Denegación por defecto y evidencia CMT | Todos | Alta | `main_shell_screen.dart`, `acopio_repository_impl.dart` | `v82_estabilizacion_test.dart`, `v83_cierre_test.dart` | Implementado |

## Especificación resumida de criterios (ejemplos clave)
- **Precondición común de escritura:** sesión/finca activa autorizada (`productorId` no vacío), validaciones numéricas finitas y positivas.
- **Postcondición offline:** todo registro confirmado persiste en SQLite (`v5`) y muestra `"Guardado en el teléfono"` hasta recibir HTTP `200`.
- **Excepciones controladas:** `DomainValidationException` para reglas de negocio, `TimeoutException` / `ClientException` para red, y `409 Conflict` con conservación de ambas versiones.
