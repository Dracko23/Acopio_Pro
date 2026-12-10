# Visión Estratégica, Propuesta de Valor y Alcance Incremental — LactoRuta Tarija

**Autor (Paquete 1):** Carlos Mauricio Aramayo Castillo (`@Dracko23` — Product Owner y Líder Técnico)  
**Asignatura:** Aplicaciones Móviles I (`SIS-0180`) · UPDS Sede Tarija · **Docente:** Ing. Nelson Huanca Victoria

---

## 1. Intención y Visión del Producto (Continuidad desde Actividad 3)

**LactoRuta Tarija** (*«Control y trazabilidad de la leche desde el productor hasta el centro de acopio»*) evoluciona la propuesta formulada en la Actividad 3 (*AgroAcopio Tarija*) hacia una solución móvil *offline-first* dedicada exclusivamente a la recolección y verificación operativa de calidad de leche cruda en cuencas productivas de Tarija.

Su visión es permitir que recolectores, responsables de calidad y administradores de centros de acopio registren y consulten entregas diarias con integridad verificable incluso en recorridos rurales sin conectividad móvil, construyendo un historial transparente que respalde posteriormente las liquidaciones con los productores.

---

## 2. Respuesta Estructurada a las 10 Preguntas de Definición

1. **Qué problema abordamos:** Dificultades asociadas al registro manual de entregas, inconsistencia o pérdida de anotaciones, control de litros entregados por productor, ausencia de historial estructurado de inspecciones sanitarias y dependencia de internet en rutas rurales.
2. **A quién afecta:** A productores lecheros rurales, recolectores de ruta, responsables de calidad y centros de acopio del departamento de Tarija.
3. **Quién utilizará la aplicación:** Operarios recolectores en ruta, encargados de control de calidad en recepción y administradores de centros de acopio.
4. **Cómo se trabaja hoy y qué debe validarse:** Se distinguen hechos públicos documentados (producción departamental reportada por INE/PROLECHE, vigilancia sanitaria SENASAG y libre negociación de precios tras RM 175/2026) frente a dinámicas operativas internas etiquetadas como *«Supuesto por validar mediante entrevista»*.
5. **Cómo funciona la solución en Etapa 1:** Aplicación Flutter en español claro para Android de gama media/baja con base local SQLite/Drift (`lactoruta_tarija.sqlite`), validaciones de dominio en tiempo real (`LactoValidators`), arquitectura UDF (`AcopioBloc`, `ActiveRecallBloc`) y módulo *Verificación Operativa de Calidad* (Active Recall).
6. **Qué ocurre sin internet:** El 100 % de las operaciones CRUD y Active Recall se ejecutan localmente en transacciones ACID con `PRAGMA foreign_keys = ON`, asignando `UUID v4` y `estadoSync = PENDIENTE` (separado del `estadoOperativo` sanitario de la leche).
7. **Qué ventajas aparecerán cuando vuelva la conexión (Etapas 3–5):** Sincronización diferida idempotente por `UUID` sin duplicar entregas, respaldo centralizado y generación de reportes según permisos.
8. **Beneficios directos:** Claridad de registros para el productor; captura ágil sin papel para el recolector; historial auditable de volumen y calidad para el centro de acopio.
9. **Evolución hacia producto real:** Diseño modular sin deuda estructural (claves `UUID`, marcas UTC `fechaCreacion`/`fechaActualizacion` y capas desacopladas) listo para validarse con asociaciones lecheras locales.
10. **Frontera estricta de Etapa 1 vs. futuro:**
    - **Etapa 1 (Actividad 5):** SQLite local (10 tablas), CRUD completo con persistencia tras reinicio, búsqueda/filtros, UI Declarativa Material 3, ciclo cerrado UDF y Active Recall agroindustrial.
    - **Etapas 2–5 (Planificado, NO implementado hoy):** cierre formal de rutas/jornadas, API REST y sincronización cloud, cámara/QR, evaluación de sensores Bluetooth, seguridad avanzada y módulo de liquidaciones.

---

## 3. Acuerdos de Gobernanza Académica y Git

- **Conformación de 5 integrantes:** Registrados `@Dracko23` (Carlos Mauricio Aramayo Castillo), `@JosueLopez21` (Estip Josué López Farfán), `@danicazon12` (Daniel Cazon), `delgadooropezabismark-bot` (Bismark Delgado) y `@vladimir865` (Vladimir Sanchez Alcoba) — documentado de forma transparente frente a la guía oficial de 3–4 integrantes para confirmación del docente.
- **Acceso docente:** Pendiente agregar al Ing. Nelson Huanca Victoria como colaborador del repositorio privado `Dracko23/Acopio_Pro`.
- **Integración limpia:** Ningún integrante sube directo a `main` ni a `develop`; cada aporte ingresa por Pull Request desde `feat/<nombre>-etapa-1` hacia `develop` con archivos delimitados sin solapamiento.
