# Jornada y cuentas en V6.2

## Cómo se reparte la leche

```mermaid
flowchart LR
  O[Ordeño de la finca] --> D[Declaración vigente]
  D -->|anular antes de recibir| L[Litros libres]
  O --> L
  D -->|una sola vez| R[Recepción y control]
  R --> A[Litros aceptados]
  R --> X[Rechazo con motivo]
  A --> C[Liquidación por recepción]
  C --> P[Cobros con recibo]
  L --> Q[Elaboración]
  E[Compra externa] --> Q
  Q --> I[Inventario descontando merma]
  I --> V[Venta a precio de lote]
  V --> X[Confirmar cobro único]
```

El saldo de un ordeño descuenta las declaraciones vigentes, las recepciones directas de ese ordeño sin declaración y el uso en quesería. Recibir una declaración mantiene la reserva previa. La parte rechazada no vuelve automáticamente al inventario. Una declaración sin ordeño de origen queda identificada como tal.

## Relaciones en SQLite

```mermaid
erDiagram
  REGISTROS_ORDENO o|--o{ ENTREGAS_DECLARADAS : origen
  ENTREGAS_DECLARADAS o|--o| REPARTO_RECEPCION : confirma
  ENTREGAS_LECHE ||--o| REPARTO_RECEPCION : desglosa
  ENTREGAS_LECHE ||--|{ CONTROLES_CALIDAD : evalua
  ENTREGAS_LECHE ||--o| LIQUIDACIONES_ENTREGAS : liquida
  LIQUIDACIONES_ENTREGAS ||--o{ MOVIMIENTOS_PAGO : recibe
  REGISTROS_ORDENO ||--o{ USO_ORDENO : asigna
  USO_ORDENO o|--|| ELABORACIONES_QUESERIA : abastece
  ELABORACIONES_QUESERIA ||--o{ VENTAS_LOTE : descuenta
  VENTAS_LOTE ||--o| COBROS_VENTA : cobra
```

El diagrama expresa las reglas del repositorio. Los identificadores históricos de origen y liquidación se validan en transacción. La vista temporal `saldo_ordeno` se reconstruye al abrir la conexión.

## Intercambio entre finca y centro

```mermaid
sequenceDiagram
  participant P as Productor
  participant L as SQLite del dispositivo
  participant S as API .NET
  participant B as PostgreSQL
  participant C as Centro
  P->>L: Guardar ordeño y declaración
  P->>S: Verificar clave personal
  S-->>P: Usuario, organización, finca y rol
  P->>L: Confirmar vínculo una vez por cuenta
  loop Sesión abierta, reconexión o reanudación
    L->>S: Cambios y revisión conocida
    S->>B: Bloquear la jornada de la organización y la finca
    alt Rol autorizado, referencias y revisión válidas
      B-->>S: Confirmar cambios
      S-->>L: Registros permitidos con revisiones
      L->>L: Aplicar padres, dependencias y acuses en transacción
      loop Solo fotos pendientes o modificadas
        L->>S: Clave de evidencia y revisión
        S->>B: Validar rol, finca y registro de origen
        S-->>L: Nueva revisión o contenido autorizado
        L->>L: Confirmar si la foto local sigue igual
      end
    else Conflicto o falta de autorización
      S-->>L: Conservar cambios sin confirmar
      opt Dos ediciones de la misma declaración
        L->>S: Leer versión compartida
        L-->>P: Mostrar ambas versiones en alertas
        P->>L: Elegir versión admisible
        L->>L: Archivar las dos y revisar litros
      end
    end
  end
  C->>S: Leer declaración y devolver recepción con control
  S->>B: Validar litros, cobros y referencias
  L->>S: Siguiente consulta
  S-->>L: Recepción, cuenta y pagos según permisos
```

La jornada remota identifica una finca compartida. Cada dispositivo conserva su productor, ruta y jornada locales. Una recepción descargada se asocia a la jornada local más reciente de la ruta de esa finca. La cola incluye fotos de animales, aretes y comprobantes con registros relacionados. Se conservan en el dispositivo las rutas GPS, las recepciones sin declaración, el inventario, las tareas y las ventas de lote. Solo el productor y la administración de la finca reciben animales. El recolector y la quesería quedan fuera de las cuentas y pagos.
