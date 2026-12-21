# Guion de Demostración (10 minutos) — LactoRuta Tarija

Demostración estructurada para la defensa de **Aplicaciones Móviles I (`SIS-0180`)**.

| Tiempo | Paso | Qué mostrar | Tema de la materia |
|---|---|---|---|
| `0:00 – 0:45` | Contexto y arranque | Presentar el problema en Tarija, abrir la app sin pedir permisos al inicio y configurar finca. | Intención del producto, permisos bajo demanda |
| `0:45 – 1:45` | Ganado y ordeño | Registrar 1 animal (con arete/foto) y anotar ordeño de `30 L` en SQLite. | CRUD local Drift/SQLite, UI declarativa |
| `1:45 – 3:00` | Declaración y recepción | Declarar `25 L` (sin crear saldo). En **Acopio → Recepciones**, vincular, registrar `4 °C`, `1.031`, alcohol aprobado y `2 L` rechazados con motivo. | BLoC / UDF, validaciones, relaciones PK/FK |
| `3:00 – 4:15` | Liquidación, cobro y quesería | Liquidar `23 L × Bs 5 = Bs 115`, registrar pago parcial de `Bs 50` → saldo `Bs 65`. Verificar `5 L` libres para quesería y transformación. | Integridad transaccional, cero doble conteo |
| `4:15 – 5:15` | Seguridad y aislamiento | Mostrar vista `Productor` (oculta otras fincas y bloquea PDFs ajenos) y estado `"Sin evaluación registrada"` sin CMT fechado. | Control de acceso y evidencia sanitaria |
| `5:15 – 6:15` | Concurrencia e Isolate | Mostrar importación CSV (`Acopio → Recepciones → Importar CSV`). | `Isolate.run()`, `Stream`, manejo de excepciones |
| `6:15 – 7:15` | Campo y Active Recall | Abrir Mapa/parcela manual, cámara/QR/audio (o alternativa manual) y responder 1 tarjeta de **Active Recall**. | Sensores Android, alternativas manuales, Active Recall |
| `7:15 – 8:30` | Modo avión y reinicio | Activar modo avión, crear/editar registro (`"Guardado en el teléfono"`), cerrar app desde recientes y reabrir. | Offline-First, persistencia tras reinicio |
| `8:30 – 9:30` | Reconexión y conflictos | Reconectar con API + PostgreSQL; mostrar transición a `"Recibido por el centro"`, backoff progresivo e idempotencia (`409` → `"Hay una diferencia que revisar"`). | Arquitectura híbrida, API .NET, PostgreSQL |
| `9:30 – 10:00` | Empaquetado y cierre | Mostrar `build.gradle.kts` (R8, sin fallback Debug), `distribucion09.py` y límites honestos / piloto de 7 días en Tarija. | Firma digital, R8, distribución Android |
