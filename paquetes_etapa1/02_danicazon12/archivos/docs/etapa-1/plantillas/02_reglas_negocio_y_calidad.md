# Reglas de Negocio y Control de Calidad — AcopioPro Tarija (Etapa 1)

**Responsable:** `@danicazon12`  
**Propósito:** Establecer las reglas operativas que rigen la recepción, trazabilidad, rechazo y conciliación de mermas en el acopio lechero de Tarija.

---

## 1. Reglas de Trazabilidad y Registro
- **RN-01 (Código único de lote):** Toda entrega genera un identificador único `TAR-YYYYMMDD-NNN` que enlaza productor, comunidad, operario, control de calidad y recepción en planta.
- **RN-02 (Volumen válido):** Toda entrega debe registrar una cantidad estrictamente mayor a `0 L` y dentro del límite operativo del envase.
- **RN-03 (Envases sanitarios):** Solo se admiten bidones de acero inoxidable, aluminio de grado alimenticio o tanques enfriadores sanitarios; quedan prohibidos bidones plásticos reciclados o de agroquímicos.
- **RN-04 (Estado de sincronización):** Todo registro capturado sin señal se guarda con `estado_sync = PENDIENTE` y fecha UTC hasta confirmar su envío en etapas posteriores.

## 2. Parámetros de Referencia de Calidad en Origen
> *Nota técnica:* Los umbrales listados actúan como criterios de referencia de diseño y deberán validarse con el reglamento interno de cada asociación y normativa sanitaria vigente antes del despliegue productivo.

| Parámetro | Rango óptimo / aceptable | Acción ante desviación |
|---|---|---|
| **Temperatura (cadena de frío)** | Óptimo `<= 4,0 °C` · Aceptable `<= 6,0 °C` | Alerta operativa `> 8,0 °C`; rechazo obligatorio `> 10,0 °C` con motivo documentado. |
| **Prueba de alcohol (72 %)** | Sin coagulación (aprobada) | Si coagula, rechazo inmediato obligatorio para evitar acidificar el tanque o cisterna. |
| **Densidad (15 °C)** | Referencia `1,028` a `1,033 g/mL` | Valores fuera de rango se marcan para revisión y observación administrativa. |

## 3. Control de Mermas y Pérdidas Económicas
- **Fórmula de merma en planta:** `Merma (L) = Litros_campo - Litros_confirmados_planta`; `Merma (%) = (Merma / Litros_campo) × 100`.
- **Prevención de pérdida crítica:** Separar a tiempo un bidón rechazado en origen evita contaminar toda la carga recolectada durante la ruta.
- **Transparencia en liquidaciones:** Únicamente las entregas aprobadas integran el cálculo de liquidación quincenal, dejando constancia auditable de cada rechazo y su motivo.
