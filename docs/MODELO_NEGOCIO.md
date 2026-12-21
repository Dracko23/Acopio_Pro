# Modelo de Negocio, Cadena de Valor y Procesos (AS-IS / TO-BE)

> **Nota metodológica:** Este documento combina hechos verificables de la cadena láctea de Tarija (`INVESTIGACION_TARIJA.md`) con **hipótesis de producto** por validar en campo. **No representa un modelo comercial validado con clientes pagos.**

## 1. Cadena de valor agroindustrial (Valle Central de Tarija)

```mermaid
flowchart LR
  IN["Insumos (forraje, agua, sanidad)"] --> PR["Producción en finca (ordeño diario)"]
  PR --> AC["Acopio y ruta (recolección y enfriamiento)"]
  AC --> CA["Control de calidad y rechazo"]
  CA --> TR["Industria / Quesería artesanal"]
  TR --> CO["Liquidación, cobro y comercialización"]
```

## 2. Mapa de actores
- **Pequeño productor / familia rural** (San Lorenzo, Cercado Rural, Padcaya)
- **Recolector / acopiador de ruta**
- **Centro de acopio / asociación lechera**
- **Quesería artesanal / emprendimiento**
- **Administrador de organización**
- **Entidades de soporte y norma:** PRO-BOLIVIA / Fondo PROLECHE, SENASAG, SENAMHI, INE, MDRyT.

## 3. Proceso AS-IS vs TO-BE (resumen)
- **AS-IS (hipótesis a contrastar en campo):** registros en cuaderno o WhatsApp, pérdida de comprobantes al no haber señal 4G, diferencias de litros al momento de liquidar y ausencia de historial de costos por litro.
- **TO-BE (propuesto con LactoRuta V9.0):** registro local instantáneo en SQLite (`v5`), separación entre declaración y recepción verificada, motivo obligatorio en rechazos, liquidación exacta en bolivianos, quesería conectada al volumen libre y sincronización automática al recuperar señal (ver diagramas BPMN editables en [docs/diagramas/v90/10_as_is.bpmn](diagramas/v90/10_as_is.bpmn), [11_to_be.bpmn](diagramas/v90/11_to_be.bpmn), [23_lotes.bpmn](diagramas/v90/23_lotes.bpmn) y [24_conflicto.bpmn](diagramas/v90/24_conflicto.bpmn)).

## 4. Business Model Canvas (hipótesis académica)

| Bloque | Descripción (académico / hipótesis) |
|---|---|
| **Propuesta de valor** | Conciliar cada litro y cada boliviano sin depender de señal 4G, con interfaz sencilla y asistente local `LactoIA` sin costo de APIs. |
| **Segmentos** | Pequeños productores lecheros, asociaciones/centros de acopio, queserías artesanales y nuevos emprendimientos rurales. |
| **Canales** | Distribución directa por APK, alianzas con asociaciones/universidades (UPDS) y talleres de capacitación comunitaria. |
| **Relación con clientes** | Soporte guiado, lenguaje rural, modo sencillo y capacitación Active Recall offline. |
| **Fuentes de ingreso (hipótesis futura)** | Licencia institucional/asociativa para panel web + hosting seguro PostgreSQL; **app base gratuita offline para pequeños productores**. |
| **Recursos clave** | Base técnica Flutter/Drift/.NET/PG, biblioteca agropecuaria verificada y red de soporte técnico local. |
| **Actividades clave** | Mantenimiento de sincronización/seguridad, validación en campo (piloto 7 días) y actualización de contenido normativo. |
| **Socios clave** | Asociaciones lecheras de Tarija, universidades, técnicos veterinarios y entidades públicas de datos abiertos. |
| **Estructura de costos** | Servidor HTTPS + respaldos PostgreSQL, soporte técnico local y pruebas en dispositivos Android reales. |

## 5. Viabilidad, riesgos y adopción progresiva

| Dimensión | Evaluación realista (sin cifras inventadas) |
|---|---|
| **Técnica** | Viable en laboratorio: stack abierto/gratuito (Flutter, Drift/SQLite, ASP.NET Core 9, PostgreSQL), sin dependencias de IA pagas. Pendiente validar Android económicos y Doze. |
| **Económica** | Costo por productor reducido en modo offline (sin servidor obligatorio). Sostenibilidad futura depende de acuerdos asociativos/institucionales (aún sin contratos ni ingresos reales). |
| **Operativa** | Requiere capacitación inicial presencial, lenguaje sencillo y acompañamiento en el centro de acopio para adoptar el código de lote y motivo de rechazo. |
| **Social y territorial** | Responde a brechas documentadas en conectividad rural (INE Censo 2024: 53,9 % hogares rurales con internet). Beneficia a pequeños productores, recolectores, queserías y centros. |

- **Riesgos principales:** resistencia al cambio desde papel, pérdida o cambio de teléfono sin cuenta de respaldo, errores de digitación en campo y ausencia de conectividad para soporte remoto.
- **Adopción progresiva:** (1) piloto controlado de 7 días con 1–2 fincas voluntarias en modo paralelo al cuaderno; (2) incorporación del centro de acopio con servidor HTTPS y respaldos diarios; (3) expansión gradual a queserías y asociaciones del Valle Central.
- **ODS 8 y 9:** Trabajo decente y crecimiento económico (trazabilidad verificable de pagos/rechazos) e industria, innovación e infraestructura (infraestructura móvil resiliente sin conexión). **No se declaran impactos cuantitativos hasta medir un piloto real.**
