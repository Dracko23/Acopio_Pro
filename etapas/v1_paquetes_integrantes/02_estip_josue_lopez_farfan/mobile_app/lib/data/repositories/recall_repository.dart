import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/tarjeta_recall_model.dart';
import '../local/app_database.dart';

enum ResultadoAutoevaluacionRecall {
  olvidado('Olvidado'),
  bien('Bien'),
  facil('Fácil');

  const ResultadoAutoevaluacionRecall(this.etiqueta);
  final String etiqueta;
}

class RecallRepository {
  RecallRepository({required AppDatabase database}) : _db = database;

  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<List<TarjetaRecallModel>> getTarjetas() async {
    final rows = await (_db.select(_db.tarjetasVerificacionCalidad)
          ..orderBy([
            (t) => OrderingTerm.asc(t.nivelDominio),
            (t) => OrderingTerm.asc(t.categoria),
          ]))
        .get();

    return rows
        .map(
          (r) => TarjetaRecallModel(
            id: r.id,
            categoria: r.categoria,
            pregunta: r.pregunta,
            pista: r.pista,
            respuestaOficial: r.respuestaOficial,
            explicacionCampo: r.explicacionCampo,
            fuente: r.fuente,
            esEjemploDemostracion: r.esEjemploDemostracion,
            nivelDominio: r.nivelDominio,
            vecesRepasada: r.vecesRepasada,
            vecesOlvidada: r.vecesOlvidada,
            ultimoRepasoUtc: r.ultimoRepasoUtc,
          ),
        )
        .toList();
  }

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
          (r) => HistorialVerificacionModel(
            id: r.id,
            tarjetaId: r.tarjetaId,
            categoria: catMap[r.tarjetaId] ?? 'Calidad',
            respuestaUsuario: r.respuestaUsuario,
            autoevaluacion: r.autoevaluacion,
            fechaUtc: r.fechaUtc,
          ),
        )
        .toList();
  }

  Future<TarjetaRecallModel> registrarAutoevaluacion({
    required TarjetaRecallModel tarjeta,
    required String respuestaUsuario,
    required ResultadoAutoevaluacionRecall resultado,
  }) async {
    final now = DateTime.now().toUtc();
    final nuevoDominio = switch (resultado) {
      ResultadoAutoevaluacionRecall.olvidado => 0,
      ResultadoAutoevaluacionRecall.bien =>
        (tarjeta.nivelDominio + 1).clamp(0, 5),
      ResultadoAutoevaluacionRecall.facil =>
        (tarjeta.nivelDominio + 2).clamp(0, 5),
    };
    final nuevasRepasadas = tarjeta.vecesRepasada + 1;
    final nuevasOlvidadas = tarjeta.vecesOlvidada +
        (resultado == ResultadoAutoevaluacionRecall.olvidado ? 1 : 0);

    await _db.transaction(() async {
      await (_db.update(_db.tarjetasVerificacionCalidad)
            ..where((t) => t.id.equals(tarjeta.id)))
          .write(
        TarjetasVerificacionCalidadCompanion(
          nivelDominio: Value(nuevoDominio),
          vecesRepasada: Value(nuevasRepasadas),
          vecesOlvidada: Value(nuevasOlvidadas),
          ultimoRepasoUtc: Value(now),
        ),
      );

      await _db.into(_db.historialVerificacionCalidad).insert(
            HistorialVerificacionCalidadCompanion.insert(
              id: _uuid.v4(),
              tarjetaId: tarjeta.id,
              respuestaUsuario: respuestaUsuario.trim(),
              autoevaluacion: resultado.etiqueta,
              fechaUtc: now,
            ),
          );
    });

    return TarjetaRecallModel(
      id: tarjeta.id,
      categoria: tarjeta.categoria,
      pregunta: tarjeta.pregunta,
      pista: tarjeta.pista,
      respuestaOficial: tarjeta.respuestaOficial,
      explicacionCampo: tarjeta.explicacionCampo,
      fuente: tarjeta.fuente,
      esEjemploDemostracion: tarjeta.esEjemploDemostracion,
      nivelDominio: nuevoDominio,
      vecesRepasada: nuevasRepasadas,
      vecesOlvidada: nuevasOlvidadas,
      ultimoRepasoUtc: now,
    );
  }
}
