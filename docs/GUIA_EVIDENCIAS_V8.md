# LactoRuta Tarija · guía de evidencias V8

Usa fincas ficticias y teléfonos de prueba sin datos de producción. Conserva intactos los datos de trabajo. Las imágenes de la galería de laboratorio ilustran la interfaz y deben identificarse como pruebas de Flutter. Las pruebas físicas de la Actividad 09 se documentan con el APK Release firmado por el equipo.

## Preparación de la entrega

1. **Identidad y versión.** Captura la configuración del paquete y la versión del proyecto. Comprueba los mismos valores en el APK mediante las herramientas Android. El identificador previsto es `bo.upds.agroacopio.agroacopio_tarija` con versión `1.0.0+1`.
2. **Firma protegida.** Documenta únicamente la vigencia y el tipo de certificado público de la llave legítima. Usa una captura recortada de las exclusiones de credenciales y de la configuración de firma. Oculta nombres personales, rutas privadas, alias, correos y contraseñas. Conserva fuera del informe la llave, su configuración privada y las credenciales.
3. **Compilación.** Guarda la salida exitosa de Release, la configuración de R8 y reducción de recursos y la verificación del certificado. Anota bytes de Release y Debug del mismo corte. El ahorro porcentual equivale a 100 × (Debug − Release) / Debug. Registra el resultado real incluso si fuera negativo.
4. **Dos equipos.** En cada teléfono identifica modelo, versión Android y versión de la app. Comprueba el mismo APK sin depurador. Activa modo avión y apaga Wi-Fi. Mantén visible el indicador en las capturas. Si hubiese una instalación de trabajo, conserva sus datos y utiliza otro equipo de prueba.

## Prueba por teléfono

| Evidencia | Pantalla que debes capturar | Qué comprobar |
|---|---|---|
| A y B · instalación | Información de la app y pantalla de Inicio | Versión e identidad, sin números de serie ni identificadores privados. |
| A y B · alta | Inicio → Anotar ordeño | Registra 30 L en A y 25 L en B. Verifica una fila por operación. |
| A y B · corrección | Historial de ordeños → Editar litros | Antes de usar la leche, corrige un valor y comprueba el nuevo total. Registra una segunda fila de prueba y anúlala con motivo. |
| A y B · repaso | Mi campo → Capacitación → Practicar sin internet | Captura una pregunta, la solución y la calificación. |
| A y B · reinicio | Inicio, historial y repaso al volver a abrir | Cierra por completo y vuelve a abrir todavía en modo avión. Comprueba volumen y avance sin duplicados. |
| A y B · error de conexión | Tiempo y pronóstico | Prueba una zona nueva sin red y una guardada. Registra el aviso, la antigüedad y el comportamiento al reconectar. |
| A y B · rendimiento | Inicio, cámara y Trabajo de campo | Anota tiempo de apertura y memoria observada, con modelo y método. Comprueba pausa, regreso y permisos denegados. |

## Verificaciones funcionales adicionales

- En una finca de prueba distinta, registra **30 L** y declara **25 L**. Vincula la recepción, registra **2 L** rechazados y comprueba **23 L** aceptados. Con precio ficticio de **Bs 5/L**, verifica **Bs 115**, abono de **Bs 50** y saldo de **Bs 65**. Asigna solo **5 L** a quesería y revisa el lote y el estado de cuenta.
- Abre **Registrar → Ordeño**, escribe con coma y cierra la hoja sin guardar. Comprueba el borrador de la misma finca y que desaparece después de guardar. En recepción cambia de productor antes de guardar y revisa que vuelva el volumen correspondiente. Repite sin aceptar cámara, ubicación o micrófono.
- En **Mapa de campo** dibuja una parcela de prueba sin GPS. En **Trabajo de campo** inicia, pausa, reanuda y finaliza una caminata. Revisa la exportación en privado. Evita mostrar coordenadas reales al compartir evidencias.
- En **Mapa detallado**, selecciona la región en la pantalla anterior. Usa un enlace HTTPS de distribución autorizado sin credenciales y la huella de la organización. Confirma avance, pausa y continuación. En modo avión, cambia el nivel y mueve el mapa dentro de la cobertura. Una actualización con huella errónea debe conservar la instalación anterior.
- Guarda una historia privada, un comentario y un favorito. Prueba el filtro de zona y el ahorro de datos. En un entorno de prueba con dos usuarios autorizados, verifica pendientes y actualización manual desde Comunidad.

## Cierre

Cada pie de imagen debe indicar equipo, fecha, acción y resultado observado. Marca los fallos y pruebas pendientes. Exporta el Word a PDF al completar las evidencias. Antes de subir, verifica que el APK firmado y el PDF correspondan al mismo corte. El archivo Debug es de laboratorio. La publicación en Moodle queda a cargo del equipo.