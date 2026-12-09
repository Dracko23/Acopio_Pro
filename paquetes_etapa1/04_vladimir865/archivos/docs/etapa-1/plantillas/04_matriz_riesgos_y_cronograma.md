# Matriz de Riesgos y Plan de Trabajo — AcopioPro Tarija (Etapa 1)

**Responsable:** `@vladimir865`  
**Alcance:** Identificación preventiva de riesgos técnicos y operativos + cronograma estructurado por etapas de ingeniería.

---

## 1. Matriz de Riesgos (Probabilidad × Impacto)

| ID | Riesgo | Probabilidad | Impacto | Nivel | Mitigación prevista en el diseño |
|---|---|---|---|---|---|
| **R-01** | Rutas rurales sin cobertura 4G bloquean el registro | Alta | Alto | **Crítico** | Arquitectura 100 % offline-first sobre SQLite local con cola diferida (`estado_sync`). |
| **R-02** | Mezcla accidental de leche ácida o caliente en cisterna | Alta | Alto | **Crítico** | Control de calidad obligatorio por entrega con bloqueo ante rechazo sin motivo. |
| **R-03** | Diferencias de volumen (mermas) entre finca y planta | Media | Alto | **Alto** | Trazabilidad por código de lote único y conciliación en `detalles_recepcion_planta`. |
| **R-04** | Pérdida de datos por cierre inesperado o batería baja | Media | Alto | **Alto** | Transacciones atómicas inmediatas en disco local sin depender de memoria volátil. |
| **R-05** | Duplicación de registros al sincronizar múltiples teléfonos | Media | Alto | **Alto** | Claves primarias UUID v4 e inserción idempotente (`upsert`) en el servidor central. |
| **R-06** | Rigidez territorial al sumar nuevas comunidades de Tarija | Baja | Medio | **Medio** | Catálogo flexible de `comunidades` y `rutas_acopio` administrables sin cambios de código. |
| **R-07** | Conflictos de integración Git entre los 5 integrantes | Media | Medio | **Medio** | Ramas individuales por archivo exclusivo, `CODEOWNERS` y revisión obligatoria en PR. |

## 2. Cronograma Maestro por Etapas

| Etapa | Entregables principales | Criterio de cierre |
|---|---|---|
| **Etapa 1 — Diseño y Planificación** | Visión comercial, 5 diagramas PNG + `.drawio`, requisitos, reglas de negocio, diccionario de datos y riesgos | PRs de los 4 colaboradores aprobados e integrados en `etapa-1 → develop → main` |
| **Etapa 2 — Núcleo Móvil Offline** | Base SQLite local, CRUD de entregas/productores, control de calidad en origen e interfaz comercial limpia | Compilación limpia, persistencia verificada tras reinicio y pruebas automatizadas |
| **Etapa 3 — Sincronización y Planta** | API REST, PostgreSQL central, sincronización idempotente y conciliación de mermas por tanque | Envío `PENDIENTE → SINCRONIZADO` verificado de punta a punta |
| **Etapa 4 — Liquidaciones y Reportes** | Liquidaciones quincenales por productor, comprobantes y panel gerencial | Validación de reportes y preparación comercial piloto |
