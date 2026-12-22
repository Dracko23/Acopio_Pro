# Requisitos No Funcionales (RNF) — Referencia ISO/IEC 25010

No se marca ninguna métrica como cumplida sin evidencia real de medición.

| ID | Categoría | Descripción | Métrica / Objetivo | Método de prueba | Resultado actual | Estado |
|---|---|---|---|---|---|---|
| RNF-001 | Rendimiento | Guardado local de operación habitual | `< 1 s` en SQLite local | Pruebas de repositorio / Android económico | `< 1 s` en lab Linux; en `SM-M105M` Debug arranque frío `10,4 s` y `TOTAL PSS ~293 MB` (falta medir Release) | Parcial |
| RNF-002 | Usabilidad | Registro de ordeño habitual | `<= 10 s` y pocos toques | Prueba de interacción / piloto | Flujo rápido en `La jornada` (falta cronometrar con productores) | Pendiente campo |
| RNF-003 | Accesibilidad | Controles táctiles mínimos | `>= 48 dp`, alto contraste y TalkBack | Revisión de tema + `v83_cierre_test.dart` | `minimumSize: Size(0, 48)` + modo exterior en V9 (falta TalkBack físico) | Parcial (falta TalkBack físico) |
| RNF-004 | Fiabilidad | Persistencia tras reinicio sin señal | `100 %` registros intactos | `recuperacion_v62_test.dart`, `SM-M105M` | Aprobado en lab y tras `am force-stop` en `SM-M105M` (falta modo avión físico y 2.º Android) | Parcial |
| RNF-005 | Fiabilidad | Cero duplicados ante reintentos | `1` fila por UUID | `v83_cierre_test.dart`, `jornada_api_test.dart` | Aprobado en lab | Cumplido (lab) |
| RNF-006 | Portabilidad | Pantallas `320×640` a `1440×900` y `1.0–2.0x` | `0` overflows | `v83_cierre_test.dart`, `SM-M105M` (`360×640 dp`) | Verificado en matriz lab + `SM-M105M` real oscuro (0 overflows) | Cumplido (lab + M10) |
| RNF-007 | Disponibilidad | Operación principal sin internet | 100 % CRUD local offline | Pruebas sin red / modo avión | Aprobado en lab | Cumplido (lab) |
| RNF-008 | Seguridad | Cero secretos en código y HTTPS Release | `0` hits en Git; `cleartext=false` | `git log`, `network_security_config.xml` | Cumplido en repo y manifiesto | Cumplido |
| RNF-009 | Seguridad | Aislamiento entre fincas y organizaciones | `403` ante cruce de `org`/`finca` | `jornada_api_test.dart`, `v83_cierre_test.dart` | Aprobado en API + UI + BLoC | Cumplido (lab) |
| RNF-010 | Resiliencia | Backoff progresivo ante fallos | `30→60→120→240→300 s` | `v82_estabilizacion_test.dart` | Aprobado | Cumplido |
| RNF-011 | Mantenibilidad | Clean Architecture + análisis estático | `0` errores/warnings | `flutter analyze`, `dotnet build -c Release` | `flutter analyze`: 0 issues; `dotnet build -c Release`: 0 warnings/errors | Cumplido |
| RNF-012 | Privacidad | LactoIA y voz sin envío externo por defecto | `0` requests externas en consultas | Revisión `lacto_ia.dart` | 100 % local | Cumplido |
| RNF-013 | Batería / memoria | Sin modelos LLM embebidos en APK | APK base sin pesos pesados | Inspección `assets/` | `biblioteca.json` = 10.8 KB | Cumplido |
| RNF-014 | Interoperabilidad | Migraciones seguras `v2→v5` | `integrity_check = ok`, `FK = []` | `migracion_copia_test.dart`, `v83_cierre_test.dart` | Aprobado en copias y rollback | Cumplido (lab) |
