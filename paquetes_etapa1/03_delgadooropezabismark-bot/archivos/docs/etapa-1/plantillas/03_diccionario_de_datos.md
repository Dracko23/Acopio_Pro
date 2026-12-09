# Diccionario de Datos — AcopioPro Tarija (Etapa 1)

**Responsable:** `delgadooropezabismark-bot`  
**Referencia gráfica:** [`../diagramas/04_esquema_fisico_bd.png`](../diagramas/04_esquema_fisico_bd.png)

---

## 1. Catálogo de Tablas del Esquema

| Tabla | Clave Primaria | Claves Foráneas y Regla | Propósito comercial |
|---|---|---|---|
| `rutas_acopio` | `id` (UUID) | — | Define recorridos, horarios y zonas de cobertura rural. |
| `productores` | `id` (UUID) | `ruta_acopio_id` (`RESTRICT`) | Padrón de productores con `codigo_productor` único y `comunidad` administrable. |
| `recolectores` | `id` (UUID) | — | Operarios móviles y responsables de vehículo de ruta. |
| `centros_acopio` | `id` (UUID) | — | Plantas o tanques comunitarios con capacidad y temperatura objetivo. |
| `entregas_leche` | `id` (UUID) | `productor_id` (`RESTRICT`), `recolector_id` (`RESTRICT`) | Registro central offline de cada entrega (`codigo_lote` único, litros, envase, `estado_sync`). |
| `controles_calidad` | `id` (UUID) | `entrega_leche_id` (`CASCADE`) | Evaluación sanitaria compuesta (`1:1..*`) por entrega con motivo obligatorio en rechazos. |
| `detalles_recepcion_planta` | `id` (UUID) | `entrega_leche_id` (`CASCADE`), `centro_acopio_id` (`RESTRICT`) | Conciliación N:M entre campo y planta para control real de mermas. |
| `liquidaciones_periodo` | `id` (UUID) | `productor_id` (`RESTRICT`) | Consolidación quincenal/mensual de litros aprobados para pago transparente. |

## 2. Índices Planificados
- `idx_entregas_lote` en `entregas_leche (codigo_lote)` — búsqueda instantánea por trazabilidad.
- `idx_entregas_sync` en `entregas_leche (estado_sync)` — selección rápida de cola pendiente de envío.
- `idx_prod_codigo` en `productores (codigo_productor)` — validación de unicidad y búsqueda.
- `idx_prod_comunidad` en `productores (comunidad)` — reportes y filtros por comunidad productiva.
- `idx_controles_entrega` en `controles_calidad (entrega_leche_id)` — carga rápida de historial de calidad.

## 3. Convenciones de Integridad
- Todas las tablas emplean **UUID v4** generados en el dispositivo para prevenir colisiones en modo offline.
- Toda tabla sincronizable incluye `estado_sync` (`PENDIENTE`, `SINCRONIZADO`, `CONFLICTO`) y `fecha_actualizacion` en formato UTC.
