import '../models/importacion_planilla_models.dart';

/// Contrato puro de dominio para importar planillas de recolección (CSV/JSON)
/// hacia la tabla real `entregas_leche` en SQLite con `estadoSync = PENDIENTE`.
abstract interface class ImportacionRepository {
  Future<ResumenImportacionPersistida> importarPlanillaRuta({
    required String contenido,
    required String jornadaId,
    required String recolectorId,
  });
}
