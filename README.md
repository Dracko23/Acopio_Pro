<div align="center">

# LactoRuta Tarija — V1

### Plataforma Móvil *Offline-First* para Recolección, Trazabilidad y Control de Calidad Lechera en Tarija, Bolivia

[![Versión](https://img.shields.io/badge/Versión-V1%20Funcional-174D3A?style=for-the-badge)](https://github.com/Dracko23/Acopio_Pro)
[![Flutter](https://img.shields.io/badge/Flutter-3.x%20%7C%20Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![SQLite Drift](https://img.shields.io/badge/SQLite-Drift%20Offline--First-23865A?style=for-the-badge&logo=sqlite&logoColor=white)](https://drift.simonbinder.eu)
[![BLoC UDF](https://img.shields.io/badge/Arquitectura-UDF%20%7C%20flutter__bloc-2878B8?style=for-the-badge)](https://bloclibrary.dev)
[![Metodología](https://img.shields.io/badge/Metodología-Scrum%20%2B%20XP-E6A23C?style=for-the-badge)](#metodología-de-desarrollo-ágil-híbrida-scrum--xp)
[![Pruebas](https://img.shields.io/badge/Tests-15%2F15%20Passing-23865A?style=for-the-badge)](#guía-rápida-de-ejecución-y-pruebas)

**Universidad Privada Domingo Savio (UPDS) — Sede Tarija**  
**Asignatura:** Aplicaciones Móviles I (`SIS-0180`) · **Docente:** Ing. Nelson Huanca Victoria  
**Equipo:** Grupo **PPG — Power One**

</div>

---

## 1. Equipo de Desarrollo — Grupo `PPG — Power One`

> **Principio de equipo:** Aunque existe una estructura clara de liderazgo técnico para coordinar entregas y calidad de código, **los cinco integrantes programan, escriben pruebas y contribuyen activamente mediante ramas personales y Pull Requests hacia `develop`**.

| Rol en el Equipo | Integrante | Usuario GitHub | Especialidad y Aportes Principales en V1 |
|---|---|---|---|
| **Líder de Proyecto & Tech Lead** | **Carlos Mauricio Aramayo Castillo** | `@Dracko23` | Coordinación técnica, arquitectura base modular (`core/di`), dominio POCO y consolidación de releases |
| **Segundo al Mando / Co-Líder Técnico** | **Vladimir Sanchez Alcoba** | `@vladimir865` | Apoyo en liderazgo técnico, módulo Active Recall (*Verificación Operativa de Calidad*) y diseño UI Declarativo |
| **Desarrollador Full-Stack & Persistencia** | **Estip Josué López Farfán** | `@JosueLopez21` | Base de datos local SQLite/Drift (10 tablas, PK/FK, `CASCADE`), operaciones CRUD e integridad referencial |
| **Desarrollador Full-Stack & Gestión de Estado** | **Daniel Cazon** | `@danicazon12` | Arquitectura reactiva UDF (`flutter_bloc`), eventos y estados inmutables `Equatable`, búsqueda y filtros |
| **Desarrollador Full-Stack & UI/Calidad** | **Bismark Delgado** | `delgadooropezabismark-bot` | Pantallas declarativas Material 3, formularios de acopio, control sanitario y modelado relacional |

---

## 2. Metodología de Desarrollo Ágil Híbrida (`Scrum + XP`)

El grupo **PPG — Power One** combina la disciplina de gestión de **Scrum** con las prácticas de ingeniería de **Extreme Programming (XP)** para construir un producto agroindustrial verificable desde la primera versión:

- **Scrum (Gestión e Incrementos):**
  - Planificación incremental por etapas (`Etapa 1 / V1` hasta `Etapa 5`), evitando sobreingeniería prematura.
  - Backlog priorizado por valor operativo real en campo (registro offline de entregas, control sanitario y refuerzo técnico).
  - Revisiones de código mediante **Pull Requests hacia `develop`** y entregas funcionales verificables al cierre de cada hito.
- **XP — Extreme Programming (Ingeniería y Calidad de Código):**
  - **Integración continua por ramas:** flujo controlado `feat/*` → `develop` → `main` sin sobrescribir historial.
  - **Propiedad colectiva y diseño desacoplado:** inyección modular (`lib/core/di/`) que permite desarrollar y probar capas en paralelo sin conflictos.
  - **Refactorización continua y estándares estrictos:** cero advertencias en `flutter analyze`.
  - **Pruebas automatizadas permanentes:** validación en cada integración con `flutter test` (pruebas unitarias de dominio, persistencia SQLite tras reinicio real, transiciones BLoC UDF y renderizado de Widgets).

---

## 3. Problemática Real en Tarija y Cumplimiento de Objetivos (Actividad 3 y Actividad 5)

En las cuencas lecheras del departamento de Tarija (**San Lorenzo, Cercado y Padcaya**), las rutas diarias de recolección atraviesan comunidades rurales sin cobertura 4G estable. El registro manual en papel dificulta controlar litros entregados por productor, conservar el historial de controles sanitarios (cadena de frío, prueba de alcohol, densidad y tipo de envase) y respaldar liquidaciones transparentes.

### Matriz de Cumplimiento Técnico — Versión 1 (`V1`)

| Pilar Académico y Técnico | Implementación Verificada en V1 | Evidencia en Código |
|---|---|---|
| **Persistencia Local Offline-First (SQLite / Drift)** | **10 tablas normalizadas** (7 entidades de Actividad 3 + `jornadas` + 2 tablas de Active Recall), claves primarias `UUID v4`, `PRAGMA foreign_keys = ON`, 6 índices, composición `ON DELETE CASCADE`, **CRUD completo** (Create, Read con búsqueda/filtros, Update, Delete con confirmación), supervivencia verificada tras cierre/reapertura y separación entre `estadoOperativo` y `estadoSync = 'PENDIENTE'`. | `mobile_app/lib/data/local/app_database.dart`<br>`mobile_app/lib/data/repositories/acopio_repository.dart`<br>`mobile_app/test/crud_local_test.dart` |
| **Arquitectura Reactiva UDF (`UI = f(Estado)`)** | Ciclo cerrado estrictamente unidireccional sin consultas SQL en widgets: la UI solo renderiza estados inmutables (`Equatable`) y despacha eventos explícitos hacia `AcopioBloc` y `ActiveRecallBloc`. | `mobile_app/lib/presentation/bloc/acopio/`<br>`mobile_app/lib/presentation/bloc/active_recall/`<br>`mobile_app/test/presentation/bloc/acopio_bloc_test.dart` |
| **Módulo Active Recall (*Verificación Operativa de Calidad*)** | Refuerzo activo de protocolos sanitarios (cadena de frío, prueba de alcohol, densidad, envases e higiene) con **criterio oculto** hasta que el operario redacta su respuesta, revelación y contraste con norma configurable, y autoevaluación (`Olvidado / Bien / Fácil`) persistida en SQLite. | `mobile_app/lib/presentation/screens/active_recall/capacitacion_screen.dart`<br>`mobile_app/lib/presentation/widgets/active_quality_check_dialog.dart`<br>`mobile_app/test/presentation/active_recall_bloc_test.dart` |
| **UI Declarativa Material 3 + Simulación Web** | Interfaz en español claro con paleta agroindustrial de alto contraste pensada para teléfonos Android de gama media/baja, acompañada de una simulación web modular para demostraciones rápidas en navegador. | `mobile_app/lib/presentation/screens/acopio/`<br>`mobile_app/lib/core/theme/app_theme.dart`<br>`web_simulation/` |

### Flujo Cerrado UDF y Persistencia Offline-First

```mermaid
flowchart LR
    UI["Vista Declarativa<br/>UI = f(Estado)<br/>Material 3"] -->|Eventos / Intents| BLOC["BLoC (UDF)<br/>AcopioBloc · ActiveRecallBloc"]
    BLOC -->|Operaciones de Dominio| REPO["Repositorios<br/>AcopioRepository · RecallRepository"]
    REPO -->|Transacciones ACID| DB[("SQLite / Drift<br/>lactoruta_tarija.sqlite<br/>estadoSync = PENDIENTE")]
    DB -->|Resultados| REPO
    REPO -->|Modelos POCO| BLOC
    BLOC -->|Nuevo Estado Inmutable Equatable| UI
```

---

## 4. Estructura del Repositorio

```text
Acopio_Pro/
├── .github/                  # CODEOWNERS y plantilla de Pull Request
├── docs/                     # Documentación general consolidada
├── etapas/                   # Planificación, diagramas 1:1, informe editable y paquetes por etapa
│   ├── etapa-1/              # Definición, RF/RNF, modelado, arquitectura, informe y evidencias
│   └── etapa-2..5/           # Espacios reservados para evolución incremental del semestre
├── mobile_app/               # Aplicación móvil Flutter V1 (Offline-First + SQLite + BLoC + Active Recall)
│   ├── lib/
│   │   ├── core/             # Tema Material 3, inyección modular (di/), validadores y generador de lote
│   │   ├── data/             # Drift SQLite (10 tablas), seeder [DEMO] y repositorios locales
│   │   ├── domain/           # Entidades POCO y enumeraciones (estadoOperativo / estadoSync)
│   │   └── presentation/     # BLoCs UDF, pantallas declarativas (acopio / active_recall) y widgets
│   └── test/                 # 15 pruebas automatizadas (dominio, SQLite CRUD/reinicio, BLoC y Widgets)
├── web_simulation/           # Simulación web interactiva modular (HTML/CSS/JS) para demos rápidas
└── README.md                 # Presentación oficial del proyecto (Grupo PPG — Power One)
```

---

## 5. Guía Rápida de Ejecución y Pruebas

### A. Aplicación Móvil Flutter (`mobile_app/`)

**Requisitos previos:** Flutter SDK `>= 3.x` y Dart SDK `>= 3.6` instalados en el sistema.

```bash
# 1. Clonar el repositorio
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro/mobile_app

# 2. Instalar dependencias
flutter pub get

# 3. Verificar análisis estático (0 problemas) y ejecutar las 15 pruebas automatizadas
flutter analyze
flutter test

# 4. Ejecutar la aplicación en emulador Android, dispositivo físico o escritorio
flutter run
```

### B. Simulación Web Modular (`web_simulation/`)

```bash
cd Acopio_Pro/web_simulation
python3 -m http.server 8000
# Abrir en el navegador: http://localhost:8000
```

---

## 6. Hoja de Ruta Incremental

| Etapa | Alcance | Estado |
|---|---|---|
| **Etapa 1 (V1 Actual)** | Base local SQLite/Drift (10 tablas), CRUD completo, persistencia tras reinicio, UI Declarativa Material 3, ciclo UDF y Active Recall | **Completada y verificada** |
| **Etapa 2** | Consolidación avanzada de rutas, apertura/cierre de jornadas e historial ampliado | Planificada |
| **Etapa 3** | API REST y sincronización diferida idempotente por `UUID` (`PENDIENTE` → `SINCRONIZADO`) | Planificada |
| **Etapa 4** | Integraciones de campo (cámara para evidencias/QR y evaluación de sensores) | Planificada |
| **Etapa 5** | Seguridad avanzada, módulo de liquidaciones y cierre del producto | Planificada |
