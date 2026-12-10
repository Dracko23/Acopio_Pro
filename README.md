# LactoRuta Tarija

> **«Control y trazabilidad de la leche desde el productor hasta el centro de acopio»**

**LactoRuta Tarija** es una solución móvil *offline-first* en desarrollo incremental dentro de la asignatura **Aplicaciones Móviles I (`SIS-0180`)** de la **Universidad Privada Domingo Savio (UPDS) — Sede Tarija**, dirigida por el docente **Ing. Nelson Huanca Victoria**.

---

## 1. Propósito y Problemática que Aborda

El sector lechero de Tarija (con cuencas productivas en San Lorenzo, Cercado, Padcaya y Villa Montes, según reportes institucionales de INE/PROLECHE) enfrenta desafíos operativos en la recolección diaria y el control sanitario de leche cruda. Entre las dificultades que el proyecto busca abordar —diferenciando hechos documentados de supuestos que deberán validarse mediante entrevistas de campo— se encuentran:

- **Registro manual en campo:** dependencia de cuadernos o mensajes informales que dificulta consolidar cantidades por productor *(supuesto por validar mediante entrevista en asociaciones locales)*.
- **Trazabilidad y control de calidad:** necesidad de conservar un historial organizado de litros entregados, controles sanitarios y motivos de observación o rechazo por entrega.
- **Conectividad limitada en zonas rurales:** recorridos de recolección con señal intermitente o nula donde las herramientas que dependen de internet fallan.
- **Base transparente para futuras liquidaciones:** disponibilidad de registros claros y auditables que respalden tanto al productor como al centro de acopio.

---

## 2. Usuarios Previstos

| Actor | Rol dentro del sistema |
|---|---|
| **Productor lechero** | Entrega leche cruda en su comunidad o ruta y requiere claridad sobre litros registrados, observaciones y respaldo de su historial. |
| **Recolector de ruta** | Registra entregas y controles operativos de calidad en campo sin depender de internet. |
| **Responsable de calidad** | Evalúa parámetros sanitarios por entrega, documenta observaciones o rechazos y refuerza criterios técnicos en campo. |
| **Administrador de centro de acopio** | Consolida jornadas, consulta historiales por productor/fecha y prepara la información para etapas posteriores de liquidación. |

---

## 3. Enfoque Offline-First y Evolución Planificada

El sistema se diseña desde la primera etapa para operar localmente sin conexión y escalar progresivamente sin rehacer el modelo de datos:

- **Sin conexión (prioridad Etapa 1 — en construcción colaborativa):** registro local de productores, entregas y controles de calidad en SQLite, validaciones de dominio, consulta/búsqueda/edición/eliminación controlada y marcación de registros con `estadoSync = PENDIENTE` (separado del estado operativo/sanitario de la leche).
- **Con conexión (planificado para Etapas 3–5 — aún no implementado):** sincronización diferida idempotente por `UUID` con servidor remoto, envío de cambios pendientes, recuperación de actualizaciones y respaldos.
- **Integraciones futuras (planificado para Etapas 4–5 — aún no implementado):** fotografía de evidencias y lectura QR mediante cámara, evaluación de instrumentos compatibles, y módulo de liquidaciones.

> **Transparencia de estado:** Este repositorio se desarrolla de forma incremental por etapas académicas. Las funcionalidades de nube, sincronización remota, cámara/QR, sensores externos y liquidaciones corresponden a **etapas futuras** y no están implementadas todavía.

---

## 4. Tecnologías Previstas

| Capa | Tecnología prevista | Estado |
|---|---|---|
| **Aplicación móvil** | Flutter + Dart (Material 3, Android gama media/baja) | En desarrollo (Etapa 1 en `develop` / ramas `feat/*`) |
| **Persistencia local** | SQLite mediante Drift (`UUID`, `PRAGMA foreign_keys = ON`) | Planificado / en integración Etapa 1 |
| **Arquitectura y estado** | UI Declarativa + Flujo Unidireccional de Datos (UDF / BLoC + Equatable) | Planificado / en integración Etapa 1 |
| **Refuerzo operativo** | Active Recall aplicado a criterios de calidad lechera | Planificado / en integración Etapa 1 |
| **Control de versiones** | Git + GitHub con flujo `main` / `etapas` / `develop` / `feat/*` | Activo |
| **Servicios remotos / Cloud** | API REST y sincronización diferida por `UUID` | Previsto para Etapa 3+ |

---

## 5. Estructura General del Repositorio

```text
Acopio_Pro/
├── .github/          # Plantilla de Pull Request y CODEOWNERS
├── .gitignore        # Exclusión de temporales, compilados, SQLite y secretos
├── README.md         # Presentación oficial de LactoRuta Tarija
├── docs/             # Espacio reservado para documentación consolidada
├── etapas/           # Planificación, materiales y paquetes por etapa (en rama etapas / develop)
└── mobile_app/       # Espacio reservado para la aplicación móvil Flutter (en desarrollo en develop)
```

> **Nota sobre la rama `main`:** Esta rama se mantiene intencionalmente limpia como presentación pública y portada técnica del proyecto. Los documentos de planificación, paquetes del equipo y código de cada etapa se gestionan en las ramas `etapas`, `develop` y las ramas personales `feat/*`.

---

## 6. Equipo de Trabajo (5 Integrantes)

> **Aclaración académica:** Las consignas oficiales de Actividad 3 y Actividad 5 indican grupos de 3 a 4 integrantes. El repositorio cuenta actualmente con **5 colaboradores**; esta conformación se mantiene señalada para confirmación expresa del docente titular.

| # | Integrante | Usuario GitHub | Rama personal Etapa 1 | Responsabilidad principal en Etapa 1 |
|---|---|---|---|---|
| 1 | **Carlos Mauricio Aramayo Castillo** *(Product Owner / Líder)* | `@Dracko23` | `feat/carlos-aramayo-etapa-1` | Coordinación, visión del producto, integración y documentación general |
| 2 | **Estip Josué López Farfán** | `@JosueLopez21` | `feat/josue-lopez-etapa-1` | Investigación del problema y contexto del acopio lechero en Tarija |
| 3 | **Daniel Cazon** | `@danicazon12` | `feat/daniel-cazon-etapa-1` | Requisitos funcionales, no funcionales, actores, casos de uso e impacto ODS 8 y 9 |
| 4 | **Bismark Delgado** | `delgadooropezabismark-bot` | `feat/bismark-delgado-etapa-1` | Modelo de datos, relaciones, multiplicidades, clases POCO y persistencia local |
| 5 | **Vladimir Sanchez Alcoba** | `@vladimir865` | `feat/vladimir-sanchez-etapa-1` | Arquitectura offline-first, UI declarativa, ciclo UDF, Active Recall y propuesta UI |

---

## 7. Hoja de Ruta por Etapas

| Etapa | Enfoque académico y técnico | Estado |
|---|---|---|
| **Etapa 1** | Definición del producto, requisitos, modelado 3FN/POCO, persistencia SQLite, UI Declarativa, UDF, Active Recall y primera versión funcional (Actividad 5) | **En organización y ejecución colaborativa** |
| **Etapa 2** | Consolidación operativa de rutas, jornadas y trazabilidad extendida | Pendiente |
| **Etapa 3** | Servicios remotos, API REST y sincronización diferida por `UUID` | Pendiente |
| **Etapa 4** | Integraciones de campo (cámara para evidencias/QR y evaluación de sensores) | Pendiente |
| **Etapa 5** | Seguridad avanzada, liquidaciones, pruebas finales y cierre del producto | Pendiente |

---

## 8. Cómo Contribuir (Flujo Git del Equipo)

El repositorio opera con cuatro niveles estrictos:

1. **`main`:** presentación oficial y entregas aprobadas (prohibido subir trabajo directo).
2. **`etapas`:** materiales académicos, guías y paquetes de trabajo por etapa.
3. **`develop`:** rama principal de integración del equipo mediante Pull Requests.
4. **Ramas personales (`feat/<nombre>-etapa-1`):** cada integrante crea su rama desde `develop` actualizado, trabaja únicamente en los archivos asignados en su paquete, verifica sus cambios y abre un **Pull Request hacia `develop`** con revisión de `@Dracko23`.

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git switch develop
git pull origin develop
git switch -c feat/<tu-nombre>-etapa-1
```

Las instrucciones detalladas y paquetes individuales de la Etapa 1 se encuentran en la rama `etapas` dentro de `etapas/etapa-1/10_paquetes_integrantes/`.
