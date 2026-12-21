# LactoRuta V7 · operación y distribución local

```mermaid
flowchart TD
  H[Hoy] --> O[Anotar ordeño]
  H --> I[Historial de ordeños]
  I --> E{Libre y sin compartir}
  E -->|Sí| C[Corrección de litros y bitácora]
  E -->|No| G[Conservar el registro vinculado]
  O --> S[(SQLite y Drift)]
  C --> S
  S -->|Stream| B[Estado BLoC]
  B --> H
  S --> D[Declaración pendiente]
  D --> R[Recepción y control]
  R --> A[Litros aceptados]
  R --> X[Rechazo registrado]
  A --> L[Liquidación, abonos y saldo]
  S --> V[Venta directa, consumo, descarte o uso en lote]
  V --> T[Stock y venta de derivados]
  F[Mi campo] --> P[Práctica sin internet]
  P --> S
  F --> N[Ganado y confirmación de arete]
  N --> M[Mediciones y notas privadas]
  M --> S
  F --> U[Mapa municipal y pronóstico]
  U --> K[Base incluida y copia de consulta]
  J[Comunidad] --> Z[Publicación, comentario y moderación]
  Z --> S
  S <-->|Sesión autorizada y conexión| API[API .NET]
  API --> PG[(PostgreSQL por organización)]
```

La bitácora guarda el valor anterior. Las mediciones individuales no aumentan la producción general. Las notas privadas con foto se guardan fuera de la cola de archivos. La publicación en Comunidad se elige explícitamente. La capa municipal incluida es una referencia de límites. Los trazos de visitas no calculan rutas de carretera.

```mermaid
flowchart LR
  F[Fuentes verificadas] --> D[APK Debug de referencia]
  F --> K{Llave privada del equipo}
  K -->|Falta| P[Detener Release]
  K -->|Disponible| R[Release universal con R8]
  R --> C[Comparar certificado y manifiesto]
  D --> V[Medir reducción]
  C --> V
  V --> A[Teléfono A en modo avión]
  V --> B[Teléfono B en modo avión]
  A --> E[Verificar filas, foto y reapertura]
  B --> E
  E --> S[Comprobar reconexión]
  S --> M[Informe y entrega individual]
```

El segundo diagrama muestra el procedimiento. La distribución sigue pendiente de la firma y la validación física.
