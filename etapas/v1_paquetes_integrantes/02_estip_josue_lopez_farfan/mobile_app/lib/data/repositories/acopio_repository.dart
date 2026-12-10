import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/lote_generator.dart';
import '../../domain/models/entrega_con_calidad.dart';
import '../../domain/models/estado_operativo.dart';
import '../../domain/models/estado_sincronizacion.dart';
import '../local/app_database.dart';

/// Repositorio local (SQLite / Drift) para LactoRuta Tarija.
///
/// Concentra todas las lecturas y escrituras persistentes sin exponer SQL a la
/// interfaz gráfica.
class AcopioRepository {
  AcopioRepository({required AppDatabase database}) : _db = database;

  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<List<CentroAcopioModel>> getCentrosAcopio() async {
    final rows = await (_db.select(_db.centrosAcopio)
          ..orderBy([(t) => OrderingTerm.asc(t.nombreCentro)]))
        .get();
    return rows
        .map(
          (c) => CentroAcopioModel(
            id: c.id,
            nombreCentro: c.nombreCentro,
            ubicacion: c.ubicacion,
            capacidadLitros: c.capacidadLitros,
            temperaturaObjetivoC: c.temperaturaObjetivoC,
          ),
        )
        .toList();
  }

  Future<List<RutaAcopioModel>> getRutas() async {
    final rows = await (_db.select(_db.rutasAcopio)
          ..orderBy([(t) => OrderingTerm.asc(t.nombreRuta)]))
        .get();
    return rows
        .map(
          (r) => RutaAcopioModel(
            id: r.id,
            centroAcopioId: r.centroAcopioId,
            nombreRuta: r.nombreRuta,
            zonaCobertura: r.zonaCobertura,
            diaRecoleccion: r.diaRecoleccion,
          ),
        )
        .toList();
  }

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
          (j) => JornadaModel(
            id: j.id,
            rutaAcopioId: j.rutaAcopioId,
            centroAcopioId: j.centroAcopioId,
            recolectorId: j.recolectorId,
            fechaJornada: j.fechaJornada,
            turno: j.turno,
            estadoJornada: j.estadoJornada,
            rutaNombre: rutaMap[j.rutaAcopioId]?.nombreRuta ?? 'Ruta',
            centroNombre:
                centroMap[j.centroAcopioId]?.nombreCentro ?? 'Centro de acopio',
            recolectorNombre:
                recMap[j.recolectorId]?.nombreCompleto ?? 'Recolector',
          ),
        )
        .toList();
  }

  Future<List<ProductorModel>> getProductores() async {
    final rows = await (_db.select(_db.productores)
          ..orderBy([(t) => OrderingTerm.asc(t.nombreCompleto)]))
        .get();
    final rutas = await _db.select(_db.rutasAcopio).get();
    final rutaMap = {for (final r in rutas) r.id: r};

    return rows
        .map(
          (p) => ProductorModel(
            id: p.id,
            rutaAcopioId: p.rutaAcopioId,
            codigoProductor: p.codigoProductor,
            nombreCompleto: p.nombreCompleto,
            documentoIdentidad: p.documentoIdentidad,
            telefono: p.telefono,
            comunidad: p.comunidad,
            rutaNombre: rutaMap[p.rutaAcopioId]?.nombreRuta ?? 'Ruta',
            estadoSync: EstadoSincronizacion.fromString(p.estadoSync),
          ),
        )
        .toList();
  }

  Future<List<RecolectorModel>> getRecolectores() async {
    final rows = await (_db.select(_db.recolectores)
          ..orderBy([(t) => OrderingTerm.asc(t.nombreCompleto)]))
        .get();
    return rows
        .map(
          (r) => RecolectorModel(
            id: r.id,
            nombreCompleto: r.nombreCompleto,
            codigoVehiculoRuta: r.codigoVehiculoRuta,
            rol: r.rol,
          ),
        )
        .toList();
  }

  /// RF01: Registra un productor localmente en SQLite con `estadoSync = PENDIENTE`.
  Future<ProductorModel> crearProductorLocal({
    required String rutaAcopioId,
    required String nombreCompleto,
    required String comunidad,
    required String documentoIdentidad,
    String telefono = '',
  }) async {
    final existentes = await _db.select(_db.productores).get();
    final correlativo = (existentes.length + 1).toString().padLeft(3, '0');
    final id = _uuid.v4();
    final codigo = 'PROD-LR-$correlativo';
    final now = DateTime.now().toUtc();

    final rutas = await _db.select(_db.rutasAcopio).get();
    final ruta = rutas.where((r) => r.id == rutaAcopioId).firstOrNull;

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
            fechaCreacion: Value(now),
            fechaActualizacion: Value(now),
          ),
        );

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
    );
  }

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

  /// RF04 / RF10: Obtiene entregas con su historial completo de controles de calidad.
  Future<List<EntregaConCalidad>> getEntregasConCalidad() async {
    final entregas = await (_db.select(_db.entregasLeche)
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

    final prodMap = {for (final p in productores) p.id: p};
    final rutaMap = {for (final r in rutas) r.id: r};
    final recMap = {for (final r in recolectores) r.id: r};
    final jornadaMap = {for (final j in jornadas) j.id: j};
    final centroMap = {for (final c in centros) c.id: c};

    final ctlListaMap = <String, List<ControlCalidadModel>>{};
    for (final c in controles) {
      ctlListaMap.putIfAbsent(c.entregaLecheId, () => []).add(
            ControlCalidadModel(
              id: c.id,
              entregaLecheId: c.entregaLecheId,
              temperaturaCelsius: c.temperaturaCelsius,
              pruebaAlcoholAprobada: c.pruebaAlcoholAprobada,
              densidad: c.densidad,
              motivoRechazo: c.motivoRechazo,
              observaciones: c.observaciones,
              fechaEvaluacion: c.fechaEvaluacion,
              estadoSync: EstadoSincronizacion.fromString(c.estadoSync),
            ),
          );
    }

    final resultado = <EntregaConCalidad>[];
    for (final e in entregas) {
      final prod = prodMap[e.productorId];
      final jornada = jornadaMap[e.jornadaId];
      final ruta = jornada != null
          ? rutaMap[jornada.rutaAcopioId]
          : (prod != null ? rutaMap[prod.rutaAcopioId] : null);
      final centro =
          jornada != null ? centroMap[jornada.centroAcopioId] : null;
      final rec = recMap[e.recolectorId];
      final listaControles = ctlListaMap[e.id] ?? const [];
      if (prod == null || listaControles.isEmpty) continue;

      resultado.add(
        EntregaConCalidad(
          id: e.id,
          jornadaId: e.jornadaId,
          productorId: e.productorId,
          recolectorId: e.recolectorId,
          codigoLoteTrazabilidad: e.codigoLoteTrazabilidad,
          fechaHoraEntrega: e.fechaHoraEntrega,
          cantidadLitros: e.cantidadLitros,
          tipoEnvase: e.tipoEnvase,
          estadoOperativo: EstadoOperativoEntrega.fromString(e.estadoOperativo),
          observaciones: e.observaciones,
          estadoSync: EstadoSincronizacion.fromString(e.estadoSync),
          fechaCreacion: e.fechaCreacion,
          fechaActualizacion: e.fechaActualizacion,
          productorNombre: prod.nombreCompleto,
          productorCodigo: prod.codigoProductor,
          comunidad: prod.comunidad,
          rutaNombre: ruta?.nombreRuta ?? 'Ruta sin asignar',
          centroAcopioNombre:
              centro?.nombreCentro ?? 'Centro Comunitario San Lorenzo',
          turnoJornada: jornada?.turno ?? 'Madrugada',
          recolectorNombre: rec?.nombreCompleto ?? 'Recolector asignado',
          controlCalidad: listaControles.first,
          controlesCalidad: listaControles,
        ),
      );
    }
    return resultado;
  }

  /// RF03: Crea una entrega y su control de calidad inicial en transacción SQLite.
  Future<String> crearEntrega({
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
    DateTime? fechaHoraEntrega,
  }) async {
    final now = (fechaHoraEntrega ?? DateTime.now()).toUtc();
    final entregaId = _uuid.v4();
    final controlId = _uuid.v4();

    await _db.transaction(() async {
      await _db.into(_db.entregasLeche).insert(
            EntregasLecheCompanion.insert(
              id: entregaId,
              jornadaId: jornadaId,
              productorId: productorId,
              recolectorId: recolectorId,
              codigoLoteTrazabilidad: codigoLoteTrazabilidad.trim(),
              fechaHoraEntrega: now,
              cantidadLitros: cantidadLitros,
              tipoEnvase: tipoEnvase,
              estadoOperativo: Value(estadoOperativo.valor),
              observaciones: Value(observaciones.trim()),
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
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
    });

    return entregaId;
  }

  /// RF07: Actualiza una entrega y su control más reciente conservando `estadoSync = PENDIENTE`.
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

    await _db.transaction(() async {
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

      await (_db.update(_db.entregasLeche)
            ..where((t) => t.id.equals(entregaId)))
          .write(
        EntregasLecheCompanion(
          estadoOperativo: Value(nuevoEstadoOperativo.valor),
          estadoSync: Value(EstadoSincronizacion.pendiente.valor),
          fechaActualizacion: Value(now),
        ),
      );
    });

    return controlId;
  }

  /// RF08: Elimina la entrega y, por composición `ON DELETE CASCADE`, sus
  /// controles de calidad y detalles asociados.
  Future<void> eliminarEntrega(String entregaId) async {
    await (_db.delete(_db.entregasLeche)..where((t) => t.id.equals(entregaId)))
        .go();
  }
}
