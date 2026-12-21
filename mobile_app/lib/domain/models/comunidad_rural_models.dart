/// Modelos puros para el Módulo Comunidad Rural (Conocimiento compartido de Tarija).
/// Sin dependencias de Flutter, Drift ni HTTP.
enum CategoriaComunidad {
  ganaderia('GANADERIA', 'Ganadería'),
  produccionLeche('PRODUCCION_LECHE', 'Producción de leche'),
  alimentacionBovina('ALIMENTACION_BOVINA', 'Alimentación bovina'),
  pasturasForraje('PASTURAS_FORRAJE', 'Pasturas y forraje'),
  aguaRiego('AGUA_RIEGO', 'Agua y riego'),
  sanidadAnimal('SANIDAD_ANIMAL', 'Sanidad animal'),
  reproduccion('REPRODUCCION', 'Reproducción'),
  ordenoHigiene('ORDENO_HIGIENE', 'Ordeño e higiene'),
  calidadLeche('CALIDAD_LECHE', 'Calidad de leche'),
  acopioTransporte('ACOPIO_TRANSPORTE', 'Acopio y transporte'),
  queseriaDerivados('QUESERIA_DERIVADOS', 'Quesería y derivados'),
  costosComercializacion('COSTOS_COMERCIALIZACION', 'Costos y comercialización'),
  tramitesDocumentacion('TRAMITES_DOCUMENTACION', 'Trámites y documentación'),
  agriculturaCultivos('AGRICULTURA_CULTIVOS', 'Agricultura y cultivos');

  const CategoriaComunidad(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static CategoriaComunidad fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final c in values) {
      if (c.codigo == v) return c;
    }
    return CategoriaComunidad.ganaderia;
  }
}

/// Etiqueta obligatoria de procedencia: una experiencia personal nunca se
/// presenta como recomendación veterinaria o normativa oficial.
enum ProcedenciaPublicacion {
  experienciaPersonal('EXPERIENCIA_PERSONAL', 'Experiencia personal'),
  consejoComunitario('CONSEJO_COMUNITARIO', 'Consejo comunitario'),
  contenidoTecnico('CONTENIDO_TECNICO', 'Contenido técnico'),
  validadoProfesional('VALIDADO_PROFESIONAL', 'Validado por profesional'),
  informacionOficial('INFORMACION_OFICIAL', 'Información oficial');

  const ProcedenciaPublicacion(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  bool get esAptaParaRecomendacionComunitaria =>
      this == consejoComunitario ||
      this == contenidoTecnico ||
      this == validadoProfesional ||
      this == informacionOficial;

  static ProcedenciaPublicacion fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final p in values) {
      if (p.codigo == v) return p;
    }
    return ProcedenciaPublicacion.experienciaPersonal;
  }
}

class RespuestaComunidadModel {
  const RespuestaComunidadModel({
    required this.id,
    required this.publicacionId,
    required this.autorAlias,
    required this.procedencia,
    required this.contenido,
    required this.fechaUtc,
    this.esDemo = false,
  });

  final String id;
  final String publicacionId;
  final String autorAlias;
  final ProcedenciaPublicacion procedencia;
  final String contenido;
  final DateTime fechaUtc;
  final bool esDemo;
}

class PublicacionComunidadModel {
  const PublicacionComunidadModel({
    required this.id,
    required this.titulo,
    required this.municipio,
    required this.comunidad,
    required this.categoria,
    required this.tipoExplotacion,
    required this.especie,
    required this.raza,
    required this.temporada,
    required this.problema,
    required this.solucionPropuesta,
    required this.resultadoObservado,
    required this.autorAlias,
    required this.procedencia,
    required this.votosUtiles,
    required this.esFavorito,
    required this.reportadaModeracion,
    this.motivoReporte = '',
    required this.esOcultaPorModeracion,
    required this.fechaUtc,
    this.fotoReferencia = '',
    this.respuestas = const [],
    this.esDemo = false,
  });

  final String id;
  final String titulo;
  final String municipio;
  final String comunidad;
  final CategoriaComunidad categoria;
  final String tipoExplotacion;
  final String especie;
  final String raza;
  final String temporada;
  final String problema;
  final String solucionPropuesta;
  final String resultadoObservado;

  /// Alias comunitario que protege identidad y ubicación exacta del predio.
  final String autorAlias;
  final ProcedenciaPublicacion procedencia;
  final int votosUtiles;
  final bool esFavorito;
  final bool reportadaModeracion;
  final String motivoReporte;
  final bool esOcultaPorModeracion;
  final DateTime fechaUtc;
  final String fotoReferencia;
  final List<RespuestaComunidadModel> respuestas;
  final bool esDemo;
}
