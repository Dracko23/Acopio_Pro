# Guía de Defensa del Proyecto — LactoRuta Tarija (V8.3)

Aplicaciones Móviles I (`SIS-0180`) · UPDS Sede Tarija. Todas las respuestas se apoyan en código real verificado en este repositorio.

## Problema real en Tarija y validación propuesta

En el Valle Central de Tarija (San Lorenzo y Cercado Rural), los productores y centros de acopio enfrentan cortes de señal, pérdidas de registro en papel o WhatsApp y diferencias entre litros declarados, aceptados y cobrados. **LactoRuta Tarija** resuelve esa conciliación en SQLite (`v5`) con sincronización por cuenta (`/api/v62`) y trazabilidad hasta el saldo en bolivianos.

- **Limitaciones honestas actuales:** falta firma Release privada del equipo, prueba en dos teléfonos Android físicos, servicio HTTPS productivo, `WorkManager` para reintentos con app cerrada y evaluación en fincas reales.
- **Piloto propuesto (7 días):** 3 productores, 1 recolector y 1 centro en Tarija, midiendo tiempo de registro, errores de liquidación, dudas de uso y diferencias de saldo frente al cuaderno actual.

---

## 40 preguntas técnicas y de negocio con respaldo en código

1. **¿Qué problema resuelve LactoRuta?** Conciliar litros ordeñados, declarados, recibidos, aceptados, rechazados y cobrados sin depender de señal (`mobile_app/lib/data/repositories/acopio_repository_impl.dart`).
2. **¿Por qué separar declaración y recepción?** La declaración reserva litros del productor sin crear deuda; solo la recepción verificada habilita liquidación (`entregas_declaradas` vs `entregas_leche` + `reparto_recepcion`).
3. **¿Por qué con 30 L ordeñados, 25 L declarados y 2 L rechazados quedan 5 L y no 7 L?** Los 2 L rechazados están dentro de los 25 L entregados (`30 - 25 = 5 L`, verificado en `ciclo_lechero_test.dart` y `v82_estabilizacion_test.dart`).
4. **¿Qué ocurre si se desconoce el precio?** Se registra la entrega sin liquidación; no se inventan ingresos (`DeclaracionEntregaModel.precioPactadoBs` nullable).
5. **¿Cómo se calcula el saldo de Bs 65?** `23 L × Bs 5 = Bs 115`; cobro parcial `Bs 50`; saldo `Bs 65` (`crearLiquidacionEntrega` y `registrarMovimientoPago`).
6. **¿Se pueden liquidar litros rechazados?** No. `crearLiquidacionEntrega` valida los litros aceptados y lanza `DomainValidationException` (`ciclo_lechero_test.dart`).
7. **¿Cómo evitan cobros duplicados?** `registrarMovimientoPago` exige referencia única por liquidación dentro de una transacción (`v83_cierre_test.dart`).
8. **¿Qué pasa con un sobrepago?** Se rechaza con `DomainValidationException` antes de alterar la BD (`v83_cierre_test.dart`).
9. **¿Cómo evitan doble conteo de mediciones individuales de vacas?** Las mediciones por animal van a `mediciones_hato` y quedan excluidas de `saldo_ordeno` (`app_database.dart`).
10. **¿Qué pasa al anular una declaración?** Conserva la fila (`estado = 'ANULADA'`) y libera los litros en la vista `saldo_ordeno`; bloquea anulación si ya fue recibida (`declaracion_entrega_test.dart`, `ciclo_lechero_test.dart`).
11. **¿Por qué se exige motivo de rechazo?** Toda recepción rechazada parcial o totalmente requiere causa verificada de al menos 5 caracteres (`entrega_form_screen.dart`).
12. **¿Cómo evitan afirmar `"Libre de mastitis"` sin evidencia?** `AcopioRepositoryImpl._cargarEvaluacionesMastitis` exige un evento `MASTITIS_CMT` realizado y fechado; si no existe, devuelve `"Sin evaluación registrada"` (`v82_estabilizacion_test.dart`).
13. **¿`"Control CMT registrado"` es una alerta sanitaria?** No. En V8.3/V8.2 `tieneAlertaSanitaria` solo marca `alerta`, `pendiente cmt`, `reactivo`, `positivo`, `sospecha` o `mastitis` (`entrega_con_calidad.dart`).
14. **¿Qué ocurre si un usuario abre la app sin configurar su finca?** Denegación por defecto: `MainShellScreen._productorRestringidoPara` devuelve `''`, `_abrirAplicacion` ya no hace fallback a `producers.first`, y se ocultan fincas, saldos, `Importar CSV` y alta de entregas (`v83_cierre_test.dart`).
15. **¿Un `Productor` puede ver saldos de otro productor en `Negocio > Acopio`?** No. `MiNegocioScreen` propaga `productorIdRestringido` a `ProductoresScreen`, `RegistrosScreen` y `AcopiadorRutaScreen`.
16. **¿Puede el botón de boleta PDF emitir el comprobante de otra finca?** No. `MainShellScreen._abrirBoletaEntrega` verifica `restringido == null || entrega.productorId == restringido`.
17. **¿Qué pasa en `Pagos` o `Gastos` si `productorActivoId` es nulo?** Se eliminó el fallback a `productores.first.id`; ambos botones de alta quedan deshabilitados (`v83_cierre_test.dart`).
18. **¿Cómo protege la API los datos entre organizaciones?** `JornadaApi.cs` exige Bearer SHA-256 en tiempo constante, filtra por `(org, finca)` y aplica `CanWrite(role, type)` (`401/403` verificados en `jornada_api_test.dart`).
19. **¿Qué sucede al cerrar sesión?** `JornadaSync.salir()` cancela el temporizador, limpia token/estado en memoria y mantiene `vinculo_jornada` para impedir vincular otra cuenta sobre la misma finca (`v83_cierre_test.dart`).
20. **¿Está deshabilitado el controlador antiguo sin autenticación?** Sí. En `Program.cs` solo se mapea en `Development` cuando `LegacyLab` es explícitamente `true`.
21. **¿Por qué SQLite y PostgreSQL juntos?** SQLite sostiene la operación sin señal en cada teléfono; PostgreSQL centraliza los registros autorizados vía ASP.NET Core.
22. **¿Por qué Flutter BLoC + UI declarativa?** Eventos explícitos (`CrearEntregaEvent`, `RegistrarControlCalidadEvent`) pasan por casos de uso y repositorios; los nuevos estados redibujan solo las vistas suscritas (`acopio_bloc.dart`).
23. **¿Dónde se usa Clean Architecture?** `domain/` contiene modelos y casos de uso sin imports de UI/SQLite; `data/` implementa Drift/HTTP; `presentation/` consume BLoC (`mobile_app/lib/`).
24. **¿Qué tarea pesada corre en `Isolate.run()`?** `ImportarPlanillaRutaUseCase.validarEnSegundoPlano` valida lotes CSV/JSON (y `cartografia.dart` verifica archivos MBTiles) sin bloquear la UI.
25. **¿Un `Future` evita bloquear la pantalla?** No. Trabajo intensivo de CPU en el isolate principal congela frames; por eso se delega a `Isolate.run()`.
26. **¿Dónde se usan `Streams`?** `SincronizacionStreamService` expone un `StreamController.broadcast` para actualizar el estado de la cola en vivo (`sincronizacion_stream_test.dart`).
27. **¿Cómo diferencia la app guardado local vs servidor?** `EstadoBadge.sync` muestra `"Guardado en el teléfono"` mientras está pendiente y `"Recibido por el centro"` solo tras confirmación HTTP `200`.
28. **¿Qué ocurre si el servidor guarda pero se pierde la respuesta?** El reintento envía el mismo UUID; el servidor conserva 1 registro y el cliente confirma `"Recibido por el centro"` (`v83_cierre_test.dart`).
29. **¿Cómo se resuelven conflictos `409`?** `JornadaSync._comparar` detecta revisiones distintas, avisa `"Hay una diferencia que revisar"` y archiva ambas versiones en `decisiones_entrega` antes de aplicar la elección.
30. **¿Qué ocurre si la red cae repetidamente?** `JornadaSync.calcularEsperaReintento` duplica la espera (`30 s → 60 s → 120 s → 240 s → 300 s`) y la reinicia tras éxito o `401/403` (`v82_estabilizacion_test.dart`).
31. **¿La app sincroniza si Android la cierra por completo?** No se promete ejecución inmediata cuando Android detiene el proceso; reintenta al abrir, reanudar o recuperar red.
32. **¿Cómo se manejan pantallas de 320 px y texto 2.0×?** `EntregaFormScreen` y `ControlCalidadFormScreen` usan `LayoutBuilder` para pasar `Temperatura`/`Densidad` de `Row` a `Column` cuando `maxWidth < 390` o `textScaler > 1.15` (`v83_cierre_test.dart`).
33. **¿Por qué se ve mejor el botón `"Revisar y guardar"` en modo oscuro?** V8.2/V8.3 agregó `elevatedButtonTheme` en `AppTheme.lightTheme` y `AppTheme.darkTheme` (`app_theme.dart`).
34. **¿Migrar esquema y sincronizar son lo mismo?** No. Migrar adapta tablas locales (`AppDatabase.onUpgrade` `v2→v5`); sincronizar intercambia datos entre dispositivos y servidor (`migracion_copia_test.dart` vs `jornada_api_test.dart`).
35. **¿Se borra la BD del usuario si falla una migración?** No. Las migraciones corren de forma transaccional y jamás recrean tablas con datos existentes (`v83_cierre_test.dart`).
36. **¿Qué hace Active Recall?** Permite responder preguntas técnicas de lechería, revelar respuesta y autoevaluarse guardando progreso en SQLite (`active_recall_bloc.dart`).
37. **¿Cómo funciona el clima sin internet?** `ClimaService` guarda respuestas Open-Meteo en caché y marca lecturas vencidas a partir de 6 horas (`clima_service.dart`).
38. **¿Qué hace la cámara y qué no hace?** Guarda evidencias de animales/recibos y asiste con QR/OCR sujeto a confirmación manual; no emite diagnósticos médicos (`CamaraCampo.kt`).
39. **¿Qué pasa si el teléfono no tiene GPS o se niega permiso?** Se permite medir parcelas tocando vértices y registrar datos manualmente; los permisos se piden bajo demanda (`AndroidManifest.xml`, `Herramientas.kt`).
40. **¿Por qué hay que probar Release firmado y no solo Debug?** R8 (`isMinifyEnabled`) e `isShrinkResources` pueden alterar el binario final y la firma Debug no sirve para actualización/distribución (`build.gradle.kts`, `distribucion09.py`).
