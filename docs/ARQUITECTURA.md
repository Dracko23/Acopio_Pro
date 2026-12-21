# LactoRuta Tarija — Arquitectura V8.3

Documento técnico alineado con el código real en `mobile_app/` y `backend_net/LactoRuta.SyncApi/` (esquema SQLite `v5`, API ASP.NET Core 9 + PostgreSQL).

## 1. Arquitectura general (Clean Architecture + UDF)

```mermaid
flowchart TB
  subgraph UI["Presentación (Flutter + Material 3)"]
    SH["MainShellScreen (5 destinos)"]
    FM["Formularios responsivos (Entrega, Calidad, Ordeño, Declaración)"]
    BL["BLoC / Cubit (AcopioBloc, GestionGanaderaBloc, ActiveRecallBloc, CuadernoCubit)"]
  end
  subgraph DOM["Dominio (puro Dart)"]
    MD["Modelos (EntregaConCalidad, DeclaracionEntregaModel, Ganadería)"]
    UC["Casos de uso (ImportarPlanillaRutaUseCase, Gestión Ganadera, Acopio)"]
    RP["Contratos de repositorio"]
  end
  subgraph DAT["Datos (Offline-First)"]
    DB[("Drift / SQLite v5 (43 tablas)")]
    ISO["Isolate.run() (CSV / MBTiles)"]
    SYN["JornadaSync (backoff 30s→5m)"]
    EXT["Clima Open-Meteo / RSS / Cartografía MBTiles"]
  end
  subgraph SRV["Servidor Central"]
    API["ASP.NET Core 9 (/api/v62/*)"]
    PG[("PostgreSQL (jornadas_v62, fotos_v62, red)")]
  end
  SH --> FM --> BL --> UC --> RP
  RP --> DB
  UC --> ISO
  SYN <--> DB
  SYN <-->|HTTPS + Bearer SHA-256| API
  API --> PG
  EXT --> DB
```

## 2. Modelo entidad-relación (núcleo de negocio)

```mermaid
erDiagram
  RUTAS_ACOPIO ||--o{ PRODUCTORES : agrupa
  RUTAS_ACOPIO ||--o{ JORNADAS : programa
  PRODUCTORES ||--o{ REGISTROS_ORDENO : produce
  PRODUCTORES ||--o{ ENTREGAS_DECLARADAS : declara
  PRODUCTORES ||--o{ ENTREGAS_LECHE : entrega
  PRODUCTORES ||--o{ ANIMALES_HATO : posee
  ANIMALES_HATO ||--o{ EVENTOS_SANITARIOS : registra
  REGISTROS_ORDENO ||--o{ ENTREGAS_DECLARADAS : reserva
  REGISTROS_ORDENO ||--o{ USO_ORDENO : destina
  JORNADAS ||--o{ ENTREGAS_LECHE : recibe
  ENTREGAS_LECHE ||--o{ CONTROLES_CALIDAD : evalua
  ENTREGAS_LECHE ||--o| REPARTO_RECEPCION : vincula
  ENTREGAS_DECLARADAS ||--o| REPARTO_RECEPCION : concilia
  ENTREGAS_LECHE ||--o{ LIQUIDACIONES_ENTREGAS : liquida
  LIQUIDACIONES_ENTREGAS ||--o{ MOVIMIENTOS_PAGO : cobra
  ELABORACIONES_QUESERIA ||--o{ VENTAS_LOTE : vende
  VENTAS_LOTE ||--o| COBROS_VENTA : confirma
```

## 3. Casos de uso principales

```mermaid
flowchart LR
  P["Productor"] --> O["Registrar ordeño y ganado"]
  P --> D["Declarar entrega (sin generar saldo)"]
  P --> E["Consultar pagos y saldo por cobrar"]
  R["Recolector / Centro"] --> V["Recibir leche y control de calidad"]
  R --> L["Liquidar litros aceptados y abonos"]
  Q["Quesería"] --> T["Transformar leche disponible y vender lote"]
  A["Administrador"] --> S["Supervisar finca, cuentas y diagnósticos"]
```

## 4. Flujo de producción, entrega, recepción y cobro

```mermaid
flowchart LR
  O["Ordeño: 30 L"] --> D["Declaración: 25 L"]
  O --> Q["Disponible quesería: 5 L"]
  D --> R["Recepción: 25 L"]
  R --> AC["Aceptados: 23 L"]
  R --> RE["Rechazados: 2 L + motivo"]
  AC --> LI["Liquidación: 23 × Bs 5 = Bs 115"]
  LI --> CO["Cobro parcial: Bs 50"]
  LI --> SA["Saldo pendiente: Bs 65"]
```

## 5. Máquina de estados: Entrega y sincronización

```mermaid
stateDiagram-v2
  [*] --> Declarada: Productor registra (reserva litros)
  Declarada --> Anulada: Anulación antes de recepción
  Declarada --> Recibida: Centro vincula recepción
  Recibida --> Aceptada: Calidad registrada (parcial o total)
  Recibida --> Rechazada: Motivo obligatorio (0 L facturables)
  Aceptada --> Liquidada: Precio confirmado (Bs/L)
  Liquidada --> PagoParcial: Abono menor al saldo
  PagoParcial --> Pagada: Saldo igual a Bs 0.00
```

## 6. Sincronización offline-first (`/api/v62`)

```mermaid
sequenceDiagram
  participant U as Productor / Centro
  participant SQL as SQLite v5 (local)
  participant JS as JornadaSync
  participant API as LactoRuta.SyncApi
  participant PG as PostgreSQL
  U->>SQL: Guardar operación (transacción atómica)
  SQL-->>U: "Guardado en el teléfono"
  JS->>SQL: Leer filas sin ACK en revisiones_jornada
  JS->>API: POST /api/v62/jornada (Bearer + changes)
  alt Red caída o API no disponible
    API-->>JS: Timeout / ClientException
    JS-->>U: "Se enviará cuando vuelva la conexión"
    Note over JS: Espera progresiva 30s → 60s → 120s → 240s → 300s
  else Conflicto de revisión
    API-->>JS: 409 Conflict
    JS->>SQL: Archiva ambas versiones en decisiones_entrega
    JS-->>U: "Hay una diferencia que revisar"
  else Confirmado
    API->>PG: Transacción por (org, finca)
    PG-->>API: Nuevas revisiones
    API-->>JS: 200 OK
    JS->>SQL: Actualiza revisiones_jornada y sync_status
    JS-->>U: "Recibido por el centro"
  end
```

## 7. Migración de esquema SQLite (`v2 → v5`)

```mermaid
flowchart LR
  V2["v2 (sin origen_ordeno_id)"] -->|"ADD COLUMN origen_ordeno_id"| V3["v3"]
  V3 -->|"CREATE TABLE entregas_declaradas + índices"| V4["v4"]
  V4 -->|"beforeOpen CREATE TABLE IF NOT EXISTS"| V5["v5 (43 tablas)"]
  V5 --> CHK["PRAGMA integrity_check = ok & foreign_key_check = []"]
```

## 8. Permisos Android y capacidades (bajo demanda)

```mermaid
flowchart TB
  START["Inicio de app"] --> ZERO["Sin solicitud de permisos al abrir"]
  ZERO --> CAM["Cámara / QR / OCR -> CAMERA (al abrir captura)"]
  ZERO --> MIC["Dictado / Audio -> RECORD_AUDIO (al grabar)"]
  ZERO --> LOC["GPS / Recorridos -> COARSE/FINE_LOCATION (al medir)"]
  ZERO --> NOT["Recordatorios -> POST_NOTIFICATIONS Android 13+ (al agendar)"]
  CAM --> ALT["Alternativa manual disponible si se deniega o falta hardware"]
  MIC --> ALT
  LOC --> ALT
  NOT --> ALT
```

## 9. Despliegue híbrido

```mermaid
flowchart LR
  AND1["Android Productor (APK Release / SQLite)"] -->|HTTPS Bearer| API["ASP.NET Core 9 SyncApi"]
  AND2["Android Centro (APK Release / SQLite)"] -->|HTTPS Bearer| API
  LIN["Linux Desktop (laboratorio / panel)"] -->|HTTP localhost o HTTPS| API
  API --> PG[("PostgreSQL 16/18")]
```

## 10. Seguridad y aislamiento (V8.3)

- **Denegación por defecto:** `MainShellScreen._productorRestringidoPara` devuelve `''` (sin acceso multi-finca) cuando no existe un rol remoto autorizado (`administrador`, `acopiador`, `centro`, `queseria`) ni una finca configurada (`productorId == null`). `ProductorPagosScreen` y `ProductorGastosScreen` ya no hacen fallback a `productores.first.id`.
- **Autorización de boletas PDF:** `_abrirBoletaEntrega` valida que `entrega.productorId` coincida con la finca restringida antes de generar el PDF.
- **API y roles:** `/api/v62/*` autentica con Bearer SHA-256 en comparación de tiempo constante (`CryptographicOperations.FixedTimeEquals`), aísla por `(org, finca)` y exige `CanWrite(role, type)`. El controlador legado sin autenticación permanece deshabilitado fuera de `Development` con `LegacyLab=true`.
- **Red segura Android:** `src/main/res/xml/network_security_config.xml` exige **HTTPS** en Release (`cleartextTrafficPermitted="false"`), permitiendo HTTP solo para `127.0.0.1`, `localhost` y `10.0.2.2`. El perfil `src/debug/res/xml/network_security_config.xml` habilita HTTP local únicamente en compilaciones Debug.
