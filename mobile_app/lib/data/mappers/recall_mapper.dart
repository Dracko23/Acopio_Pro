import '../../domain/models/tarjeta_recall_model.dart';
import '../local/app_database.dart';

/// Mappers explícitos entre filas Drift (SQLite) y entidades puras de dominio
/// para el módulo de Verificación Operativa de Calidad (Active Recall).
extension TarjetaVerificacionRowMapper on TarjetaVerificacionRow {
  TarjetaRecallModel toDomain() {
    return TarjetaRecallModel(
      id: id,
      categoria: categoria,
      pregunta: pregunta,
      pista: pista,
      respuestaOficial: respuestaOficial,
      explicacionCampo: explicacionCampo,
      fuente: fuente,
      esEjemploDemostracion: esEjemploDemostracion,
      nivelDominio: nivelDominio,
      vecesRepasada: vecesRepasada,
      vecesOlvidada: vecesOlvidada,
      ultimoRepasoUtc: ultimoRepasoUtc,
    );
  }
}

extension HistorialVerificacionRowMapper on HistorialVerificacionRow {
  HistorialVerificacionModel toDomain({required String categoria}) {
    return HistorialVerificacionModel(
      id: id,
      tarjetaId: tarjetaId,
      categoria: categoria,
      respuestaUsuario: respuestaUsuario,
      autoevaluacion: autoevaluacion,
      fechaUtc: fechaUtc,
    );
  }
}
