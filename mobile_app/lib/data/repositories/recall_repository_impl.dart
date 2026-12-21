import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/tarjeta_recall_model.dart';
import '../../domain/repositories/recall_repository.dart';
import '../local/app_database.dart';
import '../mappers/recall_mapper.dart';

/// Implementación SQLite/Drift del contrato puro [RecallRepository].
class RecallRepositoryImpl implements RecallRepository {
  RecallRepositoryImpl({required AppDatabase database}) : _db = database;

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<List<TarjetaRecallModel>> getTarjetas() async {
    if (await (_db.select(_db.tarjetasVerificacionCalidad)..limit(1))
            .getSingleOrNull() ==
        null) {
      await _db.transaction(() async {
        for (final t in const [
          (
            'lr09-1',
            'Acopio',
            'Llegan 25 L y se rechazan 2 L. ¿Cuántos litros se pagan?',
            'Resta los litros rechazados.',
            '23 L',
            '25 − 2 = 23 litros aceptados.'
          ),
          (
            'lr09-2',
            'Cobros',
            'Te deben Bs 115 y pagan Bs 50. ¿Cuánto queda por cobrar?',
            'Descuenta el abono.',
            'Bs 65',
            '115 − 50 = 65 bolivianos pendientes.'
          ),
          (
            'lr09-3',
            'Ordeño',
            'Ordeñaste 30 L y entregaste 25 L. ¿Cuánto queda en la finca?',
            'Resta lo entregado.',
            '5 L',
            '30 − 25 = 5 litros disponibles.'
          )
        ]) {
          await _db.customStatement(
              'INSERT OR IGNORE INTO tarjetas_verificacion_calidad (id,categoria,pregunta,pista,respuesta_oficial,explicacion_campo,fuente,es_ejemplo_demostracion) VALUES(?,?,?,?,?,?,?,0)',
              [
                t.$1,
                t.$2,
                t.$3,
                t.$4,
                t.$5,
                t.$6,
                'Ejercicio de práctica · LactoRuta'
              ]);
        }
      });
    }
    final rows = await (_db.select(_db.tarjetasVerificacionCalidad)
          ..orderBy([
            (t) => OrderingTerm.asc(t.nivelDominio),
            (t) => OrderingTerm.asc(t.categoria),
          ]))
        .get();

    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<List<HistorialVerificacionModel>> getHistorialReciente({
    int limite = 10,
  }) async {
    final rows = await (_db.select(_db.historialVerificacionCalidad)
          ..orderBy([(t) => OrderingTerm.desc(t.fechaUtc)])
          ..limit(limite))
        .get();
    final tarjetas = await _db.select(_db.tarjetasVerificacionCalidad).get();
    final catMap = {for (final t in tarjetas) t.id: t.categoria};

    return rows
        .map(
          (r) => r.toDomain(
            categoria: catMap[r.tarjetaId] ?? 'Calidad',
          ),
        )
        .toList();
  }

  @override
  Future<TarjetaRecallModel> guardarEvaluacionTarjeta({
    required TarjetaRecallModel tarjetaActualizada,
    required String respuestaUsuario,
    required ResultadoAutoevaluacionRecall resultado,
    required DateTime fechaUtc,
  }) async {
    await _db.transaction(() async {
      await (_db.update(_db.tarjetasVerificacionCalidad)
            ..where((t) => t.id.equals(tarjetaActualizada.id)))
          .write(
        TarjetasVerificacionCalidadCompanion(
          nivelDominio: Value(tarjetaActualizada.nivelDominio),
          vecesRepasada: Value(tarjetaActualizada.vecesRepasada),
          vecesOlvidada: Value(tarjetaActualizada.vecesOlvidada),
          ultimoRepasoUtc: Value(fechaUtc),
        ),
      );

      await _db.into(_db.historialVerificacionCalidad).insert(
            HistorialVerificacionCalidadCompanion.insert(
              id: _uuid.v4(),
              tarjetaId: tarjetaActualizada.id,
              respuestaUsuario: respuestaUsuario.trim(),
              autoevaluacion: resultado.etiqueta,
              fechaUtc: fechaUtc,
            ),
          );
    });

    return tarjetaActualizada;
  }
}
