<div align="center">

# LactoRuta Tarija V2 — Ecosistema Agro-Lechero Offline-First (3 Nodos)

### BD Central (PostgreSQL / SQL Server) + ASP.NET Core Web API + App Móvil Flutter & Drift

[![Versión](https://img.shields.io/badge/Versi%C3%B3n-V2%20Agro--Lechera%20%7C%203%20Nodos-133E2B?style=for-the-badge)](https://github.com/Dracko23/Acopio_Pro)
[![Backend](https://img.shields.io/badge/ASP.NET%20Core-Web%20API%20%7C%20Swagger-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](./backend_net/LactoRuta.SyncApi)
[![Flutter](https://img.shields.io/badge/Flutter-Drift%20SQLite%20%2B%20BLoC-02569B?style=for-the-badge&logo=flutter&logoColor=white)](./mobile_app)
[![Sincronización](https://img.shields.io/badge/Sync-UUID%20v4%20%7C%20LWW%20UTC%20%7C%20Soft%20Delete-15803D?style=for-the-badge)](#2-arquitectura-distribuida-de-3-nodos)
[![Metodología](https://img.shields.io/badge/Metodolog%C3%ADa-Scrum%20%2B%20XP-B45309?style=for-the-badge)](#5-equipo-de-desarrollo--grupo-ppg--power-one-scrum--xp)
[![Pruebas](https://img.shields.io/badge/Flutter%20Test-26%2F26%20Passing-15803D?style=for-the-badge)](#6-instalación-ejecución-y-pruebas)

**Universidad Privada Domingo Savio (UPDS — Sede Tarija)**  
**Docente:** Ing. Nelson Huanca Victoria · **Grupo:** `PPG — Power One`

</div>

---

## 1. Problemática Real en el Valle Central de Tarija y Solución V2

En el **Valle Central de Tarija** —donde **San Lorenzo** concentra entre el **50 % y 65 %** de la producción lechera regional (*Erquis, Canasmoro, Tomatitas, Coimata, Rancho Norte*) junto a **Cercado** (*Tolomosa, San Jacinto*) y **Padcaya**— las familias productoras y recolectores enfrentan rutas de madrugada sin cobertura 4G, mermas térmicas, retrasos en liquidaciones de planta (**EBA San Lorenzo, PIL Tarija, Prolac**) y la necesidad de calcular rentabilidad real tras la **desregulación de precios de abril de 2026** (tarifa de referencia `Bs 4,20/L`).

**LactoRuta Tarija V2** une una experiencia de producto **editorial agro-lechera** en 5 módulos diarios con una arquitectura distribuida **Offline-First de 3 nodos**:

1. **Inicio (Tablero Ejecutivo del Valle):** Valor a liquidar hoy en **Bolivianos (`Bs.`)**, litros útiles segregados entre **Planta Industrial (EBA/PIL)** y **Quesería Artesanal**, vacas en ordeño y 4 accesos rápidos de 1 toque.
2. **Acopio (Trazabilidad, Frío y Enrutamiento Inteligente):** CRUD offline en SQLite, importación masiva CSV en `Isolate.run()` y clasificación automática del destino:
   - `<= 6.0 °C` y alcohol 72° OK → **Planta Industrial (EBA/PIL)**
   - `6.1 – 9.5 °C` y alcohol 72° OK → **Quesería Artesanal** (evita pérdida total)
   - `> 9.5 °C` o coagulación por alcohol → **Rechazada** (`Bs 0,00`)
3. **Hato y Fincas:** Ficha ganadera persistida en SQLite (`hatos_fincas`) con raza predominante (*Holstein, Jersey, Criollo Tarijeño, Pardo Suizo*), relación vacas en ordeño / total cabezas, estado sanitario (mastitis/CMT) y saldo por cobrar en `Bs.`.
4. **Quesería y Costos:**
   - **Calculadora de Queso Criollo/Chaqueño y Yogurt:** Estima rendimiento ajustado por sólidos de raza, suero útil, ganancia neta frente a vender leche cruda y guarda lotes en bitácora local SQLite (`bitacora_queseria`).
   - **Hoja de Costos Lecheros (`Bs/L`):** Simulador de punto de equilibrio diario por vaca (forraje, balanceado, sanidad, mano de obra vs. precio de planta).
5. **Sincronizar (Consola 3 Nodos):** Topología viva `Flutter SQLite <-> ASP.NET API <-> PostgreSQL`, URL configurable sin recortes y ejecución `PUSH / PULL` con **UUID v4**, **Last-Write-Wins (LWW Epoch UTC)** y **Soft Delete (`IsDeleted`)**.

---

## 2. Arquitectura Distribuida de 3 Nodos

| Nodo | Tecnología | Ubicación en el Repo | Responsabilidad Principal |
|---|---|---|---|
| **Nodo 1 — BD Central** | PostgreSQL 16/18 o SQL Server | `backend_net/LactoRuta.SyncApi/appsettings.json` | Almacenamiento consolidado de `entregas_leche_sync` y `productores_sync` en la planta central (`lactoruta_central`). |
| **Nodo 2 — Web API Intermediaria** | ASP.NET Core (.NET 9), EF Core, Swagger | [`backend_net/LactoRuta.SyncApi/`](./backend_net/LactoRuta.SyncApi) | Controlador delgado (`SyncController`, 0 referencias a `DbContext`) + DTOs `record` + `ISyncRepository` con transacciones ACID, idempotencia por UUID y LWW. |
| **Nodo 3 — App Cliente Offline-First** | Flutter, Drift/SQLite, `http`, BLoC, `Isolate.run()` | [`mobile_app/`](./mobile_app) | Clean Architecture (`presentation -> domain <- data`), SQLite como SSOT, `hatos_fincas`, `bitacora_queseria`, importación CSV en `Isolate.run()` y `SyncEngine` (`PUSH`/`PULL` HTTP fuera de `db.transaction()`). |

### Endpoints Oficiales de la Web API (`http://0.0.0.0:5050`)

| Método | Ruta | Descripción |
|---|---|---|
| `GET` | `/api/sync/health` | Verificación de conectividad y marca de tiempo Epoch UTC del servidor. |
| `GET` | `/api/sync/pull?since={sinceMs}` | Devuelve productores y entregas con `UpdatedAtMs > sinceMs` (incluyendo `IsDeleted = true`). |
| `POST` | `/api/sync/push` | Procesa lotes del móvil en transacción atómica aplicando idempotencia por `Id` (`UUID v4`) y LWW (`UpdatedAtMs`). Retorna `{ insertados, actualizados, conflictosServidorGana, timestampServidorMs }`. |
| `GET` | `/swagger` | Interfaz Swagger UI habilitada para pruebas de idempotencia y conflictos LWW. |

---

## 3. Estructura del Repositorio

```text
Acopio_Pro/
├── .github/                              # CODEOWNERS y plantilla de Pull Request
├── .gitignore                            # Exclusiones Flutter/Dart, .NET (bin/, obj/) y *.sqlite
├── README.md                             # Documentación oficial LactoRuta Tarija V2 (3 Nodos)
├── docs/                                 # Contexto, RF/RNF, Modelo/Arquitectura y 5 Diagramas
├── backend_net/
│   └── LactoRuta.SyncApi/                # Nodos 1 y 2 — ASP.NET Core Web API
│       ├── Controllers/Api/SyncController.cs
│       ├── Data/ApplicationDbContext.cs
│       ├── DTOs/                         # EntregaSyncDto, ProductorSyncDto, SyncPush/Pull DTOs
│       ├── Models/                       # EntregaLecheEntity, ProductorEntity
│       ├── Repositories/                 # ISyncRepository, SyncRepository (ACID + LWW)
│       ├── Program.cs
│       └── appsettings.json              # PostgreSql (defecto) o SqlServer configurable
└── mobile_app/                           # Nodo 3 — App Flutter Offline-First (Clean Architecture)
    ├── lib/
    │   ├── core/                         # Tema Editorial Valle (#F7F5F0 / #133E2B / #B45309) y DI
    │   ├── domain/                       # Modelos POCO, SyncStatus, Quesería/Costos y UseCases
    │   ├── data/                         # Drift v2, hatos_fincas, bitacora_queseria, SyncEngine, Isolate CSV
    │   └── presentation/                 # BLoCs UDF, 5 pestañas V2 y MobileViewportFrame (460px)
    └── test/                             # 26 pruebas automatizadas (CRUD, BLoC, CSV, Quesería, Sync LWW y UI)
```

---

## 4. Documentación y Diagramas (`docs/`)

| Documento / Recurso | Contenido |
|---|---|
| [`docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md`](./docs/01_CONTEXTO_PROBLEMA_Y_OBJETIVOS.md) | Diagnóstico real en Tarija, actores, objetivos y alineación **ODS 8 y ODS 9**. |
| [`docs/02_REQUISITOS_RF_Y_RNF.md`](./docs/02_REQUISITOS_RF_Y_RNF.md) | Matriz verificable de Requisitos Funcionales (`RF-01` a `RF-13`) y No Funcionales (`RNF-01` a `RNF-06`). |
| [`docs/03_MODELO_DATOS_Y_ARQUITECTURA.md`](./docs/03_MODELO_DATOS_Y_ARQUITECTURA.md) | Tablas SQLite ↔ clases POCO Dart, Clean Architecture y flujo UDF. |
| [`docs/diagramas/`](./docs/diagramas/) | 5 diagramas PNG en alta resolución + fuente editable `Diagramas_LactoRuta_Tarija.drawio`. |

---

## 5. Equipo de Desarrollo — Grupo `PPG — Power One` (`Scrum + XP`)

| Rol en `PPG — Power One` | Integrante | Usuario GitHub | Enfoque Técnico Principal |
|---|---|---|---|
| **Líder de Proyecto & Tech Lead** | Carlos Mauricio Aramayo Castillo | `@Dracko23` | Clean Architecture, Web API ASP.NET Core, `SyncEngine` LWW y dominio quesero/costos |
| **Co-Líder Técnico & Diseño Product UI/UX** | Vladimir Sanchez Alcoba | `@vladimir865` | Liderazgo técnico, diseño editorial Valle de Tarija y módulo de Quesería/Costos |
| **Desarrollador Full-Stack & Persistencia** | Estip Josué López Farfán | `@JosueLopez21` | Esquema SQLite/Drift v2, `hatos_fincas`, `bitacora_queseria` y Soft Delete |
| **Desarrollador Full-Stack & Estado UDF** | Daniel Cazon | `@danicazon12` | Arquitectura reactiva UDF (`flutter_bloc`), liquidaciones `Bs.` y `Stream` de sincronización |
| **Desarrollador Full-Stack & QA / Evidencias** | Bismark Delgado | `delgadooropezabismark-bot` | Laboratorio del Caos en 3 nodos, pruebas automatizadas (26/26) y documentación |

---

## 6. Instalación, Ejecución y Pruebas

### A. Levantar el Backend Intermediario (`backend_net/LactoRuta.SyncApi`)

1. Crea la base de datos `lactoruta_central` en **PostgreSQL** (o cambia `"DatabaseProvider": "SqlServer"` en `appsettings.json` si usas SQL Server Express).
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
- **Teléfono físico en la misma red Wi-Fi:** usa la IP LAN de tu PC (ej. `http://192.168.1.15:5050/api/sync`) y permite el puerto `5050` en el Firewall.
- **Linux / Desktop:** usa `http://localhost:5050/api/sync`.
