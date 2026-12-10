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

| # | Integrante | Usuario GitHub | Rama personal V1 | Responsabilidad en Actividad 5 |
|---|---|---|---|---|
| 1 | **Carlos Mauricio Aramayo Castillo** *(Product Owner / Líder)* | `@Dracko23` | `feat/carlos-aramayo-v1` | Núcleo, dominio, configuración base, integración y documentación |
| 2 | **Estip Josué López Farfán** | `@JosueLopez21` | `feat/josue-lopez-v1` | SQLite, CRUD local, repositorios y persistencia |
| 3 | **Daniel Cazon** | `@danicazon12` | `feat/daniel-cazon-v1` | BLoC de acopio y ciclo UDF |
| 4 | **Bismark Delgado** | `delgadooropezabismark-bot` | `feat/bismark-delgado-v1` | Interfaces declarativas de acopio y operaciones CRUD |
| 5 | **Vladimir Sanchez Alcoba** | `@vladimir865` | `feat/vladimir-sanchez-v1` | Active Recall y verificación operativa de calidad |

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
4. **Ramas personales (`feat/<nombre>-v1`):** cada integrante crea su rama desde `develop` actualizado, trabaja únicamente en los archivos asignados en su paquete, verifica sus cambios y abre un **Pull Request hacia `develop`** con revisión de `@Dracko23`.

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git fetch origin
git switch develop
git pull --ff-only origin develop
git switch -c feat/<tu-nombre>-v1
```

Los paquetes de la V1 se encuentran en la rama `etapas`, dentro de `etapas/v1_paquetes_integrantes/`. Cada carpeta incluye sus archivos y `pasos.txt`.

## 9. Simulación web de la V1

La carpeta [`web_simulation/`](web_simulation/) contiene una simulación navegable y adaptable a móvil de los flujos de jornada, entregas, productores y verificación de calidad. Está dividida en cuatro módulos JavaScript (`storage_crud.js`, `state_filters.js`, `ui_acopio.js` y `active_recall.js`) más un `app.js` con fallback para que la pantalla inicial siga disponible mientras se incorporan módulos.

Para abrirla, ejecuta `python3 -m http.server 8000` desde `web_simulation/` y visita `http://localhost:8000`. Usa datos ficticios y guarda los cambios solo en el almacenamiento local del navegador; no reemplaza la base SQLite de Flutter ni sincroniza datos entre dispositivos.

## 10. Versión 1 funcional · Actividad 5

La V1 está planteada para el recolector que trabaja con señal intermitente: registrar la entrega junto al productor, revisar el estado sugerido y seguir trabajando aunque no haya conexión. Los datos de demostración y los umbrales de calidad deben contrastarse con el protocolo del centro de acopio. La versión no calcula liquidaciones en Bs. porque aún no hay una tarifa acordada.

### Base local SQLite

Drift almacena las entidades operativas con claves primarias `id` (`TEXT`/UUID), relaciones explícitas y `estado_sync = 'PENDIENTE'` para indicar que el registro local todavía no se ha enviado. El estado de sincronización se mantiene separado de la clasificación operativa de la leche.

| Tabla | Relaciones principales | Borrado relacionado |
|---|---|---|
| `centros_acopio` | Centro de acopio | — |
| `rutas_acopio` | `centro_acopio_id → centros_acopio.id` | Restringido |
| `recolectores` | Recolector | — |
| `jornadas` | Ruta, centro y recolector | Restringido |
| `productores` | `ruta_acopio_id → rutas_acopio.id` | Restringido |
| `entregas_leche` | Jornada, productor y recolector; código de lote único | Restringido |
| `controles_calidad` | `entrega_leche_id → entregas_leche.id` | Cascada |
| `detalles_recepcion_planta` | Entrega y centro de acopio | Cascada con la entrega |
| `tarjetas_verificacion_calidad` | Preguntas y respuestas de referencia | — |
| `historial_verificacion_calidad` | `tarjeta_id → tarjetas_verificacion_calidad.id` | Cascada |

La base habilita `PRAGMA foreign_keys = ON`. Al borrar una entrega, se eliminan en cascada sus controles y detalles asociados.

### Estado e interfaces

El ciclo UDF sigue una sola dirección: **Vista → Evento → BLoC → Estado inmutable → Reconstrucción de UI (`UI = f(Estado)`)**. Las pantallas muestran el estado actual y envían eventos; no escriben directamente en la base.

Active Recall oculta la respuesta de referencia hasta que el operario escribe o piensa una respuesta. Después muestra ambas respuestas, permite autoevaluarse (`Olvidado / Bien / Fácil`) y persiste el repaso localmente.

### Ejecutar desde el repositorio

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git switch develop
cd mobile_app
flutter pub get
flutter analyze
flutter test
flutter run
```

Para la simulación web, desde la raíz del repositorio:

```bash
cd web_simulation
python3 -m http.server 8000
```

Abre `http://localhost:8000` en el navegador. La web usa `localStorage` de ese navegador y solo para demostración; SQLite es la persistencia local de la aplicación Flutter.
