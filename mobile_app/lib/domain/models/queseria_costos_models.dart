/// Enrutamiento inteligente de la leche según cadena de frío y prueba de alcohol 72°
/// adaptado a la operación del Valle Central de Tarija (EBA San Lorenzo, PIL Tarija, Queserías).
enum DestinoLecheTarija {
  plantaIndustrial('Planta Industrial (EBA/PIL)'),
  queseriaArtesanal('Quesería Artesanal'),
  rechazada('Rechazada');

  const DestinoLecheTarija(this.etiqueta);
  final String etiqueta;
}

/// Productos lácteos derivados típicos del Valle Central y Chaco tarijeño.
enum ProductoDerivadoLacteo {
  quesoCriollo(
    nombre: 'Queso Criollo Prensado',
    descripcionRendimiento: '9,0 L/kg',
    litrosPorUnidad: 9.0,
    factorRendimiento: 1.0 / 9.0,
    precioVentaDefectoBs: 42.0,
    costoInsumosPorLitroBs: 0.35,
    generaSuero: true,
    unidad: 'kg',
  ),
  quesoChaqueno(
    nombre: 'Queso Chaqueño Maduro',
    descripcionRendimiento: '9,8 L/kg',
    litrosPorUnidad: 9.8,
    factorRendimiento: 1.0 / 9.8,
    precioVentaDefectoBs: 44.0,
    costoInsumosPorLitroBs: 0.42,
    generaSuero: true,
    unidad: 'kg',
  ),
  yogurtNatural(
    nombre: 'Yogurt Natural Batido',
    descripcionRendimiento: '1,05 L/L',
    litrosPorUnidad: 1.0 / 1.05,
    factorRendimiento: 1.05,
    precioVentaDefectoBs: 14.0,
    costoInsumosPorLitroBs: 2.40,
    generaSuero: false,
    unidad: 'L',
  );

  const ProductoDerivadoLacteo({
    required this.nombre,
    required this.descripcionRendimiento,
    required this.litrosPorUnidad,
    required this.factorRendimiento,
    required this.precioVentaDefectoBs,
    required this.costoInsumosPorLitroBs,
    required this.generaSuero,
    required this.unidad,
  });

  final String nombre;
  final String descripcionRendimiento;
  final double litrosPorUnidad;
  final double factorRendimiento;
  final double precioVentaDefectoBs;
  final double costoInsumosPorLitroBs;
  final bool generaSuero;
  final String unidad;
}

/// Resultado económico y técnico de transformar leche cruda en queso o yogurt.
class ResultadoCalculoQueseria {
  const ResultadoCalculoQueseria({
    required this.producto,
    required this.litrosEntrada,
    required this.cantidadObtenida,
    required this.unidad,
    required this.litrosSuero,
    required this.ingresoBrutoBs,
    required this.costoInsumosBs,
    required this.gananciaNetaBs,
    required this.ingresoLecheCrudaBs,
    required this.gananciaExtraVsCrudaBs,
    required this.precioLecheCrudaRefBs,
  });

  final ProductoDerivadoLacteo producto;
  final double litrosEntrada;
  final double cantidadObtenida;
  final String unidad;
  final double litrosSuero;
  final double ingresoBrutoBs;
  final double costoInsumosBs;
  final double gananciaNetaBs;
  final double ingresoLecheCrudaBs;
  final double gananciaExtraVsCrudaBs;
  final double precioLecheCrudaRefBs;
}

/// Resultado del simulador de costos de producción por litro en Tarija (Bs/L).
class ResultadoCostoLitro {
  const ResultadoCostoLitro({
    required this.gastoTotalVacaDiaBs,
    required this.litrosPorVacaDia,
    required this.costoPorLitroBs,
    required this.precioPlantaBs,
    required this.margenNetoPorLitroBs,
  });

  final double gastoTotalVacaDiaBs;
  final double litrosPorVacaDia;
  final double costoPorLitroBs;
  final double precioPlantaBs;
  final double margenNetoPorLitroBs;

  bool get estaEnPerdida => margenNetoPorLitroBs < 0;
  bool get margenAjustado =>
      margenNetoPorLitroBs >= 0 && margenNetoPorLitroBs < 0.50;
}

/// Registro persistido en bitácora local SQLite de lotes transformados a queso/yogurt.
class LoteTransformacionModel {
  const LoteTransformacionModel({
    required this.id,
    required this.fechaUtc,
    required this.productoNombre,
    required this.litrosUsados,
    required this.cantidadObtenida,
    required this.unidad,
    required this.ingresoBrutoBs,
    required this.costoInsumosBs,
    required this.gananciaNetaBs,
    required this.gananciaExtraVsCrudaBs,
    this.estadoSync = 'PENDIENTE',
  });

  final String id;
  final DateTime fechaUtc;
  final String productoNombre;
  final double litrosUsados;
  final double cantidadObtenida;
  final String unidad;
  final double ingresoBrutoBs;
  final double costoInsumosBs;
  final double gananciaNetaBs;
  final double gananciaExtraVsCrudaBs;
  final String estadoSync;
}
