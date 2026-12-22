# LactoRuta — checkpoints de producto

Estado local, revisado el 17-12-2026. Sprint 1 se conserva; no se ha operado sobre Git.

| Fase | Estado | Archivos / áreas | Brecha y comprobación |
|---|---|---|---|
| P0 · Línea base | Completa | `mobile_app/lib`, pruebas Flutter, `backend_net` | Respaldo `/tmp/lactoruta-pre-p1-20261216-235842.tar.gz` (SHA-256 `71cf41e1f5afc5dfa346fe836d4a13b0fe2cafdfd004b7d7e50aec499317afde`). Baseline: `flutter analyze`, 43 pruebas Flutter y build .NET Release pasaron. Base local copiada antes de v3 a `/tmp/lactoruta-database-pre-v3-20261217.sqlite` (SHA-256 `c1c5c60dda6d84cd8808131012b4d0758574d5eb9f2180860839301c972ce14d`); no se migró el archivo de usuario. |
| P1 · Jornada diaria | Completa | Shell, inicio rápido, ordeño, entrega, detalle, alertas y Acopio | Tablero Hoy con métricas basadas en registros reales; inicio configurable/omitible sin sembrar datos; relación local ordeño→entrega y apertura del detalle; jornada de ruta única por día/turno. `flutter analyze` limpio, 46 pruebas Flutter, `flutter build linux --release` y `dotnet build -c Release` aprobados. |
| P2 · Acopio y dinero | Verificado en laboratorio | Declaración, control, liquidación y pagos | Intercambio real entre SQLite y PostgreSQL aislados |
| P3 · Negocio | Disponible localmente | Lote, inventario, venta, cobro y agenda | La venta de lote se cobra de una sola vez |
| P4 · Campo | Verificación parcial | Clima, noticias, evidencias, avisos, lectura local | Falta Android físico |
| P5 · Integración y calidad | Compilaciones y laboratorio aprobados | Linux, APK debug, PostgreSQL y diagramas | Android físico, Windows y campo pendientes |

Las entradas siguientes conservan la secuencia histórica. El último punto de control refleja el estado vigente.

## Checkpoint P1

- Base confirmada antes de editar: app Flutter con persistencia Drift/SQLite; ordeño y acopio ya usaban BLoC y repositorios locales.
- Incidencias atendidas: navegación consolidada, campana única, métricas sin mezclar estimaciones con cobros, formularios sin valores de calidad inventados y selección de jornadas limitada a la fecha actual.
- Se agregó la columna nullable `entregas_leche.origen_ordeno_id` con migración Drift v2→v3. La migración pasó primero en fixture y luego en una copia temporal de la BD de usuario (v2, 9 entregas); se confirmó la columna y las 9 entregas intactas. El backup original v2 permanece intacto, con SHA-256 verificado.
- Validación P1: `dart format`; `flutter analyze` sin issues; suite completa `flutter test --timeout 30s -r compact` (46 pruebas); `flutter build linux --release`; `dotnet build --configuration Release LactoRuta.SyncApi/LactoRuta.SyncApi.csproj`; `git diff --check` y `git status` usados solo para lectura.
- Android: `flutter doctor -v` detecta el SDK base, pero falta `cmdline-tools`; solo se detectaron Linux y Chrome, sin emulador/dispositivo. No se generó APK ni se verificó hardware Android.
- Captura visual: no hay utilidad de captura instalada en este entorno. Se probaron vistas de 360×800 y 1440×900 mediante widget tests; el build Linux pasó, pero no se adjunta captura manual.
- Alcance restante de P1/P2: el ID de ordeño es trazabilidad local y no se incorporó todavía al contrato de sincronización remoto; corresponde al checkpoint P2.

## V6.0 — inventario local

- Rama observada: `local/v5-sprint1-producto`; sin operaciones Git de escritura. No existe `AGENTS.md` bajo el workspace.
- App existente: Flutter + Drift/BLoC; API existente en `backend_net/LactoRuta.SyncApi/`. Los cinco destinos actuales son Hoy, Mi Finca, Acopio, Negocio y Más. No rehacer P0/P1.
- Perfil activo es una preferencia local, no una cuenta autenticada ni una frontera de autorización. V6.1 no debe presentarlo como seguridad multiusuario.
- `flutter analyze` en el estado inicial de V6: limpio. Dispositivos detectados: Linux y Chrome. Android SDK no tiene `cmdline-tools`; faltan capturadores de pantalla y no hay video adjunto para reproducirlo, así que V6.0 toma como evidencia los problemas enumerados por el usuario.
- Respaldo previo a V6.1: fuentes locales modificadas `/tmp/lactoruta-pre-v6.1-source-20261217-080458.tar.gz` (30 archivos; SHA-256 `4be0a57b4b12d1eee87824994365b39ef04a2cd56ca43dbf47fbbbacd8856aae`). Copia SQLite consistente `/tmp/lactoruta-database-pre-v6.1-20261217-080458.sqlite` (integrity `ok`, v3, 9 entregas, 6 productores; SHA-256 `20da20b6450cf5ca498907759016ae3e5f2e98d1b89d6990aed731dd0c32a3d8`). La base de usuario no se modificó.

## V6.1 — vertical del productor

- **Completa localmente:** destinos Hoy / Actividad / Mi negocio / Explorar; Registrar persistente con acciones por área local; formulario de ordeño con fecha/hora editables; declaración propia con litros, comprador y precio opcionales, fecha revisable y vínculo opcional a un ordeño; historial con filtros, búsqueda, detalle, edición y anulación. La declaración se mantiene aparte de recepciones y liquidaciones. Hoy distingue litros producidos, declarados y recibidos y no muestra una deuda estimada.
- **Integridad:** transacción local valida que el ordeño pertenezca a la finca y que las declaraciones vigentes no excedan sus litros. Anular conserva el registro y libera litros. Precio pactado es solo una anotación; no crea liquidación ni movimiento de pago.
- **Migración:** test v3→v4 pasó en fixture. Una copia temporal de la BD previa a V6.1 migró con `user_version=4`, `integrity_check=ok`, 9 recepciones, 6 productores y 0 declaraciones nuevas; se retiró esa copia de verificación al terminar. El respaldo v3 fuente mantiene su SHA-256 original y no se migró la base de usuario.
- **Validación de código:** `flutter analyze` sin issues; `flutter test --timeout 30s -r compact` pasó (49 pruebas); `flutter build linux --release` pasó; `dotnet build --configuration Release LactoRuta.SyncApi.csproj` pasó con 0 warnings y 0 errores.
- **Diseño comprobado con widget tests:** 360×800, 412×915, 1024×768, 1366×768 y 1440×900; rutas actuales de Mi negocio/Acopio y Actividad no generaron errores de layout en esas ejecuciones.
- **No probado aquí:** dispositivo Android, permisos/cámara/QR/GPS, Windows, usuarios de campo y captura manual de pantallas. `flutter doctor -v` sigue reportando falta de `cmdline-tools` Android; no hay hardware Android disponible.
- **Siguiente:** V6.2 debe añadir reconciliación y sincronización remotas de declaraciones con reglas de conflicto, preservar permisos reales y validar recepción/cobro. Las pantallas de área usan un perfil guardado localmente, no autenticación ni control de acceso multiusuario. Foto, QR, GPS y OCR permanecen fuera de esta vertical.

## V6.2 · Recuperación de la jornada

- **Implementado**. Ajuste del detalle de recepción a 412 px y retirada del aviso que bloqueaba la liquidación al cambiar de sección.
- **Verificado**. Pasaron los siete casos de recuperación, migración en copia, anulación y ciclo de 30 L. La API pasó la prueba con tres SQLite y un clúster PostgreSQL aislado. Los registros previos confirman APK debug, integración Linux y compilación .NET Debug. Evidencia local en `/home/nero/proyecto_final/backups/lacto62-a81o_pbx/v63-cI2hB6`.
- **Pendiente**. No hay teléfono conectado. Sigue la ampliación del intercambio de fotos y la agenda.

### Punto de control V6.3 · cuaderno y quesería

Siete pruebas dirigidas aprobadas. Incluyen teclado a 360 px, agenda, pago único de una deuda ante dos confirmaciones, venta de queso con cobro único, estado de cuenta paginado y arete QR en PDF. El aviso de Android requiere validación física. El laboratorio de PostgreSQL comprobó el intercambio de un comprobante y el aislamiento entre organizaciones.

### Punto de control V6.3 · interfaz y comunicación

Pasaron 58 pruebas con cobertura, incluidas las 49 preexistentes. Se revisaron capturas de Hoy, Finca, Acopio y Noticias en modo claro y oscuro. El laboratorio de la API con cuatro SQLite y PostgreSQL aislado verificó dos versiones de una foto JPEG de recepción, la foto de un animal restringida por rol, el acceso al diagnóstico y el saldo de Bs 65. La prueba usa claves efímeras. El aviso de Drift se debe a cuatro instancias de laboratorio con conexiones independientes.

### Punto de control V6.3 · conciliación

Implementado el aviso de versiones distintas de una declaración con archivo de ambas. Verificadas las dos elecciones en PostgreSQL y cuatro bases SQLite. Ante un cierre por recepción o anulación se protege la versión cerrada. Las fotos o cambios incompatibles que devuelven un conflicto se mantienen para revisión. Se corrigieron una interpolación de estilos al cambiar el tema y tarjetas con contraste insuficiente. El siguiente paso es verificar los binarios finales y el arranque del laboratorio.

### Cierre V6.3 y entrada a V7

La suite de 58 pruebas, la integración Linux, la migración en copia y el intercambio con cuatro clientes pasaron. Los cambios de contraste se revisaron con capturas. Linux release arrancó en una sesión aislada con SQLite v5 íntegra. Se verificó la firma del APK debug. Android SDK 36 y Java 25 disponibles. Sigue pendiente la prueba con hardware real.

Se recuperó este archivo tras detectar bytes nulos al final. El respaldo de entrada a V7 y los registros se guardan en /home/nero/proyecto_final/backups/lacto7-PTTg5K. Se conserva la base existente al iniciar esta etapa. La comunidad previa tenía publicaciones y respuestas locales, sin videos ni una vía directa en la navegación. Próxima entrega V7.1.

### V7.1 · navegación y comunidad

Se implementaron cinco accesos, formularios de ancho limitado, QR por identificador interno, fotos y clips, filtros, comentarios y moderación. Pasó la navegación a 360 y 412 px tras sustituir los selectores de las pestañas antiguas. El administrador y tres clientes probaron publicación, comentarios, reacción única, privacidad y retirada en PostgreSQL local. Se conserva el módulo de prácticas anteriores en Noticias. Falta comprobar el video en un dispositivo Android. Sigue el mapa territorial.

### Actividad 09 · 18/12/2026 · corte local
Respaldo consistente y migración de copias v3 y v5 verificados. Firma Release obligatoria con R8 y reducción de recursos, icono propio y exclusiones verificadas en el índice local. Sin llave del equipo. Hoy abre historial y correcciones con bitácora y avisos Drift. Práctica con tres ejercicios en finca nueva. Seis ensayos focalizados aprobados y caso Bs 65 con API Release y PostgreSQL aislado. El mapa carga independientemente del espacio libre. Pendientes la firma, los dos teléfonos en avión y Moodle.

### V7 · revisión funcional de campo
El historial de ordeño admite edición antes de asignar leche o compartirla. Se comprobó el repaso persistente y la reapertura SQLite de los casos de 30 L y 25 L. Se separaron las notas privadas de ganado de los archivos compartidos. La búsqueda de arete exige una coincidencia exacta en la finca y confirmación. Las vistas de 7 y 30 días cuentan el cero medido y omiten fechas sin dato. El mapa incluye 11 municipios en tres zonas. La espera de la prueba de mapa se corrigió para validar el contenido. Análisis Dart y Flutter sin incidencias, reinicio con Dart MCP sin errores y suite local de 65 pruebas aprobada. El hardware de Android queda pendiente de prueba con la firma legítima.

### Actividad 09 · compilación y evidencia final del 18/12/2026
La integración Linux y las dos migraciones de copias pasaron después de los cambios de campo. El último APK Debug universal mide 251 498 576 bytes. SHA-256 del archivo `e69bfda48b0a297faf489f014b13431deca6340e2bb01ec2d81f9341f7777dc4`. Se verificaron identidad, versión, icono y firma Debug v2. El build Release se detuvo en la validación de firma y queda pendiente R8. ADB detectó un SM-M105M con Android 10. No se instaló otra variante. Las dos instalaciones y pruebas físicas del mismo APK Release requieren la firma del equipo. La carpeta hermana `Entrega_Actividad09_LactoRuta` contiene dos versiones editables del informe, vista previa y guía. Falta completar portada, capturas, resultados físicos, revisión remota y Moodle.

### V8.0 · protección y auditoría
Respaldo consistente v5 e integridad correctos. Archivo de fuentes y copia de la entrega 09 conservados fuera del repositorio. Se ejecutaron las vistas con datos aislados y se capturaron inicio, formularios, ganado, negocio, comunidad, mapa y alertas. Se observó que la acción flotante de nuevo animal tapaba controles. Se compararon tres propuestas Flutter. Se eligió Valle verde por contraste, acceso directo y fotografía incluida. El Samsung SM-M105M con Android 10 declaró GPS, cámara frontal, flash, micrófono, Bluetooth, acelerómetro y proximidad. No declaró magnetómetro, giroscopio, luz, NFC ni barómetro.

### V8.1 · 20/12/2026
Se probaron las siete vistas principales con datos ficticios y se conservaron 24 capturas de laboratorio del rediseño. La cabecera muestra disponibilidad, entregas y recepción, Registrar agrupa acciones contextuales y Ganado dejó de cubrir controles. Se aprobaron 13 pruebas de interfaz y ciclo de vida antes de incorporar borradores.

### V8.2 · formularios y navegación
Doce pruebas aprobadas para teclado, dos temas, borradores y formularios. Se validaron los seis tamaños de 320 a 1366 px. El ordeño y la declaración libre recuperan el borrador por finca. El alta correcta limpia el borrador dentro de la transacción. Se añadió búsqueda de productor y compradores previos. No todos los formularios conservan borradores.

### V8.3 · captura y sensores
Compilación Kotlin de prueba y migración en copia correctas. Se añadieron cámara integrada, notas de voz breves y detección de capacidades. En laboratorio pasaron las pruebas con GPS ausente, permiso denegado y error de almacenamiento. La calidad de las capturas, el GPS y el consumo físico siguen sin validar.

### V8.4 · mapa y recorridos
Pasaron siete casos de permisos, cálculo, exportación, lectura TMS, reanudación e integridad con archivos de prueba y 13 pruebas visuales y de navegación. Se corrigió la exportación de parcelas para que sus vértices formen un solo anillo. El mapa incluye los contornos locales y acepta paquetes MBTiles ráster con atribución. Falta el paquete autorizado de caminos de cada región y la validación sobre el terreno.

### V8.5 · negocio, ganado y comunidad
La prueba de 30 L, 25 L declarados, 23 L aceptados, 2 L rechazados, 5 L transformados, Bs 115 liquidados, Bs 50 cobrados y Bs 65 pendientes pasó con reapertura de SQLite. Pasaron cuatro pruebas nuevas de directorio, ganado, clima y video fragmentado, además del intercambio con PostgreSQL temporal y la API .NET local. Se separó el ahorro de datos de Comunidad de la sincronización de leche. Se añadieron borradores de alta de animal, gasto, cobro, recepción manual, contacto y texto de publicación. Las vinculaciones de recepción y los adjuntos temporales requieren confirmación nueva.

### V8.6 · 20/12/2026 · verificación local y entrega

- 83 pruebas Flutter aprobadas, incluidas las 65 anteriores. Cobertura LCOV de 10 934 líneas sobre 21 684 instrumentadas, equivalente al 50,4 %. Análisis Flutter y Dart MCP sin errores. Reinicio de la aplicación aislada con Dart MCP e inspección del árbol de widgets sin errores de ejecución.
- Integración Linux, migración sobre copia de la base, API .NET Release y PostgreSQL aislado aprobados. Se verificó el cambio de productor en recepción sin transferir temperatura ni litros. La primera ejecución completa detectó un botón de publicación inaccesible en 360 px. Se llevó arriba y pasó la repetición completa.
- La prueba multimedia adicional comprobó decodificación de un MP4 sintético y eliminación de título y ubicación con FFmpeg local de laboratorio. La disponibilidad del reproductor y las herramientas de escritorio depende de cada instalación.
- APK Debug universal validado con aapt y apksigner, 251 639 429 bytes. SHA-256 del archivo `f2b5faa9a5b4a8b6e74b1b4e487bdc36f24d577790db19db9a8d8a9270bf062e`. Se preservaron la entrega previa y la base original. El informe editable, la galería y los resultados están en la carpeta local `Entrega_LactoRuta_V8`, junto a `Acopio_Pro`.
- Quedan pendientes la llave Release legítima, R8 y tamaños finales, las pruebas en dos teléfonos, el consumo en Samsung y el servicio de paquetes detallados autorizados. La herramienta sdkmanager respondió localmente. ADB no detectó teléfonos en la comprobación final.
- Las mejoras de formularios son parciales. El alta de fincas, la edición de calidad, rutas, liquidación, inventario, ventas y transformación aún requieren una revisión individual de recuperación automática. El visor de detalle elige el nivel local dentro del archivo de la región, sin catálogo de paquetes por nivel. La prueba de captura, recorte, precisión y funcionamiento de periféricos Android físicos sigue pendiente.

### V8.2 · 21/12/2026 · estabilización y preparación para producción

- **Aislamiento y evidencia sanitaria:** se añadió `productorIdRestringido` desde `MainShellScreen._productorRestringidoPara` hacia `MiNegocioScreen`, `ProductoresScreen`, `RegistrosScreen` y `AcopiadorRutaScreen` (rol remoto `productor` siempre restringido a su finca; oculta saldos, búsquedas y botón de alta de otras fincas). En `AcopioRepositoryImpl`, `_cargarEvaluacionesMastitis` y `_estadoSanitarioConEvidencia` reemplazan textos heredados (`"Sano"` / `"Libre de mastitis"`) por `"Sin evaluación registrada"` salvo que exista un evento `MASTITIS_CMT` realizado y fechado (`"Control CMT registrado · dd/MM/yyyy"`). Se corrigió `ProductorConResumen.tieneAlertaSanitaria` para no marcar `"Control CMT registrado"` como alerta.
- **UX, badges y tema verificados visualmente:** `EstadoBadge.sync` distingue `"Guardado en el teléfono"` y `"Recibido por el centro"`; `aceptada` usa esmeralda `#16805B`. El estado vacío de `ProductorOrdenoScreen` incluye `"Registrar ordeño"` (y se quitó la frase duplicada `"Completa primero"` para evitar redundancia con el banner superior). `ProductorPagosScreen` muestra período, origen (`liquidaciones confirmadas`, excluyendo declaraciones pendientes), liquidado y cobrado. Tras inspeccionar las capturas en `docs/capturas/v82/`, se agregó `elevatedButtonTheme` en tema claro y oscuro de `AppTheme` (corrige bajo contraste del botón `"Revisar y guardar"` en modo oscuro) y se reubicó el badge de sincronización debajo del subtítulo en `ProductoresScreen` para evitar compresión horizontal a 360 px.
- **Resiliencia y pruebas:** `JornadaSync` incorpora espera progresiva ante fallos (`intervalo * 2^(n-1)`, tope `5 min`, reinicio en éxito o `401/403`). Se añadió `mobile_app/test/v82_estabilizacion_test.dart` (5 pruebas nuevas) cubriendo evidencia CMT, aislamiento Productor A/B, flujo `30 → 25 → 23/2 → Bs 115 → Bs 50 → Bs 65`, espera progresiva y reapertura SQLite `v5` (`integrity_check = ok`, `foreign_key_check` vacío).
- **Verificación ejecutada en entorno local (sin tocar bases originales ni operar Git de escritura):**
  - `dotnet build backend_net/LactoRuta.SyncApi --configuration Release`: `0 Warning(s), 0 Error(s)`.
  - `flutter analyze`: `No issues found!`.
  - `flutter test --timeout 30s -r compact`: `88/88 All tests passed!` (`1m05s`), incluyendo las 83 previas y 5 regresiones en `mobile_app/test/v82_estabilizacion_test.dart`.
  - Migración sobre copias temporales (`tool/migracion_copia_test.dart`): aprobada en `lacto62-a81o_pbx/antes.sqlite` (`v3→v5`), `lacto8-pzmlSs/original/antes.sqlite` (`v5→v5`), `actividad09-AILWTX/original/copia.sqlite` (`v5→v5`) y `lacto8-pzmlSs/original/corte20.sqlite` (`v5→v5`).
  - Integración Linux (`integration_test/jornada_test.dart -d linux`): aprobada.
  - Laboratorio aislado PostgreSQL 18 + API .NET Release (`tool/api_lab.py`): aprobado (`4` SQLite, fotos, `401/403/409`, conflictos en ambas direcciones, `red_campo` y aislamiento por organización).
  - Capturas visuales reproducibles: `tool/v82_vistas_test.dart` → `docs/capturas/v82/`.
- **Seguridad y firma Android (Actividad 09):** `android/app/build.gradle.kts` exige `android/key.properties` (sin fallback a Debug), habilita `isMinifyEnabled = true` e `isShrinkResources = true` con `applicationId = bo.upds.agroacopio.agroacopio_tarija` y versión `1.0.0+1`. `git ls-files` e historial sin secretos, `.jks`, `.keystore`, `.env`, `.sqlite`, `.apk` ni `.aab`. `python3 mobile_app/tool/distribucion09.py --censurado` confirma ausencia de `android/key.properties`.
- **Pendientes físicos y límites conocidos:** `adb devices -l` no detectó dispositivos Android. Siguen pendientes la generación/uso de la llave Release privada ≥ 25 años, compilación `app-release.apk` con verificación `apksigner` / `mapping.txt`, actualización sobre una Release previa compatible con mismo `applicationId` y firma, pruebas en dos teléfonos físicos en modo avión (incluidos cámara, audio, GPS, notificaciones y migración en dispositivo), verificación de HTTPS/respaldo en servidor real, y truncamientos menores en campos en fila doble de `EntregaFormScreen` con `360 px` + texto `1.3x`. Sin cambios de rama, `commit`, `merge` ni `push` en esta ejecución.

### V8.3 · 21/12/2026 · cierre de ingeniería y preparación de `develop`

- **Fase 1 (seguridad y aislamiento):** denegación por defecto cuando `productorId == null` o rol remoto desconocido en `MainShellScreen._productorRestringidoPara`, validación en `_abrirBoletaEntrega` para boletas PDF, eliminación del fallback `productores.first.id` en `ProductorPagosScreen`, `ProductorGastosScreen`, `MisDocumentosScreen` y `TerritorioRecursosScreen`, denegación por defecto en los 5 getters `*ProductorActivo` de `GestionGanaderaState`, y bloqueo de acciones en `RegistrosScreen`/`ProductoresScreen` cuando `productorIdRestringido == ''`.
- **Fase 2 (formularios responsivos):** `EntregaFormScreen` y `ControlCalidadFormScreen` usan `LayoutBuilder` para apilar `Temperatura (°C)` y `Densidad (g/mL)` si `maxWidth < 390` o `textScaler > 1.15`, con `isExpanded: true`, `helperMaxLines: 3` y `errorMaxLines: 4`. Capturas revisadas en `docs/capturas/v83/` (`320×640 @ 1.5x`, `360×800 @ 1.3x oscuro + teclado`, `768×1024 @ 1.0x`, `ControlCalidadFormScreen` y denegación sin finca).
- **Fases 3–5 (negocio, offline-first y migraciones):** mensajes cotidianos unificados en `JornadaSync` (`"Guardado en el teléfono · Sin conexión, se enviará cuando vuelva la conexión."`, `"Recibido por el centro"`, `"Hay una diferencia que revisar. Se conservan tus datos."`); pruebas nuevas en `mobile_app/test/v83_cierre_test.dart` cubriendo rechazo total, decimales (`23.33 × 3.75`), sobrepago, pago duplicado, respuesta perdida idempotente, cierre de sesión conservando `vinculo_jornada`, migraciones `v2→v5` y `v4→v5`, y rollback ante fallo transaccional.
- **Documentación:** creados `docs/ARQUITECTURA.md` (10 diagramas Mermaid), `docs/MATRIZ_REQUISITOS.md`, `docs/PRUEBAS_OFFLINE.md` y `docs/DEFENSA_PROYECTO.md` (40 preguntas).
- **Verificación ejecutada:** `dotnet build -c Release` (`0 Warning(s), 0 Error(s)`), `flutter analyze` (`No issues found!`), `flutter test --coverage --timeout 30s -r compact` (**`95/95 All tests passed!`**, cobertura LCOV **`11507/21837` = `52.7 %`**), 4 migraciones en copias temporales (`v3→v5` y `v5→v5`), `integration_test/jornada_test.dart -d linux` (`+1`), `tool/api_lab.py` con PostgreSQL 18 aislado y .NET Release (`+1`), y capturas `docs/capturas/v83/`.
- **Pendientes y límites reales:** `mobile_app/12.2.3` contiene salida accidental de `npm notice` (excluir del staging); `AndroidManifest.xml` conserva `usesCleartextTraffic="true"` (migrar a `networkSecurityConfig` HTTPS para producción); `320 px @ 1.5x` aún recorta levemente `"Pendiente de"` / `"Observaciones (o..."`; faltan keystore Release ≥ 25 años, APK Release firmado con `apksigner` / `mapping.txt`, 2 Android físicos (`adb devices -l` vacío) y piloto en Tarija. Sin operaciones de escritura en Git.

### RC2 local (`fix/rc2-demo-day`) · 21/12/2026 · cierre previo a Demo Day

- Rama local creada desde `main` (`8eb4e60` / `v1.0.0-rc.1`), **sin `push`, sin `merge` y sin alterar la Release publicada**.
- **Corregido:** inconsistencia económica `Bs 342` (`LIQUIDADO` por defecto, `centavos` enteros, `estadoEfectivo`), cabecera `Row → Wrap` en `ProductorPagosScreen`, banner multi-finca en `ProductoresScreen`, plural `\bbacas\b → vacas` en `LactoIA`, `Mi campo` en 4 categorías y `MapaCampo` ampliado con botones sobre los 5 chips de leyenda.
- **LactoIA unificado:** 30 intenciones offline, recomendaciones de `AsistenteRuralUseCase`, tarjeta `"Preguntar a LactoIA"` en `Inicio`, desglose `Bs 342`, tolerancia ortográfica y contexto.
- **Verificación real:** `flutter analyze` `0`, suite `108/109` (`50,97 %` LCOV) + `campo_v62_test.dart` `3/3` + `rc2_demo_day_test.dart` `4/4`, integración Linux `1/1`, `dotnet build -c Release` `0/0`, 4 capturas lab con fuentes reales (`docs/capturas/rc2/despues/`), `app-debug.apk` RC2 (`251 849 850 bytes`, SHA-256 `526c87a9ede237446426befd75464416185040826e025e1f210a42e9d58e7d07`) probado en **Samsung `SM-M105M`** (Android 10, `360×640 dp`, `0` excepciones, 7 capturas físicas en `docs/capturas/rc2/android_fisico/`, persistencia tras `am force-stop`, STT Google presente / TTS ausente).
- Detalle completo en [docs/RC2_CHECKPOINT.md](RC2_CHECKPOINT.md) y [docs/pruebas/AUDITORIA_FUNCIONAL_RC2.md](pruebas/AUDITORIA_FUNCIONAL_RC2.md).
