<div align="center">

# LactoRuta Tarija — v1.2

### Aplicación Móvil *Offline-First* en Flutter para Recolección, Trazabilidad y Control de Calidad de Leche Cruda en Tarija, Bolivia

[![Versión](https://img.shields.io/badge/Versi%C3%B3n-v1.2%20Operativa-059669?style=for-the-badge)](https://github.com/Dracko23/Acopio_Pro)
[![Flutter](https://img.shields.io/badge/Flutter-3.x%20%7C%20Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Arquitectura](https://img.shields.io/badge/Arquitectura-Clean%20%2B%20UDF%20BLoC-0F172A?style=for-the-badge)](https://bloclibrary.dev)
[![SQLite Drift](https://img.shields.io/badge/SQLite-Drift%20Offline--First-047857?style=for-the-badge&logo=sqlite&logoColor=white)](https://drift.simonbinder.eu)
[![Concurrencia](https://img.shields.io/badge/Dart%203-Isolate.run%20%2B%20Stream-475569?style=for-the-badge)](https://dart.dev)
[![Metodología](https://img.shields.io/badge/Metodolog%C3%ADa-Scrum%20%2B%20XP-B45309?style=for-the-badge)](#5-equipo-de-desarrollo--grupo-ppg--power-one-scrum--xp)
[![Pruebas](https://img.shields.io/badge/Flutter%20Test-20%2F20%20Passing-059669?style=for-the-badge)](#6-instalación-pruebas-y-ejecución-mobile_app)

**Universidad Privada Domingo Savio (UPDS — Sede Tarija)**  
**Asignatura:** Aplicaciones Móviles I (`SIS-0180`) · **Docente:** Ing. Nelson Huanca Victoria · **Grupo:** `PPG — Power One`

</div>

---

## 1. Problemática Real en Tarija y Solución Implementada

En las rutas de recolección lechera rural de **San Lorenzo** (*Tomatitas, Coimata, Erquis, Canasmoro*), **Cercado** (*Tolomosa, San Jacinto*) y **Padcaya**, los recolectores operan de madrugada sin cobertura 4G continua. El registro manual en papel dificulta la trazabilidad por productor, retrasa la detección temprana de lotes fuera de norma térmica o de alcohol (con riesgo de contaminar el tanque frío) y provoca discrepancias en las liquidaciones quincenales.

**LactoRuta Tarija (`v1.2`)** es una **aplicación móvil nativa en Flutter 100 % *offline-first*** (`mobile_app/`) diseñada con interfaz minimalista *field-tech* (`#F8FAFC` / `#059669`, viewport móvil centrado en escritorio y 100 % nativa en Android):

- **Operación real sin señal 4G:** Todas las altas de productores, registros CRUD de entregas y controles sanitarios se persisten en SQLite (`lactoruta_tarija.sqlite`) con `PRAGMA foreign_keys = ON`, sobreviviendo al cierre y reinicio total del teléfono.
- **Importación masiva de planillas de ruta en `Isolate.run()`:** Parsea y valida planillas reales CSV o JSON en un núcleo de CPU separado (productor existente, litros `0 < L <= 2500`, temperatura `0.0–35.0 °C`, envase permitido `Bidón / Tanque / Balde`), aísla filas inconsistentes en `IncidenciaImportacion` y guarda las válidas en transacción atómica `batch` sobre `entregas_leche` y `controles_calidad`.
- **Cola de Sincronización Offline Reactiva (`Stream`):** Observa directamente en SQLite los registros reales en estado `PENDIENTE` (`productores`, `entregas_leche`, `controles_calidad`) mediante `watch()` y despacha lotes con `.timeout(Duration(seconds: 5))` y captura explícita de `TimeoutException` / `SocketException`, cambiando a `SINCRONIZADO` solo al confirmarse el envío.
- **Verificación Operativa de Calidad (*Active Recall*):** Entrenamiento activo sobre protocolos sanitarios (cadena de frío, alcohol, densidad, envases e higiene) con criterio oculto hasta redactar respuesta y autoevaluación persistida en SQLite.
- **Lista para integración Cloud, Clima e IA *on-device* (Actividad 7):** Contratos desacoplados en `domain/` y `data/remote/` (`RemoteSyncDataSource`, `ClimaRutaDataSource` y `AsistenteCalidadLocalService`).

---

## 2. Documentación Técnica (`docs/`)

| Documento / Recurso | Contenido Principal |
|---|---|
| [`docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md`](./docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md) | Diagnóstico real en Tarija, actores, Objetivo General, Objetivos Específicos, alineación **ODS 8 y ODS 9** y evolución incremental. |
| [`docs/02_REQUISITOS_RF_Y_RNF.md`](./docs/02_REQUISITOS_RF_Y_RNF.md) | Matriz verificable de **Requisitos Funcionales (`RF-01` a `RF-13`)**, **Requisitos No Funcionales (`RNF-01` a `RNF-06`)** y persistencia local. |
| [`docs/03_MODELO_DATOS_Y_ARQUITECTURA.md`](./docs/03_MODELO_DATOS_Y_ARQUITECTURA.md) | 10 tablas SQLite ↔ clases POCO Dart, Clean Architecture (`presentation -> domain <- data`), UDF BLoC, `Isolate.run()` CSV, Cola `Stream` de Sincronización y contratos de Actividad 7. |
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

## 4. Arquitectura Técnica (`mobile_app/`)

| Pilar Técnico | Implementación Verificada | Archivos Clave en `mobile_app/` |
|---|---|---|
| **Clean Architecture Estricta** | Regla de dependencia verificada (`presentation -> domain <- data`): `domain/` libre de Flutter/Drift/HTTP; `presentation/` libre de `data/`; mappers explícitos `.toDomain()` e inyección modular en `core/di/`. | `lib/domain/repositories/*`<br>`lib/domain/usecases/*`<br>`lib/data/mappers/*` |
| **Persistencia SQLite / Drift (10 tablas)** | `PRAGMA foreign_keys = ON`, claves `UUID v4`, composición `ON DELETE CASCADE`, lecturas paralelas con `Future.wait`, CRUD completo, persistencia tras reinicio y `estadoSync = 'PENDIENTE'`. | `lib/data/local/app_database.dart`<br>`lib/data/repositories/acopio_repository_impl.dart`<br>`test/crud_local_test.dart` |
| **Importación CSV/JSON en `Isolate.run()`** | Validación paralela de planillas de ruta en otro núcleo de CPU con aislamiento de `IncidenciaImportacion` y persistencia atómica `batch.insertAll` en `entregas_leche` y `controles_calidad`. | `lib/domain/usecases/importacion/importar_planilla_ruta_usecase.dart`<br>`lib/data/services/importacion_planilla_service.dart`<br>`test/importacion_planilla_test.dart` |
| **Cola de Sincronización Offline (`Stream`)** | Observadores reactivos Drift (`watch()`) sobre registros `PENDIENTE`, despacho con `.timeout(5 s)` y manejo explícito de `TimeoutException` / `SocketException`, guardas `mounted`/`isClosed` y `dispose()`. | `lib/data/services/sincronizacion_stream_service.dart`<br>`lib/presentation/screens/sincronizacion/sincronizacion_screen.dart`<br>`test/sincronizacion_stream_test.dart` |
| **UI Declarativa + UDF + Active Recall** | Ciclo unidireccional (`Vista → Evento → BLoC → Estado inmutable Equatable → UI`), diseño minimalista sin emojis, `MobileViewportFrame` responsivo y módulo *Verificación Operativa de Calidad*. | `lib/core/theme/app_theme.dart`<br>`lib/presentation/bloc/*`<br>`lib/presentation/screens/*` |
| **Contratos Preparados (Actividad 7)** | Interfaces desacopladas listas para REST/Supabase, API climática de cuencas de Tarija y asistente sanitario *on-device*. | `lib/data/remote/remote_sync_datasource.dart`<br>`lib/data/remote/clima_ruta_datasource.dart`<br>`lib/domain/repositories/asistente_calidad_local_service.dart` |

---

## 5. Equipo de Desarrollo — Grupo `PPG — Power One` (`Scrum + XP`)

> **Trabajo colaborativo real:** Los 5 integrantes de **PPG — Power One** trabajan bajo **Scrum + Extreme Programming (XP)**: integración continua mediante Pull Requests hacia `develop`, propiedad colectiva de módulos desacoplados, análisis estático limpio (`flutter analyze`: 0 issues) y pruebas automatizadas verificadas (`flutter test`: 20/20).

| Rol en `PPG — Power One` | Integrante | Usuario GitHub | Enfoque Técnico Principal |
|---|---|---|---|
| **Líder de Proyecto & Tech Lead** | Carlos Mauricio Aramayo Castillo | `@Dracko23` | Clean Architecture, dominio POCO, concurrencia (`Isolate.run`/`Stream`) y consolidación de releases |
| **Co-Líder Técnico, Active Recall & UI** | Vladimir Sanchez Alcoba | `@vladimir865` | Apoyo en liderazgo técnico, módulo Active Recall y diseño UI Declarativo |
| **Desarrollador Full-Stack & Persistencia SQLite** | Estip Josué López Farfán | `@JosueLopez21` | Base de datos SQLite/Drift, operaciones CRUD e integridad referencial |
| **Desarrollador Full-Stack & Gestión de Estado UDF** | Daniel Cazon | `@danicazon12` | Arquitectura reactiva UDF (`flutter_bloc`), eventos/estados `Equatable` y filtros |
| **Desarrollador Full-Stack & UI/Calidad** | Bismark Delgado | `delgadooropezabismark-bot` | Pantallas declarativas Material 3, formularios de acopio y control sanitario |

---

## 6. Instalación, Pruebas y Ejecución (`mobile_app/`)

### Estructura Principal del Repositorio

```text
Acopio_Pro/
├── .github/                      # CODEOWNERS y plantilla oficial de Pull Request
├── .gitignore                    # Reglas de exclusión (build/, .dart_tool/, *.sqlite)
├── README.md                     # Documentación principal — Grupo PPG — Power One
├── docs/                         # Contexto/Objetivos, RF/RNF, Modelo/Arquitectura y 5 Diagramas
│   ├── 01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md
│   ├── 02_REQUISITOS_RF_Y_RNF.md
│   ├── 03_MODELO_DATOS_Y_ARQUITECTURA.md
│   └── diagramas/
└── mobile_app/                   # App móvil Flutter (Clean Architecture + SQLite + Isolate + Stream)
    ├── lib/
    │   ├── core/                 # Tema minimalista, DI modular y validadores
    │   ├── domain/               # Modelos POCO, contratos puros y UseCases (acopio/recall/importación/sync)
    │   ├── data/                 # SQLite/Drift (10 tablas), mappers, servicios reales y contratos remotos
    │   └── presentation/         # BLoCs UDF, 5 pantallas operativas y widgets responsivos
    └── test/                     # 20 pruebas automatizadas (dominio, CRUD + reinicio, BLoC, CSV Isolate, Sync y UI)
```

> **Organización de ramas:** `main` aloja la versión operativa estable (`v1.2`), `develop` integra los avances del equipo mediante Pull Request, `feat/flutter-concurrencia-errores` se conserva como evidencia de la Actividad 6 y `etapas` resguarda el catálogo de planificación académica.

### Comandos Exactos de Ejecución

```bash
# 1. Clonar el repositorio
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro/mobile_app

# 2. Instalar dependencias de Flutter
flutter pub get

# 3. Ejecutar análisis estático y suite completa de pruebas (20/20)
flutter analyze
flutter test

# 4. Ejecutar la aplicación móvil en Android o Linux (viewport móvil centrado)
flutter run
```
