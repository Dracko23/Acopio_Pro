// Modelos puros para los Módulos V4:
// - Territorio, Clima y Recursos (agua, forraje, sequía, combustible y pérdidas)
// - Mis Documentos y Cumplimiento Normativo (Ley 1715, 3545, 830, REGENSA, RUNSA, GTLD)
// - Asistente Rural Inteligente (Niveles 1, 2 y 3 con explicabilidad y consentimiento)

enum EstadoRecursoHidrico {
  suficiente('SUFICIENTE', 'Suficiente'),
  ajustado('AJUSTADO', 'Ajustado (racionar)'),
  criticoSequia('CRITICO_SEQUIA', 'Crítico / Sequía');

  const EstadoRecursoHidrico(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static EstadoRecursoHidrico fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final e in values) {
      if (e.codigo == v) return e;
    }
    return EstadoRecursoHidrico.ajustado;
  }
}

enum OrigenInformacionTerritorial {
  informacionOficial('OFICIAL', 'Información oficial'),
  reporteComunitario('COMUNITARIO', 'Reporte comunitario'),
  estimacionAlgoritmica('ALGORITMICO', 'Estimación algorítmica');

  const OrigenInformacionTerritorial(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static OrigenInformacionTerritorial fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final o in values) {
      if (o.codigo == v) return o;
    }
    return OrigenInformacionTerritorial.reporteComunitario;
  }
}

class RegistroRecursoPredioModel {
  const RegistroRecursoPredioModel({
    required this.id,
    required this.productorId,
    required this.municipio,
    required this.comunidad,
    required this.areaProductivaHa,
    required this.fuenteAgua,
    required this.estadoAgua,
    required this.diasReservaForraje,
    required this.cultivosForraje,
    required this.reservasAlimentoKg,
    required this.costoDieselTransporteBsMes,
    required this.fechaUtc,
    this.notas = '',
    this.esDemo = false,
  });

  final String id;
  final String productorId;
  final String municipio;
  final String comunidad;
  final double areaProductivaHa;
  final String fuenteAgua;
  final EstadoRecursoHidrico estadoAgua;
  final int diasReservaForraje;
  final String cultivosForraje;
  final double reservasAlimentoKg;
  final double costoDieselTransporteBsMes;
  final DateTime fechaUtc;
  final String notas;
  final bool esDemo;
}

class IncidenciaClimaticaModel {
  const IncidenciaClimaticaModel({
    required this.id,
    required this.productorId,
    required this.municipio,
    required this.tipo,
    required this.origen,
    required this.descripcion,
    required this.perdidaEstimadaBs,
    required this.fechaEventoUtc,
    required this.vigente,
    this.esDemo = false,
  });

  final String id;
  final String productorId;
  final String municipio;
  final String tipo;
  final OrigenInformacionTerritorial origen;
  final String descripcion;
  final double perdidaEstimadaBs;
  final DateTime fechaEventoUtc;
  final bool vigente;
  final bool esDemo;
}

enum TipoActividadNormativa {
  productorPrimario('PRODUCTOR_PRIMARIO', 'Productor primario'),
  centroAcopio('CENTRO_ACOPIO', 'Centro de acopio'),
  transportista('TRANSPORTISTA', 'Transportista'),
  establecimientoProcesamiento(
    'PROCESAMIENTO',
    'Planta / Quesería procesadora',
  );

  const TipoActividadNormativa(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;
}

class RequisitoNormativoModel {
  const RequisitoNormativoModel({
    required this.documentoRequerido,
    required this.autoridadCompetente,
    required this.fundamentoNormativo,
    required this.requisitosClave,
    required this.fechaConsulta,
    required this.enlaceOficial,
    required this.actividadesAplicables,
    this.notaAclaratoria = '',
  });

  final String documentoRequerido;
  final String autoridadCompetente;
  final String fundamentoNormativo;
  final String requisitosClave;
  final String fechaConsulta;
  final String enlaceOficial;
  final List<TipoActividadNormativa> actividadesAplicables;
  final String notaAclaratoria;
}

enum EstadoDocumentoPredio {
  vigente('VIGENTE', 'Vigente'),
  porVencer('POR_VENCER', 'Por vencer'),
  vencido('VENCIDO', 'Vencido'),
  enTramite('EN_TRAMITE', 'En trámite');

  const EstadoDocumentoPredio(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static EstadoDocumentoPredio fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final e in values) {
      if (e.codigo == v) return e;
    }
    return EstadoDocumentoPredio.enTramite;
  }
}

class DocumentoPredioModel {
  const DocumentoPredioModel({
    required this.id,
    required this.productorId,
    required this.tipoDocumento,
    required this.codigoReferencia,
    required this.autoridad,
    required this.estadoDeclarado,
    required this.fechaEmisionUtc,
    this.fechaVencimientoUtc,
    this.observaciones = '',
    this.esDemo = false,
  });

  final String id;
  final String productorId;
  final String tipoDocumento;
  final String codigoReferencia;
  final String autoridad;
  final EstadoDocumentoPredio estadoDeclarado;
  final DateTime fechaEmisionUtc;
  final DateTime? fechaVencimientoUtc;
  final String observaciones;
  final bool esDemo;

  EstadoDocumentoPredio get estadoCalculado {
    if (estadoDeclarado == EstadoDocumentoPredio.enTramite) {
      return EstadoDocumentoPredio.enTramite;
    }
    if (fechaVencimientoUtc == null) return estadoDeclarado;
    final diasRestantes =
        fechaVencimientoUtc!.difference(DateTime.now().toUtc()).inDays;
    if (diasRestantes < 0) return EstadoDocumentoPredio.vencido;
    if (diasRestantes <= 30) return EstadoDocumentoPredio.porVencer;
    return EstadoDocumentoPredio.vigente;
  }
}

enum NivelRecomendacionRural {
  nivel1Reglas('Nivel 1 · Reglas de finca'),
  nivel2Comunidad('Nivel 2 · Conocimiento comunitario'),
  nivel3Analitica('Nivel 3 · Analítica (con consentimiento)');

  const NivelRecomendacionRural(this.etiqueta);
  final String etiqueta;
}

class RecomendacionRuralModel {
  const RecomendacionRuralModel({
    required this.id,
    required this.nivel,
    required this.titulo,
    required this.mensaje,
    required this.explicacion,
    required this.fuente,
    required this.nivelConfianza,
    required this.fechaActualizacionUtc,
    this.esPrioritaria = false,
  });

  final String id;
  final NivelRecomendacionRural nivel;
  final String titulo;
  final String mensaje;
  final String explicacion;
  final String fuente;
  final String nivelConfianza;
  final DateTime fechaActualizacionUtc;
  final bool esPrioritaria;
}
