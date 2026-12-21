/// Modelos puros para el Perfil 4: «Aprende y comienza» (sin requerir datos previos).
class GuiaGanaderaModel {
  const GuiaGanaderaModel({
    required this.numero,
    required this.titulo,
    required this.categoria,
    required this.resumen,
    required this.pasosClave,
    required this.fuenteReferencial,
    required this.fechaRevision,
    this.esContenidoSanitario = false,
  });

  final int numero;
  final String titulo;
  final String categoria;
  final String resumen;
  final List<String> pasosClave;
  final String fuenteReferencial;
  final String fechaRevision;
  final bool esContenidoSanitario;
}

class TerminoGlosarioModel {
  const TerminoGlosarioModel({
    required this.termino,
    required this.definicion,
    required this.ejemploEnCampo,
  });

  final String termino;
  final String definicion;
  final String ejemploEnCampo;
}

class ResultadoSimuladorInicio {
  const ResultadoSimuladorInicio({
    required this.inversionInicialEstimadaBs,
    required this.litrosMensualesEstimados,
    required this.ingresosMensualesEstimadosBs,
    required this.gastosMensualesEstimadosBs,
    required this.resultadoMensualEstimadoBs,
    required this.costoPorLitroEstimadoBs,
    this.mesesPuntoEquilibrio,
  });

  final double inversionInicialEstimadaBs;
  final double litrosMensualesEstimados;
  final double ingresosMensualesEstimadosBs;
  final double gastosMensualesEstimadosBs;
  final double resultadoMensualEstimadoBs;
  final double costoPorLitroEstimadoBs;

  /// Null si el resultado mensual no es positivo (no recupera inversión).
  final double? mesesPuntoEquilibrio;

  bool get esRentable => resultadoMensualEstimadoBs > 0;
}
