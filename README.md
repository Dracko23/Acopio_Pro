# AcopioPro Tarija

**Solución digital comercial offline-first para la gestión integral de acopio agroindustrial, control de calidad en origen, conciliación de mermas y liquidaciones transparentes en comunidades productivas de Tarija.**

> **Fase vigente:** **Etapa 1 — Diseño, Planificación y Arquitectura**  
> *(En esta fase el repositorio consolida el diseño comercial, los requisitos, la arquitectura del sistema y los diagramas editables antes de iniciar la implementación de software en la Etapa 2.)*

---

## 1. Problema de negocio y control económico

Las asociaciones y centros de acopio en el **Valle Central de Tarija** (San Lorenzo, Cercado y proyección adaptable hacia Uriondo, Padcaya y otras zonas productivas) operan en rutas rurales de madrugada con cobertura móvil nula o intermitente. Gestionar el acopio en cuadernos de papel o mensajería informal provoca pérdidas concretas:

| Problema operativo | Gasto o pérdida controlada | Solución de AcopioPro Tarija |
|---|---|---|
| **Mermas no conciliadas** | Diferencias de volumen entre lo anotado en finca y lo confirmado en tanque de planta sin respaldo auditable. | Trazabilidad por código único de lote (`TAR-YYYYMMDD-NNN`) vinculando entrega de campo con recepción en planta (`detalles_recepcion_planta`). |
| **Contaminación de cisterna por calidad** | Mezclar un bidón alterado (temperatura elevada o prueba de alcohol positiva) puede arruinar toda la carga de la ruta. | Control de calidad obligatorio por entrega en origen y registro documentado de motivo ante rechazos. |
| **Errores en liquidaciones quincenales** | Reclamos de productores y horas administrativas de reproceso por registros perdidos o ilegibles. | Historial estructurado por productor, comunidad, volumen aprobado y calificación de calidad. |
| **Fallos operativos sin señal 4G** | Las aplicaciones web tradicionales se bloquean en ruta rural y obligan a duplicar trabajo. | Arquitectura **offline-first** con almacenamiento local persistente y sincronización diferida al recuperar señal. |

---

## 2. Adaptabilidad a distintas comunidades productivas

El diseño de datos no fija comunidades ni rutas de manera rígida:
- **`comunidades`** y **`rutas_acopio`** se modelan como catálogos administrables (San Lorenzo, Cercado, Uriondo y nuevas zonas productivas).
- La estructura admite múltiples centros de acopio y recepción parcial o consolidada en tanques, escalando desde una asociación comunitaria hasta una operación agroindustrial multi-ruta.

---

## 3. Entregables de la Etapa 1 (`docs/etapa-1/`)

Toda la documentación de diseño y planificación se centraliza en [`docs/etapa-1/`](docs/etapa-1/README.md):

- **Diagramas de arquitectura y modelado ([`docs/etapa-1/diagramas/`](docs/etapa-1/diagramas/)):**
  1. [`01_actores_casos_uso.png`](docs/etapa-1/diagramas/01_actores_casos_uso.png) — Actores del negocio y casos de uso principales.
  2. [`02_modelo_conceptual_er.png`](docs/etapa-1/diagramas/02_modelo_conceptual_er.png) — Modelo conceptual Entidad-Relación.
  3. [`03_diagrama_clases_uml.png`](docs/etapa-1/diagramas/03_diagrama_clases_uml.png) — Diagrama de clases UML de dominio.
  4. [`04_esquema_fisico_bd.png`](docs/etapa-1/diagramas/04_esquema_fisico_bd.png) — Esquema físico relacional (SQLite local + sincronización futura).
  5. [`05_arquitectura_offline_first.png`](docs/etapa-1/diagramas/05_arquitectura_offline_first.png) — Arquitectura comercial offline-first por capas.
  6. [`Diagramas_AcopioPro.drawio`](docs/etapa-1/diagramas/Diagramas_AcopioPro.drawio) — Archivo fuente multipágina editable en [draw.io / diagrams.net](https://app.diagrams.net/).
- **Documentos de planificación del equipo ([`docs/etapa-1/plantillas/`](docs/etapa-1/plantillas/)):** aportes individuales integrados mediante Pull Request hacia `develop`.

---

## 4. Equipo y ramas personales

| Colaborador GitHub | Rama personal (desde `develop`) | Responsabilidad en Etapa 1 | Archivo asignado |
|---|---|---|---|
| `@Dracko23` *(Líder)* | `Mauricio-Aramayo` | Arquitectura, 5 diagramas PNG + `.drawio`, estructura base y revisión de PRs | `README.md`, `docs/etapa-1/diagramas/*` |
| `@JosueLopez21` | `Josue-Lopez` | Requisitos Funcionales y Flujos UX | `docs/etapa-1/plantillas/01_requisitos_y_flujos_ux.md` |
| `@danicazon12` | `Dani-Cazon` | Reglas de Negocio y Calidad Agroindustrial | `docs/etapa-1/plantillas/02_reglas_negocio_y_calidad.md` |
| `delgadooropezabismark-bot` | `Bismark-Delgado` | Diccionario y Modelo de Datos | `docs/etapa-1/plantillas/03_diccionario_de_datos.md` |
| `@vladimir865` | `Vladimir-865` | Gestión de Riesgos y Cronograma | `docs/etapa-1/plantillas/04_matriz_riesgos_y_cronograma.md` |

---

## 5. Flujo oficial de ramas y trabajo colaborativo

```text
Rama personal (Nombre-Apellido) ──PR──▶ develop (integración protegida) ──PR──▶ main (estable protegida)
```

- **`main`:** rama oficial protegida e intocable; únicamente recibe versiones aprobadas desde `develop` mediante Pull Request autorizado por `@Dracko23`.
- **`develop`:** rama protegida de integración del equipo; recibe todos los Pull Requests desde las ramas personales.
- **Ramas personales:** cada integrante trabaja únicamente en su rama personal creada desde `develop`:

```bash
# 1. Clonar el repositorio por HTTPS
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro

# 2. Actualizar develop y crear tu rama personal
git switch develop
git pull origin develop
git switch -c <Tu-Rama-Personal>

# 3. Incorporar solo tu archivo, revisar git status y subir
git status
git add docs/etapa-1/plantillas/<tu-archivo>.md
git commit -m "docs(etapa-1): agrega <descripción de tu aporte>"
git push -u origin <Tu-Rama-Personal>
```

Luego abrir Pull Request en GitHub con **Base: `develop`** ← **Compare: `<Tu-Rama-Personal>`** y revisor **`@Dracko23`**.
