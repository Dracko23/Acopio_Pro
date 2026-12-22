import 'perfil_usuario.dart';

/// Catálogo configurable de compradores y criterios de recepción en Tarija.
/// Los precios y criterios son editables y deben validarse con el comprador en campo.
class CatalogoCompradorModel {
  const CatalogoCompradorModel({
    required this.id,
    required this.nombre,
    required this.tarifaReferenciaBs,
    required this.criteriosCalidad,
    required this.notaValidacion,
    this.activo = true,
    this.esDemo = false,
  });

  final String id;
  final String nombre;
  final double tarifaReferenciaBs;
  final List<String> criteriosCalidad;
  final String notaValidacion;
  final bool activo;
  final bool esDemo;
}

enum TurnoOrdeno {
  manana('MANANA', 'Mañana'),
  tarde('TARDE', 'Tarde');

  const TurnoOrdeno(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static TurnoOrdeno fromCodigo(String raw) =>
      raw.toUpperCase() == 'TARDE' ? TurnoOrdeno.tarde : TurnoOrdeno.manana;
}

enum DestinoOrdeno {
  porAsignar('POR_ASIGNAR', 'Por asignar'),
  entregaPlanta('ENTREGA_PLANTA', 'Entrega a acopiador / planta'),
  queseriaPropia('QUESERIA_PROPIA', 'Quesería propia'),
  consumoTerneros('CONSUMO_TERNEROS', 'Consumo familiar / terneros');

  const DestinoOrdeno(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static DestinoOrdeno fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final d in values) {
      if (d.codigo == v) return d;
    }
    return DestinoOrdeno.porAsignar;
  }
}

class RegistroOrdenoModel {
  const RegistroOrdenoModel({
    required this.id,
    required this.productorId,
    required this.fechaUtc,
    required this.turno,
    required this.litros,
    this.disponible,
    required this.vacasEnOrdeno,
    required this.destino,
    this.observaciones = '',
    this.esDemo = false,
  });

  final String id;
  final String productorId;
  final DateTime fechaUtc;
  final TurnoOrdeno turno;
  final double litros;
  final double? disponible;
  double get libres => (disponible ?? litros).clamp(0.0, litros);
  final int vacasEnOrdeno;
  final DestinoOrdeno destino;
  final String observaciones;
  final bool esDemo;
}

enum EstadoProductivoAnimal {
  enOrdeno('EN_ORDENO', 'En ordeño'),
  seca('SECA', 'Seca'),
  terneraVaquilla('TERNERA_VAQUILLA', 'Ternera / Vaquilla'),
  macho('MACHO', 'Macho');

  const EstadoProductivoAnimal(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static EstadoProductivoAnimal fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final e in values) {
      if (e.codigo == v) return e;
    }
    return EstadoProductivoAnimal.enOrdeno;
  }
}

class AnimalHatoModel {
  const AnimalHatoModel({
    required this.id,
    required this.productorId,
    required this.codigoIdentificacion,
    required this.nombre,
    required this.raza,
    required this.fechaNacimientoUtc,
    this.sexo = '',
    this.nacimientoExacto = false,
    required this.estadoProductivo,
    this.produccionIndividualLitros,
    this.totalPartos = 0,
    this.notas = '',
    this.esDemo = false,
  });

  final String id;
  final String productorId;
  final String codigoIdentificacion;
  final String nombre;
  final String raza;
  final DateTime fechaNacimientoUtc;
  final String sexo;
  final bool nacimientoExacto;
  final EstadoProductivoAnimal estadoProductivo;
  final double? produccionIndividualLitros;
  final int totalPartos;
  final String notas;
  final bool esDemo;

  String get edadTexto {
    final dias = DateTime.now().toUtc().difference(fechaNacimientoUtc).inDays;
    if (dias < 0) return 'Recién nacida';
    final anios = dias ~/ 365;
    final meses = (dias % 365) ~/ 30;
    if (anios == 0) return '$meses mes${meses == 1 ? '' : 'es'}';
    if (meses == 0) return '$anios año${anios == 1 ? '' : 's'}';
    return '$anios a $meses m';
  }
}

enum TipoEventoSanitario {
  parto('PARTO', 'Parto'),
  vacunacion('VACUNACION', 'Vacunación'),
  desparasitacion('DESPARASITACION', 'Desparasitación'),
  tratamiento('TRATAMIENTO', 'Tratamiento'),
  controlVeterinario('CONTROL_VET', 'Control veterinario'),
  mastitisCmt('MASTITIS_CMT', 'Control mastitis / CMT');

  const TipoEventoSanitario(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static TipoEventoSanitario fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final t in values) {
      if (t.codigo == v) return t;
    }
    return TipoEventoSanitario.controlVeterinario;
  }
}

class EventoSanitarioModel {
  const EventoSanitarioModel({
    required this.id,
    required this.animalId,
    required this.animalNombre,
    required this.productorId,
    required this.tipo,
    required this.fechaUtc,
    this.proximoEventoUtc,
    required this.descripcion,
    this.realizado = true,
    this.esDemo = false,
  });

  final String id;
  final String animalId;
  final String animalNombre;
  final String productorId;
  final TipoEventoSanitario tipo;
  final DateTime fechaUtc;
  final DateTime? proximoEventoUtc;
  final String descripcion;
  final bool realizado;
  final bool esDemo;
}

enum CategoriaGastoGanadero {
  alimentoBalanceado('ALIMENTO_BALANCEADO', 'Alimento balanceado'),
  forraje('FORRAJE', 'Forraje'),
  pasturas('PASTURAS', 'Pasturas'),
  medicamentos('MEDICAMENTOS', 'Medicamentos'),
  veterinario('VETERINARIO', 'Veterinario'),
  manoDeObra('MANO_DE_OBRA', 'Mano de obra'),
  transporte('TRANSPORTE', 'Transporte'),
  reproduccion('REPRODUCCION', 'Reproducción'),
  mantenimiento('MANTENIMIENTO', 'Mantenimiento'),
  otros('OTROS', 'Otros');

  const CategoriaGastoGanadero(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static CategoriaGastoGanadero fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final c in values) {
      if (c.codigo == v) return c;
    }
    return CategoriaGastoGanadero.otros;
  }
}

class GastoGanaderoModel {
  const GastoGanaderoModel({
    required this.id,
    required this.productorId,
    required this.fechaUtc,
    required this.categoria,
    required this.descripcion,
    required this.montoBs,
    this.esDemo = false,
  });

  final String id;
  final String productorId;
  final DateTime fechaUtc;
  final CategoriaGastoGanadero categoria;
  final String descripcion;
  final double montoBs;
  final bool esDemo;
}

enum EstadoLiquidacion {
  pendienteLiquidacion('PENDIENTE_LIQUIDACION', 'Pendiente de liquidación'),
  liquidado('LIQUIDADO', 'Liquidada · pendiente de pago'),
  pagadoParcialmente('PAGADO_PARCIAL', 'Pago parcial'),
  pagado('PAGADO', 'Pagada'),
  observado('OBSERVADO', 'Observada'),
  anulada('ANULADA', 'Anulada');

  const EstadoLiquidacion(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static EstadoLiquidacion fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final e in values) {
      if (e.codigo == v) return e;
    }
    return EstadoLiquidacion.pendienteLiquidacion;
  }
}

class MovimientoPagoModel {
  const MovimientoPagoModel({
    required this.id,
    required this.liquidacionId,
    required this.fechaPagoUtc,
    required this.montoBs,
    required this.metodoPago,
    required this.referenciaComprobante,
    required this.registradoPorPerfil,
    this.esDemo = false,
  });

  final String id;
  final String liquidacionId;
  final DateTime fechaPagoUtc;
  final double montoBs;
  final String metodoPago;
  final String referenciaComprobante;
  final PerfilUsuario registradoPorPerfil;
  final bool esDemo;
}

class LiquidacionEntregaModel {
  const LiquidacionEntregaModel({
    required this.id,
    required this.entregaId,
    required this.productorId,
    required this.productorNombre,
    required this.compradorId,
    required this.compradorNombre,
    required this.fechaEntregaUtc,
    required this.litros,
    required this.precioPactadoBs,
    required this.descuentosBs,
    required this.totalEsperadoBs,
    required this.estado,
    required this.movimientos,
    this.comprobanteLocal = '',
    this.observaciones = '',
    this.esDemo = false,
  });

  final String id;
  final String entregaId;
  final String productorId;
  final String productorNombre;
  final String compradorId;
  final String compradorNombre;
  final DateTime fechaEntregaUtc;
  final double litros;
  final double precioPactadoBs;
  final double descuentosBs;
  final double totalEsperadoBs;
  final EstadoLiquidacion estado;
  final List<MovimientoPagoModel> movimientos;
  final String comprobanteLocal;
  final String observaciones;
  final bool esDemo;

  int get totalEsperadoCentavos => (totalEsperadoBs * 100).round();

  int get totalPagadoCentavos =>
      movimientos.fold<int>(0, (acc, m) => acc + (m.montoBs * 100).round());

  int get saldoPendienteCentavos {
    if (estado == EstadoLiquidacion.anulada) return 0;
    final restante = totalEsperadoCentavos - totalPagadoCentavos;
    return restante < 0 ? 0 : restante;
  }

  /// Fuente única de verdad para el estado económico visible (separa
  /// liquidación confirmada sin pagos de una entrega aún sin liquidar).
  EstadoLiquidacion get estadoEfectivo {
    if (estado == EstadoLiquidacion.anulada) return EstadoLiquidacion.anulada;
    if (estado == EstadoLiquidacion.observado) {
      return EstadoLiquidacion.observado;
    }
    if (estado == EstadoLiquidacion.pendienteLiquidacion) {
      return EstadoLiquidacion.pendienteLiquidacion;
    }
    if (totalEsperadoCentavos > 0 && saldoPendienteCentavos == 0) {
      return EstadoLiquidacion.pagado;
    }
    if (totalPagadoCentavos > 0) return EstadoLiquidacion.pagadoParcialmente;
    return EstadoLiquidacion.liquidado;
  }

  bool get esConfirmada =>
      estado != EstadoLiquidacion.pendienteLiquidacion &&
      estado != EstadoLiquidacion.anulada;

  double get totalPagadoBs => totalPagadoCentavos / 100.0;

  double get saldoPendienteBs => saldoPendienteCentavos / 100.0;

  DateTime? get fechaUltimoPagoUtc =>
      movimientos.isEmpty ? null : movimientos.first.fechaPagoUtc;

  int get diasDesdeEntrega {
    final diff = DateTime.now().toUtc().difference(fechaEntregaUtc).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get estaPagadaTotalmente =>
      estadoEfectivo == EstadoLiquidacion.pagado && saldoPendienteCentavos == 0;
}

enum TipoDerivadoLacteo {
  quesoCriollo('QUESO_CRIOLLO', 'Queso criollo', 'kg', 9.0),
  quesoFresco('QUESO_FRESCO', 'Queso fresco', 'kg', 7.5),
  yogurt('YOGURT', 'Yogurt artesanal', 'L', 0.95),
  dulceDeLeche('DULCE_DE_LECHE', 'Dulce de leche', 'kg', 3.2);

  const TipoDerivadoLacteo(
    this.codigo,
    this.etiqueta,
    this.unidad,
    this.rendimientoRefLitrosPorUnidad,
  );

  final String codigo;
  final String etiqueta;
  final String unidad;
  final double rendimientoRefLitrosPorUnidad;

  static TipoDerivadoLacteo fromCodigo(String raw) {
    final v = raw.toUpperCase();
    for (final t in values) {
      if (t.codigo == v) return t;
    }
    return TipoDerivadoLacteo.quesoCriollo;
  }
}

class ElaboracionQueseriaModel {
  const ElaboracionQueseriaModel({
    required this.id,
    required this.fechaUtc,
    required this.producto,
    required this.litrosLecheUsados,
    required this.cantidadObtenida,
    required this.unidad,
    required this.costoLecheBs,
    required this.costoCuajoCultivosBs,
    required this.costoSalIngredientesBs,
    required this.costoEnvasesBs,
    required this.costoManoObraBs,
    required this.costoEnergiaGasBs,
    required this.mermasCantidad,
    required this.inventarioDisponible,
    required this.precioVentaUnitarioBs,
    required this.rendimientoConfigurado,
    this.notas = '',
    this.esDemo = false,
  });

  final String id;
  final DateTime fechaUtc;
  final TipoDerivadoLacteo producto;
  final double litrosLecheUsados;
  final double cantidadObtenida;
  final String unidad;
  final double costoLecheBs;
  final double costoCuajoCultivosBs;
  final double costoSalIngredientesBs;
  final double costoEnvasesBs;
  final double costoManoObraBs;
  final double costoEnergiaGasBs;
  final double mermasCantidad;
  final double inventarioDisponible;
  final double precioVentaUnitarioBs;
  final double rendimientoConfigurado;
  final String notas;
  final bool esDemo;

  double get cantidadVendible =>
      (cantidadObtenida - mermasCantidad).clamp(0.0, double.infinity);

  double get costoTotalBs =>
      costoLecheBs +
      costoCuajoCultivosBs +
      costoSalIngredientesBs +
      costoEnvasesBs +
      costoManoObraBs +
      costoEnergiaGasBs;

  double get costoUnitarioBs =>
      cantidadVendible <= 0 ? 0.0 : costoTotalBs / cantidadVendible;

  double get rendimientoRealLitrosPorUnidad =>
      cantidadObtenida <= 0 ? 0.0 : litrosLecheUsados / cantidadObtenida;

  double get ingresoEstimadoBs => cantidadVendible * precioVentaUnitarioBs;

  double get margenUnitarioBs => precioVentaUnitarioBs - costoUnitarioBs;

  double get margenEstimadoBs => ingresoEstimadoBs - costoTotalBs;

  double get resultadoLoteBs => margenEstimadoBs;
}

class VisitaRutaAcopiadorModel {
  const VisitaRutaAcopiadorModel({
    required this.id,
    required this.productorId,
    required this.fechaLlegadaUtc,
    this.notas = '',
    this.esDemo = false,
  });

  final String id;
  final String productorId;
  final DateTime fechaLlegadaUtc;
  final String notas;
  final bool esDemo;
}

/// Estado económico del productor diferenciando datos registrados vs. estimaciones.
class ResumenEconomicoProductor {
  const ResumenEconomicoProductor({
    required this.litrosProducidosHoy,
    required this.litrosEntregadosHoy,
    required this.litrosConservadosHoy,
    required this.litrosProducidosMes,
    required this.dineroEstimadoProduccionBs,
    required this.dineroPendienteCobroBs,
    required this.diasMayorAntiguedadDeuda,
    required this.gastosRegistradosBs,
    required this.gananciaBrutaEstimadaBs,
    required this.resultadoNetoEstimadoBs,
    this.costoRealPorLitroRegistradoBs,
  });

  final double litrosProducidosHoy;
  final double litrosEntregadosHoy;
  final double litrosConservadosHoy;
  final double litrosProducidosMes;
  final double dineroEstimadoProduccionBs;
  final double dineroPendienteCobroBs;
  final int diasMayorAntiguedadDeuda;
  final double gastosRegistradosBs;
  final double gananciaBrutaEstimadaBs;
  final double resultadoNetoEstimadoBs;

  /// Null si no existen litros producidos registrados en el período.
  final double? costoRealPorLitroRegistradoBs;

  bool get tieneCostoRegistrado =>
      costoRealPorLitroRegistradoBs != null && gastosRegistradosBs > 0;
}

class ConfiguracionPerfilModel {
  const ConfiguracionPerfilModel({
    required this.perfilActivo,
    required this.modoOperacion,
    this.productorActivoId,
  });

  final PerfilUsuario perfilActivo;
  final ModoOperacion modoOperacion;
  final String? productorActivoId;
}
