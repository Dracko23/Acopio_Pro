# Catálogo de Diagramas — LactoRuta Tarija V8.3

Índice completo de diagramas gráficos históricos (`.png` / `.drawio`) y los **17 diagramas Mermaid** actualizados al código real.

## Artefactos gráficos previos
- [01 — Modelo conceptual ER (PNG)](01_modelo_conceptual_er.png)
- [02 — Diagrama de clases UML (PNG)](02_diagrama_clases_uml.png)
- [03 — Modelo lógico relacional (PNG)](03_modelo_logico_relacional.png)
- [04 — Esquema físico SQLite (PNG)](04_esquema_fisico_sqlite.png)
- [05 — Arquitectura UDF Offline (PNG)](05_arquitectura_udf_offline.png)
- [Fuente editable Draw.io](Diagramas_LactoRuta_Tarija.drawio)
- Documentos previos: [06 Vertical Productor](06_vertical_productor_v6.md) · [07 Jornada](07_jornada_v62.md) · [08 Producto](08_producto_v63.md) · [09 Actividad y Campo](09_actividad_y_campo_v7.md) · [10 V8](10_v8.md)

---

## 1. Diagrama de casos de uso
```mermaid
flowchart LR
  P["Productor"] --> U1["Registrar ganado y ordeño"]
  P --> U2["Declarar entrega (sin saldo)"]
  P --> U3["Ver pagos, saldo y PDF propio"]
  R["Recolector / Acopiador"] --> U4["Ver ruta y recibir leche"]
  C["Centro de acopio"] --> U5["Controlar calidad y rechazos"]
  C --> U6["Liquidar aceptados y registrar abonos"]
  Q["Quesería"] --> U7["Transformar leche y vender lote"]
  A["Administrador"] --> U8["Gestionar finca y diagnóstico"]
```

## 2. Diagrama de arquitectura general
```mermaid
flowchart TB
  UI["Flutter Material 3 (Android / Linux / Windows)"] --> BL["BLoC / Cubit"]
  BL --> DOM["Domain (Modelos + UseCases + Contratos)"]
  DOM --> DAT["Data (Repositorios + Mappers + Services)"]
  DAT --> SQL[("Drift / SQLite v5 (43 tablas)")]
  DAT --> ISO["Isolate.run() (CSV / MBTiles)"]
  DAT --> API["ASP.NET Core 9 SyncApi (/api/v62/*)"]
  API --> PG[("PostgreSQL 16/18")]
```

## 3. Diagrama Clean Architecture (regla de dependencia)
```mermaid
flowchart LR
  P["presentation/ (Screens, Widgets, BLoC)"] --> D["domain/ (Models, UseCases, Repository Interfaces)"]
  DA["data/ (Drift DB, DTOs, RepositoryImpl, Services)"] --> D
  CORE["core/ (AppTheme, DI Modules)"] --> P
  CORE --> DA
  CORE --> D
```

## 4. Diagrama de clases principales
```mermaid
classDiagram
  class AppDatabase {
    +int schemaVersion = 5
    +MigrationStrategy migration
  }
  class AcopioRepositoryImpl {
    +getProductores()
    +crearEntrega()
    +inicializarPrimeraFinca()
  }
  class GestionGanaderaRepositoryImpl {
    +registrarOrdeno()
    +registrarDeclaracionEntrega()
    +crearLiquidacionEntrega()
    +registrarMovimientoPago()
  }
  class JornadaSync {
    +int fallosConsecutivos
    +calcularEsperaReintento()
    +conectar()
    +actualizar()
    +resolver()
    +salir()
  }
  class AcopioBloc
  class GestionGanaderaBloc
  AcopioBloc --> AcopioRepositoryImpl
  GestionGanaderaBloc --> GestionGanaderaRepositoryImpl
  AcopioRepositoryImpl --> AppDatabase
  GestionGanaderaRepositoryImpl --> AppDatabase
  JornadaSync --> AppDatabase
```

## 5. Diagrama entidad-relación SQLite (`v5`, núcleo)
```mermaid
erDiagram
  rutas_acopio ||--o{ productores : agrupa
  rutas_acopio ||--o{ jornadas : programa
  productores ||--o{ hatos_fincas : resume
  productores ||--o{ animales_hato : posee
  animales_hato ||--o{ eventos_sanitarios : evalua
  productores ||--o{ registros_ordeno : produce
  registros_ordeno ||--o{ entregas_declaradas : reserva
  registros_ordeno ||--o{ uso_ordeno : destina
  jornadas ||--o{ entregas_leche : registra
  entregas_leche ||--o{ controles_calidad : verifica
  entregas_leche ||--o| reparto_recepcion : concilia
  entregas_declaradas ||--o| reparto_recepcion : vincula
  entregas_leche ||--o{ liquidaciones_entregas : liquida
  liquidaciones_entregas ||--o{ movimientos_pago : abona
```

## 6. Diagrama entidad-relación PostgreSQL (`LactoRuta.SyncApi`)
```mermaid
erDiagram
  jornadas_v62 {
    text org PK
    text finca PK
    jsonb datos
  }
  fotos_v62 {
    text org PK
    text finca PK
    text clave PK
    int revision
    bytea foto
  }
  entregas_leche_sync {
    uuid Id PK
    varchar CodigoLote
    varchar ProductorId
    bigint UpdatedAtMs
    bool IsDeleted
  }
  productores_sync {
    uuid Id PK
    varchar CodigoProductor
    bigint UpdatedAtMs
    bool IsDeleted
  }
  jornadas_v62 ||--o{ fotos_v62 : adjunta
```

## 7. Diagrama de secuencia del ordeño
```mermaid
sequenceDiagram
  participant U as Productor
  participant UI as ProductorOrdenoScreen
  participant B as GestionGanaderaBloc
  participant R as GestionGanaderaRepositoryImpl
  participant DB as SQLite v5
  U->>UI: Ingresa 30 L (Mañana) y guarda
  UI->>B: RegistrarOrdenoEvent
  B->>R: registrarOrdeno()
  R->>DB: INSERT registros_ordeno (transacción)
  DB-->>R: Confirmado
  R-->>B: Lista actualizada
  B-->>UI: Redibuja KPI y saldo disponible (30.0 L)
```

## 8. Diagrama de entrega y recepción
```mermaid
sequenceDiagram
  participant P as Productor
  participant C as Centro / Recolector
  participant DB as SQLite / API
  P->>DB: Declarar 25 L (reserva sobre ordeño 30 L -> quedan 5 L)
  C->>DB: Vincular recepción (25 L, 2 L rechazados con motivo)
  DB-->>P: 23 L aceptados, 2 L rechazados, 5 L disponibles
```

## 9. Diagrama de calidad y rechazo
```mermaid
stateDiagram-v2
  [*] --> PendienteRevision
  PendienteRevision --> Aceptada: Temp, densidad y alcohol OK (0 L rech.)
  PendienteRevision --> AceptadaParcial: Rechazo menor al total + motivo >= 5 chars
  PendienteRevision --> Rechazada: Alcohol cortado o rechazo total + motivo >= 5 chars
  Aceptada --> Liquidable
  AceptadaParcial --> Liquidable: Solo litros aceptados
  Rechazada --> [*]: 0 L facturables
```

## 10. Diagrama de liquidación y cobros
```mermaid
flowchart LR
  AC["23 L aceptados"] --> LI["Liquidación: 23 × Bs 5 = Bs 115.00"]
  LI --> P1["Pago parcial: Bs 50.00 (ref. única)"]
  P1 --> SA["Saldo pendiente: Bs 65.00"]
  P1 --> DUP["Misma referencia -> DomainValidationException"]
  P1 --> OVR["Monto > saldo -> DomainValidationException"]
```

## 11. Diagrama de transformación en quesería
```mermaid
flowchart LR
  O["Ordeño 30 L"] --> D["Declaración 25 L"]
  O --> Q["Leche libre 5 L"]
  Q --> E["elaboraciones_queseria + uso_ordeno"]
  E --> I["Inventario disponible (unidades)"]
  I --> V["ventas_lote"]
  V --> CO["cobros_venta (cobro único)"]
```

## 12. Diagrama de sincronización Offline-First
```mermaid
sequenceDiagram
  participant A as App (JornadaSync)
  participant S as SQLite v5
  participant API as /api/v62/jornada
  A->>S: Leer cambios sin ACK en revisiones_jornada
  A->>API: POST changes + Bearer SHA-256
  alt HTTP 200
    API-->>A: Nuevas revisiones
    A->>S: Guardar ACK y sync_status=0
    A-->>A: "Recibido por el centro"
  else HTTP 409
    API-->>A: Conflicto
    A->>S: Archivar local y remota en decisiones_entrega
    A-->>A: "Hay una diferencia que revisar"
  end
```

## 13. Diagrama de recuperación de conexión
```mermaid
flowchart LR
  ERR["Timeout / ClientException"] --> MSG["Guardado en el teléfono · Se enviará cuando vuelva la conexión"]
  MSG --> B1["30 s"] --> B2["60 s"] --> B3["120 s"] --> B4["240 s"] --> B5["300 s (tope)"]
  B1 --> OK["Reconexión HTTP 200 -> reset a 0 fallos"]
  B2 --> OK
  B5 --> OK
```

## 14. Diagrama de migraciones SQLite
```mermaid
flowchart LR
  V2["v2"] -->|"ADD COLUMN origen_ordeno_id"| V3["v3"]
  V3 -->|"CREATE TABLE entregas_declaradas"| V4["v4"]
  V4 -->|"beforeOpen CREATE TABLE IF NOT EXISTS"| V5["v5 (43 tablas)"]
  V5 --> PR["integrity_check = ok · foreign_key_check = []"]
  ERR["Fallo en transacción"] --> RB["ROLLBACK (conserva versión y datos previos)"]
```

## 15. Diagrama de permisos y roles
```mermaid
flowchart TB
  REQ["Solicitud de vista / acción"] --> REM{"¿Rol remoto en servidor?"}
  REM -->|"administrador"| ALL["Acceso total a la finca"]
  REM -->|"acopiador / centro / queseria"| OPS["Operaciones de su rol"]
  REM -->|"productor"| OWN["Solo productorId propio"]
  REM -->|"desconocido"| DENY["Denegación por defecto ('')"]
  REM -->|"null (offline)"| LOC{"¿productorId configurado?"}
  LOC -->|"No"| DENY
  LOC -->|"Sí + perfil productor"| OWN
```

## 16. Diagrama de cámara y sensores
```mermaid
flowchart LR
  ACT["Acción del usuario"] --> PERM{"Permiso concedido y sensor disponible?"}
  PERM -->|"Sí"| NAT["CamaraCampo.kt / CampoAndroid.kt / Herramientas.kt"]
  PERM -->|"No / denegado"| MAN["Alternativa manual (texto, entrada de arete, parcela tocando mapa)"]
  NAT --> LOC["Almacenamiento local SQLite (fotos/audio/GeoJSON)"]
```

## 17. Diagrama de despliegue Android, API y PostgreSQL
```mermaid
flowchart LR
  T1["Android A (APK Release, HTTPS)"] --> API["ASP.NET Core 9 SyncApi"]
  T2["Android B (APK Release, HTTPS)"] --> API
  DEV["PC Windows / Linux (Debug HTTP localhost o LAN)"] --> API
  API --> PG[("PostgreSQL 16/18")]
```
