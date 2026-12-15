/// Sugerencia estructurada a partir de dictado rápido de campo (Actividad 7).
class SugerenciaDictadoEntrega {
  const SugerenciaDictadoEntrega({
    this.codigoProductor,
    this.cantidadLitros,
    this.temperaturaCelsius,
    this.tipoEnvase,
    this.observaciones = '',
    this.confianza = 0.0,
  });

  final String? codigoProductor;
  final double? cantidadLitros;
  final double? temperaturaCelsius;
  final String? tipoEnvase;
  final String observaciones;
  final double confianza;
}

/// Recomendación sanitaria generada *on-device* sin requerir señal 4G.
class RecomendacionSanitariaLocal {
  const RecomendacionSanitariaLocal({
    required this.nivelRiesgo,
    required this.accionSugerida,
    required this.fundamentoTecnico,
  });

  /// `BAJO`, `MODERADO` o `ALTO`.
  final String nivelRiesgo;
  final String accionSugerida;
  final String fundamentoTecnico;
}

/// Contrato puro preparado para asistencia *on-device* en Actividad 7
/// (dictado rápido de litros/productor y recomendación sanitaria offline).
abstract interface class AsistenteCalidadLocalService {
  Future<RecomendacionSanitariaLocal> evaluarLoteEnCampo({
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    double? temperaturaAmbienteCuencaC,
  });

  Future<SugerenciaDictadoEntrega?> interpretarDictadoNota(
    String textoTranscripcion,
  );
}
