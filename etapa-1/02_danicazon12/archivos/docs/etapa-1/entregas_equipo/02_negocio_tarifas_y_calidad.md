# Negocio, Tarifas en Bs., Calidad y Verificación Activa — AcopioPro Tarija (Etapa 1)

**Responsable:** `@danicazon12`  
**Propósito:** Formalizar las reglas económicas (control de gastos/mermas en Bolivianos), los criterios sanitarios de aceptación/rechazo y el flujo de Verificación Activa de Inocuidad en Campo.

---

## 1. Control Económico y Pérdidas Evitadas (`Bs.`)
- **Tarifas configurables por convenio (`RM 175/2026`):** Al operar bajo libre negociación de precios en Bolivia, cada asociación define en catálogo local su `precio_base_bs` por litro y `bono_frio_bs` para leche recibida en cadena de frío óptima (`<= 4,0 °C`).
- **Prevención de pérdida crítica en cisterna (`2.000 L`):** Detectar y rechazar en finca un bidón alterado de 40 L evita contaminar la cisterna completa de `2.000 L`, protegiendo el ingreso de toda la ruta.
- **Conciliación de mermas:** `Merma (L) = Litros_campo - Litros_confirmados_planta`; `Merma (%) = (Merma / Litros_campo) × 100`.
- **Liquidación transparente:** `Monto_estimado_Bs = Litros_aprobados × (precio_base_bs + bono_frio_si_aplica)`. Las entregas rechazadas quedan auditadas con motivo obligatorio y monto `0 Bs.`.

## 2. Reglas Sanitarias de Aceptación y Rechazo
| Parámetro | Criterio óptimo / aceptable | Acción ante desviación |
|---|---|---|
| **Temperatura (cadena de frío)** | Óptimo `<= 4,0 °C` (bono) · Aceptable `<= 6,0 °C` | Alerta `> 8,0 °C` (activa protocolo interactivo); rechazo obligatorio `> 10,0 °C` con motivo. |
| **Prueba de alcohol al 72 %** | Sin coagulación (aprobada) | Coagulación: rechazo inmediato obligatorio para impedir acidificación de la cisterna. |
| **Densidad lactométrica (15 °C)** | Normal `1,028` a `1,033 g/mL` | Fuera de rango: marca observación administrativa de revisión. |
| **Envase sanitario** | Acero inoxidable o aluminio grado alimenticio | Prohibidos bidones plásticos reciclados o de agroquímicos. |

## 3. Flujo de Verificación Activa de Inocuidad en Campo
1. **Disparador de alerta:** Al detectarse temperatura `> 8,0 °C` o prueba de alcohol negativa en finca, la app pausa el guardado.
2. **Evocación operativa:** Solicita al operario recordar el umbral sanitario y la acción correcta **antes** de mostrar la norma técnica oficial.
3. **Contraste y decisión auditable:** Muestra la norma oficial, registra la decisión y actualiza localmente el historial de dominio sanitario para reforzar puntos críticos en operarios nuevos.
