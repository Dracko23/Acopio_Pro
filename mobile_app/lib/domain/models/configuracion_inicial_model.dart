class ConfiguracionInicialModel {
  const ConfiguracionInicialModel({
    required this.nombreFinca,
    required this.municipio,
    required this.precioReferenciaBs,
    this.productorId,
  });

  final String nombreFinca;
  final String municipio;
  final double precioReferenciaBs;
  final String? productorId;
}
