import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/lote_generator.dart';
import '../../domain/models/estado_sincronizacion.dart';
import '../../domain/models/importacion_planilla_models.dart';
import '../../domain/repositories/importacion_repository.dart';
import '../../domain/usecases/importacion/importar_planilla_ruta_usecase.dart';
import '../local/app_database.dart';

/// Servicio de infraestructura que valida planillas de recolección en
/// `Isolate.run()` y persiste atómicamente las entregas válidas en SQLite
/// (`entregas_leche` + `controles_calidad`) con `estadoSync = 'PENDIENTE'`.
class ImportacionPlanillaService implements ImportacionRepository {
  ImportacionPlanillaService({
    required AppDatabase database,
    ImportarPlanillaRutaUseCase useCase = const ImportarPlanillaRutaUseCase(),
  })  : _db = database,
        _useCase = useCase;

  final AppDatabase _db;
  final ImportarPlanillaRutaUseCase _useCase;
  static const _uuid = Uuid();

  @override
  Future<ResumenImportacionPersistida> importarPlanillaRuta({
    required String contenido,
    required String jornadaId,
    required String recolectorId,
  }) async {
    final productores = await _db.select(_db.productores).get();
    final productoresPorCodigo = <String, String>{
      for (final p in productores) p.codigoProductor.toUpperCase(): p.id,
    };

    // Fase CPU aislada: parseo y validación de planilla en otro núcleo
    final validacion = await _useCase.validarEnSegundoPlano(
      ParametrosValidacionPlanilla(
        contenido: contenido,
        productoresPorCodigo: productoresPorCodigo,
      ),
    );

    if (validacion.validas.isEmpty) {
      return ResumenImportacionPersistida(
        entregasGuardadas: 0,
        incidencias: validacion.incidencias,
        totalLitrosValidos: 0.0,
        tiempoProcesamientoMs: validacion.tiempoProcesamientoMs,
      );
    }

    // Calcular correlativo base de lote para hoy (LR-TJ-YYYYMMDD-NNN)
    final hoy = DateTime.now();
    final prefijo =
        'LR-TJ-${hoy.year.toString().padLeft(4, '0')}${hoy.month.toString().padLeft(2, '0')}${hoy.day.toString().padLeft(2, '0')}-';
    final entregasExistentes = await _db.select(_db.entregasLeche).get();
    var maxCorr = 0;
    for (final e in entregasExistentes) {
      if (e.codigoLoteTrazabilidad.startsWith(prefijo)) {
        final sufijo = int.tryParse(
              e.codigoLoteTrazabilidad.substring(prefijo.length),
            ) ??
            0;
        if (sufijo > maxCorr) maxCorr = sufijo;
      }
    }

    final nowUtc = DateTime.now().toUtc();

    // Fase E/S: transacción atómica batch en tablas reales de SQLite
    await _db.transaction(() async {
      await _db.batch((batch) {
        final nuevasEntregas = <EntregasLecheCompanion>[];
        final nuevosControles = <ControlesCalidadCompanion>[];

        for (var i = 0; i < validacion.validas.length; i++) {
          final fila = validacion.validas[i];
          final entregaId = _uuid.v4();
          final controlId = _uuid.v4();
          final codigoLote = LoteGenerator.generarCodigoLote(
            fecha: hoy,
            correlativo: maxCorr + i + 1,
          );
          final marcaTiempo = nowUtc.add(Duration(milliseconds: i));

          nuevasEntregas.add(
            EntregasLecheCompanion.insert(
              id: entregaId,
              jornadaId: jornadaId,
              productorId: fila.productorId,
              recolectorId: recolectorId,
              codigoLoteTrazabilidad: codigoLote,
              fechaHoraEntrega: marcaTiempo,
              cantidadLitros: fila.cantidadLitros,
              tipoEnvase: fila.tipoEnvase,
              estadoOperativo: Value(fila.estadoOperativo.valor),
              observaciones: Value(fila.observaciones),
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              syncStatus: const Value(SyncStatus.pendingInsert),
              updatedAtMs: Value(marcaTiempo.millisecondsSinceEpoch),
              isDeleted: const Value(false),
              fechaCreacion: Value(marcaTiempo),
              fechaActualizacion: Value(marcaTiempo),
            ),
          );

          nuevosControles.add(
            ControlesCalidadCompanion.insert(
              id: controlId,
              entregaLecheId: entregaId,
              temperaturaCelsius: fila.temperaturaCelsius,
              pruebaAlcoholAprobada: fila.pruebaAlcoholAprobada,
              densidad: fila.densidad,
              motivoRechazo: Value(fila.motivoRechazo),
              observaciones: Value(fila.observaciones),
              fechaEvaluacion: marcaTiempo,
              estadoSync: Value(EstadoSincronizacion.pendiente.valor),
              fechaCreacion: Value(marcaTiempo),
              fechaActualizacion: Value(marcaTiempo),
            ),
          );
        }

        batch.insertAll(_db.entregasLeche, nuevasEntregas);
        batch.insertAll(_db.controlesCalidad, nuevosControles);
      });
    });

    return ResumenImportacionPersistida(
      entregasGuardadas: validacion.validas.length,
      incidencias: validacion.incidencias,
      totalLitrosValidos: validacion.totalLitrosValidos,
      tiempoProcesamientoMs: validacion.tiempoProcesamientoMs,
    );
  }
}
