# Arquitectura Offline-First, UI Declarativa y Ciclo UDF — LactoRuta Tarija (Etapa 1)

**Responsable:** Vladimir Sanchez Alcoba (`@vladimir865`) — Paquete 5
**Rama:** `feat/vladimir-sanchez-etapa-1`

---

## 1. Objetivo

Explicar cómo está organizada la aplicación **LactoRuta Tarija** para que funcione **sin internet** en el campo, y cómo la información circula siempre en **una sola dirección** (Flujo Unidireccional de Datos, UDF). La idea central es esta:

> **UI = f(Estado)**: la pantalla es solo un reflejo del estado actual. Si el estado cambia, la pantalla se redibuja sola.

Analogía: la pantalla es como un tablero de resultados en un estadio. El tablero no decide nada; solo muestra lo que el árbitro (el BLoC) anota. Nadie escribe directo en el tablero.

---

## 2. Qué significa "Offline-First"

*Offline-first* significa que la app **se diseña primero para trabajar sin señal** y la conexión a internet es un extra. En las rutas rurales de San Lorenzo y Cercado la cobertura es limitada, por eso:

- Cada entrega de leche se guarda **primero en el teléfono** (SQLite).
- El recolector nunca espera a un servidor para continuar con su trabajo.
- Todo registro nace con `estadoSync = PENDIENTE`, que significa "guardado en el teléfono, aún no enviado a la nube".

---

## 3. Las 3 capas de la aplicación

| Capa | Qué hace | Ejemplo en LactoRuta | Regla estricta |
|---|---|---|---|
| **Presentación** | Muestra pantallas y recibe toques del usuario | Pantalla de Entregas, formulario de entrega, tarjetas de Active Recall | No contiene SQL ni reglas de negocio |
| **Dominio** | Reglas y modelos del negocio | Validar que los litros sean mayores a 0, estados de una entrega, generador de código de lote | No depende de pantallas ni de la base de datos |
| **Datos** | Guarda y lee información | `AcopioRepository`, `RecallRepository`, base SQLite `lactoruta_tarija.sqlite` | Es el único lugar que habla con SQLite |

Separar en capas sirve para poder cambiar una parte sin romper las demás. Por ejemplo, en la Etapa 3 se agregará sincronización con un servidor **sin reescribir las pantallas**, solo ampliando la capa de Datos.

### Correspondencia con la estructura de carpetas

```text
mobile_app/lib/
├── core/            (tema visual y utilidades: validadores, generador de lote)
├── domain/          (modelos y estados del negocio)
├── data/            (local/ = SQLite, repositories/ = acceso a datos)
└── presentation/    (screens/, widgets/, bloc/)
```

> Nota: el código de `mobile_app/` se construye en la rama `feat/carlos-aramayo-etapa-1` y está pendiente de integrarse a `develop`. Este documento describe esa arquitectura.

---

## 4. El ciclo cerrado UDF

Todo sigue siempre el mismo camino, sin atajos:

```text
Usuario toca la pantalla
        │
        ▼
     EVENTO  ──►  BLoC  ──►  REPOSITORIO  ──►  SQLite
                    ▲                              │
                    │                              ▼
                 ESTADO nuevo  ◄───────────  datos guardados
                    │
                    ▼
        La pantalla se redibuja (UI = f(Estado))
```

**Qué es cada pieza:**

- **Evento:** un mensaje que dice "pasó esto". Ejemplo: el usuario presionó "Guardar entrega".
- **BLoC:** el "cerebro" de la pantalla. Recibe eventos, decide qué hacer y pide datos al repositorio.
- **Repositorio:** el intermediario con la base de datos. El BLoC nunca toca SQLite directamente.
- **Estado:** una "foto" completa de lo que la pantalla debe mostrar. Es **inmutable**: no se modifica, se crea una foto nueva en cada cambio.

### Ejemplo real 1: registrar una entrega de leche

| Paso | Qué ocurre |
|---|---|
| 1 | El recolector llena el formulario y presiona **Guardar** |
| 2 | La pantalla envía `CrearEntregaEvent` |
| 3 | `AcopioBloc` valida los datos con `LactoValidators` |
| 4 | `AcopioBloc` pide a `AcopioRepository` que guarde la entrega |
| 5 | El repositorio escribe en SQLite con `estadoSync = PENDIENTE` |
| 6 | `AcopioBloc` emite un nuevo `AcopioState` con la lista actualizada |
| 7 | La pantalla se redibuja mostrando la nueva entrega |

### Ejemplo real 2: buscar y filtrar entregas

El usuario escribe en el buscador → `BuscarEntregasEvent`. Si elige filtrar por fecha → `CambiarFiltroFechaEvent`. Cada acción genera un nuevo `AcopioState` (con `FiltroAcopio` y `FiltroFecha`) y la lista se actualiza sola.

### Ejemplo real 3: Active Recall

El operario escribe su respuesta → `ActualizarRespuestaUsuarioEvent`. Presiona "Revelar" → `RevelarRespuestaRecallEvent`. Si la respuesta está vacía, el BLoC **no cambia de fase** (el estado sigue en `FaseRecall.preguntaOculta`). Si tiene texto, pasa a `FaseRecall.respuestaRevelada`.

---

## 5. Eventos y estados principales

### Flujo Acopio (`presentation/bloc/acopio/`)

| Eventos |
|---|
| `CargarAcopioEvent`, `BuscarEntregasEvent`, `BuscarProductoresEvent`, `CambiarFiltroAcopioEvent`, `CambiarFiltroFechaEvent`, `CrearEntregaEvent`, `ActualizarEntregaEvent`, `RegistrarControlCalidadEvent`, `EliminarEntregaEvent`, `CrearProductorRapidoEvent`, `LimpiarMensajeAcopioEvent` |

Estado: `AcopioState` (inmutable).

### Flujo Active Recall (`presentation/bloc/active_recall/`)

| Eventos |
|---|
| `CargarTarjetasRecallEvent`, `ActualizarRespuestaUsuarioEvent`, `AlternarPistaRecallEvent`, `RevelarRespuestaRecallEvent`, `AutoevaluarTarjetaEvent`, `ReiniciarSesionRecallEvent` |

Estado: `ActiveRecallState` con las fases `preguntaOculta`, `respuestaRevelada` y `sesionCompletada`.

---

## 6. Dos tipos de estado que NO se deben mezclar

| Tipo | Valores | Para qué sirve |
|---|---|---|
| `estado_operativo` | `REGISTRADA`, `PENDIENTE_REVISION`, `ACEPTADA`, `OBSERVADA`, `RECHAZADA` | Qué pasó con la leche (calidad) |
| `estado_sync` | `PENDIENTE` (Etapa 1); `SINCRONIZADO` y `CONFLICTO` quedan reservados para Etapa 3 en adelante | Si el dato ya llegó a la nube |

Una entrega puede estar `ACEPTADA` (la leche es buena) y a la vez `PENDIENTE` de sincronizar (aún no se envía). Son cosas distintas.

---

## 7. Comportamiento sin internet vs. con internet

| Situación | Qué pasa | Etapa |
|---|---|---|
| **Sin internet** | CRUD completo, validaciones, Active Recall y guardado en SQLite con `estadoSync = PENDIENTE` | **Etapa 1 (implementado)** |
| **Con internet** | Envío diferido de pendientes sin duplicados (usando `UUID`), recuperar actualizaciones, respaldos | Etapas 3–5 (planificado, **NO implementado**) |
| **Cámara y QR** | Fotos de evidencia, lectura de QR, sensores compatibles | Etapas 4–5 (planificado, **NO implementado**) |

---

## 8. Por qué esta arquitectura conviene

- **Funciona en el campo:** no depende de la señal.
- **Es predecible:** como todo sigue el mismo camino, es fácil encontrar dónde falla algo.
- **Es probable:** el BLoC se puede probar sin abrir la pantalla.
- **Crece sin dolor:** sumar sincronización o cámara no obliga a reescribir lo existente.

Diagrama de referencia: [05_arquitectura_udf_offline.png](../03_modelado/diagramas/05_arquitectura_udf_offline.png)