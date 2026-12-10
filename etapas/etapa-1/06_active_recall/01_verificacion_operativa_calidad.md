# Verificación Operativa de Calidad (Active Recall) — LactoRuta Tarija (Etapa 1)

**Responsable:** Vladimir Sanchez Alcoba (`@vladimir865`) — Paquete 5
**Rama:** `feat/vladimir-sanchez-etapa-1`

---

## 1. Objetivo

Diseñar una función de la app que ayude al recolector y al responsable de calidad a **recordar los criterios de calidad de la leche** antes de aprobar o rechazar una entrega, aplicando la técnica de **Active Recall** (recuperación activa).

---

## 2. Qué es Active Recall (en simple)

Active Recall significa **sacar la respuesta de tu propia memoria** en lugar de solo leerla. Estudiar releyendo apuntes es pasivo; taparlos e intentar acordarte es activo, y es mucho más efectivo para aprender.

Analogía: es la diferencia entre mirar el mapa de una ruta y tratar de recorrerla de memoria. Solo en el segundo caso sabes si realmente la aprendiste.

---

## 3. Por qué sirve en el acopio lechero

En campo, de madrugada y con apuro, un error de criterio puede arruinar un lote. Por ejemplo, aceptar leche con temperatura alta o con prueba de alcohol positiva afecta a todo el recorrido. La app no solo registra datos: también **ayuda a que el operario recuerde qué hacer** en cada situación, sin depender de un manual en papel.

---

## 4. El ciclo completo (paso a paso)

```text
1. Situación real  ──►  2. Criterio oculto  ──►  3. Respuesta del operario
                                                          │
                                                          ▼
6. Se guarda el progreso  ◄──  5. Autoevaluación  ◄──  4. Revelación
```

| Paso | Qué ocurre | Ejemplo |
|---|---|---|
| 1. Situación real | La app muestra un caso típico de recepción | "Llegó un bidón con leche a 9 °C. ¿Qué haces?" |
| 2. Criterio oculto | La respuesta correcta **no se muestra todavía** | El criterio está guardado pero tapado |
| 3. Respuesta del operario | El operario escribe con sus palabras qué haría | "La observo y reviso la cadena de frío" |
| 4. Revelación | Solo si escribió algo, se muestra el criterio de referencia junto a su respuesta | Compara lo que escribió con el criterio |
| 5. Autoevaluación | El operario se califica con sinceridad | `Olvidado` / `Bien` / `Fácil` |
| 6. Persistencia | Se guarda el resultado en SQLite, sin internet | Queda en el historial local |

---

## 5. Regla clave: bloqueo ante respuesta vacía

El botón **Revelar** **no funciona si la respuesta está vacía**. Esto es lo que hace que sea Active Recall de verdad: obliga a intentar recordar antes de ver la solución.

En términos del ciclo UDF:

- El operario presiona "Revelar" sin escribir nada → el BLoC detecta la respuesta vacía → **el estado se mantiene** en `FaseRecall.preguntaOculta` y se muestra un mensaje pidiendo escribir primero.
- El operario escribe algo y presiona "Revelar" → el estado pasa a `FaseRecall.respuestaRevelada`.

---

## 6. Autoevaluación y cómo se guarda

| Botón | Significado | Efecto en el progreso |
|---|---|---|
| **Olvidado** | No me acordé | Suma a `veces_olvidada`; la tarjeta se repasa más pronto |
| **Bien** | Me acordé con algo de duda | Sube el nivel de dominio de forma moderada |
| **Fácil** | Lo sabía sin dudar | Sube el nivel de dominio y se repasa más espaciado |

Cada autoevaluación actualiza la tarjeta (`nivel_dominio`, `veces_repasada`, `veces_olvidada`) y agrega un registro en el historial local (`historial_verificacion_calidad`). Todo queda guardado en el teléfono aunque se cierre la app o no haya señal.

---

## 7. Fases del estado (UDF)

| Fase (`FaseRecall`) | Qué ve el usuario |
|---|---|
| `preguntaOculta` | La situación y el campo para escribir; el criterio está tapado |
| `respuestaRevelada` | Su respuesta junto al criterio de referencia y los botones de autoevaluación |
| `sesionCompletada` | Resumen de la sesión al terminar todas las tarjetas |

### Eventos que mueven el ciclo

| Evento | Cuándo se envía |
|---|---|
| `CargarTarjetasRecallEvent` | Al abrir la pantalla de práctica |
| `ActualizarRespuestaUsuarioEvent` | Cada vez que el operario escribe |
| `AlternarPistaRecallEvent` | Al pedir o esconder una pista |
| `RevelarRespuestaRecallEvent` | Al presionar "Revelar" |
| `AutoevaluarTarjetaEvent` | Al elegir Olvidado / Bien / Fácil |
| `ReiniciarSesionRecallEvent` | Al empezar una nueva sesión |

---

## 8. Tarjetas iniciales (8 situaciones)

La app carga 8 tarjetas de ejemplo sobre temas clave de la recepción lechera:

1. Cadena de frío
2. Alerta térmica
3. Prueba de alcohol
4. Densidad
5. Envases sanitarios
6. Higiene
7. Operación sin señal
8. Separación de estados (calidad vs. sincronización)

---

## 9. Transparencia sobre los valores numéricos

Los valores que aparecen en las tarjetas (por ejemplo `<= 6,0 °C`, `> 8,0 °C`, `> 10,0 °C` y densidad `1,028–1,033 g/mL`) son **ejemplos de demostración**. Están marcados como `esEjemploDemostracion = true` y son **configurables**.

Antes de usarlos en un centro de acopio real, deben **validarse con el propio centro** y con la normativa vigente (SENASAG / IBNORCA). La app no pretende reemplazar esos criterios oficiales.

---

## 10. Alcance en la Etapa 1

| Incluido en Etapa 1 | Para etapas posteriores |
|---|---|
| Tarjetas, bloqueo de revelación, autoevaluación y guardado local | Sincronizar el progreso a la nube (Etapa 3) |
| Funciona 100 % sin internet | Reportes compartidos del equipo (Etapas 3–5) |
| Historial local de verificaciones | Tarjetas personalizadas por centro de acopio |