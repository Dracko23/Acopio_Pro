# Changelog — LactoRuta Tarija

El versionado de distribución sigue SemVer (`1.0.0+1` en `mobile_app/pubspec.yaml`), mientras las etiquetas internas (`V1..V9`) documentan los ciclos incrementales de ingeniería.

## [v1.0.0-rc.1] — 2026-12-21 *(Release Candidate 1 · evolución interna V9.0)*

### Agregado
- **Interfaz *La jornada* (`jornada_v9.dart`):** resumen diario, paleta `#102A43` / `#147D64` / `#F97316`, modo oscuro `#0B1320` / `#152238` y alto contraste para exteriores.
- **Asistente determinista local `LactoIA`:** motor 100 % offline (`lacto_ia.dart`, biblioteca local de 18 fichas, búsqueda FTS5 con respaldo) con aislamiento por finca, bloqueo de SQL/borrados y confirmación humana obligatoria para cualquier escritura.
- **Panel de indicadores (`PanelV9`), `SimuladorCampo` A/B, `CentroAvisos` (`BitacoraV9`), `SueloCampo` e histórico climático ERA5 (`historico_clima.dart`).**
- **Integración en navegación principal (`MainShellScreen`):** acceso directo a `LactoIA`, `Mis resultados` (`PanelV9`), `Mis avisos` (`CentroAvisos`) y `Simulador A/B` bajo denegación por defecto (`_ambitoAutorizado`).
- **CI GitHub Actions (`.github/workflows/ci.yml`), plantillas de Issues/PR, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, banner SVG oficial y `README.md` rediseñado.**
- **Documentación V1.0 completa:** investigación de Tarija, 28 RF, 14 RNF, 18 RN, diccionario de datos, modelo de negocio, 24 diagramas SVG/PNG + 4 BPMN, guía Windows, seguridad, despliegue, 70 preguntas de defensa y carpeta de entregables (`docs/entrega/` + assets de Release).

### Corregido
- `ResumenJornada` reemplazaba `DefaultTextStyle` sin `fontFamily`; corregido con `DefaultTextStyle.merge`.
- Limpieza de 43 avisos de estilo (`dart fix`) en módulos V9.
- Envoltorio `RepositoryProvider.value(value: CapturaCampo(db))` en `v83_cierre_test.dart`.
- Cableado de pantallas V9 (`LactoIAScreen`, `CentroAvisos`, `PanelV9`, `SimuladorCampo`) en `MainShellScreen`.

### Pendiente para `v1.0.0` definitiva
- Keystore Release privado (`>= 25 años`), `app-release.apk` firmado con R8 y verificación `apksigner`.
- Validación física en dos teléfonos Android reales en modo avión y perfilado Flutter DevTools (`Profile`).
- Despliegue público HTTPS de `LactoRuta.SyncApi`, ensayo de `pg_restore` en servidor destino y piloto de campo de 7 días.

## [V8.3] — 2026-12-21 *(integrada previamente en `develop` `f29a60f` y `main` `4d226a6`)*
- Denegación por defecto sin finca (`productorId == null`), evidencia CMT explícita (`"Sin evaluación registrada"`), formularios responsivos `6×4`, `networkSecurityConfig` HTTPS por defecto, 95 pruebas (52,7 % LCOV), scripts Windows PowerShell y guía Android.

## [V8.0 – V8.2] — 2026-12-20–21
- Espera progresiva en `JornadaSync` (`30→60→120→240→300 s`), captura de cámara/audio/GPS bajo demanda, visor MBTiles ráster opcional, borradores por finca y 83–88 pruebas.

## [V6.2 – V7.1] — 2026-12-17–18
- API `/api/v62` con PostgreSQL y autenticación Bearer SHA-256, conciliación de conflictos `409`, fotos JPEG, cuaderno de negocio/quesería, comunidad rural y SQLite `schemaVersion = 5`.

## [V1 – V5] — 2026-12-09–16
- Base Flutter Clean Architecture + Drift/SQLite + BLoC/UDF + Active Recall + `Isolate.run()`/`Stream` + primer ecosistema híbrido ASP.NET Core / PostgreSQL.
