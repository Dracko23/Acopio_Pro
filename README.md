# AcopioPro Tarija

**Plataforma digital offline-first para la gestión integral de acopio agroindustrial en comunidades productivas de Tarija.**

> **Estado actual del proyecto:** **Etapa 1 — Diseño, Planificación y Arquitectura**  
> *(En esta etapa se consolida el análisis del negocio, los requisitos, el modelado de datos y la arquitectura del sistema antes de iniciar la implementación de software.)*

---

## Propuesta de valor comercial

En las rutas rurales de acopio del Valle Central de Tarija (San Lorenzo, Cercado y proyección adaptable hacia Uriondo y otras zonas productivas), la recolección se ejecuta en horarios de madrugada y con cobertura móvil intermitente. Los registros en papel o mensajería informal ocasionan:

- **Mermas no conciliadas** entre el volumen recibido en finca y el volumen confirmado en centro de acopio o planta.
- **Pérdidas por calidad en origen** cuando lotes alterados no se detectan antes de mezclarse con el resto de la carga.
- **Errores en liquidaciones quincenales**, generando reclamos con los productores por falta de trazabilidad por lote.
- **Interrupción operativa sin señal 4G**, impidiendo utilizar sistemas web tradicionales en campo.

**AcopioPro Tarija** aborda estos problemas mediante un diseño **offline-first** modular y adaptable a distintas comunidades y asociaciones productivas, priorizando control de calidad en origen, trazabilidad por lote y respaldo transparente para liquidaciones.

---

## Hoja de ruta por etapas de ingeniería

| Etapa | Enfoque | Estado |
|---|---|---|
| **Etapa 1** | Diseño, Planificación, Modelado y Arquitectura (`etapa-1`) | En curso |
| **Etapa 2** | Base de datos local offline-first y núcleo móvil operativo | Planificada |
| **Etapa 3** | Sincronización diferida, control de mermas y conciliación en planta | Planificada |
| **Etapa 4** | Liquidaciones transparentes, reportes administrativos y despliegue comercial | Planificada |

---

## Equipo de desarrollo

| N.º | Colaborador GitHub | Rol principal |
|---:|---|---|
| 1 | `@Dracko23` | Líder de Proyecto y Arquitecto de Software |
| 2 | `@JosueLopez21` | Requisitos Funcionales y Experiencia de Usuario (UX) |
| 3 | `@danicazon12` | Reglas de Negocio y Criterios de Calidad Agroindustrial |
| 4 | `delgadooropezabismark-bot` | Modelado y Diccionario de Datos |
| 5 | `@vladimir865` | Gestión de Riesgos, Planificación y Aseguramiento Documental |

---

## Estructura de ramas

- **`main`:** versión oficial y estable aprobada por el líder del proyecto.
- **`develop`:** rama de integración general entre etapas.
- **`etapa-1`:** rama de trabajo de la **Etapa 1 — Diseño, Planificación y Arquitectura** (base para los Pull Requests del equipo).
