enum TipoOperacion { finca, centroAcopio, queseria, combinado }

extension TipoOperacionLabel on TipoOperacion {
  String get etiqueta => switch (this) {
        TipoOperacion.finca => 'Finca productora',
        TipoOperacion.centroAcopio => 'Recolector o centro de acopio',
        TipoOperacion.queseria => 'Quesería',
        TipoOperacion.combinado => 'Operación combinada',
      };
}

class ConfiguracionInicialModel {
  const ConfiguracionInicialModel({
    required this.nombreFinca,
    required this.municipio,
    this.precioReferenciaBs,
    this.tipoOperacion = TipoOperacion.finca,
    this.productorId,
  });

  final String nombreFinca;
  final String municipio;
  final double? precioReferenciaBs;
  final TipoOperacion tipoOperacion;
  final String? productorId;
}
