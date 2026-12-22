# Checkpoint RC3 — LactoRuta Tarija (`feat/v1-rc3-experiencia-campo`)

**Fecha:** 21 de diciembre de 2026  
**Base:** `main` (`24ee6a5` / `v1.0.0-rc.2`). `v1.0.0-rc.1` y `v1.0.0-rc.2` permanecen intactas.  
**Video auditado:** `Screencast From 2026-12-21 22-47-34.webm` (`00:13` Comunidad vacía, `00:16` contraste oscuro en Quesería, `01:13` `Bs 342` en BD antigua `PENDIENTE_LIQUIDACION`).

## Cambios implementados en RC3 (`1.0.0+3`)
1. **Identidad visual RC3 (`app_theme.dart`):** tokens agrícolas centralizados `#123B56`, `#087F5B`, `#0D9488`, `#D95D39`, `#F4B740`, claro `#F5F7FA`/`#FFFFFF`, oscuro `#0B1220`/`#162337`.
2. **Contraste oscuro corregido (`planta_queseria_screen.dart`):** `_dato(...)` usa `Builder` + `context.tono(...)` (corrige texto oscuro sobre tarjeta oscura detectado en `00:16` del video).
3. **Claridad económica `Bs 342` (`productor_pagos_screen.dart`):** muestra explícitamente **`Por confirmar: Bs 342.00`** separado de **`Bs 0.00`** confirmado cuando existen filas heredadas `PENDIENTE_LIQUIDACION`.
4. **Burbuja flotante `LactoIAFlotante` (`inicio_demoday.dart`, `main_shell_screen.dart`):** mascota vaca propia (`CustomPainter`), arrastrable, minimizable, persistente en `SharedPreferences`, se oculta con teclado, no tapa `Registrar` ni pide `SYSTEM_ALERT_WINDOW`.
5. **Comunidad (`comunidad_campo.dart`):** botón directo *«Ver noticias del sector»* enlazando a `NoticiasAgroScreen` (RSS reales y caché, sin noticias falsas).
6. **QR inteligente (`GuiaCampo` + `16_ETIQUETAS_QR/`):** tutorial *«Cómo identificar mi ganado con QR»* (`lr7/`) y PDF de 6 etiquetas reales de laboratorio imprimibles.
7. **Pruebas nuevas (`rc3_experiencia_campo_test.dart`):** regresión `Por confirmar: Bs 342.00` vs `Bs 0.00` y comportamiento de `LactoIAFlotante`.

## Verificación real RC3
- `flutter analyze`: **`No issues found!`** (`8,0 s`).
- `flutter test --concurrency=1 --coverage --timeout 60s`: **`111/111 All tests passed!`** (`3m47s`).
- **Cobertura LCOV:** **`12 888 / 24 691` (`52,20 %`)**.
- `integration_test/jornada_test.dart -d linux`: **`1/1 All tests passed!`** (`5 s`).
- `dotnet build -c Release`: **`0 Warning(s), 0 Error(s)`** (`6,42 s`).
- **APK Debug `1.0.0+3`:** **`222 812 274 bytes` (`222,812 MB`)**, SHA-256 `2014c789559cd65d69a8fd27706bdba0c8351c2f425a85f047d4d415dfb90c9b`, firma Debug v2.

## Pendientes honestos
- Reconectar **Samsung `SM-M105M`** para instalar `1.0.0+3` (evidencia física existente corresponde a `1.0.0+1`/`1.0.0+2`).
- Firma Release privada (`android/key.properties` / keystore `>= 25 años`), modo avión en 2 teléfonos, cámara/QR/GPS/micrófono en exterior, TalkBack, DevTools `Profile` y video de respaldo con `scrcpy`.
