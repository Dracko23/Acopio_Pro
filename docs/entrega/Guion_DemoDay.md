# Guion Demo Day — LactoRuta Tarija V1.0 (13 minutos)

> **Regla de oro:** Comienza siempre por el valor para el productor y el centro de acopio. **No muestres líneas de código ni GitHub durante la demostración comercial** (solo abre un archivo si el tribunal lo pide en las preguntas).
>
> **Caso demostrativo central (datos ficticios identificados como laboratorio):** `30 L` producidos → `25 L` declarados → `23 L` aceptados y `2 L` rechazados con motivo → `5 L` libres para quesería → precio `Bs 5,00/L` → liquidación `Bs 115,00` → pago parcial `Bs 50,00` → saldo `Bs 65,00`.

## Distribución del equipo (Grupo PPG — Power One)

*Nota transparente:* la guía académica sugiere 3–4 expositores; el equipo real está conformado por 5 integrantes (confirmar con el docente quiénes exponen en vivo y cómo intervienen en las preguntas).

| Bloque | Duración | Responsable sugerido | Foco principal |
|---|---|---|---|
| **1. Problema y propuesta de valor** | `0:00 – 2:00` (2 min) | Carlos Aramayo (`@Dracko23`) | Pitch de 2 min: Tarija, falta de señal, caso `30 L`, ODS 8 y 9 |
| **2. Demostración en vivo en Android** | `2:00 – 8:00` (6 min) | Vladimir Sanchez + Estip López | Ordeño, modo avión, reinicio, recepción, calidad, liquidación, pago, quesería, Active Recall, LactoIA y error controlado |
| **3. Arquitectura y decisiones técnicas** | `8:00 – 10:00` (2 min) | Daniel Cazon + Bismark Delgado | Clean Architecture, BLoC/UDF, SQLite `v5`, API .NET/PG, seguridad y estado honesto de firma/pruebas |
| **4. Defensa y preguntas** | `10:00 – 13:00` (3 min) | Todo el equipo | Respuestas apoyadas en el banco de 70 preguntas y archivos reales |

---

## Minuto a minuto

### `0:00 – 2:00` · Problema, contexto y propuesta de valor
- Abrir **Diapositiva 1** (*LactoRuta_DemoDay.pptx*).
- Presentar el **Pitch de 2 minutos** (`Pitch_2_Minutos.md`): en comunidades rurales de Tarija (San Lorenzo, Cercado Rural), el internet en el hogar (INE Censo 2024: `53,9 %` rural) no garantiza señal en la parcela. Anotar en papel o WhatsApp genera diferencias entre lo que el productor cree entregar y lo que el centro realmente acepta.
- Plantear la pregunta central: *«Si una familia produce 30 litros, entrega 25 y se rechazan 2 por calidad, ¿cuánto debe cobrar y dónde quedaron los otros 5?»*
- Transición natural: *«Veámoslo directamente en el teléfono, sin conexión a internet.»*

### `2:00 – 8:00` · Demostración en vivo (Android proyectado con `scrcpy` / Device Mirroring)
*(Si no existe aún APK Release firmado, advertir con transparencia que se ejecuta `app-debug.apk` en laboratorio. Tener el video real de respaldo listo solo si falla la proyección.)*
- **`2:00 – 3:00` Modo avión y producción:** Mostrar icono de **modo avión** (Wi-Fi y datos apagados). Abrir *La jornada (`Hoy`)* y registrar un ordeño de `30 L` (`"Guardado en el teléfono"`).
- **`3:00 – 4:15` Declaración, recepción y calidad:** Declarar `25 L` (verificar que **no crea deuda**). En *Acopio → Recepciones*, vincular la declaración, ingresar temperatura `4 °C`, densidad `1.031`, alcohol aprobado y `2 L` rechazados con motivo (`"Envase dañado"`). Comprobar `23 L` aceptados y `5 L` libres.
- **`4:15 – 5:30` Liquidación, pago parcial, saldo y quesería:** Liquidar `23 L × Bs 5 = Bs 115`. Registrar abono de `Bs 50` → saldo `Bs 65`. Intentar sobrepago (`Bs 65,01`) para evidenciar el rechazo controlado. Transformar los `5 L` restantes en quesería (cero doble conteo).
- **`5:30 – 6:30` Persistencia tras reinicio y Active Recall:** Cerrar completamente la app desde recientes y volver a abrir en modo avión. Confirmar que siguen `30 L`, `23/2 L`, `Bs 65` y el lote. Abrir *Mi campo → Capacitación → Practicar sin internet* y responder una tarjeta de **Active Recall**.
- **`6:30 – 7:20` LactoIA y error controlado:** Abrir *Mi campo → LactoIA* sin red. Consultar *«¿Cuánto me deben?»* → `Bs 65,00` y pedir *«Registrar 25 litros de leche»* → mostrar que exige confirmación humana antes de guardar. Consultar *clima* en modo avión para mostrar el error/caché controlado sin tumbar la app.
- **`7:20 – 8:00` Reconexión (si hay servidor local disponible):** Mostrar recuperación de red y cómo una recepción confirmada pasa de `"Guardado en el teléfono"` a `"Recibido por el centro"`, o explicar el flujo `409 Conflict` si se demuestra en laboratorio local.

### `8:00 – 10:00` · Arquitectura y decisiones técnicas
- Mostrar **Diapositiva 2 y Diapositiva 3** (*LactoRuta_DemoDay.pptx*).
- Recorrer en lenguaje claro: **Pantalla → BLoC/UDF → Caso de uso → Repositorio → SQLite (`v5`, 43 tablas) → sincronización opcional con ASP.NET Core 9 + PostgreSQL**.
- Destacar 3 decisiones con impacto real: (1) `Isolate.run()` y `Stream` para no congelar la pantalla, (2) denegación por defecto y `networkSecurityConfig` HTTPS por defecto, (3) `LactoIA` 100 % determinista local sin costo de APIs.
- Cerrar con honestidad: indicar resultados reales verificados y distinguir **preparación académica**, **distribución instalable** (pendiente firma privada) y **producción pública** (pendiente servidor HTTPS y piloto de 7 días).

### `10:00 – 13:00` · Defensa y preguntas
- Responder de forma directa, breve y citando evidencia real cuando el docente pregunte. Si un elemento está pendiente (p. ej. keystore Release, DevTools físico, piloto en finca), decirlo sin rodeos y explicar cómo validarlo.
