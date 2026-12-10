# 01. Definición del Producto — LactoRuta Tarija

**Responsables de esta carpeta:**
- **Carlos Mauricio Aramayo Castillo (`@Dracko23`):** Consolidación de visión, propuesta de valor y alcance (`01_vision_y_alcance_producto.md`).
- **Estip Josué López Farfán (`@JosueLopez21`):** Investigación y contexto lechero de Tarija (`02_contexto_y_problematica_tarija.md`).

---

## 1. Marco Base de Definición (10 Preguntas Clave)

1. **Qué problema resolvemos:** Las dificultades de registro manual de entregas de leche cruda, pérdida o inconsistencia de datos, control de litros por productor, historial fragmentado de controles de calidad y fallos operativos ante conectividad rural limitada.
2. **A quién afecta:** Productores lecheros rurales, recolectores de ruta, responsables de calidad y administradores de centros de acopio de Tarija.
3. **Quién utilizará la aplicación:** Principalmente el recolector y el responsable de calidad en ruta/centro de acopio, además del administrador para consultas y conciliaciones.
4. **Cómo se trabaja actualmente y qué debe investigarse:** Se identifican dinámicas documentadas en fuentes institucionales (INE/PROLECHE, SENASAG, prensa departamental) y se etiquetan explícitamente como **«Supuesto por validar mediante entrevista»** las prácticas exactas de cuadernos manuales, mermas por ruta y cobertura celular por comunidad.
5. **Cómo funcionará la solución:** Captura estructurada en teléfono Android (gama media/baja) con validaciones en el momento, trazabilidad por código de lote y persistencia local inmediata en SQLite.
6. **Qué ocurre cuando no existe internet:** La aplicación opera al 100 % en modo local (*offline-first*), conservando entregas, productores y controles en SQLite con `estadoSync = PENDIENTE`.
7. **Qué ventajas aparecen cuando vuelve la conexión (Etapas 3–5):** Envío diferido sin duplicados (idempotencia por `UUID`), actualización centralizada, respaldos y consulta compartida según permisos.
8. **Beneficios por actor:** Transparencia en registros para el productor; registro ágil sin papel para el recolector; historial organizado y base auditable para el centro de acopio.
9. **Cómo podría convertirse en un producto real:** Evolución modular por etapas (Etapa 1 núcleo offline → Etapa 2 rutas/jornadas → Etapa 3 sincronización cloud → Etapa 4 cámara/QR y sensores → Etapa 5 seguridad y liquidaciones), previa validación de campo con asociaciones de Tarija.
10. **Alcance Etapa 1 vs. futuro:** En Etapa 1 se abarca definición, requisitos, modelado 3FN/POCO, persistencia SQLite, CRUD local, UI Declarativa, UDF y Active Recall. Quedan para etapas posteriores: backend/nube, sincronización remota, cámara/QR, IA, mapas, Bluetooth y liquidaciones.

---

## 2. Continuidad con Actividad 3

En la Actividad 3 el equipo presentó el diseño inicial bajo el nombre *AgroAcopio Tarija*. En la Etapa 1 el proyecto adopta la identidad específica **LactoRuta Tarija** (*«Control y trazabilidad de la leche desde el productor hasta el centro de acopio»*), conservando las **7 entidades base** de la Actividad 3 y documentando formalmente cada ampliación.

---

## 3. Hechos Verificados vs. Supuestos Pendientes de Entrevista (Base para `@JosueLopez21`)

### Hechos documentados (consulta: 9 de diciembre de 2026)
- **Volumen y cuencas (INE / MDRyT / PRO-BOLIVIA PROLECHE):** Tarija registra alrededor o más de 19 millones de litros de leche cruda al año (> 3 % del volumen nacional), con cuencas relevantes en San Lorenzo (Méndez), Cercado, Padcaya y Villa Montes (`https://www.ine.gob.bo`, `https://www.produccion.gob.bo`, `https://www.probolivia.gob.bo`).
- **Actores de acopio reportados (INE / AEMP / prensa):** Plantas regionales (Pil Tarija S.A., Prolac Tarija), asociaciones productoras y la planta estatal EBA (`https://www.autoridadempresas.gob.bo`).
- **Sanidad bovina (SENASAG):** Vigilancia y certificaciones sanitarias en Tarija contra brucelosis y tuberculosis bovina (`https://www.senasag.gob.bo`).
- **Marco de precios 2025–2026 (prensa especializada):** La Resolución Ministerial 175/2026 (marzo 2026) dejó sin efecto bandas estatales obligatorias previas (RM 003/2025), pasando a negociación libre (*Publiagro*, *El Deber*).
- **Dificultades reportadas en prensa local:** Episodios de restricción temporal de acopio, demoras de pago (EBA) y presión por costos de insumos/sanidad reportados por asociaciones (*El País Tarija*, *La Voz de Tarija*, *El Andaluz*).

### Supuestos por validar mediante entrevista (NO declarados como hechos)
- **Supuesto por validar mediante entrevista:** Frecuencia real de pérdida o error de transcripción en cuadernos de ruta en comunidades de San Lorenzo y Cercado.
- **Supuesto por validar mediante entrevista:** Magnitud exacta de diferencias de volumen entre litros recolectados en finca y litros confirmados en tanque.
- **Supuesto por validar mediante entrevista:** Tramos específicos sin cobertura móvil durante los recorridos de recolección.
- **Supuesto por validar mediante entrevista:** Parámetros exactos de aceptación/rechazo de temperatura, prueba de alcohol y densidad aplicados por cada centro de acopio.
