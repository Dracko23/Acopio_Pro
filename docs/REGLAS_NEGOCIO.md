# Reglas de Negocio (RN) — LactoRuta Tarija V9.0

Reglas verificadas en el dominio (`mobile_app/lib/domain/`), repositorios SQLite y servidor ASP.NET Core (`JornadaApi.cs`).

- **RN-001 (Separación de producción y seguimiento individual):** las mediciones por vaca (`mediciones_hato`) no se suman al volumen colectivo (`registros_ordeno`).
- **RN-002 (Reserva de litros):** una declaración vigente descuenta su volumen de `saldo_ordeno`; anularla antes de la recepción libera ese volumen sin borrar el historial (`estado = 'ANULADA'`).
- **RN-003 (Declaración no genera deuda):** `entregas_declaradas` nunca crea `liquidaciones_entregas` ni saldo por cobrar.
- **RN-004 (Rechazo incluido en entrega):** con `30 L` ordeñados, `25 L` declarados y `2 L` rechazados, quedan `5 L` libres para finca/quesería (`30 - 25 = 5`), y solo `23 L` son liquidables.
- **RN-005 (Motivo obligatorio de rechazo):** todo rechazo parcial o total exige causa verificada de al menos 5 caracteres.
- **RN-006 (Precio pendiente):** si el precio no fue acordado, los litros se conservan sin inventar deuda.
- **RN-007 (Liquidación única sobre aceptados):** no se liquida más de los litros aceptados ni dos veces la misma entrega (`DomainValidationException`). En RC2, `crearLiquidacionEntrega` inicia en `LIQUIDADO` (*«Liquidada · pendiente de pago»*), nunca como *«Pendiente de liquidación»*.
- **RN-008 (Cobro único y sin sobrepago):** `movimientos_pago` impide duplicar `referencia_comprobante` por liquidación y rechaza montos superiores al saldo pendiente. Tanto `Cobros` como `LactoIA` calculan `totalEsperadoCentavos`, `totalPagadoCentavos`, `saldoPendienteCentavos` y `estadoEfectivo` en **centavos enteros** para evitar deriva y contradicciones.
- **RN-009 (Transformación en quesería):** solo consume leche libre de `saldo_ordeno`; la venta de lote se cobra en un solo pago confirmado (`cobros_venta`).
- **RN-010 (Evidencia sanitaria real):** nunca se muestra `"Sano"` o `"Libre de mastitis"` sin un evento `MASTITIS_CMT` realizado y fechado; en ausencia se muestra `"Sin evaluación registrada"`.
- **RN-011 (Denegación por defecto):** sin `productorId` ni rol remoto autorizado multi-finca, no se exponen fincas, saldos, PDFs ni formularios de escritura.
- **RN-012 (Aislamiento en LactoIA):** `ResumenFinca` filtra todas las colecciones por `finca` incluso para un administrador; rechaza SQL arbitrario, borrados y consultas de otras fincas.
- **RN-013 (Confirmación humana en acciones IA):** toda intención de escritura detectada por texto/voz solo prepara un formulario o borrador; nunca modifica SQLite sin confirmación explícita.
- **RN-014 (Sincronización idempotente):** un registro se considera `"Recibido por el centro"` solo tras HTTP `200` y actualización de `revisiones_jornada`.
- **RN-015 (Conflictos `409`):** ambas versiones se archivan en `decisiones_entrega`; si la declaración ya fue recibida o anulada en el servidor, solo se permite aceptar la versión cerrada.
- **RN-016 (Origen de datos climáticos y de suelo):** se distingue explícitamente medición del usuario, análisis de laboratorio, pronóstico/modelo (`Open-Meteo` / `ERA5`) y copia vencida (`>= 6 h`).
- **RN-017 (Simulador aislado):** los escenarios de `"Quiero comenzar"` / `SimuladorCampo` nunca escriben en `registros_ordeno`, `entregas_leche` ni `liquidaciones_entregas`.
- **RN-018 (Sin diagnósticos veterinarios automáticos):** ni cámara ni `LactoIA` emiten diagnósticos médicos ni reemplazan análisis de laboratorio o veterinarios.
