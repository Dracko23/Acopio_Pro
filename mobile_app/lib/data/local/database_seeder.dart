import 'package:drift/drift.dart';

import 'app_database.dart';
import 'v3_demo_seeder.dart';

/// Datos de DEMOSTRACIÓN precargados para LactoRuta Tarija (Etapa 1 / Actividad 5).
///
/// IMPORTANTE: No corresponden a entrevistas ni registros reales de campo.
/// Todos los registros iniciales se identifican con `[DEMO]` y permanecen con
/// `estado_sync = 'PENDIENTE'` porque en esta primera etapa no existe
/// sincronización remota.
class DatabaseSeeder {
  DatabaseSeeder._();

  static const centroSanLorenzoId = '44444444-4444-4444-8444-000000000001';
  static const centroValleCentralId = '44444444-4444-4444-8444-000000000002';

  static const rutaSanLorenzoId = '11111111-1111-4111-8111-000000000001';
  static const rutaCoimataId = '11111111-1111-4111-8111-000000000002';
  static const rutaCercadoId = '11111111-1111-4111-8111-000000000003';

  static const recCarlosId = '33333333-3333-4333-8333-000000000001';
  static const recEstipId = '33333333-3333-4333-8333-000000000002';

  static const jornadaHoyId = '99999999-9999-4999-8999-000000000001';
  static const jornadaAyerId = '99999999-9999-4999-8999-000000000002';

  static const prodJuanCarlosId = '22222222-2222-4222-8222-000000000001';
  static const prodMariaElenaId = '22222222-2222-4222-8222-000000000002';
  static const prodRobertoId = '22222222-2222-4222-8222-000000000003';
  static const prodLuciaId = '22222222-2222-4222-8222-000000000004';
  static const prodPedroId = '22222222-2222-4222-8222-000000000005';
  static const prodCarmenId = '22222222-2222-4222-8222-000000000006';

  static const entrega1Id = '55555555-5555-4555-8555-000000000001';
  static const entrega2Id = '55555555-5555-4555-8555-000000000002';
  static const entrega3Id = '55555555-5555-4555-8555-000000000003';
  static const entrega4Id = '55555555-5555-4555-8555-000000000004';
  static const entrega5Id = '55555555-5555-4555-8555-000000000005';

  static const fuenteDemoConfigurable =
      'Ejemplo de demostración configurable (Actividad 3). Validar umbrales con el reglamento del centro de acopio y normativa SENASAG/IBNORCA.';
  static const fuenteDisenoApp =
      'Diseño offline-first de LactoRuta Tarija (Actividad 3 y Actividad 5).';

  static Future<void> seedIfNeeded(AppDatabase db) async {
    final centros = await db.select(db.centrosAcopio).get();
    if (centros.isEmpty) {
      await _seedDominio(db);
    }
    final tarjetas = await db.select(db.tarjetasVerificacionCalidad).get();
    if (tarjetas.isEmpty) {
      await _seedTarjetas(db);
    }
    await _seedHatosSiVacio(db);
    await V3DemoSeeder.seedSiVacio(db);
  }

  static Future<void> _seedHatosSiVacio(AppDatabase db) async {
    final existentes =
        await db.customSelect('SELECT COUNT(*) AS c FROM hatos_fincas').getSingle();
    if (existentes.read<int>('c') > 0) return;

    final registros = <(String, String, int, int, double, String)>[
      (prodJuanCarlosId, 'Holstein', 26, 18, 12.8, 'Sin evaluación registrada'),
      (prodMariaElenaId, 'Holstein / Jersey', 22, 15, 11.6, 'Sin evaluación registrada'),
      (prodRobertoId, 'Criollo Tarijeño', 19, 12, 8.9, 'Sin evaluación registrada'),
      (prodLuciaId, 'Jersey', 20, 14, 10.9, 'Sin evaluación registrada'),
      (prodPedroId, 'Pardo Suizo', 28, 20, 13.4, 'Sin evaluación registrada'),
      (prodCarmenId, 'Holstein', 16, 11, 11.2, 'Sin evaluación registrada'),
    ];

    for (final r in registros) {
      await db.customInsert(
        'INSERT OR IGNORE INTO hatos_fincas '
        '(productor_id, raza_predominante, total_cabezas, vacas_ordeno, promedio_litros_vaca, estado_sanitario) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(r.$1),
          Variable.withString(r.$2),
          Variable.withInt(r.$3),
          Variable.withInt(r.$4),
          Variable.withReal(r.$5),
          Variable.withString(r.$6),
        ],
      );
    }
  }

  static Future<void> _seedDominio(AppDatabase db) async {
    final ahoraLocal = DateTime.now();
    final hoy =
        DateTime(ahoraLocal.year, ahoraLocal.month, ahoraLocal.day, 5, 30)
            .toUtc();
    final ayer =
        DateTime(ahoraLocal.year, ahoraLocal.month, ahoraLocal.day - 1, 5, 30)
            .toUtc();
    const p = 'PENDIENTE';

    String fmtFecha(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

    await db.batch((b) {
      b.insertAll(
        db.centrosAcopio,
        [
          CentrosAcopioCompanion.insert(
            id: centroSanLorenzoId,
            nombreCentro: 'Centro Comunitario San Lorenzo [DEMO]',
            ubicacion: 'San Lorenzo, Tarija',
            capacidadLitros: 3500.0,
            temperaturaObjetivoC: const Value(4.0),
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
          CentrosAcopioCompanion.insert(
            id: centroValleCentralId,
            nombreCentro: 'Centro de Acopio Valle Central [DEMO]',
            ubicacion: 'Cercado, Tarija',
            capacidadLitros: 12000.0,
            temperaturaObjetivoC: const Value(3.8),
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
        ],
        mode: InsertMode.insertOrIgnore,
      );

      b.insertAll(
        db.rutasAcopio,
        [
          RutasAcopioCompanion.insert(
            id: rutaSanLorenzoId,
            centroAcopioId: centroSanLorenzoId,
            nombreRuta: 'Ruta San Lorenzo Norte',
            zonaCobertura: 'Tomatitas - Erquis - Canasmoro',
            diaRecoleccion: 'Diaria (04:30)',
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
          RutasAcopioCompanion.insert(
            id: rutaCoimataId,
            centroAcopioId: centroValleCentralId,
            nombreRuta: 'Ruta Valle Coimata',
            zonaCobertura: 'Coimata - Rancho Norte - San Mateo',
            diaRecoleccion: 'Diaria (05:00)',
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
          RutasAcopioCompanion.insert(
            id: rutaCercadoId,
            centroAcopioId: centroValleCentralId,
            nombreRuta: 'Ruta Cercado Rural',
            zonaCobertura: 'Tolomosa - San Jacinto - Yesera',
            diaRecoleccion: 'Lunes a sábado (05:15)',
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
        ],
        mode: InsertMode.insertOrIgnore,
      );

      b.insertAll(
        db.recolectores,
        [
          RecolectoresCompanion.insert(
            id: recCarlosId,
            nombreCompleto: 'Carlos Mauricio Aramayo Castillo',
            documentoIdentidad: '7120456 TJ',
            codigoVehiculoRuta: 'LR-CAM-01',
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
          RecolectoresCompanion.insert(
            id: recEstipId,
            nombreCompleto: 'Estip Josué López Farfán',
            documentoIdentidad: '7189321 TJ',
            codigoVehiculoRuta: 'LR-CAM-02',
            rol: const Value('ResponsableCalidad'),
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
        ],
        mode: InsertMode.insertOrIgnore,
      );

      b.insertAll(
        db.jornadas,
        [
          JornadasCompanion.insert(
            id: jornadaHoyId,
            rutaAcopioId: rutaSanLorenzoId,
            centroAcopioId: centroSanLorenzoId,
            recolectorId: recCarlosId,
            fechaJornada: hoy,
            turno: const Value('Madrugada'),
            estadoJornada: const Value('ABIERTA'),
            observaciones: const Value('[DEMO] Recorrido matutino San Lorenzo'),
            estadoSync: const Value(p),
            fechaCreacion: Value(hoy),
            fechaActualizacion: Value(hoy),
          ),
          JornadasCompanion.insert(
            id: jornadaAyerId,
            rutaAcopioId: rutaCoimataId,
            centroAcopioId: centroValleCentralId,
            recolectorId: recCarlosId,
            fechaJornada: ayer,
            turno: const Value('Madrugada'),
            estadoJornada: const Value('CERRADA'),
            observaciones: const Value('[DEMO] Jornada anterior Valle Coimata'),
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          ),
        ],
        mode: InsertMode.insertOrIgnore,
      );

      ProductoresCompanion prod(String id, String ruta, int n, String nombre,
              String ci, String comunidad) =>
          ProductoresCompanion.insert(
            id: id,
            rutaAcopioId: ruta,
            codigoProductor: 'PROD-LR-00$n',
            nombreCompleto: nombre,
            documentoIdentidad: ci,
            telefono: Value('7291100$n'),
            comunidad: comunidad,
            estadoSync: const Value(p),
            syncStatus: const Value(SyncStatus.pendingInsert),
            updatedAtMs: Value(ayer.millisecondsSinceEpoch),
            isDeleted: const Value(false),
            fechaCreacion: Value(ayer),
            fechaActualizacion: Value(ayer),
          );

      b.insertAll(
        db.productores,
        [
          prod(prodJuanCarlosId, rutaSanLorenzoId, 1, 'Juan Carlos Méndez',
              '5012341 TJ', 'Erquis'),
          prod(prodMariaElenaId, rutaSanLorenzoId, 2, 'María Elena Flores',
              '5045612 TJ', 'Canasmoro'),
          prod(prodRobertoId, rutaCoimataId, 3, 'Roberto Tolaba', '5078923 TJ',
              'Coimata'),
          prod(prodLuciaId, rutaSanLorenzoId, 4, 'Lucía Aramayo', '5091234 TJ',
              'Tomatitas'),
          prod(prodPedroId, rutaCoimataId, 5, 'Pedro Pablo Gareca',
              '5034567 TJ', 'Rancho Norte'),
          prod(prodCarmenId, rutaCercadoId, 6, 'Carmen Rosa Vaca',
              '5067890 TJ', 'Tolomosa'),
        ],
        mode: InsertMode.insertOrIgnore,
      );

      EntregasLecheCompanion ent({
        required String id,
        required String jornada,
        required String prod,
        required String lote,
        required DateTime fecha,
        required double litros,
        required String envase,
        required String estadoOp,
        required String obs,
      }) =>
          EntregasLecheCompanion.insert(
            id: id,
            jornadaId: jornada,
            productorId: prod,
            recolectorId: recCarlosId,
            codigoLoteTrazabilidad: lote,
            fechaHoraEntrega: fecha,
            cantidadLitros: litros,
            tipoEnvase: envase,
            estadoOperativo: Value(estadoOp),
            observaciones: Value('[DEMO] $obs'),
            estadoSync: const Value(p),
            syncStatus: const Value(SyncStatus.pendingInsert),
            updatedAtMs: Value(fecha.millisecondsSinceEpoch),
            isDeleted: const Value(false),
            fechaCreacion: Value(fecha),
            fechaActualizacion: Value(fecha),
          );

      b.insertAll(
        db.entregasLeche,
        [
          ent(
            id: entrega1Id,
            jornada: jornadaHoyId,
            prod: prodJuanCarlosId,
            lote: 'LR-TJ-${fmtFecha(hoy)}-001',
            fecha: hoy.add(const Duration(minutes: 20)),
            litros: 85.5,
            envase: 'Bidón Acero Inoxidable',
            estadoOp: 'ACEPTADA',
            obs: 'Entrega de madrugada en Erquis dentro de parámetros.',
          ),
          ent(
            id: entrega2Id,
            jornada: jornadaHoyId,
            prod: prodMariaElenaId,
            lote: 'LR-TJ-${fmtFecha(hoy)}-002',
            fecha: hoy.add(const Duration(minutes: 45)),
            litros: 62.0,
            envase: 'Bidón Aluminio Alimenticio',
            estadoOp: 'OBSERVADA',
            obs: 'Temperatura en zona de precaución en Canasmoro; revisar enfriado.',
          ),
          ent(
            id: entrega3Id,
            jornada: jornadaHoyId,
            prod: prodRobertoId,
            lote: 'LR-TJ-${fmtFecha(hoy)}-003',
            fecha: hoy.add(const Duration(minutes: 70)),
            litros: 48.0,
            envase: 'Bidón Acero Inoxidable',
            estadoOp: 'RECHAZADA',
            obs: 'Falla de enfriamiento reportada antes del acopio.',
          ),
          ent(
            id: entrega4Id,
            jornada: jornadaHoyId,
            prod: prodLuciaId,
            lote: 'LR-TJ-${fmtFecha(hoy)}-004',
            fecha: hoy.add(const Duration(minutes: 95)),
            litros: 74.5,
            envase: 'Bidón Acero Inoxidable',
            estadoOp: 'PENDIENTE_REVISION',
            obs: 'Capturada sin cobertura en Tomatitas; pendiente confirmación.',
          ),
          ent(
            id: entrega5Id,
            jornada: jornadaAyerId,
            prod: prodPedroId,
            lote: 'LR-TJ-${fmtFecha(ayer)}-001',
            fecha: ayer.add(const Duration(minutes: 30)),
            litros: 91.0,
            envase: 'Tanque Enfriador Inox',
            estadoOp: 'ACEPTADA',
            obs: 'Entrega de la jornada anterior en Rancho Norte.',
          ),
        ],
        mode: InsertMode.insertOrIgnore,
      );

      ControlesCalidadCompanion ctl(int n, String entrega, double temp,
              bool alcohol, double dens, DateTime f,
              {String? motivo, String obs = ''}) =>
          ControlesCalidadCompanion.insert(
            id: '66666666-6666-4666-8666-00000000000$n',
            entregaLecheId: entrega,
            temperaturaCelsius: temp,
            pruebaAlcoholAprobada: alcohol,
            densidad: dens,
            motivoRechazo: Value(motivo),
            observaciones: Value(obs),
            fechaEvaluacion: f,
            estadoSync: const Value(p),
            fechaCreacion: Value(f),
            fechaActualizacion: Value(f),
          );

      b.insertAll(
        db.controlesCalidad,
        [
          ctl(1, entrega1Id, 3.9, true, 1.031,
              hoy.add(const Duration(minutes: 22)),
              obs: 'Frío óptimo y alcohol estable.'),
          ctl(2, entrega2Id, 8.6, true, 1.029,
              hoy.add(const Duration(minutes: 47)),
              obs: 'Temperatura sobre 8 °C (ejemplo configurable).'),
          ctl(3, entrega3Id, 11.4, false, 1.026,
              hoy.add(const Duration(minutes: 72)),
              motivo:
                  'La prueba de alcohol coaguló y la temperatura superó 10 °C.',
              obs: 'Lote separado para evitar contaminación del tanque.'),
          ctl(4, entrega4Id, 5.4, true, 1.032,
              hoy.add(const Duration(minutes: 97)),
              obs: 'En revisión operativa de rutina.'),
          ctl(5, entrega5Id, 4.1, true, 1.030,
              ayer.add(const Duration(minutes: 32)),
              obs: 'Verificada sin incidencias en jornada previa.'),
        ],
        mode: InsertMode.insertOrIgnore,
      );

      b.insertAll(
        db.detallesRecepcionPlanta,
        [
          DetallesRecepcionPlantaCompanion.insert(
            id: '77777777-7777-4777-8777-000000000001',
            entregaLecheId: entrega1Id,
            centroAcopioId: centroSanLorenzoId,
            fechaRecepcion: hoy.add(const Duration(hours: 2)),
            litrosConfirmados: 85.0,
            temperaturaRecepcionC: 4.1,
            numeroTanqueDestino: 'TANQUE-SL-01',
            estadoRecepcion: const Value('Recibido'),
            estadoSync: const Value(p),
            fechaCreacion: Value(hoy.add(const Duration(hours: 2))),
            fechaActualizacion: Value(hoy.add(const Duration(hours: 2))),
          ),
          DetallesRecepcionPlantaCompanion.insert(
            id: '77777777-7777-4777-8777-000000000002',
            entregaLecheId: entrega5Id,
            centroAcopioId: centroValleCentralId,
            fechaRecepcion: ayer.add(const Duration(hours: 2)),
            litrosConfirmados: 90.5,
            temperaturaRecepcionC: 4.2,
            numeroTanqueDestino: 'TANQUE-VC-02',
            estadoRecepcion: const Value('Recibido'),
            estadoSync: const Value(p),
            fechaCreacion: Value(ayer.add(const Duration(hours: 2))),
            fechaActualizacion: Value(ayer.add(const Duration(hours: 2))),
          ),
        ],
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  static Future<void> _seedTarjetas(AppDatabase db) async {
    TarjetasVerificacionCalidadCompanion c(
      int n,
      String cat,
      String situacion,
      String pista,
      String ref,
      String expl, {
      String fuente = fuenteDemoConfigurable,
      bool demo = true,
    }) =>
        TarjetasVerificacionCalidadCompanion.insert(
          id: '88888888-8888-4888-8888-00000000000$n',
          categoria: cat,
          pregunta: situacion,
          pista: pista,
          respuestaOficial: ref,
          explicacionCampo: expl,
          fuente: Value(fuente),
          esEjemploDemostracion: Value(demo),
        );

    await db.batch((b) {
      b.insertAll(
        db.tarjetasVerificacionCalidad,
        [
          c(
            1,
            'Protocolo de recepción',
            'Antes de registrar la aceptación de una entrega en campo, ¿qué condiciones y parámetros clave debes verificar según el protocolo de tu centro de acopio?',
            'Piensa en temperatura, estabilidad al alcohol, densidad, envase e higiene.',
            'Verificar temperatura de cadena de frío, prueba de alcohol, densidad referencial, estado higiénico del envase y concordancia del productor.',
            'Registrar cada control documentado respalda las decisiones de aceptación, observación o rechazo ante el centro de acopio y el productor.',
          ),
          c(
            2,
            'Cadena de frío (Ejemplo)',
            'En una parada de Erquis el termómetro marca 5,5 °C. Según los parámetros de demostración configurados, ¿qué clasificación corresponde?',
            'Compara 5,5 °C con los umbrales de referencia de recepción (óptimo vs. aceptable).',
            'Ejemplo configurable: óptimo hasta 4,0 °C y aceptable hasta 6,0 °C. A 5,5 °C puede aceptarse priorizando enfriamiento rápido.',
            'Mantener la leche fría frena el crecimiento bacteriano durante el traslado hacia el centro de acopio.',
          ),
          c(
            3,
            'Alerta térmica (Ejemplo)',
            'Un bidón llega a 9,0 °C en Canasmoro. ¿Qué diferencia existe entre una entrega «Observada» y una «Rechazada»?',
            'Revisa los umbrales de alerta (> 8 °C) y de rechazo (> 10 °C) del ejemplo configurable.',
            'Sobre 8,0 °C se clasifica como Observada con verificación activa; sobre 10,0 °C corresponde Rechazada con motivo obligatorio.',
            'Diferenciar entregas observadas y rechazadas evita mezclar lotes críticos sin perder trazabilidad.',
          ),
          c(
            4,
            'Prueba de alcohol',
            'Al mezclar la muestra con alcohol se forman grumos visibles (coagulación). ¿Qué acción debes registrar en LactoRuta?',
            'Piensa en el riesgo para el resto de la carga del vehículo recolector.',
            'Clasificar la entrega como Rechazada, no mezclarla con la carga buena y registrar el motivo obligatorio del rechazo.',
            'La coagulación indica inestabilidad proteica o acidez elevada que podría dañar toda la leche recolectada en la jornada.',
          ),
          c(
            5,
            'Densidad referencial (Ejemplo)',
            'El lactodensímetro marca 1,026 g/mL en una entrega. ¿Qué acción operativa corresponde si el rango de demostración es 1,028 a 1,033 g/mL?',
            'Compara la lectura contra el rango de referencia configurado.',
            'Marcar la entrega como Observada y anotar la desviación para revisión de calidad antes de la aceptación definitiva.',
            'Una densidad fuera de rango puede requerir verificación de posible adulteración o variación composicional.',
          ),
          c(
            6,
            'Envases sanitarios',
            'Un productor presenta leche en un bidón plástico reciclado de agroquímicos. ¿Puede registrarse como entrega aceptada?',
            'Recuerda los materiales admitidos para contacto con leche cruda.',
            'No. Solo se permiten envases sanitarios de acero inoxidable o aluminio de grado alimenticio.',
            'Los envases de agroquímicos retienen residuos tóxicos incompatibles con la inocuidad alimentaria.',
          ),
          c(
            7,
            'Estado operativo vs. sincronización',
            'Un recolector registra una entrega sin señal 4G y la leche pasa el control de calidad. ¿Qué valor tienen su estado operativo y su estado de sincronización?',
            'Recuerda que aceptación de leche y envío al servidor son conceptos distintos.',
            'Estado operativo: «Aceptada». Estado de sincronización: «PENDIENTE» (guardada localmente en SQLite hasta futura sincronización).',
            'Separar ambos estados permite auditar la calidad en campo sin depender de conectividad a internet.',
            fuente: fuenteDisenoApp,
            demo: false,
          ),
          c(
            8,
            'Higiene en toma de muestra',
            'Antes de medir temperatura y extraer la muestra del bidón, ¿qué pasos de higiene y homogeneización debes ejecutar?',
            'Una acción sobre el líquido y otra sobre los utensilios.',
            'Agitar suavemente la leche para homogeneizar la grasa y asegurar que tapa, válvula y muestreador estén limpios y desinfectados.',
            'Evita lecturas sesgadas y reduce la contaminación cruzada entre productores durante la ruta.',
          ),
        ],
        mode: InsertMode.insertOrIgnore,
      );
    });
  }
}
