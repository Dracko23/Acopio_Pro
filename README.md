<div align="center">

# LactoRuta Tarija — Ecosistema Híbrido Offline-First (3 Nodos)

### BD Central Windows (PostgreSQL / SQL Server) + ASP.NET Core Web API + App Móvil Flutter & Drift

[![Versión](https://img.shields.io/badge/Arquitectura-3%20Nodos%20Offline--First-059669?style=for-the-badge)](https://github.com/Dracko23/Acopio_Pro)
[![Backend](https://img.shields.io/badge/ASP.NET%20Core-Web%20API%20%7C%20Swagger-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](./backend_net/LactoRuta.SyncApi)
[![Flutter](https://img.shields.io/badge/Flutter-Drift%20SQLite%20%2B%20BLoC-02569B?style=for-the-badge&logo=flutter&logoColor=white)](./mobile_app)
[![Sincronización](https://img.shields.io/badge/Sync-UUID%20v4%20%7C%20LWW%20UTC%20%7C%20Soft%20Delete-047857?style=for-the-badge)](#2-arquitectura-distribuida-de-3-nodos)
[![Metodología](https://img.shields.io/badge/Metodolog%C3%ADa-Scrum%20%2B%20XP-B45309?style=for-the-badge)](#5-equipo-de-desarrollo--grupo-ppg--power-one-scrum--xp)
[![Pruebas](https://img.shields.io/badge/Flutter%20Test-22%2F22%20Passing-059669?style=for-the-badge)](#6-instalación-ejecución-y-pruebas)

**Universidad Privada Domingo Savio (UPDS — Sede Tarija)**  
**Docente:** Ing. Nelson Huanca Victoria · **Grupo:** `PPG — Power One`

</div>

---

## 1. Problemática Real en Tarija y Solución Implementada

En las rutas de recolección lechera rural de **San Lorenzo** (*Tomatitas, Coimata, Erquis, Canasmoro*), **Cercado** (*Tolomosa, San Jacinto*) y **Padcaya**, los recolectores operan de madrugada sin cobertura 4G estable. **LactoRuta Tarija** garantiza continuidad operativa total con una arquitectura distribuida **Offline-First de 3 nodos** adaptada al dominio lechero (`EntregaLeche` y `Productor`):

- **Identidad global sin colisiones (`UUID v4`):** Cada productor y entrega creada en campo genera su clave primaria `Id` como `Uuid().v4()` en Dart (`Guid` en C#), evitando duplicados ante reintentos de red.
- **Resolución de conflictos Last-Write-Wins (`UpdatedAtMs`):** Toda mutación registra el instante en milisegundos Epoch UTC (`int` / `long`), eliminando desfases horarios entre Android, Windows y PostgreSQL/SQL Server.
- **Borrado lógico (`IsDeleted`):** Los registros ya sincronizados eliminados offline se marcan con `isDeleted = true` y `syncStatus = pendingDelete`, propagando la eliminación en `PUSH` y `PULL`.
- **Base de datos local como Única Fuente de Verdad (SSOT):** La interfaz Flutter observa SQLite filtrando `isDeleted == false`, diferenciando visualmente `Sincronizado` (verde) de `Pendiente` (ámbar) y ejecutando las peticiones HTTP estrictamente **fuera** de `db.transaction()`.

---

## 2. Arquitectura Distribuida de 3 Nodos

| Nodo | Tecnología | Ubicación en el Repo | Responsabilidad Principal |
|---|---|---|---|
| **Nodo 1 — BD Central (Windows)** | PostgreSQL 16/18 o SQL Server | `backend_net/LactoRuta.SyncApi/appsettings.json` | Almacenamiento consolidado de `entregas_leche_sync` y `productores_sync` en la planta central. |
| **Nodo 2 — Web API Intermediaria** | ASP.NET Core (.NET 9), EF Core, Swagger | [`backend_net/LactoRuta.SyncApi/`](./backend_net/LactoRuta.SyncApi) | Controlador delgado (`SyncController`) + DTOs `record` + `ISyncRepository` con transacciones ACID, idempotencia por UUID y LWW. |
| **Nodo 3 — App Cliente Offline-First** | Flutter, Drift/SQLite, `http`, BLoC, `Isolate.run()` | [`mobile_app/`](./mobile_app) | Clean Architecture, CRUD offline, importación CSV en `Isolate.run()`, Active Recall y motor bidireccional `SyncEngine` (`PUSH`/`PULL`). |

### Endpoints Oficiales de la Web API (`http://0.0.0.0:5050`)

| Método | Ruta | Descripción |
|---|---|---|
| `GET` | `/api/sync/health` | Verificación de conectividad y marca de tiempo Epoch UTC del servidor. |
| `GET` | `/api/sync/pull?since={sinceMs}` | Devuelve productores y entregas con `UpdatedAtMs > sinceMs` (incluyendo `IsDeleted = true`). |
| `POST` | `/api/sync/push` | Procesa lotes del móvil en transacción atómica aplicando idempotencia por `Id` (UUID) y LWW (`UpdatedAtMs`). Retorna `{ insertados, actualizados, conflictosServidorGana, timestampServidorMs }`. |
| `GET` | `/swagger` | Interfaz Swagger UI habilitada para pruebas de idempotencia y conflictos LWW. |

---

## 3. Estructura del Repositorio

```text
Acopio_Pro/
├── .github/                              # CODEOWNERS y plantilla de Pull Request
├── .gitignore                            # Exclusiones Flutter/Dart, .NET (bin/, obj/) y *.sqlite
├── README.md                             # Documentación principal del ecosistema híbrido
├── docs/                                 # Contexto, RF/RNF, Modelo/Arquitectura y 5 Diagramas
├── backend_net/
│   └── LactoRuta.SyncApi/                # Nodos 1 y 2 — ASP.NET Core Web API (Windows)
│       ├── Controllers/Api/SyncController.cs
│       ├── Data/ApplicationDbContext.cs
│       ├── DTOs/                         # EntregaSyncDto, ProductorSyncDto, SyncPush/Pull DTOs
│       ├── Models/                       # EntregaLecheEntity, ProductorEntity
│       ├── Repositories/                 # ISyncRepository, SyncRepository (ACID + LWW)
│       ├── Program.cs
│       └── appsettings.json              # PostgreSql (defecto) o SqlServer configurable
└── mobile_app/                           # Nodo 3 — App Flutter Offline-First (Clean Architecture)
    ├── lib/
    │   ├── core/                         # Tema minimalista, DI modular y validadores
    │   ├── domain/                       # Modelos POCO, SyncStatus, contratos y UseCases
    │   ├── data/                         # Drift (schema v2), SyncEngine PUSH/PULL, CSV Isolate
    │   └── presentation/                 # BLoCs UDF, 5 pestañas operativas y MobileViewportFrame
    └── test/                             # 22 pruebas automatizadas (CRUD, BLoC, CSV, Sync LWW y UI)
```

---

## 4. Documentación y Diagramas (`docs/`)

| Documento / Recurso | Contenido |
|---|---|
| [`docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md`](./docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md) | Diagnóstico real en Tarija, actores, objetivos y alineación **ODS 8 y ODS 9**. |
| [`docs/02_REQUISITOS_RF_Y_RNF.md`](./docs/02_REQUISITOS_RF_Y_RNF.md) | Matriz verificable de Requisitos Funcionales (`RF-01` a `RF-13`) y No Funcionales (`RNF-01` a `RNF-06`). |
| [`docs/03_MODELO_DATOS_Y_ARQUITECTURA.md`](./docs/03_MODELO_DATOS_Y_ARQUITECTURA.md) | Tablas SQLite ↔ clases POCO Dart, Clean Architecture, UDF y Active Recall. |
| [`docs/diagramas/`](./docs/diagramas/) | 5 diagramas PNG en alta resolución + fuente editable `Diagramas_LactoRuta_Tarija.drawio`. |

---

## 5. Equipo de Desarrollo — Grupo `PPG — Power One` (`Scrum + XP`)

| Rol en `PPG — Power One` | Integrante | Usuario GitHub | Enfoque Técnico Principal |
|---|---|---|---|
| **Líder de Proyecto & Tech Lead** | Carlos Mauricio Aramayo Castillo | `@Dracko23` | Clean Architecture, Web API ASP.NET Core, `SyncEngine` LWW y releases |
| **Co-Líder Técnico, Active Recall & UI** | Vladimir Sanchez Alcoba | `@vladimir865` | Liderazgo técnico, módulo Active Recall y diseño UI minimalista |
| **Desarrollador Full-Stack & Persistencia** | Estip Josué López Farfán | `@JosueLopez21` | Esquema SQLite/Drift, migraciones, Soft Delete e integridad referencial |
| **Desarrollador Full-Stack & Estado UDF** | Daniel Cazon | `@danicazon12` | Arquitectura reactiva UDF (`flutter_bloc`), `Stream` y filtros |
| **Desarrollador Full-Stack & UI/Calidad** | Bismark Delgado | `delgadooropezabismark-bot` | Pantallas Material 3, formularios de acopio y validación de calidad |

---

## 6. Instalación, Ejecución y Pruebas

### A. Levantar el Backend Intermediario en Windows (`backend_net/LactoRuta.SyncApi`)

1. Crea la base de datos `lactoruta_central_db` en **PostgreSQL** (o cambia `"DatabaseProvider": "SqlServer"` en `appsettings.json` si usas SQL Server Express).
2. Ajusta usuario/contraseña en `backend_net/LactoRuta.SyncApi/appsettings.json`.
3. Ejecuta la Web API:

```bash
cd backend_net/LactoRuta.SyncApi
dotnet restore
dotnet run
```

La API quedará disponible en `http://0.0.0.0:5050` y Swagger UI en `http://localhost:5050/swagger`.

### B. Ejecutar y Probar la App Flutter (`mobile_app/`)

```bash
cd mobile_app
flutter pub get
flutter analyze
flutter test --timeout 30s
flutter run
```

- **Emulador Android conectado al backend en Windows:** en la pestaña **Sincronizar**, usa `http://10.0.2.2:5050/api/sync`.
- **Teléfono físico en la misma red Wi-Fi:** usa la IP LAN de tu PC Windows (ej. `http://192.168.1.15:5050/api/sync`) y permite el puerto `5050` en el Firewall de Windows.
- **Linux / Desktop:** usa `http://localhost:5050/api/sync`.
