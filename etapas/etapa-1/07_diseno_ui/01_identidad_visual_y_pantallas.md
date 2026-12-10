# Identidad Visual y Mapa de Pantallas — LactoRuta Tarija (Etapa 1)

**Responsable:** Vladimir Sanchez Alcoba (`@vladimir865`) — Paquete 5
**Rama:** `feat/vladimir-sanchez-etapa-1`

---

## 1. Objetivo

Proponer la **identidad visual** y el **mapa de pantallas** de LactoRuta Tarija para teléfonos Android de gama media y baja, pensando en quien la usa: un recolector de leche o un responsable de calidad que trabaja de madrugada, con apuro y a veces con las manos mojadas o sucias.

Principio de diseño: **que se entienda de un vistazo y que sea difícil equivocarse.**

---

## 2. Identidad visual

La paleta busca transmitir **agroindustria, confianza, limpieza y control operativo**.

| Rol del color | HEX | Dónde se usa |
|---|---|---|
| Verde agroindustrial (primario) | `#174D3A` | Barras superiores, encabezados y botones principales |
| Verde secundario | `#23865A` | Entregas `Aceptada` e indicadores positivos |
| Azul frescura / confianza | `#2878B8` | Insignia `PENDIENTE` de sincronización y pistas técnicas |
| Turquesa acento | `#4CB7A5` | Separadores y métricas de trazabilidad |
| Ámbar alerta | `#E6A23C` | Entregas `Observada` y advertencias de temperatura |
| Rojo crítico | `#C83D3D` | Entregas `Rechazada` y confirmación de borrado |
| Fondo claro | `#F4F8F5` | Fondo general, para cansar menos la vista |

Analogía: funciona como un **semáforo**. Verde significa "todo bien", ámbar "ojo, revisar" y rojo "detenerse". El operario entiende el estado de una entrega sin leer.

---

## 3. Criterios de accesibilidad y uso en campo

- **El color nunca va solo:** cada estado lleva también **texto** (`Aceptada`, `Observada`, `Rechazada`). Así lo entiende también quien tiene dificultad para distinguir colores o ve la pantalla con mucho sol.
- **Botones grandes:** se recomienda un área táctil de al menos **48 dp** para tocar con dedos húmedos o con guantes.
- **Alto contraste:** texto oscuro sobre fondo claro para leer a plena luz y de madrugada.
- **Lenguaje cotidiano del rubro:** "Registrar entrega", "Control de calidad", "Pendiente de envío". Se evita la jerga técnica en pantalla.
- **Una acción principal por pantalla:** menos botones, menos errores.
- **Confirmación antes de borrar:** el borrado pide confirmación en rojo para evitar pérdidas por un toque accidental.
- **Funciona sin internet:** ninguna pantalla de Etapa 1 depende de conexión.

---

## 4. Mapa de pantallas: Etapa 1 vs. propuestas futuras

> **Aclaración importante:** las vistas marcadas como "Etapa 1" son las que forman parte del alcance de esta etapa. Las marcadas como "Propuesta" son **diseños planificados que NO están implementados**.

| Vista | Qué muestra | Estado |
|---|---|---|
| **Inicio** | Resumen del día (indicadores clave) y accesos rápidos | **Etapa 1** |
| **Productores** | Lista, búsqueda y alta rápida local de productores | **Etapa 1** |
| **Entregas e historial** | Lista de entregas con búsqueda y filtros por fecha y estado | **Etapa 1** |
| **Formulario de entrega** | Crear y editar una entrega de leche | **Etapa 1** |
| **Detalle de entrega** | Datos de la entrega, historial de controles y confirmación de borrado | **Etapa 1** |
| **Control de calidad** | Registrar un control adicional sobre una entrega | **Etapa 1** |
| **Active Recall** | Práctica de criterios de calidad con tarjetas y autoevaluación | **Etapa 1** |
| **Rutas y Jornadas (gestión avanzada)** | Administrar rutas y abrir o cerrar jornadas de recolección | Propuesta — **Etapa 2** |
| **Panel de sincronización** | Estado de lo pendiente de enviar y reportes compartidos | Propuesta — **Etapa 3** |
| **Cámara y QR** | Fotos de evidencia y lectura de códigos QR | Propuesta — **Etapas 4–5** |
| **Liquidaciones** | Cálculo y comprobantes de pago a productores | Propuesta — **Etapas 4–5** |

---

## 5. Cómo se relacionan las vistas con la arquitectura

Cada pantalla es una **vista declarativa**: dibuja lo que dice el estado actual (`UI = f(Estado)`) y no contiene consultas a la base de datos. Cuando el usuario toca algo, la pantalla envía un evento al BLoC y se redibuja con el nuevo estado.

Esto permite que, en etapas futuras, se agreguen vistas nuevas (rutas, sincronización, cámara) **sin reescribir las que ya existen**.

Ver el detalle del ciclo en `etapas/etapa-1/04_arquitectura/01_arquitectura_offline_udf.md`.

---

## 6. Límites de este documento

- Es una **propuesta de diseño** y no un manual de la interfaz final.
- Los colores y textos pueden ajustarse tras probar la app con operarios reales de centros de acopio de Tarija.
- No presenta ningún módulo de las Etapas 2 a 5 como si ya estuviera construido.