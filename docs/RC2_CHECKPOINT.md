# Checkpoint RC2 — LactoRuta Tarija (`fix/rc2-demo-day`)

**Fecha:** 21 de diciembre de 2026  
**Rama local:** `fix/rc2-demo-day` (creada desde `main` `8eb4e60` / tag `v1.0.0-rc.1`; **sin `git push`, sin `merge`, sin sobrescribir `v1.0.0-rc.1`**)  
**Recursos Ubuntu:** `7,1 GiB` RAM, `11 GiB` Swap. Ejecución estrictamente secuencial (`--concurrency=1`, Gradle `max=2` / `Xmx1400m`).  
**Dispositivo físico probado:** **Samsung Galaxy M10 `SM-M105M`** (`equipo de laboratorio`, `m10lteub`, Android 10 / API 29, `720×1280` @ `320 dpi` = `360×640 dp`, `1,86 GiB` RAM, batería `11 % → 15 %` cargando por USB, `NO_EXISTING_INSTALL`).

| Fase | Estado | Evidencia real |
|---|---|---|
| **0 · Auditoría y rama** | Completa | `fix/rc2-demo-day` sobre `8eb4e60`; `v1.0.0-rc.1` intacto. |
| **1 · Error económico (`Bs 342`)** | **Verificado** | `crearLiquidacionEntrega` crea **`LIQUIDADO`** (`"Liquidada · pendiente de pago"`). `demo-liq-001` corregida. `LiquidacionEntregaModel` en centavos enteros + `estadoEfectivo` + `esConfirmada`. `rc2_demo_day_test.dart` (`Bs 342 → Bs 242 → Bs 0`) aprobado. |
| **2 · Permisos y privacidad** | **Verificado** | Banner explícito `"Vista multi-finca autorizada / entorno de laboratorio (no visible para productores)"` en `ProductoresScreen` cuando `restringido == null`; denegación por defecto `''` y aislamiento por `productorId` mantenidos. |
| **3 · LactoIA unificado (30 intenciones)** | **Verificado** | `LactoIA` unificado con `AsistenteRuralUseCase`, tarjeta `"Preguntar a LactoIA"` en `Inicio`, saludo `"¿En qué puedo ayudarte hoy?"`, 6 chips rápidos, tarjeta de desglose exacto (`Bs 342`), `Nueva conversación`, 30 intenciones offline, tolerancia ortográfica (`bacas`/`baca`, `produge`, `deven`, `rechaso`) y contexto. |
| **4 · `Inicio`, `Mi campo` y `Mapa`** | **Verificado** | `Mi campo` en 4 categorías (`Mi producción`, `Mi negocio`, `Herramientas de campo`, `Aprender y compartir`). `MapaCampo` ampliado (`0.56×`, `_MapaPantallaCompleta`, botones inmediatamente bajo el mapa + 5 chips de leyenda sin recortes). |
| **5 · Suite y compilación** | **Verificado** | `flutter analyze`: **`0` issues (`5,2 s`)**. Suite completa: **`109/109 All tests passed!`** (**`52,01 %` LCOV**, `12 795/24 600`). `integration_test/jornada_test.dart -d linux`: **`1/1` (`15 s`)**. `dotnet build -c Release`: **`0` warnings / `0` errors (`2,24 s`)**. |
| **6 · Capturas RC2 (lab)** | **Verificado** | 4 PNG con fuentes reales (`NotoSans`/`MaterialIcons`) inspeccionadas en `docs/capturas/rc2/despues/`. Detectado y corregido defecto visual en `ProductorPagosScreen` (`Row → Wrap`). |
| **7 · APK Debug `1.0.0+2` + `SM-M105M`** | **Verificado (parcial físico)** | `app-debug.apk` (`1.0.0+2`): **`222 801 382 bytes`** (`222,801 MB`), SHA-256 `976531713bc0cd2656fed0e2f9dfce9240f99ede427e8ed857aa34a2c5007b95`, firma Debug v2. Probado en `SM-M105M` (`45–46 %` batería, instalación limpia `firstInstallTime=22:20:28`): 0 excepciones/`FATAL EXCEPTION`, `TOTAL PSS 304 406 KB` (~297 MB Debug), clima Open-Meteo `22°`, 12 capturas físicas en `docs/capturas/rc2/android_fisico/` (`Inicio`, `Cierre de jornada`, `Atajos`, burbuja `LactoIA`, ordeño rápido `10/20/30 L`). STT Google presente (offline no garantizado en API 29); **TTS no instalado** (`tts_default_synth = null`). |
| **8 · Docs y guía demo** | Completa | `AUDITORIA_FUNCIONAL_RC2.md`, `comparativa.html`, `GUIA_DEMOSTRACION_FINAL_RC2.docx` (+ copia en `Entrega_Final_LactoRuta_V1_0/08_Defensa/`) y docs actualizados con cifras reales. |

## Pendientes físicos manuales / fuera de alcance RC2
- Activar modo avión manualmente y completar un flujo de entrega + cierre/reapertura sin señal en `SM-M105M`.
- Probar permisos bajo demanda y captura real de **cámara/QR/OCR**, **micrófono/STT** (verificar si el paquete español offline de Google está descargado) y **GPS exterior**.
- Probar accesibilidad **TalkBack** y **segundo teléfono Android** para sincronización real `/api/v62`.
- Generar keystore Release privado (`>= 25 años`, `android/key.properties` ausente) para compilar `app-release.apk` con R8/`apksigner`.

## Demo Day · 1. Verificación previa
Tras fetch, fix/rc2-demo-day parte de main 8eb4e60 y conserva el trabajo pendiente. Se respaldaron los cambios y se verificó integridad de una copia SQLite 5. Sin AGENTS.md en el proyecto. Las dos pruebas de captura de laboratorio pasaron y generaron 20 vistas en docs/capturas/rc2/antes_demo. Se encontró LactoIA por debajo del primer pliegue y el gasto interpretado sin precargar. El Samsung con Android 10 está conectado sin instalación visible. Sin configuración privada de firma. Sigue integrar el cierre y los accesos.
