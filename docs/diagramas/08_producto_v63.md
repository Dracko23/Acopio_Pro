# LactoRuta V6.3

## Arquitectura y componentes

```mermaid
flowchart TB
  UI[Flutter Material 3] -->|Eventos| B[AcopioBloc y GestionGanaderaBloc]
  UI -->|Agenda y balance| C[CuadernoCubit]
  B --> R[Repositorios de dominio]
  C --> CR[CuadernoRepository]
  R --> D[Drift y transacciones SQLite]
  CR --> D
  D -->|Consultas y cambios| B
  B -->|Estados| UI
  C -->|Estados| UI
  UI --> E[Servicios de clima y noticias]
  E --> F[Open-Meteo y RSS]
  E --> D
  UI --> PDF[ComprobantePdfService]
  UI --> T[CapturaCampo]
  T --> A[Android por MethodChannel]
  A --> M[Cámara, ML Kit, GPS, dictado y avisos]
  T --> D
  D <--> S[JornadaSync]
  S <-->|Sesión, cambios y fotos| API[ASP.NET Core]
  API --> DB[EF Core y Npgsql]
  DB --> P[(PostgreSQL por organización y finca)]
```

La composición de los servicios locales parte de `mobile_app/lib/main.dart`. El cliente compara registros con su última revisión confirmada. La API valida la cuenta y bloquea la jornada durante cada actualización. Consulta la [secuencia de reintentos, comprobantes y jornada productiva](07_jornada_v62.md).

## Navegación

```mermaid
flowchart LR
  Inicio[Configurar finca] --> Hoy
  Hoy --> Accion[Registrar]
  Hoy --> Alertas[Centro de alertas]
  Accion --> Ordeno[Ordeño]
  Accion --> Declaracion[Declarar entrega]
  Actividad --> Detalle[Detalle, edición o anulación según estado]
  Negocio[Mi negocio] --> Finca[Ordeño, ganado y sanidad]
  Negocio --> Acopio[Ruta, recepciones y productores]
  Negocio --> Transformar[Lotes, inventario y ventas]
  Negocio --> Dinero[Gastos, cobros y balance]
  Explorar --> Agenda[Agenda de campo]
  Explorar --> Balance[Estado de cuenta y PDF]
  Explorar --> Feed[Noticias y comunidad]
  Explorar --> Guias[Aprendizaje y herramientas]
  Explorar --> Cuenta[Mi organización]
  Alertas --> Agenda
  Alertas --> Actividad
  Alertas --> Negocio
```

## Relaciones añadidas al modelo de la jornada

```mermaid
erDiagram
  PRODUCTORES ||--o{ AGENDA_CAMPO : programa
  PRODUCTORES ||--o{ DECISIONES_ENTREGA : conserva
  LIQUIDACIONES_ENTREGAS o|--o{ AGENDA_CAMPO : recuerda
  PRODUCTORES ||--o{ ANIMALES_HATO : identifica
  ANIMALES_HATO ||--o{ MEDICIONES_HATO : mide
  PRODUCTORES ||--o{ FINCA_LOTE : gestiona
  ELABORACIONES_QUESERIA ||--o| FINCA_LOTE : pertenece
  ELABORACIONES_QUESERIA ||--o{ VENTAS_LOTE : descuenta
  VENTAS_LOTE ||--o| COBROS_VENTA : confirma
  EVIDENCIAS_LOCALES ||--o| COLA_FOTOS : encola
```

Una medición por animal y día, una finca por lote identificado y un cobro por venta. La cola se vincula por clave de evidencia mediante disparador. La API almacena fotos aparte de los datos de la jornada.

## Casos de uso

```mermaid
flowchart LR
  P[Productor] --> O([Registrar producción y declarar entrega])
  P --> H([Consultar ganado, tareas y saldos])
  R[Recolector] --> V([Visitar y documentar recepción])
  C[Centro] --> V
  Q[Quesería] --> V
  C --> L([Liquidar litros aceptados y abonar])
  P --> L
  Q --> B([Transformar, descontar stock y vender localmente])
  D[Administración] --> M([Revisar el intercambio de su finca])
  V --> K([Documentar el control y justificar rechazo])
  L --> PDF([Generar comprobante])
```

Los casos representan tareas de trabajo. La autorización remota depende de la cuenta y del tipo de registro, como se detalla en el [README](../../README.md).
