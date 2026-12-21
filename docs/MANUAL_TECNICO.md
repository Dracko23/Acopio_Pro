# Manual técnico · LactoRuta Tarija V9

# 1. Preparar un laboratorio seguro

El cliente se encuentra en mobile_app. El proyecto de servidor está en backend_net/LactoRuta.SyncApi. Se requiere el SDK Flutter compatible con pubspec.yaml, Dart incluido, las dependencias de compilación del destino elegido y Android SDK para empaquetar. Registra las versiones usadas con flutter --version, flutter doctor -v y dotnet --info antes de comparar resultados.

## Protección

Trabaja en una carpeta de pruebas privada. Para una base abierta utiliza la API de respaldo de SQLite en modo de solo lectura sobre el origen. Copia también los adjuntos externos que correspondan. Verifica la integridad de la copia y prueba su restauración antes de efectuar cualquier actualización de datos de trabajo. Evita exponer la base, tokens y archivos de firma.

## Puesta en marcha aislada

En mobile_app resuelve las dependencias con flutter pub get. Ejecuta flutter run -d linux -t tool/laboratorio.dart para abrir la finca ficticia. Este punto de entrada prepara SQLite en memoria y preferencias de prueba. Para estudiar reinicios usa las pruebas con archivo temporal. La ejecución ordinaria de main.dart accede al almacenamiento de la aplicación.

# 2. Seguir una operación de extremo a extremo

## Presentación y dominio

La vista emite un evento de registro. GestionGanaderaBloc recibe los datos de producción. GestionGanaderaRepositoryImpl verifica la escritura y el volumen de origen. AcopioBloc coordina la recepción y sus cambios de estado. El control de duplicados y los límites contables deben mantenerse en la capa que guarda, incluso si se desactiva temporalmente el botón de la interfaz.

## Persistencia y migraciones

AppDatabase define el esquema principal y las tablas auxiliares. Verifica user_version y PRAGMA integrity_check antes y después de la prueba. Reabre los datos y compara claves, cantidades y relaciones. Comprueba tanto la actualización como dos aperturas sucesivas. Debe preservarse la copia inicial si se simula un error.

En Linux, con una copia desechable y desde mobile_app, ejecuta LAB_RESPALDO=/ruta/copia.sqlite flutter test tool/migracion_copia_test.dart. El archivo señalado debe ser una copia separada, bajo control del equipo.

## Operación remota

Compila con dotnet build --configuration Release desde el proyecto de API. En un entorno aislado configura PostgreSQL y cuentas de laboratorio con organización y rol explícitos. Revisa Program.cs y JornadaApi.cs. El servicio local de ensayo necesita una dirección accesible y autorizada. Los controladores anteriores deben permanecer deshabilitados fuera del laboratorio.

El cliente conserva las revisiones pendientes y consulta la jornada al recuperar conexión. Investiga la causa de 401 o 403 antes de reintentar. Para 409 conserva las versiones de entrega y solicita una elección. Después de una interrupción, comprueba que el mismo identificador no haya generado otra fila en servidor.

# 3. Verificar y distribuir

## Pruebas repetibles

Ejecuta flutter analyze y luego flutter test --coverage --concurrency=1. Verifica el resumen y conserva coverage/lcov.info. Comprueba formularios en claro y oscuro, con teclado visible y texto ampliado. Ejecuta flutter test integration_test/jornada_test.dart -d linux.

Para el laboratorio PostgreSQL usa un clúster temporal separado, sin exposición externa, y el guion tool/api_lab.py. El guion requiere una carpeta de laboratorio con prefijo lacto62- y un subdirectorio pg inicializado. Inicia PostgreSQL con el socket dentro de la carpeta y sin escucha TCP. Asegura que el puerto local de la API esté libre. Cierra el clúster de prueba al finalizar. No registres cabeceras de autorización.

## Criterios antes de instalar

Genera el APK de prueba con flutter build apk --debug. Comprueba identidad, versión, tipos de procesador y firma con python3 tool/distribucion09.py --debug. Para Release configura únicamente la llave legítima del equipo en el entorno de compilación protegido. Ejecuta flutter build apk --release, verifica el certificado público esperado, las reglas R8 y el resultado en equipos autorizados.

Revisa las opciones de red del manifiesto fusionado y configura HTTPS para el entorno de producción. Verifica la confidencialidad del contenido de pantalla y de los respaldos. No compartas credenciales, fotos, recibos ni rutas reales dentro de los artefactos de clase.

## Ensayo de recuperación

En dos equipos de laboratorio crea un registro por dispositivo en modo avión. Cierra la app y vuelve a abrirla. Confirma que los datos y el repaso sobreviven. Al reconectar, simula una respuesta perdida y prueba el reintento con el mismo identificador. Evalúa memoria, tiempos y fotogramas mediante perfilado separado. Anota versión, método, muestra y fallos. Si aparece una discrepancia, detén la distribución y conserva el caso reproducible.
