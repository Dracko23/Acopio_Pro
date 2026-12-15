/// Condición climática de una cuenca lechera de Tarija (riesgo de acidificación).
class CondicionClimaticaCuenca {
  const CondicionClimaticaCuenca({
    required this.cuenca,
    required this.temperaturaAmbienteC,
    required this.humedadRelativaPct,
    required this.riesgoAcidificacion,
    required this.fechaConsultaUtc,
  });

  final String cuenca;
  final double temperaturaAmbienteC;
  final int humedadRelativaPct;

  /// `BAJO`, `MODERADO` o `ALTO` según temperatura ambiente en ruta.
  final String riesgoAcidificacion;
  final DateTime fechaConsultaUtc;
}

/// Contrato en `data/remote/` preparado para consultar clima en cuencas
/// lecheras de Tarija (San Lorenzo, Cercado, Padcaya) en Actividad 7.
abstract interface class ClimaRutaDataSource {
  Future<CondicionClimaticaCuenca?> obtenerClimaCuenca(
    String cuencaTarija, {
    Duration timeout = const Duration(seconds: 5),
  });
}

/// Implementación offline segura mientras no haya API climática conectada.
class OfflineClimaRutaDataSource implements ClimaRutaDataSource {
  const OfflineClimaRutaDataSource();

  @override
  Future<CondicionClimaticaCuenca?> obtenerClimaCuenca(
    String cuencaTarija, {
    Duration timeout = const Duration(seconds: 5),
  }) async =>
      null;
}
