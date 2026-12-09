<div align="center">

# AcopioPro Tarija — Arquitectura y Visión 2027

**Plataforma móvil comercial _Offline-First_ para gestión de acopio agroindustrial, georreferenciación rural sin señal, control económico en Bolivianos (Bs.), verificación activa de inocuidad y trazabilidad QR de finca a planta en el Valle Central de Tarija.**

![Offline-First](https://img.shields.io/badge/Arquitectura-Offline--First-0B3B36?style=for-the-badge)
![Clean Architecture + UDF](https://img.shields.io/badge/Patr%C3%B3n-Clean%20Architecture%20%2B%20UDF-1B7366?style=for-the-badge)
![GIS / Mapas Offline Tarija](https://img.shields.io/badge/GIS-Mapas%20Offline%20Tarija-D95D39?style=for-the-badge)
![Flutter + SQLite](https://img.shields.io/badge/Stack-Flutter%20%2B%20SQLite%20(Drift)-1F5D7A?style=for-the-badge)
![Etapa 1 — Arquitectura](https://img.shields.io/badge/Estado-Etapa%201%20%E2%80%94%20Arquitectura%202027-0B3B36?style=for-the-badge)

*UPDS Sede Tarija · Facultad de Ingenierías · Aplicaciones Móviles I (`SIS-0180`) · Docente: Ing. Nelson Huanca Victoria*

</div>

---

## 1. Problema Real y Propuesta de Valor (Valle Central de Tarija)

En las comunidades lecheras de **San Lorenzo** (*Tomatitas, Coimata, Erquis, Canasmoro, Rancho Norte*) y áreas rurales de **Cercado** (*Tolomosa, San Jacinto, Yesera*), la recolección diaria ocurre de madrugada (`04:30`–`07:30`) en rutas sin cobertura móvil 4G estable. A partir de la libre negociación de precios por calidad (`RM 175/2026`), operar con cuadernos húmedos o mensajes sueltos destruye rentabilidad:

| Dolor operativo real | Impacto económico que controla AcopioPro Tarija |
|---|---|
| **Contaminación de cisterna (`2.000 L`)** | Un solo bidón ácido (alcohol 72 % positivo) o `> 10,0 °C` arruina toda la carga del recorrido; la validación en origen frena la mezcla antes de cargar. |
| **Mermas no conciliadas entre finca y planta** | El código único por lote (`TAR-SL-YYYYMMDD-NNN`) enlaza finca, ruta y tanque receptor para auditar cada litro y porcentaje de merma. |
| **Liquidaciones quincenales imprecisas (`Bs.`)** | Tarifas y bonificaciones por cadena de frío (`<= 4,0 °C`) configurables por convenio, separando entregas aprobadas y rechazos documentados. |
| **Rutas sin señal 4G y rigidez territorial** | Operación 100 % offline en SQLite local y catálogos editables adaptables a nuevas comunidades (**Uriondo, Padcaya**) o cadenas **vitivinícolas y frutícolas**. |

---

## 2. Novedades Tecnológicas — Visión 2027

- **Mapa Geográfico Offline del Valle Central (`GIS / MBTiles`):** Rutas georreferenciadas (*San Lorenzo Norte*, *Valle Coimata*, *Cercado Rural*), geocercas de fincas (150 m) sin internet, mapa de calor de volumen recolectado y alertas sanitarias visuales sobre el mapa.
- **Trazabilidad QR por Bidón (Finca → Tanque Planta):** Identificador `UUID v4` y código QR único por entrega vinculando productor, GPS offline, parámetros sanitarios y conciliación en planta.
- **Control Económico Automático en Bolivianos (`Bs.`):** Cálculo instantáneo del monto estimado con bono por frío óptimo y comprobante offline para el productor.
- **Verificación Activa de Inocuidad en Campo:** Protocolo interactivo integrado al flujo de recepción que exige al operario confirmar de memoria umbrales críticos antes de aprobar o rechazar lotes en alerta (`> 8,0 °C` o prueba de alcohol positiva).

---

## 3. Arquitectura de 3 Capas de Datos y Flujo Unidireccional (UDF)

| Capa | Tecnología objetivo | Responsabilidad estricta |
|---|---|---|
| **1. Memoria (RAM — UDF)** | `flutter_bloc` + estados inmutables | Única fuente de verdad para renderizar `UI = f(Estado)` (filtros, semáforo sanitario, capas de mapa y verificación activa). Cero lógica SQL en la vista. |
| **2. Local Offline-First** | **SQLite (Drift)** + almacenamiento cifrado + caché de mapas | Persistencia atómica en el teléfono (`UUID`, `PRAGMA foreign_keys = ON`, `ON DELETE CASCADE`, `estado_sync = 'PENDIENTE'`) sobreviviente a cierre y reinicio sin señal. |
| **3. Sincronización Remota** | API REST + PostgreSQL central *(Etapa 3)* | Envío diferido e idempotente por `UUID` al recuperar cobertura 4G/Wi-Fi (`PENDIENTE -> SINCRONIZADO`). |

> Documentación arquitectónica completa en [`docs/etapa-1/00_ARQUITECTURA_Y_VISION_2027.md`](docs/etapa-1/00_ARQUITECTURA_Y_VISION_2027.md).

---

## 4. Galería Visual de Arquitectura (6 Diagramas Editables)

> Todos los diagramas se conservan editables en el archivo multipágina [`docs/etapa-1/diagramas/Diagramas_AcopioPro.drawio`](docs/etapa-1/diagramas/Diagramas_AcopioPro.drawio) (6 pestañas compatibles con `diagrams.net`).

### 4.1. Visión 2027 — Mapa Geográfico Offline y Módulos Comerciales
![Visión 2027 — Mapa Geográfico Offline y Módulos Comerciales](docs/etapa-1/diagramas/06_mapa_geografico_y_modulos_2027.png)

### 4.2. Arquitectura Comercial Offline-First por Capas
![Arquitectura Comercial Offline-First por Capas](docs/etapa-1/diagramas/05_arquitectura_offline_first.png)

### 4.3. Actores y Casos de Uso del Dominio
![Diagrama de Actores y Casos de Uso](docs/etapa-1/diagramas/01_actores_casos_uso.png)

### 4.4. Modelo Conceptual Entidad-Relación
![Modelo Conceptual Entidad-Relación](docs/etapa-1/diagramas/02_modelo_conceptual_er.png)

### 4.5. Diagrama de Clases UML
![Diagrama de Clases UML](docs/etapa-1/diagramas/03_diagrama_clases_uml.png)

### 4.6. Esquema Físico de Base de Datos Relacional (`UUID`)
![Esquema Físico de Base de Datos Relacional](docs/etapa-1/diagramas/04_esquema_fisico_bd.png)

---

## 5. Estructura Modular del Proyecto (Etapa 1 — Arquitectura Limpia sin Código Prematuro)

```text
Acopio_Pro/
├── .github/
│   ├── CODEOWNERS                                   # Revisión obligatoria por @Dracko23
│   └── pull_request_template.md                     # Checklist estándar de PR hacia develop
├── .gitignore
├── README.md
├── docs/
│   ├── etapa-1/
│   │   ├── README.md
│   │   ├── 00_ARQUITECTURA_Y_VISION_2027.md
│   │   ├── diagramas/
│   │   │   ├── 01_actores_casos_uso.png
│   │   │   ├── 02_modelo_conceptual_er.png
│   │   │   ├── 03_diagrama_clases_uml.png
│   │   │   ├── 04_esquema_fisico_bd.png
│   │   │   ├── 05_arquitectura_offline_first.png
│   │   │   ├── 06_mapa_geografico_y_modulos_2027.png
│   │   │   └── Diagramas_AcopioPro.drawio
│   │   └── entregas_equipo/                         # Recibe los 4 PRs aprobados en develop
│   └── etapa-2/                                     # Reservado para Etapa 2
└── mobile_app/                                      # Clean Architecture lista (solo .gitkeep en Etapa 1)
    ├── assets/
    │   ├── iconos/
    │   └── mapas_offline/
    ├── lib/
    │   ├── core/          (theme/, utils/)
    │   ├── data/          (local/, remote/, repositories/)
    │   ├── domain/        (models/, usecases/)
    │   └── presentation/  (bloc/, screens/, widgets/)
    └── test/              (data/, domain/, presentation/)
```

---

## 6. Equipo de Ingeniería y Flujo Colaborativo en GitHub

| N.º | Integrante | Usuario GitHub | Rama personal | Entregable asignado (Etapa 1) |
|---|---|---|---|---|
| 1 | Carlos Mauricio Aramayo Castillo | `@Dracko23` | `Mauricio-Aramayo` | Coordinación, estructura modular, README visual 2027 y 6 diagramas |
| 2 | Estip Josué López Farfán | `@JosueLopez21` | `Josue-Lopez` | `docs/etapa-1/entregas_equipo/01_modulo_geografia_mapa_offline.md` |
| 3 | Integrante 3 *(nombre por confirmar)* | `@danicazon12` | `Dani-Cazon` | `docs/etapa-1/entregas_equipo/02_negocio_tarifas_y_calidad.md` |
| 4 | Integrante 4 *(nombre por confirmar)* | `delgadooropezabismark-bot` | `Bismark-Delgado` | `docs/etapa-1/entregas_equipo/03_arquitectura_modulos_y_datos.md` |
| 5 | Integrante 5 *(nombre por confirmar)* | `@vladimir865` | `Vladimir-865` | `docs/etapa-1/entregas_equipo/04_ux_2027_y_plan_etapas.md` |

### Estrategia de Ramas
- **`main`:** Rama oficial y estable. Solo `@Dracko23` autoriza integraciones desde `develop`.
- **`develop`:** Rama de integración del equipo; recibe los Pull Requests de las 5 ramas personales.
- **`etapas`:** Rama de distribución donde se publican los paquetes de trabajo por etapa (`etapa-1/`, y posteriormente `etapa-2/`).
- **Flujo del equipo:** `git switch develop && git pull` → `git switch -c <Tu-Rama-Personal>` → extraer archivo desde `origin/etapas` → `commit` → `push` → Pull Request hacia **`develop`** (revisor `@Dracko23`).
