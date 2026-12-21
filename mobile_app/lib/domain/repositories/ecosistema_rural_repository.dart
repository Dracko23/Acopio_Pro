import '../models/comunidad_rural_models.dart';
import '../models/ecosistema_rural_models.dart';

/// Contrato puro de dominio para los 4 nuevos pilares de LactoRuta V4:
/// Comunidad Rural, Asistente Inteligente (consentimiento), Territorio/Clima
/// y Mis Documentos (cumplimiento normativo).
abstract interface class EcosistemaRuralRepository {
  // Preferencias de consentimiento del Asistente Nivel 3 (Opt-in / Opt-out)
  Future<bool> getConsentimientoAnalitica();
  Future<void> setConsentimientoAnalitica(bool autorizado);

  // Comunidad Rural (publicaciones, respuestas, votos, favoritos y moderación)
  Future<List<PublicacionComunidadModel>> getPublicacionesComunidad();

  Future<PublicacionComunidadModel> crearPublicacionComunidad({
    required String titulo,
    required String municipio,
    required String comunidad,
    required CategoriaComunidad categoria,
    required String tipoExplotacion,
    required String especie,
    required String raza,
    required String temporada,
    required String problema,
    required String solucionPropuesta,
    required String resultadoObservado,
    required String autorAlias,
    required ProcedenciaPublicacion procedencia,
  });

  Future<RespuestaComunidadModel> responderPublicacion({
    required String publicacionId,
    required String autorAlias,
    required ProcedenciaPublicacion procedencia,
    required String contenido,
  });

  Future<void> votarUtilPublicacion(String publicacionId);

  Future<void> alternarFavoritoPublicacion(String publicacionId);

  Future<void> reportarPublicacion({
    required String publicacionId,
    required String motivo,
  });

  // Territorio, Clima y Recursos
  Future<List<RegistroRecursoPredioModel>> getRecursosPredio({
    String? productorId,
  });

  Future<RegistroRecursoPredioModel> guardarRecursoPredio({
    required String productorId,
    required String municipio,
    required String comunidad,
    required double areaProductivaHa,
    required String fuenteAgua,
    required EstadoRecursoHidrico estadoAgua,
    required int diasReservaForraje,
    required String cultivosForraje,
    required double reservasAlimentoKg,
    required double costoDieselTransporteBsMes,
    String notas = '',
  });

  Future<List<IncidenciaClimaticaModel>> getIncidenciasClimaticas({
    String? productorId,
  });

  Future<IncidenciaClimaticaModel> registrarIncidenciaClimatica({
    required String productorId,
    required String municipio,
    required String tipo,
    required OrigenInformacionTerritorial origen,
    required String descripcion,
    required double perdidaEstimadaBs,
    bool vigente = true,
  });

  // Mis Documentos (Cumplimiento Normativo)
  Future<List<DocumentoPredioModel>> getDocumentosPredio({String? productorId});

  Future<DocumentoPredioModel> registrarDocumentoPredio({
    required String productorId,
    required String tipoDocumento,
    required String codigoReferencia,
    required String autoridad,
    required EstadoDocumentoPredio estadoDeclarado,
    required DateTime fechaEmisionUtc,
    DateTime? fechaVencimientoUtc,
    String observaciones = '',
  });
}
