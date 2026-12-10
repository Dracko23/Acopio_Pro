# Contexto Productivo y Problemática del Acopio Lechero en Tarija — LactoRuta Tarija

- **Proyecto:** LactoRuta Tarija *(continuidad de AgroAcopio Tarija — Actividad 3)*
- **Asignatura:** Aplicaciones Móviles I (`SIS-0180`) — UPDS Sede Tarija
- **Responsable:** Estip Josué López Farfán (`@JosueLopez21`)
- **Rama de trabajo:** `feat/estip-lopez-etapa-1` → `develop`
- **Fecha de elaboración y consulta documental:** 10 de diciembre de 2026

---

## 1. Propósito y Criterio de Rigor Documental

Este documento fundamenta el contexto real del sector lechero en el departamento de **Tarija** (con foco operativo en **San Lorenzo / provincia Méndez**, **Cercado** y zonas rurales del Valle Central) y la problemática que origina el desarrollo de la aplicación móvil *offline-first* **LactoRuta Tarija**.

Con el fin de garantizar rigurosidad técnica y académica:
- Todo dato productivo, normativo o institucional se respalda exclusivamente en **fuentes públicas verificables** (instituciones del Estado y prensa boliviana/tarijeña).
- Toda afirmación sobre prácticas internas de ruta, errores de transcripción, tiempos operativos o zonas específicas sin cobertura celular se identifica explícitamente con la etiqueta **«Supuesto por validar mediante entrevista»**.
- No se incluyen cifras inventadas, entrevistas ficticias, asociaciones no confirmadas como participantes ni estimaciones económicas no verificadas.

---

## 2. Contexto Verificable del Sector Lechero en Tarija

### 2.1. Relevancia productiva y cuencas lecheras
1. **Volumen departamental frente al contexto nacional:** Según series estadísticas de acopio formal monitoreadas por el Instituto Nacional de Estadística (**INE**), el Ministerio de Desarrollo Productivo y Economía Plural (**MDPyEP**) / **PRO-BOLIVIA (PROLECHE)** y el **Observatorio Lácteo de Bolivia**, Bolivia registra una producción nacional anual entre 530 y 562 millones de litros de leche cruda. En ese contexto, Tarija representa una cuenca regional especializada (> 3 % del volumen nacional), con alrededor de **11 a 14,8 millones de litros/año en acopio formal industrial** y una producción departamental total estimada en torno a **19 millones de litros anuales** (incluyendo transformación artesanal y consumo local), equivalente a un rango diario aproximado de 38.000 a 50.000 litros diarios.
2. **Municipio de San Lorenzo y Valle Central como motor productivo:** Reportes regionales y de prensa especializada coinciden en que el municipio de **San Lorenzo** (provincia Méndez) concentra aproximadamente entre el **60 % y 65 %** de la producción lechera del departamento de Tarija, complementado por productores de **Cercado**, Padcaya y Villa Montes.

### 2.2. Actores institucionales, plantas receptoras y marco sanitario/normativo
3. **Plantas procesadoras y centros de acopio en el departamento:** Fuentes institucionales (INE, Autoridad de Fiscalización de Empresas — **AEMP**, y prensa regional) identifican en Tarija la operación de industrias privadas/tradicionales como **PIL Tarija S.A.** y **Prolac Tarija**, además de la planta estatal de la Empresa de Apoyo a la Producción de Alimentos (**EBA** / Lácteosbol) y organizaciones productoras locales.
4. **Control sanitario y vigilancia bovina (SENASAG):** El Servicio Nacional de Sanidad Agropecuaria e Inocuidad Alimentaria (**SENASAG**, bajo la Ley N.º 2061) ejecuta vigilancia, control de inocuidad de leche cruda y certificaciones sanitarias en hatos lecheros de Tarija, incluyendo campañas contra brucelosis y tuberculosis bovina.
5. **Cambio de marco de precios (Resolución Ministerial 175/2026):** En marzo de 2026, la **Resolución Ministerial 175/2026** dejó sin efecto la banda estatal obligatoria previa (Resolución Biministerial 003/2025) que regulaba el precio base al productor y al consumidor, habilitando esquemas de negociación directa entre productores e industrias bajo seguimiento de **PRO-BOLIVIA** y mesas de concertación.
6. **Tensiones operativas reportadas en prensa tarijeña:** Medios locales (*El País Tarija*, *La Voz de Tarija*, *El Andaluz*) han documentado episodios de restricción temporal de acopio, reclamos por demoras de pago en la planta estatal (EBA) y presión por costos de insumos veterinarios y alimento balanceado. Esta coyuntura vuelve crítica la transparencia en la medición de litros entregados y en el respaldo documental de calidad para el productor.

---

## 3. Problemática Operativa del Acopio en Campo (Hechos vs. Supuestos)

A partir de los requerimientos del dominio definidos en la Actividad 3 y la Etapa 1 del proyecto, se analizan cinco dimensiones de la problemática operativa, separando el respaldo contextual de los supuestos pendientes de verificación en campo:

### 3.1. Registro manual en planillas y libretas de ruta
- **Contexto general:** La cadena primaria en zonas rurales requiere registrar diariamente entregas por productor, envase, fecha/hora y observaciones antes del traslado a planta.
- **«Supuesto por validar mediante entrevista»:** Los técnicos recolectores en rutas de San Lorenzo (Tomatitas, Coimata, Erquis, Canasmoro, Rancho Norte) y Cercado Rural anotan actualmente las entregas en planillas de papel, libretas de campo o mensajes informales por WhatsApp, transcribiendo posteriormente los datos a hojas de cálculo al retornar a la ciudad.

### 3.2. Pérdida de datos, errores de transcripción y conciliación de volumen
- **Contexto general:** En un entorno de negociación directa de precios y márgenes ajustados (marco RM 175/2026), cualquier diferencia entre el volumen entregado en finca y el recibido en planta impacta directamente en la liquidación quincenal del productor.
- **«Supuesto por validar mediante entrevista»:** La doble digitación (papel → planilla digital) genera errores de transcripción en litros o códigos de productor, deterioro físico de hojas por humedad durante el ordeño de madrugada y reclamos durante las liquidaciones por diferencias no trazadas entre `cantidad_litros` en finca y `litros_confirmados` en tanque receptor.

### 3.3. Historial fragmentado de controles de calidad sanitaria
- **Contexto general:** El cumplimiento de normas de inocuidad fiscalizadas por el **SENASAG** exige evaluar parámetros críticos en la recepción de leche cruda (temperatura de cadena de frío, prueba de alcohol al 72 %, densidad lactométrica y estado higiénico del envase).
- **«Supuesto por validar mediante entrevista»:** Cuando un bidón presenta ruptura de cadena de frío o coagulación en la prueba de alcohol, el motivo de rechazo suele comunicarse de manera verbal o sin registro histórico vinculado al lote, dificultando el seguimiento preventivo por productor y la capacitación técnica de los operarios de ruta.

### 3.4. Operación bajo conectividad rural intermitente o nula
- **Contexto general:** El acopio lechero se ejecuta en horarios de madrugada en comunidades rurales dispersas de la provincia Méndez y Cercado.
- **«Supuesto por validar mediante entrevista»:** En múltiples tramos de las rutas rurales de San Lorenzo y Cercado la cobertura de datos móviles 4G es nula o intermitente, lo que bloquea el uso de formularios web en tiempo real y obliga a depender de aplicaciones *offline-first* con almacenamiento local en SQLite y marcación de sincronización (`estado_sync = PENDIENTE`).

### 3.5. Ausencia de trazabilidad inmediata y visibilidad para cierre de jornada
- **Contexto general:** Las plantas receptoras y centros comunitarios necesitan consolidar el volumen y estado sanitario de los lotes en tránsito para planificar recepción en tanques.
- **«Supuesto por validar mediante entrevista»:** Actualmente, los responsables de centro de acopio no conocen el total de litros acopiados ni las alertas de rechazo en ruta hasta que el vehículo arriba físicamente al centro de acopio, retrasando la conciliación diaria de jornada y la detección temprana de mermas.

---

## 4. Justificación de la Solución Móvil (*Offline-First* + Active Recall)

El análisis previo demuestra por qué **LactoRuta Tarija** responde directamente a la problemática descrita sin depender de conectividad continua:

1. **Persistencia local inmediata (SQLite):** Garantiza que cada entrega (`entregas_leche`) y su control sanitario 1:1 (`controles_calidad`) queden almacenados en el teléfono con clave única **UUID v4**, código trazable (`TAR-SL-YYYYMMDD-NNN`) y marca `estado_sync = PENDIENTE`.
2. **Validación preventiva y trazabilidad completa:** Obliga a registrar motivo de rechazo cuando la prueba de alcohol falla o la temperatura supera umbrales críticos, vinculando productor, ruta, recolector, coordenadas GPS y recepción en planta.
3. **Módulo Active Recall para operarios de campo:** Refuerza la retención de protocolos sanitarios (cadena de frío `<= 4.0 °C` / `<= 6.0 °C`, prueba de alcohol al 72 %, densidad `1.028–1.033 g/mL` e inocuidad de envases) antes de confirmar controles críticos, reduciendo errores humanos en ruta.

---

## 5. Guion de Entrevista para Validación de Campo (Pendiente de Aplicación)

Este guion de **7 preguntas** está diseñado para aplicarse en futuras visitas a recolectores de ruta y responsables de centros de acopio en San Lorenzo y Cercado, con el objetivo de confirmar o ajustar cada **«Supuesto por validar mediante entrevista»**:

1. **Flujo actual de registro:** ¿Cómo registran hoy cada entrega en la finca o punto de parada (cuaderno, planilla impresa, WhatsApp o aplicación) y cuánto tiempo después pasan esos datos a computadora?
2. **Conectividad en ruta:** ¿En qué comunidades o tramos exactos de la ruta pierden señal móvil durante el horario de recolección de madrugada?
3. **Errores y pérdidas de información:** ¿Con qué frecuencia ocurren confusiones de nombre/código de productor, hojas dañadas o diferencias de litros al momento de hacer la liquidación quincenal?
4. **Pruebas rápidas de calidad:** ¿Qué mediciones realizan en campo antes de subir la leche al camión (temperatura, prueba de alcohol al 72 %, lactodensímetro) y qué umbrales utilizan para aceptar, observar o rechazar un bidón?
5. **Gestión de rechazos y envases:** Cuando se rechaza leche o se detecta un bidón inadecuado, ¿cómo dejan constancia del motivo frente al productor?
6. **Conciliación en planta / centro de acopio:** Al llegar el camión al centro de acopio, ¿cómo comparan los litros sumados en ruta contra los litros medidos al descargar en el tanque receptor (mermas)?
7. **Usabilidad en campo:** ¿Qué características físicas y de pantalla consideran indispensables en el celular del recolector (tamaño de botones, lectura bajo sol o madrugada, uso con una mano, duración de batería)?

---

## 6. Fuentes Reales Consultadas

| # | Institución / Medio | Tema Respaldado | Fecha de Consulta | Enlace Verificable |
|---|---|---|---|---|
| 1 | **Instituto Nacional de Estadística (INE)** | Estadísticas agropecuarias y producción/acopio lácteo departamental | 10/12/2026 | https://www.ine.gob.bo |
| 2 | **Ministerio de Desarrollo Productivo y Economía Plural (MDPyEP)** | Políticas de fomento productivo, seguimiento lácteo y normativa sectorial | 10/12/2026 | https://www.produccion.gob.bo |
| 3 | **PRO-BOLIVIA / Fondo PROLECHE** | Registros formales de acopio industrial y monitoreo de precios lácteos | 10/12/2026 | https://www.probolivia.gob.bo |
| 4 | **Observatorio Lácteo de Bolivia** | Estimación de producción nacional y participación departamental de Tarija | 10/12/2026 | https://observatoriolacteobolivia.agro.bo |
| 5 | **SENASAG** | Sanidad bovina (brucelosis/tuberculosis) y control de inocuidad de leche cruda (Ley 2061) | 10/12/2026 | https://www.senasag.gob.bo |
| 6 | **Autoridad de Fiscalización de Empresas (AEMP)** | Información del complejo industrial lácteo y operadores formales | 10/12/2026 | https://www.autoridadempresas.gob.bo |
| 7 | **El País Tarija** | Concentración lechera en San Lorenzo y problemática de productores en el Valle Central | 10/12/2026 | https://elpais.bo |
| 8 | **La Voz de Tarija** | Coyuntura de acopio en Tarija, relación con industrias locales y pagos EBA | 10/12/2026 | https://lavozdetarija.com |
| 9 | **Publiagro** | Cobertura técnica sobre cuenca lechera de San Lorenzo y liberación de precios (RM 175/2026) | 10/12/2026 | https://publiagro.com.bo |
| 10 | **El Andaluz (Tarija)** | Volúmenes diarios estimados y situación de productores lecheros tarijeños | 10/12/2026 | https://elandaluz.com.bo |
