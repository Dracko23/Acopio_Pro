# Guía para Grabar un Video Real de Respaldo (Contingencia Demo Day)

> **Propósito:** El video se reproduce **únicamente si falla la proyección en vivo** (`scrcpy` / cable / proyector). Debe mostrar una ejecución real de la aplicación, sin montajes ni simulaciones.

## Requisitos previos
- Teléfono Android físico con `LactoRuta Tarija` instalada (`app-release.apk` preferido, o `app-debug.apk` claramente rotulado).
- Finca demostrativa limpia con datos ficticios (`Finca Laboratorio`, *San Lorenzo*).
- Modo **No molestar** activado.

## Opciones de grabación (Linux / Windows)

### Opción A — `scrcpy` (recomendada, incluye pantalla desde el PC)
```bash
scrcpy --no-audio --record lactoruta_respaldo_real.mp4
```

### Opción B — `adb shell screenrecord` (límite 3 min por archivo)
```bash
adb shell screenrecord --time-limit 180 /sdcard/lactoruta_demo_parte1.mp4
adb pull /sdcard/lactoruta_demo_parte1.mp4 ./
```

## Secuencia sugerida (4 a 6 minutos, sin cortes engañosos)
1. Mostrar pantalla de inicio Android con icono **LactoRuta Tarija** y activar **modo avión** (Wi-Fi y datos apagados).
2. Abrir la app y registrar ordeño de `30 L`.
3. Declarar `25 L`, vincular recepción con `4 °C`, `1.031`, alcohol aprobado y `2 L` rechazados (`"Envase dañado"`).
4. Liquidar `23 L × Bs 5 = Bs 115`, cobrar `Bs 50`, mostrar saldo `Bs 65` e intento rechazado de sobrepago (`Bs 65,01`).
5. Transformar los `5 L` libres en quesería.
6. Cerrar completamente la app desde aplicaciones recientes y volver a abrir en modo avión: verificar persistencia.
7. Abrir **Active Recall** (`Practicar sin internet`) y completar 1 tarjeta.
8. Abrir **LactoIA**, preguntar *«¿Cuánto me deben?»* y preparar *«Registrar 25 litros de leche»* sin guardar.
9. Abrir **Clima** sin conexión para evidenciar el manejo controlado de errores.
10. Guardar el archivo `.mp4` en una carpeta local sin internet junto a `LactoRuta_DemoDay.pptx`.
