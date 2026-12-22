# Changelog — LactoRuta Tarija

El versionado de distribución sigue SemVer (`1.0.0+3` en `mobile_app/pubspec.yaml`), mientras las etiquetas internas (`V1..V9`) documentan los ciclos incrementales de ingeniería.

## [v1.0.0-rc.3] — 2026-12-21 *(prerelease · `1.0.0+3` · conserva `v1.0.0-rc.1` y `v1.0.0-rc.2` intactas)*

### Corregido
- **Contraste oscuro en Quesería (`planta_queseria_screen.dart`):** corregido `_dato(...)` usando `Builder` + `context.tono(...)` (detectado en `Screencast From 2026-12-21 22-47-34.webm` `00:16`).
- **Claridad económica `Bs 342` (`productor_pagos_screen.dart`):** si una fila heredada sigue en `PENDIENTE_LIQUIDACION`, muestra explícitamente `Por confirmar: Bs 342.00` separado de `Bs 0.00` confirmado.

### Agregado y mejorado
- **Paleta agrícola RC3 (`app_theme.dart`):** `#123B56`, `#087F5B`, `#0D9488`, `#D95D39`, `#F4B740`, oscuro `#0B1220`/`#162337`.
- **Burbuja flotante `LactoIAFlotante` (`inicio_demoday.dart`):** mascota vaca estilizada (`CustomPainter`), arrastrable, minimizable, persistente, se oculta con teclado y no solicita `SYSTEM_ALERT_WINDOW`.
- **`Comunidad` y guía QR:** botón *«Ver noticias del sector»* en estado vacío enlazado a `NoticiasAgroScreen` (RSS reales/caché) y guía *«Cómo identificar mi ganado con QR»* (`lr7/`) en `GuiaCampo`.
- **Pruebas RC3:** `test/rc3_experiencia_campo_test.dart` (`+2` pruebas).

### Verificado
- `flutter analyze`: **`0` incidencias** (`8,0 s`); `flutter test --concurrency=1 --coverage`: **`111/111 All tests passed!`** (**`52,20 %` LCOV**); integración Linux **`1/1`**; `.NET 9 Release` **`0/0`**.
- **`app-debug.apk` (`1.0.0+3`)**: **`222 812 274 bytes` (`222,812 MB`)**, SHA-256 `2014c789559cd65d69a8fd27706bdba0c8351c2f425a85f047d4d415dfb90c9b`, firma Debug v2. *(Reconectar `SM-M105M` para instalar `1.0.0+3`; evidencia física previa corresponde a `1.0.0+1`/`1.0.0+2`.)*

## [v1.0.0-rc.2] — 2026-12-21 *(prerelease · `1.0.0+2` · conserva `v1.0.0-rc.1` intacta)*

### Agregado y mejorado
- **Inicio renovado (`inicio_demoday.dart`, `cierre_jornada.dart`):** saludo horario dinámico, burbuja `LactoIA` en encabezado (pulsación larga minimiza sin tapar `Registrar`), barra horizontal de atajos (`Guía`, `Clima`, `Alertas`, `Ganado`, `Ventas`, `Mapa`, `Foto`, `QR`, `Pendientes`, `Comunidad`, `Jornada`) y `Cierre de jornada` (`Hoy/Semana/Mes/Año/Personalizado` con 10 indicadores interactivos en centavos enteros).
- **Ordeño rápido (`productor_ordeno_screen.dart`):** solo exige litros; botones configurables `10/20/30 L`, turno sugerido, fecha automática (bloqueando fechas futuras) y detalles opcionales plegables (`Agregar detalles · Destino y notas`).
- **Guía interactiva y libro auxiliar:** `GuiaCampo` (*«Comienza con LactoRuta»*) y `RecursosFinca` (jornales × tarifa e inventario sin negativos, separados de caja).
- **Verificación de CI y Gradle:** `ci.yml` actualizado a `--concurrency=1 --timeout 60s`; `gradle.properties` optimizado para equipos de `8 GB` (`-Xmx1400m`, `workers.max=1`); `distribucion09.py` valida `versionCode` dinámico.

### Verificado
- `flutter analyze`: **`0` incidencias** (`5,2 s`); `flutter test --concurrency=1 --coverage --timeout 60s`: **`109/109 All tests passed!`** (**`52,01 %` LCOV**, `12 795/24 600`); `integration_test/jornada_test.dart -d linux`: **`1/1`** (`15 s`); `dotnet build -c Release`: **`0` warnings / `0` errors** (`2,24 s`).
- **`app-debug.apk` (`1.0.0+2`)**: **`222 801 382 bytes` (`222,801 MB`)**, SHA-256 `976531713bc0cd2656fed0e2f9dfce9240f99ede427e8ed857aa34a2c5007b95`, firma Debug v2. Probado en **Samsung `SM-M105M`** (`Android 10`, `360×640 dp`, `45–46 %` batería, `0` errores `logcat`, `TOTAL PSS ~297 MB` Debug, clima real Open-Meteo `22°`).

### Corregido
- **Inconsistencia económica `Bs 342`:** `crearLiquidacionEntrega` y `demo-liq-001` pasan a `LIQUIDADO` (`"Liquidada · pendiente de pago"`). `LiquidacionEntregaModel` acumula en **centavos enteros** (`totalEsperadoCentavos`, `totalPagadoCentavos`, `saldoPendienteCentavos`) y expone `estadoEfectivo` / `esConfirmada`. `ProductorPagosScreen` separa estimaciones pendientes de deuda confirmada y corrige `Row → Wrap`; `PlantaRecepcionScreen` alinea su badge y botón `"Registrar abono"`.
- **Claridad de alcance multi-finca:** `ProductoresScreen` muestra banner explícito cuando `restringido == null`.
- **Corrección ortográfica y orden de reglas en `LactoIA`:** separado `\bbacas\b → vacas` / `\bbaca\b → vaca` y reordenada la intención de información guardada offline antes de la regla genérica.
- **Disposición de `MapaCampo`:** canvas ampliado (`0.56×`, `_MapaPantallaCompleta`), botones inmediatamente bajo el mapa y 5 chips de leyenda.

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
