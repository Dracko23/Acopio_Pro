# Roadmap — LactoRuta Tarija

Fuente única del historial de hitos y evolución planificada: [docs/ROADMAP.md](docs/ROADMAP.md).

## Resumen de estado (`v1.0.0-rc.1`)

- **Implementado y verificado en laboratorio:** núcleo *offline-first* (`SQLite/Drift v5`, 43 tablas), Clean Architecture + BLoC/UDF, ciclo económico completo (`30→25→23/2→Bs 115→50→65 + 5 L`), Active Recall, `LactoIA` determinista local, `PanelV9`, `CentroAvisos`, `SimuladorCampo`, `Isolate.run()`/`Stream`, API ASP.NET Core 9 + PostgreSQL 18 (`/api/v62`, `401/403/409`), `pg_dump -Fc`, 24 diagramas SVG/PNG + 4 BPMN y `105/105` pruebas Flutter (`52,3 %` LCOV).
- **Pendiente de distribución (`v1.0.0`):** keystore Release privado (`>= 25 años`), `app-release.apk` firmado con R8/`apksigner`, validación en 2 teléfonos Android físicos en modo avión y perfilado Flutter DevTools (`Profile`).
- **Evolución futura (P2):** despliegue público HTTPS, `pg_restore` verificado en servidor destino, `WorkManager` para Doze/app cerrada, cifrado local SQLCipher opcional, paquetes MBTiles viales autorizados y piloto de campo de 7 días en Tarija.
