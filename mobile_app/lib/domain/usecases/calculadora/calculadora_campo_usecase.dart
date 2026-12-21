class ResultadoPagoLeche {
  const ResultadoPagoLeche({
    required this.litros,
    required this.precioPorLitroBs,
    required this.bonificacionBs,
    required this.descuentoBs,
  });

  final double litros;
  final double precioPorLitroBs;
  final double bonificacionBs;
  final double descuentoBs;

  double get totalBs =>
      litros * precioPorLitroBs + bonificacionBs - descuentoBs;
}

class ResultadoRendimientoQueso {
  const ResultadoRendimientoQueso({
    required this.litrosLeche,
    required this.litrosPorKilo,
    required this.precioVentaPorKiloBs,
    required this.precioLechePorLitroBs,
  });

  final double litrosLeche;
  final double litrosPorKilo;
  final double precioVentaPorKiloBs;
  final double precioLechePorLitroBs;

  double get kilosEstimados => litrosLeche / litrosPorKilo;
  double get ingresoQuesoBs => kilosEstimados * precioVentaPorKiloBs;
  double get ingresoLecheBs => litrosLeche * precioLechePorLitroBs;
  double get diferenciaBrutaBs => ingresoQuesoBs - ingresoLecheBs;
}

class CalculadoraCampoUseCase {
  const CalculadoraCampoUseCase._();

  static ResultadoPagoLeche calcularPago({
    required double litros,
    required double precioPorLitroBs,
    double bonificacionBs = 0,
    double descuentoBs = 0,
  }) {
    if (litros < 0 ||
        precioPorLitroBs < 0 ||
        bonificacionBs < 0 ||
        descuentoBs < 0) {
      throw ArgumentError('Los montos y litros deben ser cero o mayores.');
    }
    return ResultadoPagoLeche(
      litros: litros,
      precioPorLitroBs: precioPorLitroBs,
      bonificacionBs: bonificacionBs,
      descuentoBs: descuentoBs,
    );
  }

  static ResultadoRendimientoQueso calcularQueso({
    required double litrosLeche,
    required double litrosPorKilo,
    required double precioVentaPorKiloBs,
    required double precioLechePorLitroBs,
  }) {
    if (litrosLeche < 0 ||
        litrosPorKilo <= 0 ||
        precioVentaPorKiloBs < 0 ||
        precioLechePorLitroBs < 0) {
      throw ArgumentError('Revisa litros, rendimiento y precios ingresados.');
    }
    return ResultadoRendimientoQueso(
      litrosLeche: litrosLeche,
      litrosPorKilo: litrosPorKilo,
      precioVentaPorKiloBs: precioVentaPorKiloBs,
      precioLechePorLitroBs: precioLechePorLitroBs,
    );
  }

  static double calcularCostoPorLitro({
    required double costoTotalBs,
    required double litrosProducidos,
  }) {
    if (costoTotalBs < 0 || litrosProducidos <= 0) {
      throw ArgumentError(
          'Ingresa costos no negativos y litros mayores a cero.');
    }
    return costoTotalBs / litrosProducidos;
  }
}
