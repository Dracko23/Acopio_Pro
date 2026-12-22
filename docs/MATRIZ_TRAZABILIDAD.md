# Matriz de Trazabilidad — Aplicaciones Móviles I (`SIS-0180`) V9.0

Mapeo directo entre unidades del curso, requisitos (`RF`/`RNF`), implementación real, pruebas y estado honesto.

| Unidad / Actividad | Tema | RF | RNF | Implementación real | Archivo / clase | Prueba | Estado |
|---|---|---|---|---|---|---|---|
| Unidad 1 | IDE, SDK, Flutter | RF-001 | RNF-006 | App multiplataforma Android/Linux/Windows | `mobile_app/pubspec.yaml`, `lib/main.dart` | `app_ui_test.dart` | Verificado |
| Unidad 2 | Persistencia SQLite / relaciones | RF-002..012 | RNF-004, RNF-014 | Drift `schemaVersion = 5`, 43 tablas | `lib/data/local/app_database.dart` (`AppDatabase`) | `crud_local_test.dart`, `migracion_copia_test.dart` | Verificado (lab) |
| Unidad 2 | UI declarativa y accesibilidad | RF-001, RF-004 | RNF-003, RNF-006 | Material 3, modo claro/oscuro/exterior, `LayoutBuilder` | `lib/core/theme/app_theme.dart`, `entrega_form_screen.dart` | `v83_cierre_test.dart`, `widget/panel_v9_test.dart` | Verificado (lab) |
| Unidad 2 | Active Recall | RF-027 | RNF-007 | Tarjetas offline con autoevaluación en SQLite | `active_recall_bloc.dart` (`ActiveRecallBloc`) | `active_recall_bloc_test.dart`, `actividad09_test.dart` | Verificado |
| Unidad 2 | UDF / BLoC / Clean Architecture | RF-004..012 | RNF-011 | `presentation → domain ← data` | `acopio_bloc.dart`, `gestion_ganadera_bloc.dart` | `regression_lifecycle_test.dart` | Verificado |
| Unidad 2 | Futures / Streams / Isolates / Errores | RF-007, RF-014 | RNF-001, RNF-010 | `Isolate.run()` CSV/MBTiles, `StreamController.broadcast`, backoff | `importar_planilla_ruta_usecase.dart`, `sincronizacion_stream_service.dart` | `importacion_planilla_test.dart`, `sincronizacion_stream_test.dart` | Verificado (lab) |
| Unidad 3 | APIs externas | RF-016 | RNF-007 | Open-Meteo pronóstico + archivo ERA5 + RSS | `clima_service.dart`, `historico_clima.dart`, `noticias_agro_service.dart` | `agro_features_test.dart`, `clima_v9_test.dart` | Verificado (lab) |
| Unidad 3 | Offline-First y ecosistema híbrido | RF-014, RF-015 | RNF-005, RNF-009 | ASP.NET Core 9 + PostgreSQL `/api/v62/*` + `JornadaSync` | `JornadaApi.cs`, `jornada_sync.dart` | `api_lab.py` → `jornada_api_test.dart`, `v83_cierre_test.dart` | Verificado (Linux) |
| Unidad 3 | IA local offline (`LactoIA`) | RF-019..021 | RNF-012, RNF-013 | Motor de 30 intenciones offline + recomendaciones + desglose exacto en centavos | `domain/usecases/lacto_ia.dart`, `lacto_ia_screen.dart`, `main_shell_screen.dart` | `lacto_ia_y_avisos_v9_test.dart`, `rc2_demo_day_test.dart` | Verificado (lab + M10) |
| Unidad 4 | Cámara, micrófono, GPS, permisos | RF-017, RF-018 | RNF-003, RNF-008 | Canales Kotlin, `FileProvider`, permisos bajo demanda | `CamaraCampo.kt`, `CampoAndroid.kt`, `Herramientas.kt` | `trabajo_campo_test.dart`, `campo09_test.dart`, `SM-M105M` | Parcial (permisos sin autootorgamiento; falta prueba física cámara/GPS/voz) |
| Act. 09 | Firma digital, R8, APK universal | RF-028 | RNF-008 | `signingConfigs.release`, `isMinifyEnabled`, `networkSecurityConfig` | `android/app/build.gradle.kts`, `tool/distribucion09.py` | `distribucion09.py --debug`, `SM-M105M` (`app-debug.apk` RC2) | Parcial (falta `.jks` Release y 2.º Android) |
