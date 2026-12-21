import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/validators.dart';

import '../../core/utils/lote_generator.dart';
import '../../domain/models/entrega_con_calidad.dart';
import '../../domain/models/estado_operativo.dart';
import '../../domain/models/estado_sincronizacion.dart';
import '../../domain/repositories/acopio_repository.dart';
import '../../domain/usecases/domain_validation_exception.dart';
import '../local/app_database.dart';
import '../mappers/acopio_mapper.dart';

/// Implementación SQLite/Drift del contrato puro [AcopioRepository].
///
/// Concentra todas las lecturas y escrituras persistentes sin exponer SQL ni
/// filas Drift a las capas `domain/` o `presentation/`.
class AcopioRepositoryImpl implements AcopioRepository {
  AcopioRepositoryImpl({required AppDatabase database}) : _db = database;

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<List<CentroAcopioModel>> getCentrosAcopio() async {
    final rows = await (_db.select(_db.centrosAcopio)
          ..orderBy([(t) => OrderingTerm.asc(t.nombreCentro)]))
        .get();
    return rows.map((c) => c.toDomain()).toList();
  }

  @override
  Future<List<RutaAcopioModel>> getRutas() async {
    final rows = await (_db.select(_db.rutasAcopio)
          ..orderBy([(t) => OrderingTerm.asc(t.nombreRuta)]))
        .get();
    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<List<JornadaModel>> getJornadas() async {
    final jornadas = await (_db.select(_db.jornadas)
          ..orderBy([(t) => OrderingTerm.desc(t.fechaJornada)]))
        .get();
    final rutas = await _db.select(_db.rutasAcopio).get();
    final centros = await _db.select(_db.centrosAcopio).get();
    final recs = await _db.select(_db.recolectores).get();

    final rutaMap = {for (final r in rutas) r.id: r};
    final centroMap = {for (final c in centros) c.id: c};
    final recMap = {for (final r in recs) r.id: r};

    return jornadas
        .map(
          (j) => j.toDomain(
            rutaNombre: rutaMap[j.rutaAcopioId]?.nombreRuta ?? 'Ruta',
            centroNombre:
                centroMap[j.centroAcopioId]?.nombreCentro ?? 'Centro de acopio',
            recolectorNombre:
                recMap[j.recolectorId]?.nombreCompleto ?? 'Recolector',
          ),
        )
        .toList();
  }

  @override
  Future<void> crearJornada({
    required String rutaAcopioId,
    required String recolectorId,
    required DateTime fechaJornada,
    required String turno,
  }) async {
    final ruta = await (_db.select(_db.rutasAcopio)
          ..where((row) => row.id.equals(rutaAcopioId)))
        .getSingleOrNull();
    if (ruta == null || !ruta.activa) {
      throw const DomainValidationException(
          'La ruta seleccionada no está disponible.');
    }
    final recolector = await (_db.select(_db.recolectores)
          ..where((row) => row.id.equals(recolectorId)))
        .getSingleOrNull();
    if (recolector == null || !recolector.activo) {
      throw const DomainValidationException(
          'La persona responsable no está disponible.');
    }

    final fechaLocal = fechaJornada.toLocal();
    final existentes = await (_db.select(_db.jornadas)
          ..where((row) => row.rutaAcopioId.equals(rutaAcopioId)))
        .get();
    final duplicada = existentes.any((jornada) {
      final local = jornada.fechaJornada.toLocal();
      return jornada.estadoJornada == 'ABIERTA' &&
          jornada.turno.toLowerCase() == turno.trim().toLowerCase() &&
          local.year == fechaLocal.year &&
          local.month == fechaLocal.month &&
          local.day == fechaLocal.day;
    });
    if (duplicada) {
      throw const DomainValidationException(
          'Ya existe una jornada abierta para esa ruta, fecha y turno.');
    }

    final now = DateTime.now().toUtc();
    await _db.into(_db.jornadas).insert(JornadasCompanion.insert(
          id: _uuid.v4(),
          rutaAcopioId: rutaAcopioId,
          centroAcopioId: ruta.centroAcopioId,
          recolectorId: recolectorId,
          fechaJornada: fechaJornada.toUtc(),
          turno: Value(turno.trim()),
          estadoJornada: const Value('ABIERTA'),
          estadoSync: Value(EstadoSincronizacion.pendiente.valor),
          fechaCreacion: Value(now),
          fechaActualizacion: Value(now),
        ));
  }

  Future<
      Map<
          String,
          ({
            String raza,
            int cabezas,
            int ordeno,
            double prom,
            String salud
          })>> _cargarMapaHatos() async {
    try {
      final rows = await _db.customSelect('SELECT * FROM hatos_fincas').get();
      return {
        for (final r in rows)
          r.read<String>('productor_id'): (
            raza: r.read<String>('raza_predominante'),
            cabezas: r.read<int>('total_cabezas'),
            ordeno: r.read<int>('vacas_ordeno'),
            prom: r.read<double>('promedio_litros_vaca'),
            salud: r.read<String>('estado_sanitario'),
          ),
      };
    } catch (_) {
      return const {};
    }
  }

  Future<Map<String, String>> _cargarEvaluacionesMastitis() async {
    try {
      final rows = await _db
          .customSelect(
            "SELECT productor_id, MAX(fecha_utc) AS ultima_fecha "
            "FROM eventos_sanitarios WHERE tipo = 'MASTITIS_CMT' AND realizado = 1 "
            "GROUP BY productor_id",
          )
          .get();
      final out = <String, String>{};
      for (final r in rows) {
        final ms = r.readNullable<int>('ultima_fecha');
        if (ms == null) continue;
        final f =
            DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
        final dd = f.day.toString().padLeft(2, '0');
        final mm = f.month.toString().padLeft(2, '0');
        out[r.read<String>('productor_id')] =
            'Control CMT registrado · $dd/$mm/${f.year}';
      }
      return out;
    } catch (_) {
      return const {};
    }
  }

  String _estadoSanitarioConEvidencia(String? rawSalud, String? cmtConFecha) {
    if (cmtConFecha != null) return cmtConFecha;
    final limpio = (rawSalud ?? '').trim();
    final lower = limpio.toLowerCase();
    // Nunca mostrar "Libre de mastitis" ni "Sano" sin evidencia CMT fechada.
    if (limpio.isEmpty ||
        lower == 'sin datos' ||
        lower.contains('libre de mastitis') ||
        lower.contains('sano')) {
      return 'Sin evaluación registrada';
    }
    return limpio;
  }

  @override
  Future<List<ProductorModel>> getProductores() async {
    final rows = await (_db.select(_db.productores)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.nombreCompleto)]))
        .get();
    final rutas = await _db.select(_db.rutasAcopio).get();
    final hatos = await _cargarMapaHatos();
    final evaluacionesCmt = await _cargarEvaluacionesMastitis();
    final rutaMap = {for (final r in rutas) r.id: r};

    return rows.map((p) {
      final hato = hatos[p.id];
      return p.toDomain(
        rutaNombre: rutaMap[p.rutaAcopioId]?.nombreRuta ?? 'Ruta',
        razaPredominante: hato?.raza ?? 'Sin registrar',
        totalCabezas: hato?.cabezas ?? 0,
        vacasEnOrdeno: hato?.ordeno ?? 0,
        promedioLitrosVaca: hato?.prom ?? 0,
        estadoSanitarioHato: _estadoSanitarioConEvidencia(
          hato?.salud,
          evaluacionesCmt[p.id],
        ),
      );
    }).toList();
  }

  @override
  Future<List<RecolectorModel>> getRecolectores() async {
    final rows = await (_db.select(_db.recolectores)
          ..orderBy([(t) => OrderingTerm.asc(t.nombreCompleto)]))
        .get();
    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<String> inicializarPrimeraFinca({
    required String nombreFinca,
    required String municipio,
  }) async {
    final existing =
        await (_db.select(_db.productores)..limit(1)).getSingleOrNull();
    if (existing != null) return existing.id;

    final now = DateTime.now().toUtc();
    final centerId = _uuid.v4();
    final routeId = _uuid.v4();
    final collectorId = _uuid.v4();
    final shiftId = _uuid.v4();
    final producerId = _uuid.v4();

    await _db.transaction(() async {
      await _db.into(_db.centrosAcopio).insert(
            CentrosAcopioCompanion.insert(
              id: centerId,
              nombreCentro: 'Centro local',
              ubicacion: '$municipio, Tarija',
              capacidadLitros: 0,
              temperaturaObjetivoC: const Value(4),
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );
      await _db.into(_db.rutasAcopio).insert(
            RutasAcopioCompanion.insert(
              id: routeId,
              centroAcopioId: centerId,
              nombreRuta: 'Ruta local',
              zonaCobertura: municipio,
              diaRecoleccion: 'Por configurar',
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );
      await _db.into(_db.recolectores).insert(
            RecolectoresCompanion.insert(
              id: collectorId,
              nombreCompleto: nombreFinca.trim(),
              documentoIdentidad: 'S/D-$collectorId',
              codigoVehiculoRuta: 'Por asignar',
              rol: const Value('Responsable local'),
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );
      await _db.into(_db.jornadas).insert(
            JornadasCompanion.insert(
              id: shiftId,
              rutaAcopioId: routeId,
              centroAcopioId: centerId,
              recolectorId: collectorId,
              fechaJornada: now,
              turno: const Value('Mañana'),
              observaciones: const Value('Jornada local inicial'),
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );
      await _db.into(_db.productores).insert(
            ProductoresCompanion.insert(
              id: producerId,
              rutaAcopioId: routeId,
              codigoProductor: 'FINCA-LR-001',
              nombreCompleto: nombreFinca.trim(),
              documentoIdentidad: 'S/D',
              telefono: const Value(''),
              comunidad: municipio,
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              syncStatus: const Value(SyncStatus.pendingInsert),
              updatedAtMs: Value(now.millisecondsSinceEpoch),
              isDeleted: const Value(false),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );
      await _db.customInsert(
        'INSERT INTO hatos_fincas '
        '(productor_id, raza_predominante, total_cabezas, vacas_ordeno, promedio_litros_vaca, estado_sanitario) '
        "VALUES (?, 'Sin registrar', 0, 0, 0, 'Sin evaluación registrada')",
        variables: [Variable.withString(producerId)],
      );
    });
    return producerId;
  }

  /// RF01: Registra un productor y su ficha de hato en SQLite con `estadoSync = PENDIENTE`.
  @override
  Future<ProductorModel> crearProductorLocal({
    required String rutaAcopioId,
    required String nombreCompleto,
    required String comunidad,
    required String documentoIdentidad,
    String telefono = '',
    String razaPredominante = 'Sin registrar',
    int totalCabezas = 0,
    int vacasEnOrdeno = 0,
    String estadoSanitarioHato = 'Sin evaluación registrada',
  }) async {
    final existentes = await _db.select(_db.productores).get();
    final correlativo = (existentes.length + 1).toString().padLeft(3, '0');
    final id = _uuid.v4();
    final codigo = 'PROD-LR-$correlativo';
    final now = DateTime.now().toUtc();
    final cabezasSeguras =
        totalCabezas < vacasEnOrdeno ? vacasEnOrdeno : totalCabezas;

    final rutas = await _db.select(_db.rutasAcopio).get();
    final ruta = rutas.where((r) => r.id == rutaAcopioId).firstOrNull;

    await _db.transaction(() async {
      await _db.into(_db.productores).insert(
            ProductoresCompanion.insert(
              id: id,
              rutaAcopioId: rutaAcopioId,
              codigoProductor: codigo,
              nombreCompleto: nombreCompleto.trim(),
              documentoIdentidad: documentoIdentidad.trim().isEmpty
                  ? 'S/D'
                  : documentoIdentidad.trim(),
              telefono: Value(telefono.trim()),
              comunidad: comunidad.trim(),
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              syncStatus: const Value(SyncStatus.pendingInsert),
              updatedAtMs: Value(now.millisecondsSinceEpoch),
              isDeleted: const Value(false),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );

      await _db.customInsert(
        'INSERT OR REPLACE INTO hatos_fincas '
        '(productor_id, raza_predominante, total_cabezas, vacas_ordeno, promedio_litros_vaca, estado_sanitario) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(id),
          Variable.withString(razaPredominante),
          Variable.withInt(cabezasSeguras),
          Variable.withInt(vacasEnOrdeno),
          const Variable<double>(0),
          Variable.withString(estadoSanitarioHato),
        ],
      );
    });

    return ProductorModel(
      id: id,
      rutaAcopioId: rutaAcopioId,
      codigoProductor: codigo,
      nombreCompleto: nombreCompleto.trim(),
      documentoIdentidad:
          documentoIdentidad.trim().isEmpty ? 'S/D' : documentoIdentidad.trim(),
      telefono: telefono.trim(),
      comunidad: comunidad.trim(),
      rutaNombre: ruta?.nombreRuta ?? 'Ruta',
      estadoSync: EstadoSincronizacion.pendiente,
      razaPredominante: razaPredominante,
      totalCabezas: cabezasSeguras,
      vacasEnOrdeno: vacasEnOrdeno,
      promedioLitrosVaca: 0,
      estadoSanitarioHato: estadoSanitarioHato,
    );
  }

  @override
  Future<String> sugerirSiguienteCodigoLote() async {
    final hoy = DateTime.now();
    final prefijo =
        'LR-TJ-${hoy.year.toString().padLeft(4, '0')}${hoy.month.toString().padLeft(2, '0')}${hoy.day.toString().padLeft(2, '0')}-';
    final entregas = await _db.select(_db.entregasLeche).get();
    var maxCorr = 0;
    for (final e in entregas) {
      if (e.codigoLoteTrazabilidad.startsWith(prefijo)) {
        final sufijo = int.tryParse(
              e.codigoLoteTrazabilidad.substring(prefijo.length),
            ) ??
            0;
        if (sufijo > maxCorr) maxCorr = sufijo;
      }
    }
    return LoteGenerator.generarCodigoLote(
      fecha: hoy,
      correlativo: maxCorr + 1,
    );
  }

  /// RF04 / RF10: Obtiene entregas activas (`isDeleted == false`) con historial de calidad.
  @override
  Future<List<EntregaConCalidad>> getEntregasConCalidad() async {
    final entregas = await (_db.select(_db.entregasLeche)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.fechaHoraEntrega)]))
        .get();
    final controles = await (_db.select(_db.controlesCalidad)
          ..orderBy([(t) => OrderingTerm.desc(t.fechaEvaluacion)]))
        .get();
    final productores = await _db.select(_db.productores).get();
    final rutas = await _db.select(_db.rutasAcopio).get();
    final recolectores = await _db.select(_db.recolectores).get();
    final jornadas = await _db.select(_db.jornadas).get();
    final centros = await _db.select(_db.centrosAcopio).get();
    final hatos = await _cargarMapaHatos();

    final prodMap = {for (final p in productores) p.id: p};
    final rutaMap = {for (final r in rutas) r.id: r};
    final recMap = {for (final r in recolectores) r.id: r};
    final jornadaMap = {for (final j in jornadas) j.id: j};
    final centroMap = {for (final c in centros) c.id: c};

    final ctlListaMap = <String, List<ControlCalidadModel>>{};
    for (final c in controles) {
      ctlListaMap.putIfAbsent(c.entregaLecheId, () => []).add(c.toDomain());
    }

    final reparto = {
      for (final r
          in await _db.customSelect('SELECT * FROM reparto_recepcion').get())
        r.read<String>('entrega_id'): r
    };
    final resultado = <EntregaConCalidad>[];
    for (final e in entregas) {
      final prod = prodMap[e.productorId];
      final jornada = jornadaMap[e.jornadaId];
      final ruta = jornada != null
          ? rutaMap[jornada.rutaAcopioId]
          : (prod != null ? rutaMap[prod.rutaAcopioId] : null);
      final centro = jornada != null ? centroMap[jornada.centroAcopioId] : null;
      final rec = recMap[e.recolectorId];
      final listaControles = ctlListaMap[e.id] ?? const [];
      if (prod == null || listaControles.isEmpty) continue;

      resultado.add(
        e.toDomain(
          productor: prod,
          rutaNombre: ruta?.nombreRuta ?? 'Ruta sin asignar',
          centroAcopioNombre:
              centro?.nombreCentro ?? 'Centro Comunitario San Lorenzo',
          turnoJornada: jornada?.turno ?? 'Madrugada',
          recolectorNombre: rec?.nombreCompleto ?? 'Recolector asignado',
          controlesCalidad: listaControles,
          declaracionId: reparto[e.id]?.readNullable<String>('declaracion_id'),
          litrosRechazados: reparto[e.id]?.read<double>('rechazados') ?? 0,
          razaHato: hatos[prod.id]?.raza ?? 'Holstein',
        ),
      );
    }
    return resultado;
  }

  /// RF03: Crea una entrega y su control de calidad inicial en transacción SQLite.
  @override
  Future<String> crearEntrega({
    required String jornadaId,
    required String productorId,
    required String recolectorId,
    required String codigoLoteTrazabilidad,
    String? origenOrdenoId,
    String? declaracionId,
    double litrosRechazados = 0,
    required double cantidadLitros,
    required String tipoEnvase,
    required EstadoOperativoEntrega estadoOperativo,
    required String observaciones,
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    String? motivoRechazo,
    String observacionesCalidad = '',
    DateTime? fechaHoraEntrega,
  }) async {
    final now = (fechaHoraEntrega ?? DateTime.now()).toUtc();
    final entregaId = _uuid.v4();
    final controlId = _uuid.v4();

    await _db.transaction(() async {
      if (!cantidadLitros.isFinite ||
          cantidadLitros <= 0 ||
          !temperaturaCelsius.isFinite ||
          !densidad.isFinite ||
          !litrosRechazados.isFinite ||
          litrosRechazados < 0 ||
          (litrosRechazados > 0 &&
              (litrosRechazados >= cantidadLitros ||
                  estadoOperativo != EstadoOperativoEntrega.aceptada)) ||
          ((litrosRechazados > 0 ||
                  estadoOperativo == EstadoOperativoEntrega.rechazada) &&
              (motivoRechazo ?? '').trim().isEmpty)) {
        throw const DomainValidationException(
            'Revisa los litros y el motivo del rechazo.');
      }
      _validarCalidad(estadoOperativo, temperaturaCelsius,
          pruebaAlcoholAprobada, densidad, motivoRechazo);
      if (declaracionId != null) {
        if (![EstadoOperativoEntrega.aceptada, EstadoOperativoEntrega.rechazada]
            .contains(estadoOperativo)) {
          throw const DomainValidationException(
              'Confirma la aceptación o el rechazo de la entrega declarada.');
        }
        final d = await (_db.select(_db.entregasDeclaradas)
              ..where((t) => t.id.equals(declaracionId)))
            .getSingleOrNull();
        if (d == null ||
            d.productorId != productorId ||
            d.isDeleted ||
            d.estado != 'DECLARADA' ||
            (d.litros - cantidadLitros).abs() > 0.000001 ||
            (origenOrdenoId != null && d.origenOrdenoId != origenOrdenoId) ||
            await _db.customSelect(
                    'SELECT 1 FROM reparto_recepcion WHERE declaracion_id=?',
                    variables: [
                      Variable.withString(declaracionId)
                    ]).getSingleOrNull() !=
                null) {
          throw const DomainValidationException(
              'La declaración ya fue recibida o no coincide con la finca y los litros.');
        }
        origenOrdenoId = d.origenOrdenoId;
      } else if (origenOrdenoId != null) {
        final origen = await _db
            .customSelect('SELECT * FROM saldo_ordeno WHERE id=?', variables: [
          Variable.withString(origenOrdenoId!)
        ]).getSingleOrNull();
        if (origen == null ||
            origen.read<String>('productor_id') != productorId ||
            cantidadLitros > origen.read<double>('disponible') + 0.000001) {
          throw const DomainValidationException('Revisa el saldo del ordeño.');
        }
      }
      await _db.into(_db.entregasLeche).insert(
            EntregasLecheCompanion.insert(
              id: entregaId,
              jornadaId: jornadaId,
              productorId: productorId,
              recolectorId: recolectorId,
              codigoLoteTrazabilidad: codigoLoteTrazabilidad.trim(),
              origenOrdenoId: Value(origenOrdenoId),
              fechaHoraEntrega: now,
              cantidadLitros: cantidadLitros,
              tipoEnvase: tipoEnvase,
              estadoOperativo: Value(estadoOperativo.valor),
              observaciones: Value(observaciones.trim()),
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              syncStatus: const Value(SyncStatus.pendingInsert),
              updatedAtMs: Value(now.millisecondsSinceEpoch),
              isDeleted: const Value(false),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );

      await _db.into(_db.controlesCalidad).insert(
            ControlesCalidadCompanion.insert(
              id: controlId,
              entregaLecheId: entregaId,
              temperaturaCelsius: temperaturaCelsius,
              pruebaAlcoholAprobada: pruebaAlcoholAprobada,
              densidad: densidad,
              motivoRechazo: Value(
                motivoRechazo?.trim().isEmpty == true
                    ? null
                    : motivoRechazo?.trim(),
              ),
              observaciones: Value(observacionesCalidad.trim()),
              fechaEvaluacion: now,
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );
      if (declaracionId != null || litrosRechazados > 0) {
        await _db.customStatement('INSERT INTO reparto_recepcion VALUES(?,?,?)',
            [entregaId, declaracionId, litrosRechazados]);
      }
      if (declaracionId == null && origenOrdenoId == null) {
        await _db.customStatement('DELETE FROM borradores_campo WHERE clave=?',
            ['recepcion:$jornadaId:$productorId']);
      }
    });

    return entregaId;
  }

  /// RF07: Actualiza una entrega y su control más reciente conservando `estadoSync = PENDIENTE`.
  @override
  Future<void> actualizarEntrega({
    required String entregaId,
    required String controlId,
    required String jornadaId,
    required String productorId,
    required String recolectorId,
    required String codigoLoteTrazabilidad,
    required double cantidadLitros,
    required String tipoEnvase,
    required EstadoOperativoEntrega estadoOperativo,
    required String observaciones,
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    String? motivoRechazo,
    String observacionesCalidad = '',
  }) async {
    final now = DateTime.now().toUtc();
    final existente = await (_db.select(_db.entregasLeche)
          ..where((t) => t.id.equals(entregaId)))
        .getSingleOrNull();
    final nuevoSyncStatus = existente?.syncStatus == SyncStatus.pendingInsert
        ? SyncStatus.pendingInsert
        : SyncStatus.pendingUpdate;

    await _db.transaction(() async {
      await _validarEditable(entregaId);
      _validarCalidad(estadoOperativo, temperaturaCelsius,
          pruebaAlcoholAprobada, densidad, motivoRechazo);
      if (!cantidadLitros.isFinite ||
          cantidadLitros <= 0 ||
          existente == null) {
        throw const DomainValidationException(
            'Verifica el volumen de la entrega.');
      }
      if (existente.origenOrdenoId != null) {
        final sal = await _db.customSelect(
            'SELECT disponible,productor_id FROM saldo_ordeno WHERE id=?',
            variables: [
              Variable.withString(existente.origenOrdenoId!)
            ]).getSingleOrNull();
        if (sal == null ||
            sal.read<String>('productor_id') != productorId ||
            cantidadLitros >
                sal.read<double>('disponible') +
                    existente.cantidadLitros +
                    0.000001) {
          throw const DomainValidationException(
              'El volumen supera los litros disponibles.');
        }
      }
      if (await (_db.select(_db.controlesCalidad)
                ..where((r) =>
                    r.id.equals(controlId) &
                    r.entregaLecheId.equals(entregaId)))
              .getSingleOrNull() ==
          null) {
        throw const DomainValidationException(
            'El control no corresponde a esa entrega.');
      }
      await (_db.update(_db.entregasLeche)
            ..where((t) => t.id.equals(entregaId)))
          .write(
        EntregasLecheCompanion(
          jornadaId: Value(jornadaId),
          productorId: Value(productorId),
          recolectorId: Value(recolectorId),
          codigoLoteTrazabilidad: Value(codigoLoteTrazabilidad.trim()),
          cantidadLitros: Value(cantidadLitros),
          tipoEnvase: Value(tipoEnvase),
          estadoOperativo: Value(estadoOperativo.valor),
          observaciones: Value(observaciones.trim()),
          estadoSync: Value(EstadoSincronizacion.pendiente.valor),
          syncStatus: Value(nuevoSyncStatus),
          updatedAtMs: Value(now.millisecondsSinceEpoch),
          fechaActualizacion: Value(now),
        ),
      );

      await (_db.update(_db.controlesCalidad)
            ..where((t) => t.id.equals(controlId)))
          .write(
        ControlesCalidadCompanion(
          temperaturaCelsius: Value(temperaturaCelsius),
          pruebaAlcoholAprobada: Value(pruebaAlcoholAprobada),
          densidad: Value(densidad),
          motivoRechazo: Value(
            motivoRechazo?.trim().isEmpty == true
                ? null
                : motivoRechazo?.trim(),
          ),
          observaciones: Value(observacionesCalidad.trim()),
          fechaEvaluacion: Value(now),
          estadoSync: Value(EstadoSincronizacion.pendiente.valor),
          fechaActualizacion: Value(now),
        ),
      );
    });
  }

  /// RF09: Registra un nuevo control de calidad adicional asociado a una entrega
  /// existente y actualiza el estado operativo de la entrega en una transacción.
  @override
  Future<String> registrarControlCalidadAdicional({
    required String entregaId,
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    required EstadoOperativoEntrega nuevoEstadoOperativo,
    String? motivoRechazo,
    String observaciones = '',
  }) async {
    final now = DateTime.now().toUtc();
    final controlId = _uuid.v4();

    await _db.transaction(() async {
      await _validarEditable(entregaId);
      _validarCalidad(nuevoEstadoOperativo, temperaturaCelsius,
          pruebaAlcoholAprobada, densidad, motivoRechazo);
      await _db.into(_db.controlesCalidad).insert(
            ControlesCalidadCompanion.insert(
              id: controlId,
              entregaLecheId: entregaId,
              temperaturaCelsius: temperaturaCelsius,
              pruebaAlcoholAprobada: pruebaAlcoholAprobada,
              densidad: densidad,
              motivoRechazo: Value(
                motivoRechazo?.trim().isEmpty == true
                    ? null
                    : motivoRechazo?.trim(),
              ),
              observaciones: Value(observaciones.trim()),
              fechaEvaluacion: now,
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );

      final existente = await (_db.select(_db.entregasLeche)
            ..where((t) => t.id.equals(entregaId)))
          .getSingleOrNull();
      final nuevoSyncStatus = existente?.syncStatus == SyncStatus.pendingInsert
          ? SyncStatus.pendingInsert
          : SyncStatus.pendingUpdate;

      await (_db.update(_db.entregasLeche)
            ..where((t) => t.id.equals(entregaId)))
          .write(
        EntregasLecheCompanion(
          estadoOperativo: Value(nuevoEstadoOperativo.valor),
          estadoSync: Value(EstadoSincronizacion.pendiente.valor),
          syncStatus: Value(nuevoSyncStatus),
          updatedAtMs: Value(now.millisecondsSinceEpoch),
          fechaActualizacion: Value(now),
        ),
      );
      await _db.customStatement(
          'DELETE FROM borradores_campo WHERE clave=?', ['calidad:$entregaId']);
    });

    return controlId;
  }

  void _validarCalidad(EstadoOperativoEntrega estado, double temperatura,
      bool prueba, double densidad, String? motivo) {
    if (!temperatura.isFinite ||
        !densidad.isFinite ||
        LactoValidators.validateTemperatura(temperatura) != null ||
        LactoValidators.validateDensidad(densidad) != null) {
      throw const DomainValidationException(
          'Revisa la temperatura y la densidad medidas.');
    }
    if (estado == EstadoOperativoEntrega.aceptada &&
        LactoValidators.requiereRechazoObligatorio(
            temperaturaC: temperatura, pruebaAlcoholAprobada: prueba)) {
      throw const DomainValidationException(
          'El control registrado impide aceptar este lote.');
    }
    if (estado == EstadoOperativoEntrega.rechazada &&
        (motivo ?? '').trim().isEmpty) {
      throw const DomainValidationException('Indica el motivo de rechazo.');
    }
  }

  Future<void> _validarEditable(String id) async {
    if ((await _db.customSelect(
            'SELECT 1 FROM reparto_recepcion WHERE entrega_id=? UNION SELECT 1 FROM liquidaciones_entregas WHERE entrega_id=?',
            variables: [
          Variable.withString(id),
          Variable.withString(id)
        ]).get())
        .isNotEmpty) {
      throw const DomainValidationException(
          'Esta recepción ya está vinculada o liquidada.');
    }
  }

  /// RF08 / Actividad 7: Si la entrega nunca se sincronizó (`pendingInsert`),
  /// se elimina físicamente (con `ON DELETE CASCADE`). Si ya existe en servidor
  /// (`synced` o `pendingUpdate`), aplica borrado lógico (`isDeleted = true`,
  /// `syncStatus = pendingDelete`) para propagarlo en el próximo PUSH.
  @override
  Future<void> eliminarEntrega(String entregaId) => _db.transaction(() async {
        await _validarEditable(entregaId);
        final existente = await (_db.select(_db.entregasLeche)
              ..where((t) => t.id.equals(entregaId)))
            .getSingleOrNull();
        if (existente == null) return;

        if (existente.syncStatus == SyncStatus.pendingInsert) {
          await (_db.delete(_db.entregasLeche)
                ..where((t) => t.id.equals(entregaId)))
              .go();
          return;
        }

        final now = DateTime.now().toUtc();
        await (_db.update(_db.entregasLeche)
              ..where((t) => t.id.equals(entregaId)))
            .write(
          EntregasLecheCompanion(
            isDeleted: const Value(true),
            syncStatus: const Value(SyncStatus.pendingDelete),
            estadoSync: Value(EstadoSincronizacion.pendiente.valor),
            updatedAtMs: Value(now.millisecondsSinceEpoch),
            fechaActualizacion: Value(now),
          ),
        );
      });
}
