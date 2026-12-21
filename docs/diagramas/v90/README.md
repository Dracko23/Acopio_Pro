# LactoRuta Tarija · esquemas de V9

Las figuras SVG conservan texto, formas y flechas editables. Las imágenes PNG son exportaciones de las mismas fuentes a 1600 × 1040. Los procesos BPMN incluyen sus modelos XML y posiciones de edición. Son descriptivos, sin motor de ejecución. Las secuencias muestran interacciones seleccionadas. La disponibilidad real de cada función se consulta en la [matriz](../../MATRIZ_TRAZABILIDAD.md).

| Figura | Escenario | Formatos |
|---|---|---|
| 01 · Contexto de la jornada lechera | Cada organización vincula sus usuarios. La finca conserva sus registros incluso sin red. | [SVG](01_contexto.svg) · [PNG](01_contexto.png) |
| 02 · Casos de uso por actor | Las opciones de interfaz orientan la tarea. Las facultades de intercambio las establece el servidor. | [SVG](02_casos_uso.svg) · [PNG](02_casos_uso.png) |
| 03 · Clases del núcleo lechero | Dependencias principales del cliente. Las flechas indican uso o realización de un contrato. | [SVG](03_clases.svg) · [PNG](03_clases.png) |
| 04 · Componentes y límites de intercambio | La interfaz conserva los datos al perder señal. La cola se confirma después de aplicar los cambios válidos. | [SVG](04_componentes.svg) · [PNG](04_componentes.png) |
| 05 · Distribución física de la solución | Topología prevista. La prueba de escritorio y el servicio aislado no acreditan despliegue público. | [SVG](05_despliegue.svg) · [PNG](05_despliegue.png) |
| 06 · SQLite · relaciones de la jornada | Diagrama lógico del núcleo. PK indica clave primaria, FK indica referencia física. Los nombres corresponden al esquema local. | [SVG](06_sqlite.svg) · [PNG](06_sqlite.png) |
| 07 · PostgreSQL · persistencia de la organización | La API autentica al usuario. Los nombres org y finca expresan el alcance de las consultas y no son claves externas. | [SVG](07_postgresql.svg) · [PNG](07_postgresql.png) |
| 08 · Capas y dirección de dependencias | El dominio define las reglas de cálculo. Los adaptadores de persistencia e integración se implementan en la capa de datos. | [SVG](08_arquitectura.svg) · [PNG](08_arquitectura.png) |
| 09 · Flujo unidireccional de estado | Ejemplo de un ordeño. El formulario conserva la entrada si falla la validación. | [SVG](09_bloc.svg) · [PNG](09_bloc.png) |
| 10 · Proceso de referencia · antes del registro compartido | Hipótesis de trabajo para contrastar en entrevistas. El flujo no describe una asociación observada directamente. | [SVG](10_as_is.svg) · [PNG](10_as_is.png) · [BPMN](10_as_is.bpmn) |
| 11 · Proceso propuesto · de la finca al cobro | Ejemplo de recepción con aceptación total o parcial. Un rechazo total se documenta y queda fuera de la liquidación. | [SVG](11_to_be.svg) · [PNG](11_to_be.png) · [BPMN](11_to_be.bpmn) |
| 12 · Secuencia · registro de ordeño | Un solo registro alimenta el resumen y el cálculo de leche disponible. El borrador se elimina al guardar. | [SVG](12_ordeno.svg) · [PNG](12_ordeno.png) |
| 13 · Secuencia · recepción vinculada a una declaración | La entrega del productor se vincula explícitamente y la evaluación se registra en la misma transacción de recepción. | [SVG](13_acopio.svg) · [PNG](13_acopio.png) |
| 14 · Secuencia · liquidación de leche | Prueba con valores ficticios. El precio acordado se aplica solo a la cantidad aceptada. | [SVG](14_liquidacion.svg) · [PNG](14_liquidacion.png) |
| 15 · Secuencia · abono y saldo pendiente | El número de comprobante se revisa dentro de la liquidación. Un segundo envío idéntico no debe producir otro cobro. | [SVG](15_pagos.svg) · [PNG](15_pagos.png) |
| 16 · Secuencia · recuperación y conflicto | La API verifica cuenta, organización, finca y rol antes de aplicar cambios. La revisión remota evita reescribir una declaración a ciegas. | [SVG](16_sincronizacion.svg) · [PNG](16_sincronizacion.png) |
| 17 · Secuencia · consulta y acción asistida | Diseño de LactoIA. Una operación de escritura requiere revisión humana y las validaciones del formulario normal. | [SVG](17_asistente.svg) · [PNG](17_asistente.png) |
| 18 · Voz local y confirmación de la persona | Flujo condicionado por el dispositivo, el motor de reconocimiento, el idioma y los permisos. Mantener siempre la entrada escrita. | [SVG](18_voz.svg) · [PNG](18_voz.png) |
| 19 · Mapas sin conexión y trabajo de campo | Los límites incluidos permiten comenzar sin señal. El paquete ráster detallado depende de una fuente autorizada. | [SVG](19_mapas.svg) · [PNG](19_mapas.png) |
| 20 · Controles de acceso y privacidad | Camino autorizado de una jornada. Las preferencias de interfaz y el perfil remoto tienen responsabilidades distintas. | [SVG](20_seguridad.svg) · [PNG](20_seguridad.png) |
| 21 · Apertura y evolución de SQLite | Drift conserva el esquema v5 en el corte de referencia. Las extensiones idempotentes se comprueban en una copia desechable. | [SVG](21_migraciones.svg) · [PNG](21_migraciones.png) |
| 22 · Recuperación según el tipo de fallo | Cada fila describe una ruta independiente. El cliente distingue indisponibilidad, conflicto y denegación de acceso. | [SVG](22_recuperacion.svg) · [PNG](22_recuperacion.png) |
| 23 · Transformación, inventario y venta | El lote se vincula a leche disponible. Si faltan existencias, el responsable corrige o cancela antes de registrar la salida. | [SVG](23_lotes.svg) · [PNG](23_lotes.png) · [BPMN](23_lotes.bpmn) |
| 24 · Sincronización y resolución de diferencias | La revisión local se compara con la versión aceptada. El caso representado admite conciliación de una declaración. | [SVG](24_conflicto.svg) · [PNG](24_conflicto.png) · [BPMN](24_conflicto.bpmn) |
