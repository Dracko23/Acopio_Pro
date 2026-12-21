# Diccionario de datos · LactoRuta Tarija V9

El modelo SQLite procede de la estructura de una copia íntegra de versión 5. La extracción solo consulta metadatos. Las extensiones de V9 se reproducen en memoria cuando están presentes en el código.

En PostgreSQL se describe el DDL de la API autenticada y el mapeo de Entity Framework Core del protocolo de laboratorio. No se presume una base de producción desplegada.

NN señala la restricción NOT NULL declarada. La clave primaria se informa por separado. Un guion en valor inicial significa que no se extrajo una expresión por defecto.

Solo se declaran como FK las relaciones que informa SQLite. Los vínculos de negocio por identificador se validan además en los repositorios.

Las fechas de Drift en segundos deben distinguirse de los milisegundos de las tablas auxiliares. Antes de cruzar turnos se convierten los instantes a la hora local.

La clasificación es orientativa para minimizar datos en evidencias. No se incluyen registros reales, números de documento, fotografías ni claves de acceso.

## Inventario de almacenamiento

Se describen 59 tablas lógicas de SQLite y cinco conjuntos del servidor. Hay 427 campos locales, 33 del servidor y 45 referencias físicas en SQLite.

| Motor | Área | Tabla | Propósito | Campos | PK | FK | Procedencia |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SQLite | Negocio | agenda_campo | Actividades y recordatorios de cuentas | 9 | id | 2 | Copia de referencia v5 |
| SQLite | Finca | animales_hato | Identificación de los animales del productor | 11 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | bitacora_ordeno | Huella de las correcciones o anulaciones de ordeño | 7 | id | 0 | Copia de referencia v5 |
| SQLite | Negocio | bitacora_queseria | Resumen histórico de transformación | 11 | id | 0 | Copia de referencia v5 |
| SQLite | Herramientas | borradores_campo | Campos recuperables identificados por formulario | 3 | clave | 0 | Copia de referencia v5 |
| SQLite | Negocio | catalogo_compradores_tarifas | Referencias editables de compradores y tarifas | 7 | id | 0 | Copia de referencia v5 |
| SQLite | Leche y acopio | centros_acopio | Infraestructura y capacidad del centro | 8 | id | 0 | Copia de referencia v5 |
| SQLite | Negocio | cobros_venta | Confirmación del cobro de una venta | 3 | venta_id | 1 | Copia de referencia v5 |
| SQLite | Intercambio | cola_fotos | Revisión y estado de envío de fotografías | 3 | clave | 0 | Copia de referencia v5 |
| SQLite | Intercambio | comunidad_publicaciones | Historias y experiencias de la comunidad | 22 | id | 0 | Copia de referencia v5 |
| SQLite | Intercambio | comunidad_respuestas | Respuestas asociadas a una publicación | 7 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | controles_calidad | Observaciones y resultados de control por entrega | 11 | id | 1 | Copia de referencia v5 |
| SQLite | Intercambio | decisiones_entrega | Comparación y resolución de cambios concurrentes | 6 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | destinos_leche | Destinos domésticos, descartes y ventas directas | 7 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | detalles_recepcion_planta | Confirmación de recepción por el centro | 11 | id | 2 | Copia de referencia v5 |
| SQLite | Finca | documentos_cumplimiento | Declaraciones y vencimientos de documentos | 10 | id | 1 | Copia de referencia v5 |
| SQLite | Negocio | elaboraciones_queseria | Lotes, costos, lotes remanentes y rendimiento | 18 | id | 0 | Copia de referencia v5 |
| SQLite | Leche y acopio | entregas_declaradas | Reserva de leche declarada por el productor | 15 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | entregas_leche | Recepción física y estado operativo de la leche | 18 | id | 3 | Copia de referencia v5 |
| SQLite | Finca | equipo_campo | Directorio de proveedores y personal | 7 | id | 1 | Copia de referencia v5 |
| SQLite | Finca | eventos_sanitarios | Controles y recordatorios de seguimiento animal | 9 | id | 2 | Copia de referencia v5 |
| SQLite | Herramientas | evidencias_locales | Fotografías del registro local | 2 | clave | 0 | Copia de referencia v5 |
| SQLite | Finca | ficha_privada_animal | Sexo y precisión de fecha de nacimiento | 3 | animal | 1 | Copia de referencia v5 |
| SQLite | Negocio | finca_lote | Asignación de una elaboración a la finca | 2 | elaboracion_id | 2 | Copia de referencia v5 |
| SQLite | Negocio | gastos_ganaderos | Egresos registrados por fecha y categoría | 7 | id | 1 | Copia de referencia v5 |
| SQLite | Finca | hatos_fincas | Resumen ganadero asociado a un productor | 6 | productor_id | 1 | Copia de referencia v5 |
| SQLite | Herramientas | historial_verificacion_calidad | Respuestas y valoración de la práctica | 5 | id | 1 | Copia de referencia v5 |
| SQLite | Finca | incidencias_climaticas | Eventos registrados con su procedencia | 10 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | jornadas | Turno de trabajo de una ruta y centro | 11 | id | 3 | Copia de referencia v5 |
| SQLite | Negocio | liquidaciones_entregas | Obligación por leche aceptada, precio y descuentos | 14 | id | 2 | Copia de referencia v5 |
| SQLite | Leche y acopio | lotes_masivos_staging | Preparación de planillas antes de conciliarlas | 7 | codigo_lote | 0 | Copia de referencia v5 |
| SQLite | Herramientas | lugares_campo | Puntos guardados en el dispositivo | 5 | id | 0 | Copia de referencia v5 |
| SQLite | Finca | mediciones_hato | Observaciones individuales de producción | 4 | id | 1 | Copia de referencia v5 |
| SQLite | Negocio | movimientos_pago | Abonos con referencia de comprobante | 8 | id | 1 | Copia de referencia v5 |
| SQLite | Herramientas | notas_audio | Notas de audio vinculadas a un registro | 2 | clave | 0 | Copia de referencia v5 |
| SQLite | Finca | notas_privadas_hato | Anotaciones e imágenes del animal | 5 | id | 1 | Copia de referencia v5 |
| SQLite | Herramientas | noticias_agro_cache | Noticias almacenadas para lectura posterior | 3 | id | 0 | Copia de referencia v5 |
| SQLite | Finca | perfiles_usuario | Perfil local y selección de productor | 5 | id | 0 | Copia de referencia v5 |
| SQLite | Herramientas | preferencias_asistente | Consentimiento para la asistencia local | 3 | id | 0 | Copia de referencia v5 |
| SQLite | Finca | productores | Personas productoras registradas en una ruta | 14 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | recolectores | Personas y vehículos habilitados para las rutas | 9 | id | 0 | Copia de referencia v5 |
| SQLite | Finca | recursos_predio | Superficie, cultivos y recursos de la finca | 14 | id | 1 | Copia de referencia v5 |
| SQLite | Intercambio | red_avance | Última secuencia consultada de cada organización | 2 | org | 0 | Copia de referencia v5 |
| SQLite | Intercambio | red_campo | Datos de alcance, adjunto y ubicación aproximada | 10 | id | 1 | Copia de referencia v5 |
| SQLite | Intercambio | red_cola | Eventos comunitarios por enviar | 4 | id | 0 | Copia de referencia v5 |
| SQLite | Intercambio | red_denuncias | Incidencias de moderación | 3 | id | 0 | Copia de referencia v5 |
| SQLite | Intercambio | red_enviados | Identificadores ya aplicados por este cliente | 1 | id | 0 | Copia de referencia v5 |
| SQLite | Leche y acopio | registros_ordeno | Producción por fecha, finca y turno | 9 | id | 1 | Copia de referencia v5 |
| SQLite | Leche y acopio | reparto_recepcion | Vinculación de recepción y volumen rechazado | 3 | entrega_id | 2 | Copia de referencia v5 |
| SQLite | Intercambio | revisiones_jornada | Versión aceptada de cada registro de jornada | 3 | clave | 0 | Copia de referencia v5 |
| SQLite | Leche y acopio | rutas_acopio | Recorrido asignado a un centro | 9 | id | 1 | Copia de referencia v5 |
| SQLite | Herramientas | tarjetas_verificacion_calidad | Preguntas, explicaciones y estado del repaso | 12 | id | 0 | Copia de referencia v5 |
| SQLite | Herramientas | trabajo_campo | Rutas por tramos y polígonos medidos | 9 | id | 0 | Copia de referencia v5 |
| SQLite | Negocio | uso_ordeno | Vinculación de leche utilizada por lote | 2 | elaboracion_id | 2 | Copia de referencia v5 |
| SQLite | Negocio | ventas_lote | Salida comercial de inventario | 5 | id | 1 | Copia de referencia v5 |
| SQLite | Intercambio | video_campo | Segmentos de video ordenados por parte | 3 | id, parte | 1 | Copia de referencia v5 |
| SQLite | Intercambio | vinculo_jornada | Asociación local entre identidad remota y productor | 2 | id | 0 | Copia de referencia v5 |
| SQLite | Leche y acopio | visitas_ruta_acopiador | Llegadas registradas en paradas de recolección | 5 | id | 1 | Copia de referencia v5 |
| SQLite | Herramientas | zonas_campo | Contornos por zona y fecha de descarga | 3 | zona | 0 | Copia de referencia v5 |
| PostgreSQL | API autenticada | jornadas_v62 | Documento de jornada y revisiones por registro | 3 | org, finca | 0 | JornadaApi.cs |
| PostgreSQL | API autenticada | fotos_v62 | Evidencia de jornada y control de versión | 5 | org, finca, clave | 0 | JornadaApi.cs |
| PostgreSQL | API autenticada | red_campo_v7 | Eventos comunitarios de la organización | 7 | org, id | 0 | RedCampo.cs |
| PostgreSQL | EF Core · laboratorio | entregas_leche_sync | Proyección del protocolo histórico de sincronización | 11 | Id | 0 | Models/EntregaLecheEntity.cs |
| PostgreSQL | EF Core · laboratorio | productores_sync | Proyección del protocolo histórico de sincronización | 7 | Id | 0 | Models/ProductorEntity.cs |


## Relaciones explícitas

| Tabla | Campo | Referencia | Actualización | Eliminación |
| --- | --- | --- | --- | --- |
| agenda_campo | productor_id | productores.id | NO ACTION | NO ACTION |
| agenda_campo | liquidacion_id | liquidaciones_entregas.id | NO ACTION | NO ACTION |
| animales_hato | productor_id | productores.id | NO ACTION | CASCADE |
| cobros_venta | venta_id | ventas_lote.id | NO ACTION | NO ACTION |
| comunidad_respuestas | publicacion_id | comunidad_publicaciones.id | NO ACTION | CASCADE |
| controles_calidad | entrega_leche_id | entregas_leche.id | NO ACTION | CASCADE |
| decisiones_entrega | productor_id | productores.id | NO ACTION | NO ACTION |
| destinos_leche | ordeno_id | registros_ordeno.id | NO ACTION | NO ACTION |
| detalles_recepcion_planta | entrega_leche_id | entregas_leche.id | NO ACTION | CASCADE |
| detalles_recepcion_planta | centro_acopio_id | centros_acopio.id | NO ACTION | RESTRICT |
| documentos_cumplimiento | productor_id | productores.id | NO ACTION | CASCADE |
| entregas_declaradas | productor_id | productores.id | NO ACTION | RESTRICT |
| entregas_leche | jornada_id | jornadas.id | NO ACTION | RESTRICT |
| entregas_leche | productor_id | productores.id | NO ACTION | RESTRICT |
| entregas_leche | recolector_id | recolectores.id | NO ACTION | RESTRICT |
| equipo_campo | finca | productores.id | NO ACTION | CASCADE |
| eventos_sanitarios | animal_id | animales_hato.id | NO ACTION | CASCADE |
| eventos_sanitarios | productor_id | productores.id | NO ACTION | CASCADE |
| ficha_privada_animal | animal | animales_hato.id | NO ACTION | CASCADE |
| finca_lote | elaboracion_id | elaboraciones_queseria.id | NO ACTION | NO ACTION |
| finca_lote | productor_id | productores.id | NO ACTION | NO ACTION |
| gastos_ganaderos | productor_id | productores.id | NO ACTION | CASCADE |
| hatos_fincas | productor_id | productores.id | NO ACTION | CASCADE |
| historial_verificacion_calidad | tarjeta_id | tarjetas_verificacion_calidad.id | NO ACTION | CASCADE |
| incidencias_climaticas | productor_id | productores.id | NO ACTION | CASCADE |
| jornadas | ruta_acopio_id | rutas_acopio.id | NO ACTION | RESTRICT |
| jornadas | centro_acopio_id | centros_acopio.id | NO ACTION | RESTRICT |
| jornadas | recolector_id | recolectores.id | NO ACTION | RESTRICT |
| liquidaciones_entregas | productor_id | productores.id | NO ACTION | CASCADE |
| liquidaciones_entregas | comprador_id | catalogo_compradores_tarifas.id | NO ACTION | NO ACTION |
| mediciones_hato | animal_id | animales_hato.id | NO ACTION | CASCADE |
| movimientos_pago | liquidacion_id | liquidaciones_entregas.id | NO ACTION | CASCADE |
| notas_privadas_hato | animal_id | animales_hato.id | NO ACTION | CASCADE |
| productores | ruta_acopio_id | rutas_acopio.id | NO ACTION | RESTRICT |
| recursos_predio | productor_id | productores.id | NO ACTION | CASCADE |
| red_campo | id | comunidad_publicaciones.id | NO ACTION | CASCADE |
| registros_ordeno | productor_id | productores.id | NO ACTION | CASCADE |
| reparto_recepcion | entrega_id | entregas_leche.id | NO ACTION | NO ACTION |
| reparto_recepcion | declaracion_id | entregas_declaradas.id | NO ACTION | NO ACTION |
| rutas_acopio | centro_acopio_id | centros_acopio.id | NO ACTION | RESTRICT |
| uso_ordeno | elaboracion_id | elaboraciones_queseria.id | NO ACTION | NO ACTION |
| uso_ordeno | ordeno_id | registros_ordeno.id | NO ACTION | NO ACTION |
| ventas_lote | elaboracion_id | elaboraciones_queseria.id | NO ACTION | NO ACTION |
| video_campo | id | red_campo.id | NO ACTION | CASCADE |
| visitas_ruta_acopiador | productor_id | productores.id | NO ACTION | CASCADE |


## Campos por entidad

### SQLite · agenda_campo

Actividades y recordatorios de cuentas.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| tipo | TEXT | — | Sí | — | — | — | Tipo |
| titulo | TEXT | — | Sí | — | — | — | Titulo |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |
| importe_cent | INTEGER | — | Sí | 0 | — | centavos | Importe expresado con base entera de cien por boliviano |
| hecho | INTEGER | — | Sí | 0 | — | — | Hecho |
| aviso | INTEGER | — | Sí | 0 | — | — | Aviso |
| liquidacion_id | TEXT | — | No | — | liquidaciones_entregas.id | — | Referencia a liquidaciones_entregas.id |


### SQLite · animales_hato

Identificación de los animales del productor.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| codigo_identificacion | TEXT | — | Sí | — | — | — | Arete o código del animal dentro de la finca |
| nombre | TEXT | — | Sí | — | — | — | Nombre |
| raza | TEXT | — | Sí | — | — | — | Raza |
| fecha_nacimiento_utc | INTEGER | — | Sí | — | — | Epoch ms | Fecha nacimiento utc |
| estado_productivo | TEXT | — | Sí | — | — | — | Estado productivo |
| produccion_individual_litros | REAL | — | No | — | — | L | Produccion individual litros |
| total_partos | INTEGER | — | Sí | 0 | — | — | Total partos |
| notas | TEXT | — | Sí | '' | — | — | Notas |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · bitacora_ordeno

Huella de las correcciones o anulaciones de ordeño.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | INTEGER | PK 1 | No | — | — | — | Identificador del registro |
| ordeno_id | TEXT | — | Sí | — | — | — | Identificador de ordeno |
| productor_id | TEXT | — | Sí | — | — | — | Identificador de productor |
| accion | TEXT | — | Sí | — | — | — | Accion |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |
| anterior | TEXT | — | Sí | — | — | L | Cantidad anterior a la modificación |
| litros_nuevos | REAL | — | No | — | — | L | Litros nuevos |


### SQLite · bitacora_queseria

Resumen histórico de transformación.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| producto_nombre | TEXT | — | Sí | — | — | — | Producto nombre |
| litros_usados | REAL | — | Sí | — | — | L | Litros usados |
| cantidad_obtenida | REAL | — | Sí | — | — | unidad del lote | Cantidad obtenida |
| unidad | TEXT | — | Sí | — | — | — | Unidad |
| ingreso_bruto_bs | REAL | — | Sí | — | — | Bs | Ingreso bruto bs |
| costo_insumos_bs | REAL | — | Sí | — | — | Bs | Costo insumos bs |
| ganancia_neta_bs | REAL | — | Sí | — | — | Bs | Ganancia neta bs |
| ganancia_extra_bs | REAL | — | Sí | — | — | Bs | Ganancia extra bs |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |


### SQLite · borradores_campo

Campos recuperables identificados por formulario.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| clave | TEXT | PK 1 | No | — | — | — | Clave local de asociación o búsqueda |
| datos | TEXT | — | Sí | — | — | — | Contenido serializado del registro |
| actualizado | INTEGER | — | Sí | — | — | Epoch ms | Fecha de última escritura del recurso |


### SQLite · catalogo_compradores_tarifas

Referencias editables de compradores y tarifas.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| nombre | TEXT | — | Sí | — | — | — | Nombre |
| tarifa_referencia_bs | REAL | — | Sí | — | — | Bs/L | Tarifa referencia bs |
| criterios_calidad | TEXT | — | Sí | — | — | — | Criterios calidad |
| nota_validacion | TEXT | — | Sí | — | — | — | Nota validacion |
| activo | INTEGER | — | Sí | 1 | — | — | Activo |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · centros_acopio

Infraestructura y capacidad del centro.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| nombre_centro | TEXT | — | Sí | — | — | — | Nombre centro |
| ubicacion | TEXT | — | Sí | — | — | — | Ubicacion |
| capacidad_litros | REAL | — | Sí | — | — | L | Capacidad litros |
| temperatura_objetivo_c | REAL | — | Sí | 4.0 | — | °C | Temperatura objetivo c |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |


### SQLite · cobros_venta

Confirmación del cobro de una venta.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| venta_id | TEXT | PK 1 | No | — | ventas_lote.id | — | Referencia a ventas_lote.id |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |
| importe_cent | INTEGER | — | Sí | — | — | centavos | Importe expresado con base entera de cien por boliviano |


### SQLite · cola_fotos

Revisión y estado de envío de fotografías.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| clave | TEXT | PK 1 | No | — | — | — | Clave local de asociación o búsqueda |
| revision | INTEGER | — | Sí | 0 | — | — | Versión de conciliación o de adjunto |
| pendiente | INTEGER | — | Sí | 1 | — | — | Pendiente |


### SQLite · comunidad_publicaciones

Historias y experiencias de la comunidad.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| titulo | TEXT | — | Sí | — | — | — | Titulo |
| municipio | TEXT | — | Sí | — | — | — | Municipio |
| comunidad | TEXT | — | Sí | — | — | — | Comunidad |
| categoria | TEXT | — | Sí | — | — | — | Categoria |
| tipo_explotacion | TEXT | — | Sí | — | — | — | Tipo explotacion |
| especie | TEXT | — | Sí | — | — | — | Especie |
| raza | TEXT | — | Sí | — | — | — | Raza |
| temporada | TEXT | — | Sí | — | — | — | Temporada |
| problema | TEXT | — | Sí | — | — | — | Problema |
| solucion_propuesta | TEXT | — | Sí | — | — | — | Solucion propuesta |
| resultado_observado | TEXT | — | Sí | — | — | — | Resultado observado |
| autor_alias | TEXT | — | Sí | — | — | — | Nombre elegido para mostrar al compartir |
| procedencia | TEXT | — | Sí | — | — | — | Procedencia |
| votos_utiles | INTEGER | — | Sí | 0 | — | — | Votos utiles |
| es_favorito | INTEGER | — | Sí | 0 | — | — | Es favorito |
| reportada_moderacion | INTEGER | — | Sí | 0 | — | — | Reportada moderacion |
| motivo_reporte | TEXT | — | Sí | '' | — | — | Motivo reporte |
| es_oculta_por_moderacion | INTEGER | — | Sí | 0 | — | — | Es oculta por moderacion |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| foto_referencia | TEXT | — | Sí | '' | — | — | Foto referencia |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · comunidad_respuestas

Respuestas asociadas a una publicación.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| publicacion_id | TEXT | — | Sí | — | comunidad_publicaciones.id | — | Referencia a comunidad_publicaciones.id |
| autor_alias | TEXT | — | Sí | — | — | — | Nombre elegido para mostrar al compartir |
| procedencia | TEXT | — | Sí | — | — | — | Procedencia |
| contenido | TEXT | — | Sí | — | — | — | Contenido |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · controles_calidad

Observaciones y resultados de control por entrega.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| entrega_leche_id | TEXT | — | Sí | — | entregas_leche.id | — | Referencia a entregas_leche.id |
| temperatura_celsius | REAL | — | Sí | — | — | °C | Temperatura celsius |
| prueba_alcohol_aprobada | INTEGER | — | Sí | — | — | — | Resultado informado de la prueba de estabilidad de la leche |
| densidad | REAL | — | Sí | — | — | g/mL | Densidad |
| motivo_rechazo | TEXT | — | No | — | — | — | Motivo rechazo |
| observaciones | TEXT | — | Sí | '' | — | — | Observaciones |
| fecha_evaluacion | INTEGER | — | Sí | — | — | Epoch s | Fecha evaluacion |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |


### SQLite · decisiones_entrega

Comparación y resolución de cambios concurrentes.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | INTEGER | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |
| local | TEXT | — | Sí | — | — | — | Local |
| remota | TEXT | — | Sí | — | — | — | Remota |
| uso_local | INTEGER | — | Sí | — | — | — | Elección de la versión local al resolver una diferencia |


### SQLite · destinos_leche

Destinos domésticos, descartes y ventas directas.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| ordeno_id | TEXT | — | Sí | — | registros_ordeno.id | — | Referencia a registros_ordeno.id |
| tipo | TEXT | — | Sí | — | — | — | Tipo |
| litros | REAL | — | Sí | — | — | L | Litros |
| detalle | TEXT | — | Sí | — | — | — | Detalle |
| importe_cent | INTEGER | — | Sí | — | — | centavos | Importe expresado con base entera de cien por boliviano |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |


### SQLite · detalles_recepcion_planta

Confirmación de recepción por el centro.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| entrega_leche_id | TEXT | — | Sí | — | entregas_leche.id | — | Referencia a entregas_leche.id |
| centro_acopio_id | TEXT | — | Sí | — | centros_acopio.id | — | Referencia a centros_acopio.id |
| fecha_recepcion | INTEGER | — | Sí | — | — | Epoch s | Fecha recepcion |
| litros_confirmados | REAL | — | Sí | — | — | L | Litros confirmados |
| temperatura_recepcion_c | REAL | — | Sí | — | — | °C | Temperatura recepcion c |
| numero_tanque_destino | TEXT | — | Sí | — | — | — | Numero tanque destino |
| estado_recepcion | TEXT | — | Sí | 'Recibido' | — | — | Estado recepcion |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |


### SQLite · documentos_cumplimiento

Declaraciones y vencimientos de documentos.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| tipo_documento | TEXT | — | Sí | — | — | — | Tipo documento |
| codigo_referencia | TEXT | — | Sí | — | — | — | Codigo referencia |
| autoridad | TEXT | — | Sí | — | — | — | Autoridad |
| estado_declarado | TEXT | — | Sí | — | — | — | Estado declarado |
| fecha_emision_utc | INTEGER | — | Sí | — | — | Epoch ms | Fecha emision utc |
| fecha_vencimiento_utc | INTEGER | — | No | — | — | Epoch ms | Fecha vencimiento utc |
| observaciones | TEXT | — | Sí | '' | — | — | Observaciones |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · elaboraciones_queseria

Lotes, costos, lotes remanentes y rendimiento.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| producto | TEXT | — | Sí | — | — | — | Producto |
| litros_leche_usados | REAL | — | Sí | — | — | L | Litros leche usados |
| cantidad_obtenida | REAL | — | Sí | — | — | unidad del lote | Cantidad obtenida |
| unidad | TEXT | — | Sí | — | — | — | Unidad |
| costo_leche_bs | REAL | — | Sí | — | — | Bs | Costo leche bs |
| costo_cuajo_cultivos_bs | REAL | — | Sí | — | — | Bs | Costo cuajo cultivos bs |
| costo_sal_ingredientes_bs | REAL | — | Sí | — | — | Bs | Costo sal ingredientes bs |
| costo_envases_bs | REAL | — | Sí | — | — | Bs | Costo envases bs |
| costo_mano_obra_bs | REAL | — | Sí | — | — | Bs | Costo mano obra bs |
| costo_energia_gas_bs | REAL | — | Sí | — | — | Bs | Costo energia gas bs |
| mermas_cantidad | REAL | — | Sí | 0 | — | unidad del lote | Mermas cantidad |
| inventario_disponible | REAL | — | Sí | — | — | unidad del lote | Inventario disponible |
| precio_venta_unitario_bs | REAL | — | Sí | — | — | Bs/unidad | Precio venta unitario bs |
| rendimiento_configurado | REAL | — | Sí | — | — | — | Rendimiento configurado |
| notas | TEXT | — | Sí | '' | — | — | Notas |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · entregas_declaradas

Reserva de leche declarada por el productor.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| comprador_nombre | TEXT | — | No | — | — | — | Comprador nombre |
| origen_ordeno_id | TEXT | — | No | — | — | — | Identificador de ordeño de procedencia si está vinculado |
| fecha_hora_utc | INTEGER | — | Sí | — | — | Epoch s | Fecha hora utc |
| litros | REAL | — | Sí | — | — | L | Litros |
| precio_pactado_bs | REAL | — | No | — | — | Bs/L | Precio acordado por litro de leche |
| estado | TEXT | — | Sí | 'DECLARADA' | — | — | Estado |
| observaciones | TEXT | — | Sí | '' | — | — | Observaciones |
| remote_id | TEXT | — | No | — | — | — | Identificador asignado por el servicio remoto |
| sync_status | INTEGER | — | Sí | 1 | — | — | Acción de sincronización pendiente o aplicada |
| updated_at_ms | INTEGER | — | Sí | 0 | — | Epoch ms | Updated at ms |
| is_deleted | INTEGER | — | Sí | 0 | — | — | Marcador de eliminación lógica |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |


### SQLite · entregas_leche

Recepción física y estado operativo de la leche.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| jornada_id | TEXT | — | Sí | — | jornadas.id | — | Referencia a jornadas.id |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| recolector_id | TEXT | — | Sí | — | recolectores.id | — | Referencia a recolectores.id |
| codigo_lote_trazabilidad | TEXT | — | Sí | — | — | — | Codigo lote trazabilidad |
| fecha_hora_entrega | INTEGER | — | Sí | — | — | Epoch s | Fecha hora entrega |
| cantidad_litros | REAL | — | Sí | — | — | L | Cantidad litros |
| tipo_envase | TEXT | — | Sí | — | — | — | Tipo envase |
| estado_operativo | TEXT | — | Sí | 'REGISTRADA' | — | — | Clasificación operativa de la leche recibida |
| observaciones | TEXT | — | Sí | '' | — | — | Observaciones |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |
| remote_id | TEXT | — | No | — | — | — | Identificador asignado por el servicio remoto |
| sync_status | INTEGER | — | Sí | 1 | — | — | Acción de sincronización pendiente o aplicada |
| updated_at_ms | INTEGER | — | Sí | 0 | — | Epoch ms | Updated at ms |
| is_deleted | INTEGER | — | Sí | 0 | — | — | Marcador de eliminación lógica |
| origen_ordeno_id | TEXT | — | No | — | — | — | Identificador de ordeño de procedencia si está vinculado |


### SQLite · equipo_campo

Directorio de proveedores y personal.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| finca | TEXT | — | Sí | — | productores.id | — | Identificador de finca en el dispositivo |
| tipo | TEXT | — | Sí | — | — | — | Tipo |
| nombre | TEXT | — | Sí | — | — | — | Nombre |
| detalle | TEXT | — | Sí | — | — | — | Detalle |
| telefono | TEXT | — | Sí | — | — | — | Telefono |
| activo | INTEGER | — | Sí | 1 | — | — | Activo |


### SQLite · eventos_sanitarios

Controles y recordatorios de seguimiento animal.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| animal_id | TEXT | — | Sí | — | animales_hato.id | — | Referencia a animales_hato.id |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| tipo | TEXT | — | Sí | — | — | — | Tipo |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| proximo_evento_utc | INTEGER | — | No | — | — | Epoch ms | Fecha futura del control programado |
| descripcion | TEXT | — | Sí | — | — | — | Descripcion |
| realizado | INTEGER | — | Sí | 1 | — | — | Realizado |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · evidencias_locales

Fotografías del registro local.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| clave | TEXT | PK 1 | No | — | — | — | Clave local de asociación o búsqueda |
| foto | BLOB | — | Sí | — | — | bytes | Datos binarios de la fotografía |


### SQLite · ficha_privada_animal

Sexo y precisión de fecha de nacimiento.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| animal | TEXT | PK 1 | No | — | animales_hato.id | — | Referencia a animales_hato.id |
| sexo | TEXT | — | Sí | — | — | — | Sexo |
| exacta | INTEGER | — | Sí | — | — | — | Fecha de nacimiento conocida con precisión |


### SQLite · finca_lote

Asignación de una elaboración a la finca.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| elaboracion_id | TEXT | PK 1 | No | — | elaboraciones_queseria.id | — | Referencia a elaboraciones_queseria.id |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |


### SQLite · gastos_ganaderos

Egresos registrados por fecha y categoría.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| categoria | TEXT | — | Sí | — | — | — | Categoria |
| descripcion | TEXT | — | Sí | — | — | — | Descripcion |
| monto_bs | REAL | — | Sí | — | — | Bs | Monto bs |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · hatos_fincas

Resumen ganadero asociado a un productor.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| productor_id | TEXT | PK 1 | No | — | productores.id | — | Referencia a productores.id |
| raza_predominante | TEXT | — | Sí | 'Holstein' | — | — | Raza predominante |
| total_cabezas | INTEGER | — | Sí | 18 | — | — | Total cabezas |
| vacas_ordeno | INTEGER | — | Sí | 12 | — | — | Vacas ordeno |
| promedio_litros_vaca | REAL | — | Sí | 11.5 | — | L | Promedio litros vaca |
| estado_sanitario | TEXT | — | Sí | 'Sano · Libre de Mastitis' | — | — | Estado sanitario |


### SQLite · historial_verificacion_calidad

Respuestas y valoración de la práctica.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| tarjeta_id | TEXT | — | Sí | — | tarjetas_verificacion_calidad.id | — | Referencia a tarjetas_verificacion_calidad.id |
| respuesta_usuario | TEXT | — | Sí | — | — | — | Respuesta usuario |
| autoevaluacion | TEXT | — | Sí | — | — | — | Autoevaluacion |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch s | Instante UTC del registro |


### SQLite · incidencias_climaticas

Eventos registrados con su procedencia.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| municipio | TEXT | — | Sí | — | — | — | Municipio |
| tipo | TEXT | — | Sí | — | — | — | Tipo |
| origen | TEXT | — | Sí | — | — | — | Procedencia de la información |
| descripcion | TEXT | — | Sí | — | — | — | Descripcion |
| perdida_estimada_bs | REAL | — | Sí | 0 | — | Bs | Perdida estimada bs |
| fecha_evento_utc | INTEGER | — | Sí | — | — | Epoch ms | Fecha evento utc |
| vigente | INTEGER | — | Sí | 1 | — | — | Indica si el evento sigue activo |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · jornadas

Turno de trabajo de una ruta y centro.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| ruta_acopio_id | TEXT | — | Sí | — | rutas_acopio.id | — | Referencia a rutas_acopio.id |
| centro_acopio_id | TEXT | — | Sí | — | centros_acopio.id | — | Referencia a centros_acopio.id |
| recolector_id | TEXT | — | Sí | — | recolectores.id | — | Referencia a recolectores.id |
| fecha_jornada | INTEGER | — | Sí | — | — | Epoch s | Fecha jornada |
| turno | TEXT | — | Sí | 'Madrugada' | — | — | Franja de trabajo o de ordeño |
| estado_jornada | TEXT | — | Sí | 'ABIERTA' | — | — | Estado jornada |
| observaciones | TEXT | — | Sí | '' | — | — | Observaciones |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |


### SQLite · liquidaciones_entregas

Obligación por leche aceptada, precio y descuentos.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| entrega_id | TEXT | — | Sí | — | — | — | Identificador de entrega |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| comprador_id | TEXT | — | Sí | — | catalogo_compradores_tarifas.id | — | Referencia a catalogo_compradores_tarifas.id |
| comprador_nombre | TEXT | — | Sí | — | — | — | Comprador nombre |
| fecha_entrega_utc | INTEGER | — | Sí | — | — | Epoch ms | Fecha entrega utc |
| litros | REAL | — | Sí | — | — | L | Litros |
| precio_pactado_bs | REAL | — | Sí | — | — | Bs/L | Precio acordado por litro de leche |
| descuentos_bs | REAL | — | Sí | 0 | — | Bs | Descuentos bs |
| total_esperado_bs | REAL | — | Sí | — | — | Bs | Total esperado bs |
| estado | TEXT | — | Sí | 'PENDIENTE_LIQUIDACION' | — | — | Estado |
| comprobante_local | TEXT | — | Sí | '' | — | — | Referencia del comprobante local |
| observaciones | TEXT | — | Sí | '' | — | — | Observaciones |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · lotes_masivos_staging

Preparación de planillas antes de conciliarlas.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| codigo_lote | TEXT | PK 1 | No | — | — | — | Codigo lote |
| codigo_productor | TEXT | — | Sí | — | — | — | Codigo productor |
| comunidad | TEXT | — | Sí | — | — | — | Comunidad |
| litros | REAL | — | Sí | — | — | L | Litros |
| temperatura_c | REAL | — | Sí | — | — | °C | Temperatura c |
| clasificacion_termica | TEXT | — | Sí | — | — | — | Clasificacion termica |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |


### SQLite · lugares_campo

Puntos guardados en el dispositivo.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| nombre | TEXT | — | Sí | — | — | — | Nombre |
| tipo | TEXT | — | Sí | — | — | — | Tipo |
| lat | REAL | — | Sí | — | — | grados | Latitud del punto |
| lon | REAL | — | Sí | — | — | grados | Longitud del punto |


### SQLite · mediciones_hato

Observaciones individuales de producción.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| animal_id | TEXT | — | Sí | — | animales_hato.id | — | Referencia a animales_hato.id |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |
| litros | REAL | — | Sí | — | — | L | Litros |


### SQLite · movimientos_pago

Abonos con referencia de comprobante.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| liquidacion_id | TEXT | — | Sí | — | liquidaciones_entregas.id | — | Referencia a liquidaciones_entregas.id |
| fecha_pago_utc | INTEGER | — | Sí | — | — | Epoch ms | Fecha pago utc |
| monto_bs | REAL | — | Sí | — | — | Bs | Monto bs |
| metodo_pago | TEXT | — | Sí | — | — | — | Metodo pago |
| referencia_comprobante | TEXT | — | Sí | — | — | — | Referencia del recibo contrastada por liquidación |
| registrado_por_perfil | TEXT | — | Sí | — | — | — | Registrado por perfil |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · notas_audio

Notas de audio vinculadas a un registro.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| clave | TEXT | PK 1 | No | — | — | — | Clave local de asociación o búsqueda |
| audio | BLOB | — | Sí | — | — | bytes | Audio |


### SQLite · notas_privadas_hato

Anotaciones e imágenes del animal.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| animal_id | TEXT | — | Sí | — | animales_hato.id | — | Referencia a animales_hato.id |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |
| texto | TEXT | — | Sí | — | — | — | Texto |
| imagen | BLOB | — | No | — | — | bytes | Imagen incorporada al registro |


### SQLite · noticias_agro_cache

Noticias almacenadas para lectura posterior.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| payload | TEXT | — | Sí | — | — | — | Contenido de caché serializado |
| actualizado_ms | INTEGER | — | Sí | — | — | Epoch ms | Actualizado ms |


### SQLite · perfiles_usuario

Perfil local y selección de productor.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| perfil_activo | TEXT | — | Sí | 'productor' | — | — | Perfil activo |
| modo_operacion | TEXT | — | Sí | 'demo' | — | — | Modo operacion |
| productor_activo_id | TEXT | — | No | — | — | — | Identificador de productor activo |
| actualizado_ms | INTEGER | — | Sí | — | — | Epoch ms | Actualizado ms |


### SQLite · preferencias_asistente

Consentimiento para la asistencia local.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| consentimiento_analitica | INTEGER | — | Sí | 0 | — | — | Consentimiento analitica |
| actualizado_ms | INTEGER | — | Sí | — | — | Epoch ms | Actualizado ms |


### SQLite · productores

Personas productoras registradas en una ruta.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| ruta_acopio_id | TEXT | — | Sí | — | rutas_acopio.id | — | Referencia a rutas_acopio.id |
| codigo_productor | TEXT | — | Sí | — | — | — | Codigo productor |
| nombre_completo | TEXT | — | Sí | — | — | — | Nombre completo |
| documento_identidad | TEXT | — | Sí | — | — | — | Documento identidad |
| telefono | TEXT | — | Sí | '' | — | — | Telefono |
| comunidad | TEXT | — | Sí | — | — | — | Comunidad |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |
| remote_id | TEXT | — | No | — | — | — | Identificador asignado por el servicio remoto |
| sync_status | INTEGER | — | Sí | 1 | — | — | Acción de sincronización pendiente o aplicada |
| updated_at_ms | INTEGER | — | Sí | 0 | — | Epoch ms | Updated at ms |
| is_deleted | INTEGER | — | Sí | 0 | — | — | Marcador de eliminación lógica |


### SQLite · recolectores

Personas y vehículos habilitados para las rutas.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| nombre_completo | TEXT | — | Sí | — | — | — | Nombre completo |
| documento_identidad | TEXT | — | Sí | — | — | — | Documento identidad |
| codigo_vehiculo_ruta | TEXT | — | Sí | — | — | — | Codigo vehiculo ruta |
| rol | TEXT | — | Sí | 'Recolector' | — | — | Rol |
| activo | INTEGER | — | Sí | 1 | — | — | Activo |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |


### SQLite · recursos_predio

Superficie, cultivos y recursos de la finca.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| municipio | TEXT | — | Sí | — | — | — | Municipio |
| comunidad | TEXT | — | Sí | — | — | — | Comunidad |
| area_productiva_ha | REAL | — | Sí | — | — | ha | Area productiva ha |
| fuente_agua | TEXT | — | Sí | — | — | — | Fuente agua |
| estado_agua | TEXT | — | Sí | — | — | — | Estado agua |
| dias_reserva_forraje | INTEGER | — | Sí | — | — | — | Dias reserva forraje |
| cultivos_forraje | TEXT | — | Sí | — | — | — | Cultivos forraje |
| reservas_alimento_kg | REAL | — | Sí | — | — | kg | Reservas alimento kg |
| costo_diesel_transporte_bs_mes | REAL | — | Sí | — | — | Bs | Costo diesel transporte bs mes |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| notas | TEXT | — | Sí | '' | — | — | Notas |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · red_avance

Última secuencia consultada de cada organización.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| org | TEXT | PK 1 | No | — | — | — | Identificador de organización |
| ultimo | INTEGER | — | Sí | — | — | — | Número de secuencia visto más recientemente |


### SQLite · red_campo

Datos de alcance, adjunto y ubicación aproximada.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | comunidad_publicaciones.id | — | Identificador del registro |
| tema | TEXT | — | Sí | — | — | — | Tema |
| departamento | TEXT | — | Sí | — | — | — | Departamento |
| org | TEXT | — | No | — | — | — | Identificador de organización |
| propio | INTEGER | — | Sí | — | — | — | Propio |
| formato | TEXT | — | No | — | — | — | Formato |
| archivo | BLOB | — | No | — | — | bytes | Archivo |
| lat | REAL | — | No | — | — | grados | Latitud del punto |
| lon | REAL | — | No | — | — | grados | Longitud del punto |
| util | INTEGER | — | Sí | 0 | — | — | Util |


### SQLite · red_cola

Eventos comunitarios por enviar.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| publicacion | TEXT | — | Sí | — | — | — | Publicacion |
| org | TEXT | — | Sí | — | — | — | Identificador de organización |
| datos | TEXT | — | Sí | — | — | — | Contenido serializado del registro |


### SQLite · red_denuncias

Incidencias de moderación.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| publicacion | TEXT | — | Sí | — | — | — | Publicacion |
| motivo | TEXT | — | Sí | — | — | — | Motivo |


### SQLite · red_enviados

Identificadores ya aplicados por este cliente.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |


### SQLite · registros_ordeno

Producción por fecha, finca y turno.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| fecha_utc | INTEGER | — | Sí | — | — | Epoch ms | Instante UTC del registro |
| turno | TEXT | — | Sí | — | — | — | Franja de trabajo o de ordeño |
| litros | REAL | — | Sí | — | — | L | Litros |
| vacas_en_ordeno | INTEGER | — | Sí | — | — | — | Vacas en ordeno |
| destino | TEXT | — | Sí | — | — | — | Destino |
| observaciones | TEXT | — | Sí | '' | — | — | Observaciones |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · reparto_recepcion

Vinculación de recepción y volumen rechazado.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| entrega_id | TEXT | PK 1 | No | — | entregas_leche.id | — | Referencia a entregas_leche.id |
| declaracion_id | TEXT | — | No | — | entregas_declaradas.id | — | Referencia a entregas_declaradas.id |
| rechazados | REAL | — | Sí | — | — | L | Volumen rechazado de una recepción vinculada |


### SQLite · revisiones_jornada

Versión aceptada de cada registro de jornada.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| clave | TEXT | PK 1 | No | — | — | — | Clave local de asociación o búsqueda |
| revision | INTEGER | — | Sí | — | — | — | Versión de conciliación o de adjunto |
| datos | TEXT | — | Sí | — | — | — | Contenido serializado del registro |


### SQLite · rutas_acopio

Recorrido asignado a un centro.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| centro_acopio_id | TEXT | — | Sí | — | centros_acopio.id | — | Referencia a centros_acopio.id |
| nombre_ruta | TEXT | — | Sí | — | — | — | Nombre ruta |
| zona_cobertura | TEXT | — | Sí | — | — | — | Zona cobertura |
| dia_recoleccion | TEXT | — | Sí | — | — | — | Dia recoleccion |
| activa | INTEGER | — | Sí | 1 | — | — | Activa |
| estado_sync | TEXT | — | Sí | 'PENDIENTE' | — | — | Estado local de intercambio de datos |
| fecha_creacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha creacion |
| fecha_actualizacion | INTEGER | — | Sí | CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER) | — | Epoch s | Fecha actualizacion |


### SQLite · tarjetas_verificacion_calidad

Preguntas, explicaciones y estado del repaso.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | — | — | Identificador del registro |
| categoria | TEXT | — | Sí | — | — | — | Categoria |
| pregunta | TEXT | — | Sí | — | — | — | Pregunta |
| pista | TEXT | — | Sí | — | — | — | Pista |
| respuesta_oficial | TEXT | — | Sí | — | — | — | Respuesta oficial |
| explicacion_campo | TEXT | — | Sí | — | — | — | Explicacion campo |
| fuente | TEXT | — | Sí | 'Ejemplo de demostración configurable (pendiente de validar con protocolo oficial del centro)' | — | — | Fuente |
| es_ejemplo_demostracion | INTEGER | — | Sí | 1 | — | — | Es ejemplo demostracion |
| nivel_dominio | INTEGER | — | Sí | 0 | — | — | Nivel dominio |
| veces_repasada | INTEGER | — | Sí | 0 | — | — | Veces repasada |
| veces_olvidada | INTEGER | — | Sí | 0 | — | — | Veces olvidada |
| ultimo_repaso_utc | INTEGER | — | No | — | — | Epoch s | Ultimo repaso utc |


### SQLite · trabajo_campo

Rutas por tramos y polígonos medidos.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| finca | TEXT | — | Sí | — | — | — | Identificador de finca en el dispositivo |
| tipo | TEXT | — | Sí | — | — | — | Tipo |
| nombre | TEXT | — | Sí | — | — | — | Nombre |
| fecha | INTEGER | — | Sí | — | — | Epoch ms | Fecha |
| segundos | INTEGER | — | Sí | — | — | — | Segundos |
| metros | REAL | — | Sí | — | — | m o m² | Longitud de la ruta o superficie de la parcela según tipo |
| puntos | TEXT | — | Sí | — | — | — | Lista serializada de posiciones, tramos e instantes |
| finalizado | INTEGER | — | Sí | — | — | — | Finalizado |


### SQLite · uso_ordeno

Vinculación de leche utilizada por lote.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| elaboracion_id | TEXT | PK 1 | No | — | elaboraciones_queseria.id | — | Referencia a elaboraciones_queseria.id |
| ordeno_id | TEXT | — | Sí | — | registros_ordeno.id | — | Referencia a registros_ordeno.id |


### SQLite · ventas_lote

Salida comercial de inventario.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| elaboracion_id | TEXT | — | Sí | — | elaboraciones_queseria.id | — | Referencia a elaboraciones_queseria.id |
| fecha_ms | INTEGER | — | Sí | — | — | Epoch ms | Fecha ms |
| cantidad | REAL | — | Sí | — | — | unidad del lote | Cantidad |
| precio_bs | REAL | — | Sí | — | — | Bs/unidad | Precio bs |


### SQLite · video_campo

Segmentos de video ordenados por parte.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | Sí | — | red_campo.id | — | Identificador del registro |
| parte | INTEGER | PK 2 | Sí | — | — | — | Posición del fragmento dentro del archivo |
| datos | BLOB | — | Sí | — | — | bytes | Contenido serializado del registro |


### SQLite · vinculo_jornada

Asociación local entre identidad remota y productor.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | INTEGER | PK 1 | No | — | — | — | Identificador del registro |
| identidad | TEXT | — | Sí | — | — | — | Vínculo de sesión y finca, sin guardar la clave |


### SQLite · visitas_ruta_acopiador

Llegadas registradas en paradas de recolección.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| id | TEXT | PK 1 | No | — | — | — | Identificador del registro |
| productor_id | TEXT | — | Sí | — | productores.id | — | Referencia a productores.id |
| fecha_llegada_utc | INTEGER | — | Sí | — | — | Epoch ms | Fecha llegada utc |
| notas | TEXT | — | Sí | '' | — | — | Notas |
| es_demo | INTEGER | — | Sí | 0 | — | — | Marca que excluye datos de demostración de resultados reales |


### SQLite · zonas_campo

Contornos por zona y fecha de descarga.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| zona | INTEGER | PK 1 | No | — | — | — | Zona |
| datos | TEXT | — | Sí | — | — | — | Contenido serializado del registro |
| fecha | INTEGER | — | Sí | — | — | Epoch ms | Fecha |


### PostgreSQL · jornadas_v62

Documento de jornada y revisiones por registro.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| org | text | PK | Sí | — | — | — | Organización verificada a partir de la cuenta |
| finca | text | PK | Sí | — | — | — | Referencia de finca vinculada |
| datos | jsonb | — | Sí | — | — | — | Mapa por tipo e identificador con revisión, datos y usuario |


### PostgreSQL · fotos_v62

Evidencia de jornada y control de versión.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| org | text | PK | Sí | — | — | — | Organización verificada a partir de la cuenta |
| finca | text | PK | Sí | — | — | — | Referencia de finca vinculada |
| clave | text | PK | Sí | — | — | — | Referencia del archivo vinculado |
| revision | integer | — | Sí | — | — | — | Número de revisión del adjunto |
| foto | bytea | — | Sí | — | — | — | Contenido de la foto compartida |


### PostgreSQL · red_campo_v7

Eventos comunitarios de la organización.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| numero | bigserial | — | Sí | secuencia | — | — | Posición de lectura por organización |
| org | text | PK | Sí | — | — | — | Organización verificada a partir de la cuenta |
| autor | text | — | Sí | — | — | — | Identidad emisora |
| id | uuid | PK | Sí | — | — | — | Identificador del evento |
| padre | uuid | — | Sí | — | — | — | Referencia de publicación, sin FK física |
| tipo | text | — | Sí | — | — | — | Clase de evento comunitario |
| valor | jsonb | — | Sí | — | — | — | Datos del evento |


### PostgreSQL · entregas_leche_sync

Proyección del protocolo histórico de sincronización.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Id | uuid | PK | Sí | — | — | — | Campo de EF Core · Id |
| CodigoLote | varchar(64) | — | Sí | — | — | — | Campo de EF Core · Codigo Lote |
| ProductorId | varchar(64) | — | Sí | — | — | — | Campo de EF Core · Productor Id |
| ProductorNombre | varchar(160) | — | Sí | — | — | — | Campo de EF Core · Productor Nombre |
| Comunidad | varchar(120) | — | Sí | — | — | — | Campo de EF Core · Comunidad |
| CantidadLitros | double precision | — | Sí | — | — | — | Campo de EF Core · Cantidad Litros |
| TemperaturaCelsius | double precision | — | Sí | — | — | — | Campo de EF Core · Temperatura Celsius |
| TipoEnvase | varchar(100) | — | Sí | — | — | — | Campo de EF Core · Tipo Envase |
| EstadoOperativo | varchar(40) | — | Sí | — | — | — | Campo de EF Core · Estado Operativo |
| UpdatedAtMs | bigint | — | Sí | — | — | — | Campo de EF Core · Updated At Ms |
| IsDeleted | boolean | — | Sí | — | — | — | Campo de EF Core · Is Deleted |


### PostgreSQL · productores_sync

Proyección del protocolo histórico de sincronización.

| Campo | Tipo | Clave | NN | Valor inicial | Referencia FK | Unidad | Significado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Id | uuid | PK | Sí | — | — | — | Campo de EF Core · Id |
| CodigoProductor | varchar(48) | — | Sí | — | — | — | Campo de EF Core · Codigo Productor |
| NombreCompleto | varchar(160) | — | Sí | — | — | — | Campo de EF Core · Nombre Completo |
| Comunidad | varchar(120) | — | Sí | — | — | — | Campo de EF Core · Comunidad |
| Telefono | varchar(40) | — | Sí | — | — | — | Campo de EF Core · Telefono |
| UpdatedAtMs | bigint | — | Sí | — | — | — | Campo de EF Core · Updated At Ms |
| IsDeleted | boolean | — | Sí | — | — | — | Campo de EF Core · Is Deleted |


## Índices secundarios

| Tabla | Índice | Columnas | Único | Parcial |
| --- | --- | --- | --- | --- |
| agenda_campo | sqlite_autoindex_agenda_campo_2 | productor_id, titulo, fecha_ms, tipo | Sí | No |
| comunidad_publicaciones | idx_comunidad_cat_mun | categoria, municipio | No | No |
| comunidad_respuestas | idx_comunidad_resp_pub | publicacion_id | No | No |
| controles_calidad | idx_controles_entrega | entrega_leche_id | No | No |
| destinos_leche | sqlite_autoindex_destinos_leche_2 | ordeno_id, tipo, detalle | Sí | No |
| documentos_cumplimiento | idx_docs_prod | productor_id | No | No |
| entregas_declaradas | idx_entregas_declaradas_ordeno | origen_ordeno_id | No | Sí |
| entregas_declaradas | idx_entregas_declaradas_prod_fecha | productor_id, fecha_hora_utc | No | No |
| entregas_leche | idx_entregas_updated_ms | updated_at_ms | No | No |
| entregas_leche | idx_entregas_jornada | jornada_id | No | No |
| entregas_leche | idx_entregas_estado_op | estado_operativo | No | No |
| entregas_leche | idx_entregas_sync | estado_sync | No | No |
| entregas_leche | idx_entregas_lote | codigo_lote_trazabilidad | No | No |
| entregas_leche | sqlite_autoindex_entregas_leche_1 | codigo_lote_trazabilidad | Sí | No |
| equipo_campo | sqlite_autoindex_equipo_campo_2 | finca, tipo, nombre | Sí | No |
| gastos_ganaderos | idx_gastos_prod_fecha | productor_id, fecha_utc | No | No |
| liquidaciones_entregas | idx_liq_entrega | entrega_id | No | No |
| liquidaciones_entregas | idx_liq_prod_estado | productor_id, estado | No | No |
| mediciones_hato | sqlite_autoindex_mediciones_hato_2 | animal_id, fecha_ms | Sí | No |
| movimientos_pago | idx_pagos_liq | liquidacion_id | No | No |
| productores | idx_productores_codigo | codigo_productor | No | No |
| productores | sqlite_autoindex_productores_1 | codigo_productor | Sí | No |
| recolectores | sqlite_autoindex_recolectores_1 | documento_identidad | Sí | No |
| recursos_predio | idx_recursos_prod | productor_id, fecha_utc | No | No |
| registros_ordeno | idx_ordeno_prod_fecha | productor_id, fecha_utc | No | No |
| reparto_recepcion | sqlite_autoindex_reparto_recepcion_2 | declaracion_id | Sí | No |
| uso_ordeno | idx_uso_leche | ordeno_id | No | No |
| red_campo_v7 | red_lectura | org, numero | No | No |
| red_campo_v7 | red_util | org, padre, autor | Sí | tipo = 'util' |
| entregas_leche_sync | HasIndex | UpdatedAtMs | No | No |
| entregas_leche_sync | HasIndex | CodigoLote | No | No |
| productores_sync | HasIndex | UpdatedAtMs | No | No |
| productores_sync | HasIndex | CodigoProductor | No | No |
