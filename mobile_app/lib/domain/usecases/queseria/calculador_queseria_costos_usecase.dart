import '../../models/queseria_costos_models.dart';

/// Reglas puras de dominio agro-lechero y quesero para el Valle Central de Tarija.
///
/// Sin dependencias de Flutter, SQLite ni HTTP.
class CalculadorQueseriaCostosUseCase {
  const CalculadorQueseriaCostosUseCase._();

  /// Tarifa de referencia negociada post-desregulación (abril 2026) con plantas
  /// de Tarija (EBA San Lorenzo, PIL Tarija, Prolac) en Bolivianos por litro.
  static const double tarifaNegociadaPlantaBs = 4.20;

  /// Enrutamiento sanitario inteligente según cadena de frío y prueba de alcohol 72°:
  /// - `<= 6.0 °C` y alcohol OK -> **Planta Industrial (EBA/PIL)**
  /// - `6.1 – 9.5 °C` y alcohol OK -> **Quesería Artesanal** (evita pérdida total)
  /// - `> 9.5 °C` o alcohol coagulado -> **Rechazada**
  static DestinoLecheTarija determinarDestino({
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
  }) {
    if (!pruebaAlcoholAprobada || temperaturaCelsius > 9.5) {
      return DestinoLecheTarija.rechazada;
    }
    if (temperaturaCelsius > 6.0) {
      return DestinoLecheTarija.queseriaArtesanal;
    }
    return DestinoLecheTarija.plantaIndustrial;
  }

  /// Calcula el monto estimado a liquidar en Bolivianos (Bs.).
  static double calcularMontoLiquidacionBs({
    required double litros,
    required DestinoLecheTarija destino,
    double tarifaPlantaBs = tarifaNegociadaPlantaBs,
  }) {
    if (litros <= 0 || destino == DestinoLecheTarija.rechazada) return 0.0;
    // La leche derivada a quesería artesanal mantiene valor base (~90 % o transformación)
    final tarifaAplicada = destino == DestinoLecheTarija.plantaIndustrial
        ? tarifaPlantaBs
        : tarifaPlantaBs * 0.90;
    return double.parse((litros * tarifaAplicada).toStringAsFixed(2));
  }

  /// Factor de rendimiento quesero según raza del hato tarijeño (sólidos/grasa).
  static double factorRazaQueso(String raza) {
    final r = raza.toLowerCase();
    if (r.contains('jersey')) return 1.12; // Mayor grasa y sólidos totales (~8,0 L/kg)
    if (r.contains('pardo')) return 1.06; // Excelente caseína para queso
    if (r.contains('criollo')) return 1.03;
    return 1.00; // Holstein estándar (~9,0 L/kg)
  }

  /// Calcula rendimiento y rentabilidad de transformar leche en Queso o Yogurt.
  static ResultadoCalculoQueseria calcularTransformacion({
    required double litrosDisponibles,
    required ProductoDerivadoLacteo producto,
    required double precioVentaUnitarioBs,
    String razaHato = 'Holstein',
    double precioLecheCrudaRefBs = tarifaNegociadaPlantaBs,
  }) {
    final litros = litrosDisponibles < 0 ? 0.0 : litrosDisponibles;
    final ajusteRaza =
        producto.generaSuero ? factorRazaQueso(razaHato) : 1.0;

    final cantidadObtenida = litros * producto.factorRendimiento * ajusteRaza;
    // En quesería, ~85 % del volumen inicial queda como suero útil para porcinos/ricota
    final litrosSuero = producto.generaSuero ? litros * 0.85 : 0.0;
    final ingresoBrutoBs = cantidadObtenida * precioVentaUnitarioBs;
    final costoInsumosBs = litros * producto.costoInsumosPorLitroBs;
    final gananciaNetaBs = ingresoBrutoBs - costoInsumosBs;
    final ingresoLecheCrudaBs = litros * precioLecheCrudaRefBs;
    final gananciaExtraVsCrudaBs = gananciaNetaBs - ingresoLecheCrudaBs;

    return ResultadoCalculoQueseria(
      producto: producto,
      litrosEntrada: double.parse(litros.toStringAsFixed(1)),
      cantidadObtenida: double.parse(cantidadObtenida.toStringAsFixed(2)),
      unidad: producto.unidad,
      litrosSuero: double.parse(litrosSuero.toStringAsFixed(1)),
      ingresoBrutoBs: double.parse(ingresoBrutoBs.toStringAsFixed(2)),
      costoInsumosBs: double.parse(costoInsumosBs.toStringAsFixed(2)),
      gananciaNetaBs: double.parse(gananciaNetaBs.toStringAsFixed(2)),
      ingresoLecheCrudaBs: double.parse(ingresoLecheCrudaBs.toStringAsFixed(2)),
      gananciaExtraVsCrudaBs:
          double.parse(gananciaExtraVsCrudaBs.toStringAsFixed(2)),
      precioLecheCrudaRefBs: precioLecheCrudaRefBs,
    );
  }

  /// Calcula el costo real de producción por litro (Bs/L) y el margen frente al
  /// precio pagado por la planta industrial.
  static ResultadoCostoLitro calcularCostoPorLitro({
    required double costoForrajeDiaBs,
    required double costoBalanceadoDiaBs,
    required double costoSanidadSalesDiaBs,
    required double costoManoObraServiciosDiaBs,
    required double litrosPorVacaDia,
    required double precioPlantaBs,
  }) {
    final gastoTotal = costoForrajeDiaBs +
        costoBalanceadoDiaBs +
        costoSanidadSalesDiaBs +
        costoManoObraServiciosDiaBs;
    final litrosSeguros = litrosPorVacaDia <= 0.5 ? 0.5 : litrosPorVacaDia;
    final costoPorLitro = gastoTotal / litrosSeguros;
    final margen = precioPlantaBs - costoPorLitro;

    return ResultadoCostoLitro(
      gastoTotalVacaDiaBs: double.parse(gastoTotal.toStringAsFixed(2)),
      litrosPorVacaDia: double.parse(litrosSeguros.toStringAsFixed(1)),
      costoPorLitroBs: double.parse(costoPorLitro.toStringAsFixed(2)),
      precioPlantaBs: double.parse(precioPlantaBs.toStringAsFixed(2)),
      margenNetoPorLitroBs: double.parse(margen.toStringAsFixed(2)),
    );
  }
}
