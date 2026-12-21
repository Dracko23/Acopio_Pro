# V6.1 — vertical local del productor

Este diagrama describe los componentes que participan en el flujo implementado en Flutter. Las recepciones de Acopio usan su propio BLoC y repositorio; no se insertan al guardar una declaración del productor.

```mermaid
flowchart LR
  U[Productor] --> H[Hoy]
  U --> A[Actividad]
  U --> R[Registrar]
  H --> O[Formulario de ordeño]
  R --> D[Declarar entrega propia]
  O --> GE[RegistrarOrdenoEvent]
  D --> DE[Registrar o actualizar declaración]
  A --> EA[Editar o anular declaración]
  GE --> B[GestionGanaderaBloc]
  DE --> B
  EA --> B
  B --> I[GestionGanaderaRepository]
  I --> IMPL[GestionGanaderaRepositoryImpl]
  IMPL --> DB[(Drift / SQLite)]
  DB --> ORD[(registros_ordeno)]
  DB --> DEC[(entregas_declaradas)]

  C[Recepción autorizada del centro] --> EF[Formulario de recepción]
  EF --> AB[AcopioBloc]
  AB --> AR[AcopioRepositoryImpl]
  AR --> REC[(entregas_leche)]
  DEC -. "sin reconciliación remota todavía" .- REC
```

## Persistencia y relación

```mermaid
erDiagram
  PRODUCTORES ||--o{ REGISTROS_ORDENO : produce
  PRODUCTORES ||--o{ ENTREGAS_DECLARADAS : declara
  REGISTROS_ORDENO o|..o{ ENTREGAS_DECLARADAS : "referencia opcional validada en repositorio"

  PRODUCTORES {
    text id PK
  }
  REGISTROS_ORDENO {
    text id PK
    text productor_id
    datetime fecha_utc
    real litros
  }
  ENTREGAS_DECLARADAS {
    text id PK
    text productor_id FK
    text comprador_nombre "nullable"
    text origen_ordeno_id "nullable, sin FK SQL"
    datetime fecha_hora_utc
    real litros
    real precio_pactado_bs "nullable"
    text estado
    int sync_status
    int updated_at_ms
    bool is_deleted
  }
  ENTREGAS_LECHE {
    text id PK
    text productor_id FK
    datetime fecha_hora_entrega
    real cantidad_litros
    text estado_operativo
  }
```

`origen_ordeno_id` se comprueba contra la finca propietaria y la suma de declaraciones vigentes antes de guardar o editar. Una declaración anulada se conserva como historial y deja de reservar litros. Guardar, editar o anular una declaración no crea una recepción, liquidación ni movimiento de pago.
