# Guía de defensa · LactoRuta Tarija V9

# Plan de demostración de doce minutos

Preparación. Ensayar con una finca de laboratorio y un Android físico autorizado. La guía pide instalar la compilación Release firmada y proyectarla mediante scrcpy o Device Mirroring. Usa un video previamente grabado solo como respaldo ante una falla de proyección. Hasta contar con las evidencias, presenta cualquier ensayo en Linux como laboratorio.

## 0 a 2 min · Problema y alcance

La primera persona plantea el caso de Tarija. Se producen 30 L y se entregan 25 L. ¿Cuántos se cobran si 2 L no se aceptan? Explica cómo un recibo verificable puede ayudar a identificar discrepancias y enlaza el proyecto con organización del trabajo e infraestructura digital, ODS 8 y 9.

## 2 a 5 min · Registro y corrección

La segunda persona activa el modo avión y comprueba que Wi-Fi esté apagado. Registra 18 L en la mañana y 10 L en la tarde. Abre el historial y corrige la segunda fila a 12 L antes de asignar leche. Anula un registro auxiliar con motivo y muestra que quedan 30 L útiles. Distingue anular de borrar el historial.

## 5 a 8 min · Continuidad y aprendizaje

La tercera persona declara 25 L, conserva 5 L para transformación y registra un lote de prueba si el perfil está habilitado. Cierra la app por completo, vuelve a abrirla y revisa el lote y la declaración. Resuelve una tarjeta de repaso. Muestra cómo se corrige una cantidad excesiva o la respuesta del clima ante la falta de red. En una jornada de prueba ya conciliada, señala el rechazo de 2 L y el saldo de Bs 65.

## 8 a 10 min · Arquitectura y distribución

La cuarta persona sigue el evento desde la vista hasta el repositorio. La quinta explica las diferencias entre Future, Stream e Isolate, la autorización del servidor y los pasos de firma. Expón los resultados medidos de esta compilación. Separa el estado del prototipo de las pruebas de campo.

## 10 a 12 min · Preguntas

Distribuir las respuestas entre integrantes. Abrir el archivo citado cuando se solicite evidencia. Si falta una prueba, explicar el ensayo propuesto y cómo decidir si pasa. Los nombres de archivo del banco se encuentran bajo mobile_app, excepto Program.cs y JornadaApi.cs, que pertenecen a backend_net/LactoRuta.SyncApi. Las pruebas referenciadas son puntos de verificación y no certifican por sí solas las condiciones de uso físico.

# Producto y valor

## 1. ¿Por qué desarrollar la aplicación?

Una finca necesita conciliar lo producido, lo que declara y los litros realmente reconocidos para cobro. El caso de 30 L permite comprobar cada paso sin estimar la producción de la región. Evidencia en ciclo_lechero_test.dart · registrarOrdeno.

## 2. ¿Qué problema concreto resuelve en Tarija?

Permite registrar durante la jornada aun si la conexión se interrumpe y mantener la entrega pendiente hasta que el centro la reconozca. Evidencia en declaracion_entrega_test.dart · registrarDeclaracionEntrega.

## 3. ¿Cómo validaron la necesidad?

Se contrastaron documentos estadísticos y la estructura de acopio de San Lorenzo con escenarios de laboratorio. Faltan entrevistas y observación en fincas. Evidencia en INVESTIGACION_TARIJA.md · jornada_test.dart.

## 4. ¿Quiénes intervienen?

El productor declara, el recolector documenta el traslado y el centro recibe. La quesería consume litros disponibles. El permiso remoto se asigna por cuenta. Evidencia en JornadaApi.cs · jornada_api_test.dart.

## 5. ¿Cómo se relaciona con el ODS 8?

La consulta de deudas y pagos permite organizar el trabajo y revisar ingresos. Para medir el impacto habría que comparar discrepancias antes y después de un piloto. Evidencia en BalanceCampo · cuaderno_test.dart.

## 6. ¿Cómo se relaciona con el ODS 9?

Aprovecha infraestructura local y reconecta servicios de forma diferida. Se podría medir la fracción de jornadas recuperadas después de cortes reales. Evidencia en JornadaSync.actualizar · recuperacion_v62_test.dart.

## 7. ¿Por qué Flutter?

El equipo puede reutilizar vistas y reglas en Android y Linux. Las diferencias de hardware se atienden mediante servicios y canales de plataforma. Evidencia en main.dart · app_ui_test.dart.

## 8. ¿Por qué Dart?

Los tipos y las operaciones asíncronas permiten expresar modelos, resultados y errores sin mezclar cada lectura con el dibujo del formulario. Evidencia en ganaderia_models.dart · perfiles_v3_test.dart.

## 9. ¿Qué significa una interfaz declarativa?

La pantalla representa el estado vigente. Un cambio de estado permite reconstruir la parte observada y evita coordinar etiquetas por separado. Evidencia en MainShellScreen · regression_lifecycle_test.dart.

## 10. ¿Por qué usar BLoC?

Se pueden enviar eventos de acopio y comprobar la secuencia de resultados. Una vista nueva reutiliza el tratamiento de la operación. Evidencia en AcopioBloc · acopio_bloc_test.dart.

# Diseño y almacenamiento

## 11. ¿Qué aporta Clean Architecture?

Separa decisiones de negocio, acceso a datos y presentación. La validación puede probarse sin abrir una pantalla ni invocar sensores. Evidencia en gestion_ganadera_usecases.dart · agro_features_test.dart.

## 12. ¿Se cumple la separación de capas en todo el código?

Hay contratos de dominio y repositorios, pero algunas vistas coordinan directamente servicios. Esas dependencias son candidatas a extraerse según crezca la aplicación. Evidencia en main_shell_screen.dart · jornada_sync.dart.

## 13. ¿Qué aporta un modelo de dominio?

Expresa campos, unidades y relaciones relevantes para la operación. No necesita conocer el botón que lo muestra. Evidencia en AnimalHatoModel · gestion_v8_test.dart.

## 14. ¿Cuál es la fuente de verdad?

Durante la jornada la vista parte del registro local confirmado. La aceptación compartida y su revisión dependen de la respuesta autorizada del centro. Evidencia en JornadaSync._rows · v83_cierre_test.dart.

## 15. ¿Por qué SQLite y PostgreSQL?

SQLite permite escribir en cada dispositivo sin red. PostgreSQL concentra los cambios de distintas cuentas a través de la API. Evidencia en AppDatabase · JornadaApi.cs · jornada_api_test.dart.

## 16. ¿Qué diferencia hay entre Drift y SQLite?

Drift organiza el acceso y las consultas reactivas en Dart. SQLite ejecuta las sentencias y conserva los datos en el archivo. Evidencia en app_database.dart · app_database_migration_test.dart.

## 17. ¿Qué protege una transacción?

Si falla una comprobación de la recepción, la operación debe revertirse sin dejar un vínculo parcial con la declaración. Evidencia en AcopioRepositoryImpl.crearEntrega · ciclo_lechero_test.dart.

## 18. ¿Cómo se realizan las migraciones?

Se comprueba la versión, se aplican cambios compatibles y se reabre una copia. Se verifica integridad y conservación de datos antes de usarla con datos reales. Evidencia en AppDatabase · migracion_copia_test.dart.

## 19. ¿Qué pasa si se pierde el teléfono?

Solo es recuperable lo que figure en un respaldo válido o en el servicio autorizado. Pueden perderse notas privadas, borradores y operaciones pendientes. Evidencia en jornada_sync.dart · borradores.dart.

## 20. ¿Dónde se guardan los borradores?

En SQLite con una clave que identifica el formulario y su ámbito. Una recepción manual debe separar los datos por jornada y productor. Evidencia en Borradores.leer · recepcion_v8_test.dart.

# Red y permisos

## 21. ¿Qué ocurre si se pierde internet?

Se conserva lo escrito localmente. El envío pendiente se intenta de nuevo cuando el cliente puede conectarse. Evidencia en JornadaSync.actualizar · recuperacion_v62_test.dart.

## 22. ¿Qué pasa si dos equipos editan la misma declaración?

Una revisión incompatible se presenta como diferencia. Se comparan valores y se conserva la decisión de conciliación. Evidencia en JornadaSync._comparar y resolver · jornada_api_test.dart.

## 23. ¿El último cambio siempre gana?

Hay un motor anterior de conciliación por marca temporal. Para discrepancias de declaración se maneja un conflicto de revisión y una elección explícita. Evidencia en sync_engine_lww_test.dart · jornada_sync.dart.

## 24. ¿Qué significa un error 403?

La solicitud carece de autorización para ese ámbito u operación. Hay que revisar la cuenta y la organización antes de continuar. Evidencia en JornadaApi.cs · jornada_api_test.dart.

## 25. ¿Qué ocurre si se pierde la respuesta del servidor?

El cliente reintenta con la misma identidad de operación. El ensayo verifica que el cambio remoto no se duplique. Evidencia en v83_cierre_test.dart · JornadaSync.actualizar.

## 26. ¿Qué puede consultar cada usuario?

Depende de finca activa, organización y rol remoto. Cambiar las preferencias visuales no otorga acceso a producción ajena. Evidencia en MainShellScreen._productorRestringidoPara · v83_cierre_test.dart.

## 27. ¿Puede enviarse información con la app cerrada?

Los reintentos de la sesión aprovechan la apertura, la reanudación y la reconexión. El equipo debe comprobar por separado el trabajo diferido en cada Android. Evidencia en jornada_sync.dart · regression_lifecycle_test.dart.

## 28. ¿Cómo se protege la API anterior?

El registro de los controladores antiguos se restringe al entorno de desarrollo con LegacyLab habilitado. Debe revisarse la configuración de cada despliegue. Evidencia en Program.cs · MapJornada.

## 29. ¿Cómo se evita insistir ante cortes?

Se calcula una espera progresiva con límite. Un reintento de red tiene un tratamiento diferente de la denegación de permisos. Evidencia en calcularEsperaReintento · v82_estabilizacion_test.dart.

## 30. ¿Qué diferencia hay entre Future e Isolate?

Future representa un resultado posterior. Un isolate permite ejecutar trabajo de CPU fuera del contexto que atiende la interfaz. Evidencia en ImportarPlanillaRutaUseCase · importar_planilla_ruta_usecase.dart.

# Cálculos y conciliación

## 31. ¿Dónde se usan streams?

El estado de sincronización se puede observar a medida que cambia, sin consultar desde la vista en cada instante. Evidencia en SincronizacionStreamService · sincronizacion_stream_test.dart.

## 32. ¿Cómo se mide la fluidez?

En un teléfono de prueba se captura el perfil de una importación reproducible en DevTools. Hay que registrar tamaño del lote, duración y fotogramas lentos. Evidencia en importacion_planilla_test.dart · ImportarPlanillaRutaUseCase.

## 33. ¿Qué distingue una declaración de una recepción?

La primera registra lo que anuncia el productor. La segunda registra lo recibido con control de calidad y puede reconocer menos litros. Evidencia en jornada_test.dart · crearEntrega.

## 34. ¿Por qué quedan 5 L para transformar?

De los 30 L del ordeño, 25 L ya se reservaron para entrega. Los rechazados no vuelven automáticamente a la disponibilidad del ordeño. Evidencia en ciclo_lechero_test.dart · registrarDeclaracionEntrega.

## 35. ¿Cuántos litros se liquidan?

Si se reciben 25 L y se rechazan 2 L, se reconocen 23 L. Debe conservarse la causa del rechazo. Evidencia en crearLiquidacionEntrega · ciclo_lechero_test.dart.

## 36. ¿Cómo se calcula el saldo?

En el ejercicio, 23 L por Bs 5 generan Bs 115. Al registrar un abono de Bs 50, siguen pendientes Bs 65. Evidencia en registrarMovimientoPago · ciclo_lechero_test.dart.

## 37. ¿Cómo evitan duplicar pagos?

Se comprueba la referencia dentro de la liquidación y se contrasta el importe con el saldo. Una referencia distinta para el mismo hecho aún exige revisión humana. Evidencia en registrarMovimientoPago · v82_estabilizacion_test.dart.

## 38. ¿Cómo distinguen facturación y caja?

El derecho de cobro nace de la liquidación. La entrada de caja depende de los abonos efectivos. Sumar ambos conceptos duplicaría el ingreso. Evidencia en BalanceCampo · cuaderno_screen.dart.

## 39. ¿Cómo calcularon la rentabilidad?

Se compara el precio ponderado con los costos registrados por litro del período. Costos faltantes o inventarios no valorados impiden interpretar esa diferencia como utilidad final. Evidencia en BalanceCampo · agro_features_test.dart.

## 40. ¿Qué pasa cuando no hay producción?

La razón gasto sobre litros queda indefinida. Se debe indicar falta de base para calcularla y mostrar por separado los importes registrados. Evidencia en cuaderno_screen.dart · BalanceCampo.

# Seguimiento y asistencia

## 41. ¿Por qué ponderar el precio?

Dos compradores pueden recibir volúmenes distintos. La suma de los importes liquidados dividida entre los litros reconocidos evita dar igual peso a lotes desiguales. Evidencia en LiquidacionEntregaModel · BalanceCampo.

## 42. ¿Qué controla la quesería?

El lote liga litros de origen, producto obtenido, costos y salidas. La unidad elegida determina cómo interpretar su rendimiento. Evidencia en CalculadorQueseriaCostosUseCase · queseria_costos_test.dart.

## 43. ¿Las mediciones individuales aumentan el total diario?

Son evidencia de seguimiento del animal. Sumarlas sobre el mismo ordeño de finca duplicaría producción. Evidencia en CuadernoRepository · cuaderno_test.dart.

## 44. ¿Cómo diferencian corregir y anular?

Corregir cambia el valor y registra la explicación. Anular invalida la fila para el cálculo y conserva el antecedente. Evidencia en actividad09_test.dart · jornada09_test.dart.

## 45. ¿Para qué sirve Active Recall?

La persona intenta recordar una respuesta, revisa la solución y califica el intento. El progreso queda disponible tras reabrir la aplicación. Evidencia en ActiveRecallBloc · actividad09_test.dart.

## 46. ¿Qué parte corresponde a inteligencia artificial?

La interpretación por intenciones (30 intenciones offline en RC2, con tolerancia ortográfica básica y contexto conversacional), la recuperación de contenido local y el aviso de recomendaciones (`AsistenteRuralUseCase`) sirven para orientar y responder con datos acotados. No emplea un LLM en la nube ni de pago; la aritmética monetaria permanece en reglas exactas en centavos enteros. Evidencia en `lacto_ia.dart` · `rc2_demo_day_test.dart`.

## 47. ¿Cómo funciona el asistente sin internet?

Consulta datos del ámbito local de la finca y 18 fichas de conocimiento incluidas en la instalación. Las respuestas que requieren una actualización externa (como el clima) muestran la fuente y la antigüedad de la última lectura local. Evidencia en `bitacora_v9.dart` · `biblioteca.json` · `05_lacto_ia_respuesta_fisico.png`.

## 48. ¿Cómo evitan que invente información?

Se delimitan las consultas posibles y se separan resultados numéricos de material documental. Si faltan datos (por ejemplo costos o registros previos), `LactoIA` lo declara explícitamente (`"Todavía no tienes registros suficientes para calcularlo."`). Evidencia en `LactoIA` · `rc2_demo_day_test.dart`.

## 49. ¿Una frase de voz genera un gasto directamente?

El valor reconocido es una propuesta. El usuario debe comprobar el concepto y el importe y completar el formulario autorizado. Evidencia en `lacto_ia_screen.dart` · `abrirFormularioGasto`.

## 50. ¿Qué ocurre si falla el reconocimiento de voz o falta TTS?

Se mantiene disponible la entrada por teclado. En el **Samsung `SM-M105M` (Android 10)** probado, `GoogleRecognitionService` está presente (sin garantía offline en API 29) y **no hay servicio TTS instalado** (`tts_default_synth = null`). El modo texto funciona al 100 % sin internet ni fallos. Evidencia en `LactoIAScreen` · `docs/RC2_CHECKPOINT.md`.

# Dispositivos y límites

## 51. ¿Qué garantiza el OCR de un recibo?

Solo propone importes y referencias. Antes del registro se cotejan los datos con el documento original. Evidencia en CapturaCampo.sugerir · campo_v62_test.dart.

## 52. ¿Es obligatorio permitir GPS?

La captura por GPS es voluntaria. El usuario puede seleccionar puntos manualmente en el mapa. Evidencia en trabajo_campo_test.dart · MapaCampo.

## 53. ¿Qué limitaciones tiene el área medida?

La posición de los vértices y el método de proyección condicionan el área. Sirve para planificación aproximada y carece de valor catastral. Evidencia en superficieCampo · trabajo_campo_test.dart.

## 54. ¿Cómo se evita sumar el salto de una pausa?

Se separan los tramos y se calculan distancias entre puntos consecutivos del mismo tramo. Evidencia en TrabajoRepository.guardar · trabajo_campo_test.dart.

## 55. ¿Qué ocurre con una descarga de mapa dañada?

El paquete se valida antes del reemplazo. La prueba comprueba que el mapa anterior se sigue leyendo. Evidencia en Cartografia.descargar · cartografia_test.dart.

## 56. ¿Se puede conocer el suelo con una fotografía?

La imagen documenta el lugar. La composición química exige una fuente de medición identificada. Las observaciones deben distinguirse de estudios y estimaciones. Evidencia en Territorio · territorio.dart.

## 57. ¿Cómo se presenta el clima guardado?

Se distingue la lectura almacenada de una actualización, se conserva su fecha y se informa la falta de datos al consultar un sitio nuevo sin red. Evidencia en ClimaService.pronostico · campo09_test.dart.

## 58. ¿Qué privacidad hay en Comunidad?

Solo se comparte según la elección y la cuenta disponibles. Se reducen metadatos y la precisión de la posición. Los elementos visibles de una foto aún pueden identificar un lugar. Evidencia en RedCampo.crear · jornada_api_test.dart.

## 59. ¿Por qué validar una compilación Release?

La firma, la reducción de código y los recursos pueden modificar el resultado respecto de Debug. Se debe verificar el paquete final y su comportamiento físico. Evidencia en build.gradle.kts · distribucion09.py.

## 60. ¿Cuáles son las limitaciones reales del sistema?

Siguen siendo necesarias la distribución controlada, las mediciones en teléfonos, la validación de uso rural y el ensayo de restauración con datos representativos. Evidencia en V9_CHECKPOINT.md · GUIA_EVIDENCIAS_V8.md.

# Preguntas adicionales de cierre V1.0

## 61. ¿Qué es Active Recall y dónde está implementado realmente?

Es una técnica de recuerdo activo donde el operario ve una situación de calidad con la respuesta oculta, escribe su respuesta, contrasta con el criterio oficial y se autoevalúa (`Olvidado`, `Bien`, `Fácil`). No se confunde con `LactoIA` ni con notificaciones. Se accede en *Mi campo → Capacitación → Practicar sin internet*. Evidencia en `active_recall_bloc.dart` · `capacitacion_screen.dart` · `active_recall_bloc_test.dart`.

## 62. ¿En qué se parece y en qué difiere el flujo BLoC/UDF de MVI?

Comparte el ciclo unidireccional (la vista emite un evento o intención, el bloque procesa la regla de negocio y emite un estado inmutable que redibuja la pantalla). No se afirma que sea idéntico a un framework MVI puro porque algunas vistas también coordinan `FutureBuilder` o servicios auxiliares como `JornadaSync`. Evidencia en `acopio_bloc.dart` · `main_shell_screen.dart`.

## 63. ¿Cómo se garantiza sincronización si Android cierra la aplicación?

En la versión actual `JornadaSync` opera con `Timer` mientras la app está abierta y reintenta al volver de suspensión (`resumed`) o recuperar red. No promete ejecución inmediata con la app cerrada bajo Doze; integrar `WorkManager` queda documentado como evolución futura. Evidencia en `jornada_sync.dart` · `PRUEBAS_OFFLINE.md`.

## 64. ¿Cómo respaldan y restauran PostgreSQL y SQLite?

PostgreSQL se respalda con `pg_dump -Fc` y se verifica restaurando con `pg_restore` en una base limpia de prueba. SQLite nunca se migra sobre el archivo original: se trabaja sobre copias temporales (`LAB_RESPALDO=... flutter test tool/migracion_copia_test.dart`). Sin cuenta central no existe respaldo automático remoto de SQLite. Evidencia en `DESPLIEGUE_PRODUCCION.md`.

## 65. ¿Cómo protegen el tráfico de red en Release?

`network_security_config.xml` define `cleartextTrafficPermitted="false"` por defecto, exigiendo HTTPS en Release. HTTP solo se admite explícitamente para `127.0.0.1`, `localhost` y `10.0.2.2` en laboratorio local. Evidencia en `network_security_config.xml` · `AndroidManifest.xml`.

## 66. ¿Qué ocurre con `mapping.txt` y R8 al publicar?

`build.gradle.kts` habilita `isMinifyEnabled = true` e `isShrinkResources = true` en Release. R8 genera `mapping.txt` para depurar trazas ofuscadas; ese archivo y el keystore privado **nunca** se suben a GitHub ni al paquete público. Evidencia en `build.gradle.kts` · `distribucion09.py`.

## 67. ¿Cómo sería sostenible económicamente LactoRuta sin cobrar al pequeño productor?

Como hipótesis de modelo de negocio, la aplicación base *offline-first* sería gratuita para pequeños productores, mientras organizaciones o centros de acopio podrían financiar hosting HTTPS, soporte y panel administrativo. Aún no existen contratos ni ingresos reales. Evidencia en `MODELO_NEGOCIO.md`.

## 68. ¿Por qué etiquetar la entrega como `v1.0.0-rc.1` y no como Release definitiva?

Porque falta la firma Release privada del equipo (keystore ≥ 25 años), las pruebas físicas en dos teléfonos Android en modo avión y el despliegue HTTPS público. Usar `rc.1` evita engañar sobre la madurez real. Evidencia en `CHANGELOG.md` · `V1_0_CHECKPOINT.md`.

## 69. ¿Qué falta medir en Flutter DevTools (`Profile`)?

En dispositivo Android físico compatible: tiempo de arranque, frames (`build`/`raster`), uso de memoria durante importación CSV con `Isolate.run()`, tiempo real de guardado en SQLite y comportamiento de formularios con teclado real. No se declaran 60 FPS constantes sin esa medición. Evidencia en `V1_0_RESULTADOS.md`.

## 70. ¿Cómo participó el equipo real y cómo se audita cada aporte?

El equipo `PPG — Power One` está compuesto por 5 integrantes reales (Carlos Aramayo `@Dracko23`, Vladimir Sanchez `@vladimir865`, Estip López `@JosueLopez21`, Daniel Cazon `@danicazon12` y Bismark Delgado `delgadooropezabismark-bot`), cada uno con ramas personales e historial propio en GitHub (`git log`). Se deja constancia transparente de que la consigna estándar indica 3–4 integrantes para confirmación del docente. Evidencia en `README.md` · `git branch -a`.
