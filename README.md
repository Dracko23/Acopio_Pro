<div align="center">

# LactoRuta Tarija — V1

### Aplicación Móvil *Offline-First* en Flutter para Recolección, Trazabilidad y Control de Calidad de Leche Cruda en Tarija, Bolivia

[![Versión](https://img.shields.io/badge/Versi%C3%B3n-V1%20Funcional-174D3A?style=for-the-badge)](https://github.com/Dracko23/Acopio_Pro)
[![Flutter](https://img.shields.io/badge/Flutter-3.x%20%7C%20Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![SQLite Drift](https://img.shields.io/badge/SQLite-Drift%20Offline--First-23865A?style=for-the-badge&logo=sqlite&logoColor=white)](https://drift.simonbinder.eu)
[![BLoC UDF](https://img.shields.io/badge/Arquitectura-UDF%20%7C%20flutter__bloc-2878B8?style=for-the-badge)](https://bloclibrary.dev)
[![Metodología](https://img.shields.io/badge/Metodolog%C3%ADa-Scrum%20%2B%20XP-E6A23C?style=for-the-badge)](#5-equipo-de-desarrollo--grupo-ppg--power-one-scrum--xp)
[![Pruebas](https://img.shields.io/badge/Flutter%20Test-15%2F15%20Passing-23865A?style=for-the-badge)](#6-instalación-pruebas-y-ejecución-mobile_app)

**Universidad Privada Domingo Savio (UPDS — Sede Tarija)**  
**Asignatura:** Aplicaciones Móviles I (`SIS-0180`) · **Docente:** Ing. Nelson Huanca Victoria · **Grupo:** `PPG — Power One`

</div>

---

## 1. Problemática Real en Tarija y Solución Implementada

En las rutas de recolección lechera rural de **San Lorenzo** (*Tomatitas, Coimata, Erquis, Canasmoro*), **Cercado** (*Tolomosa, San Jacinto*) y **Padcaya**, los recolectores operan en zonas sin cobertura 4G continua. El registro en cuadernos manuales dificulta la trazabilidad por productor, retrasa la detección temprana de lotes fuera de norma térmica o de alcohol (con riesgo de contaminar el tanque frío) y genera desacuerdos en las liquidaciones quincenales.

**LactoRuta Tarija (V1)** resuelve este escenario con una **aplicación móvil nativa en Flutter 100 % *offline-first*** (`mobile_app/`) que entrega utilidad real en campo:

- **Cero dependencia de señal 4G:** Todas las operaciones CRUD y controles de calidad se ejecutan y persisten localmente en SQLite (`lactoruta_tarija.sqlite`) sobreviviendo al cierre y reinicio total del teléfono.
- **Protección del tanque frío:** Resumen operativo en tiempo real de **litros útiles aceptados vs. litros rechazados**, validando temperatura (°C), prueba de alcohol, densidad y motivo obligatorio de rechazo.
- **Trazabilidad auditable por lote:** Generación automática de códigos únicos `LR-TJ-YYYYMMDD-NNN` enlazando centro de acopio, ruta, jornada, productor, recolector e historial de controles sanitarios.
- **Respaldo para futuras liquidaciones y sincronización:** Separación estricta entre `estadoOperativo` (`Aceptada`, `Observada`, `Rechazada`, `Por revisar`, `Registrada`) y `estadoSync = 'PENDIENTE'`.

---

## 2. Documentación Técnica Completa (`docs/`)

Toda la ingeniería del proyecto (Actividad 3 + Actividad 5) se encuentra organizada y verificable en [`docs/`](./docs/):

| Documento / Recurso | Contenido Principal |
|---|---|
| [`docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md`](./docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md) | Diagnóstico real en Tarija, actores, Objetivo General, 4 Objetivos Específicos, alineación **ODS 8 y ODS 9** y alcance V1 vs. evolución incremental. |
| [`docs/02_REQUISITOS_RF_Y_RNF.md`](./docs/02_REQUISITOS_RF_Y_RNF.md) | Matriz verificable de **Requisitos Funcionales (`RF-01` a `RF-13`)**, **Requisitos No Funcionales (`RNF-01` a `RNF-06`)** y estrategia de persistencia. |
| [`docs/03_MODELO_DATOS_Y_ARQUITECTURA.md`](./docs/03_MODELO_DATOS_Y_ARQUITECTURA.md) | 10 tablas SQLite ↔ clases POCO Dart, PK/FK, multiplicidades, agregación, composición `ON DELETE CASCADE`, clases asociativas `N:M`, ciclo UDF y flujo Active Recall. |
| [`docs/diagramas/`](./docs/diagramas/) | 5 diagramas técnicos en alta resolución + archivo fuente editable `Diagramas_LactoRuta_Tarija.drawio`. |

---

## 3. Galería de Diagramas de Arquitectura y Datos (`docs/diagramas/`)

| 1. Modelo Conceptual ER | 2. Diagrama de Clases UML (POCO) |
| :---: | :---: |
| ![Modelo Conceptual ER](./docs/diagramas/01_modelo_conceptual_er.png) | ![Diagrama de Clases UML](./docs/diagramas/02_diagrama_clases_uml.png) |

| 3. Modelo Lógico Relacional (3FN) | 4. Esquema Físico SQLite / Drift |
| :---: | :---: |
| ![Modelo Lógico Relacional](./docs/diagramas/03_modelo_logico_relacional.png) | ![Esquema Físico SQLite](./docs/diagramas/04_esquema_fisico_sqlite.png) |

<div align="center">

**5. Arquitectura UI Declarativa + Ciclo Cerrado UDF + Offline-First**

![Arquitectura UDF Offline-First](./docs/diagramas/05_arquitectura_udf_offline.png)

</div>

---

## 4. Arquitectura Técnica V1 (`mobile_app/`)

| Pilar Técnico | Implementación Verificada en V1 | Archivos Clave en `mobile_app/` |
|---|---|---|
| **Persistencia SQLite / Drift (10 tablas)** | `PRAGMA foreign_keys = ON`, claves `UUID v4`, composición `ON DELETE CASCADE` (`entregas_leche -> controles_calidad` y `tarjetas -> historial`), 6 índices, CRUD completo (Create, Read con búsqueda/filtros, Update, Delete con confirmación), persistencia tras reinicio y `estadoSync = 'PENDIENTE'`. | `lib/data/local/app_database.dart`<br>`lib/data/repositories/acopio_repository.dart`<br>`test/crud_local_test.dart` |
| **UI Declarativa + UDF (`UI = f(Estado)`)** | Ciclo unidireccional estricto (`Vista → Evento → BLoC → Estado inmutable Equatable → UI`) con inyección modular (`lib/core/di/`) y cero consultas SQL en widgets. | `lib/presentation/bloc/acopio/*`<br>`lib/presentation/screens/acopio/*`<br>`test/presentation/bloc/acopio_bloc_test.dart` |
| **Active Recall (*Verificación Operativa de Calidad*)** | Evocación activa de protocolos lecheros (cadena de frío, alcohol, densidad, envases e higiene): norma oculta hasta redactar respuesta, contraste oficial y autoevaluación (`Olvidado / Bien / Fácil`) guardada en SQLite. | `lib/presentation/bloc/active_recall/*`<br>`lib/presentation/screens/active_recall/capacitacion_screen.dart`<br>`test/presentation/active_recall_bloc_test.dart` |

---

## 5. Equipo de Desarrollo — Grupo `PPG — Power One` (`Scrum + XP`)

> **Trabajo colaborativo real:** Los 5 integrantes de **PPG — Power One** programan, escriben pruebas y revisan código bajo una metodología ágil híbrida **Scrum + Extreme Programming (XP)**: sprints incrementales por etapas (`Etapa 1 / V1` a `Etapa 5`), integración continua mediante Pull Requests hacia `develop`, propiedad colectiva de módulos desacoplados, estándares limpios (`flutter analyze` sin advertencias) y verificación automatizada (`flutter test`: 15/15).

| Rol en `PPG — Power One` | Integrante | Usuario GitHub | Enfoque Técnico Principal |
|---|---|---|---|
| **Líder de Proyecto & Tech Lead** | Carlos Mauricio Aramayo Castillo | `@Dracko23` | Arquitectura base modular, dominio POCO, validadores y consolidación de releases |
| **Co-Líder Técnico, Active Recall & UI** | Vladimir Sanchez Alcoba | `@vladimir865` | Apoyo en liderazgo técnico, módulo Active Recall y diseño UI Declarativo |
| **Desarrollador Full-Stack & Persistencia SQLite** | Estip Josué López Farfán | `@JosueLopez21` | Base de datos SQLite/Drift, operaciones CRUD e integridad referencial |
| **Desarrollador Full-Stack & Gestión de Estado UDF** | Daniel Cazon | `@danicazon12` | Arquitectura reactiva UDF (`flutter_bloc`), eventos/estados `Equatable` y filtros |
| **Desarrollador Full-Stack & UI/Calidad** | Bismark Delgado | `delgadooropezabismark-bot` | Pantallas declarativas Material 3, formularios de acopio y control sanitario |

---

## 6. Instalación, Pruebas y Ejecución (`mobile_app/`)

### Estructura Principal del Repositorio

```text
Acopio_Pro/
├── .github/                  # CODEOWNERS y plantilla oficial de Pull Request
├── .gitignore                # Reglas de exclusión (build/, .dart_tool/, *.sqlite)
├── README.md                 # Presentación oficial de LactoRuta Tarija — Grupo PPG — Power One
├── docs/                     # Contexto/Objetivos, RF/RNF, Modelo/Arquitectura y 5 Diagramas PNG/.drawio
│   ├── 01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md
│   ├── 02_REQUISITOS_RF_Y_RNF.md
│   ├── 03_MODELO_DATOS_Y_ARQUITECTURA.md
│   └── diagramas/
└── mobile_app/               # Aplicación móvil Flutter V1 (SQLite Drift + BLoC UDF + Active Recall)
    ├── lib/
    │   ├── core/             # Sistema de diseño Agro-Tech Tarija, DI modular y validadores
    │   ├── domain/           # Entidades POCO y enumeraciones (estadoOperativo / estadoSync)
    │   ├── data/             # Esquema SQLite/Drift (10 tablas) y repositorios ACID
    │   └── presentation/     # BLoCs UDF, pantallas declarativas (acopio / active_recall) y widgets
    └── test/                 # 15 pruebas automatizadas (dominio, SQLite CRUD + reinicio, BLoC y Widget UI)
```

> **Organización de ramas:** `main` contiene la versión estable evaluable (V1), `develop` integra los avances diarios vía Pull Request y la rama dedicada [`etapas`](https://github.com/Dracko23/Acopio_Pro/tree/etapas) aloja el catálogo de planificación académica y los paquetes modulares con `PROMPT_ANTIGRAVITY.md` por integrante.

### Comandos Exactos de Ejecución

```bash
# 1. Clonar el repositorio
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro/mobile_app

# 2. Instalar dependencias de Flutter
flutter pub get

# 3. Ejecutar análisis estático y suite completa de pruebas (15/15)
flutter analyze
flutter test

# 4. Ejecutar la aplicación móvil en emulador o dispositivo Android
flutter run
```
