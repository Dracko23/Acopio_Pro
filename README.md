# AcopioPro Tarija

**Solución digital comercial offline-first para la gestión integral de acopio agroindustrial, control de calidad en origen, conciliación de mermas y liquidaciones transparentes en comunidades productivas de Tarija.**

> **Fase vigente:** **Etapa 1 — Diseño, Planificación y Arquitectura** (rama `etapa-1`)  
> *(En esta fase el repositorio contiene únicamente el diseño comercial, la arquitectura del sistema, los diagramas editables y las plantillas de planificación. La implementación de código móvil y backend se ejecutará en etapas posteriores.)*

---

## 1. Problema de negocio y control de pérdidas

Las asociaciones y centros de acopio en el **Valle Central de Tarija** (San Lorenzo, Cercado y zonas productivas como Uriondo, Padcaya o Méndez) operan en rutas rurales de madrugada con cobertura móvil nula o intermitente. Gestionar el acopio en cuadernos de papel o mensajería informal genera impactos económicos directos:

| Problema operativo | Impacto en gastos y pérdidas | Respuesta de AcopioPro Tarija |
|---|---|---|
| **Mermas no conciliadas** | Diferencias de volumen entre lo anotado en finca y lo confirmado en tanque de planta sin respaldo auditable. | Trazabilidad por código único de lote (`TAR-YYYYMMDD-NNN`) vinculando entrega de campo con recepción en planta. |
| **Contaminación de carga por calidad** | Mezclar un lote alterado (temperatura elevada o prueba de alcohol positiva) puede arruinar toda la cisterna del recorrido. | Control de calidad obligatorio por entrega en origen y registro documentado de motivo ante rechazos. |
| **Errores en liquidaciones quincenales** | Reclamos de productores y horas administrativas de reproceso por registros extraviados o ilegibles. | Historial estructurado por productor, comunidad, fecha, volumen y calificación de calidad. |
| **Fallos sin conectividad 4G** | Las aplicaciones web tradicionales se bloquean en ruta rural. | Arquitectura **offline-first** con almacenamiento local persistente y sincronización diferida al recuperar señal. |

---

## 2. Adaptabilidad a distintas comunidades productivas

El diseño de datos no fija comunidades ni rutas de forma rígida:
- **`comunidades`** y **`rutas_acopio`** se modelan como catálogos administrables (San Lorenzo, Cercado, Uriondo y nuevas zonas del departamento).
- La estructura soporta múltiples centros de acopio y recepción parcial o consolidada en tanques (`detalles_recepcion_planta`), permitiendo escalar desde una asociación comunitaria hasta una operación agroindustrial multi-ruta.

---

## 3. Arquitectura y entregables de la Etapa 1

Toda la documentación técnica de esta fase se centraliza en [`docs/etapa-1/`](docs/etapa-1/README.md):

- **Diagramas de ingeniería ([`docs/etapa-1/diagramas/`](docs/etapa-1/diagramas/)):**
  1. [`01_actores_casos_uso.png`](docs/etapa-1/diagramas/01_actores_casos_uso.png) — Actores del negocio y casos de uso principales.
  2. [`02_modelo_conceptual_er.png`](docs/etapa-1/diagramas/02_modelo_conceptual_er.png) — Modelo conceptual Entidad-Relación.
  3. [`03_diagrama_clases_uml.png`](docs/etapa-1/diagramas/03_diagrama_clases_uml.png) — Diagrama de clases UML de dominio.
  4. [`04_esquema_fisico_bd.png`](docs/etapa-1/diagramas/04_esquema_fisico_bd.png) — Esquema físico relacional (SQLite local + sincronización futura).
  5. [`05_arquitectura_offline_first.png`](docs/etapa-1/diagramas/05_arquitectura_offline_first.png) — Arquitectura comercial offline-first por capas.
  6. [`Diagramas_AcopioPro.drawio`](docs/etapa-1/diagramas/Diagramas_AcopioPro.drawio) — Archivo fuente multipágina editable en [draw.io / diagrams.net](https://app.diagrams.net/).
- **Espacio para aportes de planificación ([`docs/etapa-1/plantillas/`](docs/etapa-1/plantillas/)):** destino ordenado para los Pull Requests individuales de los 4 colaboradores.

---

## 4. Equipo y responsabilidades (Etapa 1)

| Colaborador GitHub | Rol en Etapa 1 | Rama individual (desde `etapa-1`) | Aporte en `docs/etapa-1/plantillas/` |
|---|---|---|---|
| `@Dracko23` | Líder y Arquitecto de Software | `etapa-1` *(base y revisión)* | Arquitectura, 5 diagramas PNG + `.drawio` y revisión de PRs |
| `@JosueLopez21` | Requisitos y Flujos UX | `docs/etapa1-requisitos-ux` | `01_requisitos_y_flujos_ux.md` |
| `@danicazon12` | Reglas de Negocio y Calidad | `docs/etapa1-reglas-negocio` | `02_reglas_negocio_y_calidad.md` |
| `delgadooropezabismark-bot` | Diccionario y Modelo de Datos | `docs/etapa1-diccionario-datos` | `03_diccionario_de_datos.md` |
| `@vladimir865` | Gestión de Riesgos y Cronograma | `docs/etapa1-riesgos-plan-trabajo` | `04_matriz_riesgos_y_cronograma.md` |

---

## 5. Guía de ramas y flujo colaborativo

```text
rama personal (docs/etapa1-...) ──PR──▶ etapa-1 ──PR──▶ develop ──PR──▶ main
```

1. **Clonar por HTTPS (recomendado):**
   ```bash
   git clone https://github.com/Dracko23/Acopio_Pro.git
   cd Acopio_Pro
   git fetch origin
   git switch etapa-1
   git pull origin etapa-1
   ```
2. **Crear tu rama personal desde `etapa-1`:**
   ```bash
   git switch -c docs/etapa1-<tu-modulo>
   ```
3. **Incorporar solo tus archivos asignados, revisar `git status` y subir:**
   ```bash
   git status
   git add docs/etapa-1/plantillas/<tu-archivo>.md
   git commit -m "docs(etapa-1): agrega <descripción de tu aporte>"
   git push -u origin docs/etapa1-<tu-modulo>
   ```
4. **Abrir Pull Request en GitHub:** **Base: `etapa-1`** ← **Compare: tu rama**, asignando como revisor al líder **`@Dracko23`**.
5. Al cerrar la Etapa 1, el líder integra `etapa-1 → develop → main` mediante Pull Requests revisados.
