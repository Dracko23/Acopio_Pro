import '../../models/ganaderia_models.dart';
import '../../models/perfil_usuario.dart';
import '../domain_validation_exception.dart';

/// Reglas puras de dominio para ganadería lechera, liquidaciones auditables,
/// control de roles y quesería artesanal (0 dependencias de Flutter/SQLite/HTTP).
class GestionGanaderaUseCases {
  const GestionGanaderaUseCases._();

  static void validarOrdeno({
    required double litros,
    required int vacasEnOrdeno,
  }) {
    if (!litros.isFinite || litros <= 0 || litros > 5000) {
      throw const DomainValidationException(
        'Ingresa una cantidad válida de litros producidos (mayor a 0).',
      );
    }
    if (vacasEnOrdeno < 0 || vacasEnOrdeno > 2000) {
      throw const DomainValidationException(
        'El número de vacas en producción debe ser mayor o igual a 0.',
      );
    }
  }

  static void validarGasto({
    required String descripcion,
    required double montoBs,
  }) {
    if (descripcion.trim().length < 2) {
      throw const DomainValidationException(
        'Describe brevemente el gasto registrado.',
      );
    }
    if (!montoBs.isFinite || montoBs <= 0) {
      throw const DomainValidationException(
        'El monto del gasto debe ser mayor a Bs 0.',
      );
    }
  }

  static void validarAnimal({
    required String codigo,
    required String nombre,
    double? produccionIndividualLitros,
  }) {
    if (codigo.trim().isEmpty || nombre.trim().isEmpty) {
      throw const DomainValidationException(
        'Ingresa el código/arete y el nombre del animal.',
      );
    }
    if (produccionIndividualLitros != null && produccionIndividualLitros < 0) {
      throw const DomainValidationException(
        'La producción individual opcional no puede ser negativa.',
      );
    }
  }

  /// Regla crítica de seguridad y auditoría financiera:
  /// 1) Un acopiador nunca puede modificar una liquidación ya pagada.
  /// 2) Nunca se puede marcar una liquidación como `pagado` sin registrar un movimiento de pago.
  static void validarCambioEstadoLiquidacion({
    required LiquidacionEntregaModel actual,
    required EstadoLiquidacion nuevoEstado,
    required PerfilUsuario perfilSolicitante,
  }) {
    if (perfilSolicitante == PerfilUsuario.acopiador &&
        actual.estaPagadaTotalmente) {
      throw const DomainValidationException(
        'Un acopiador no puede modificar una liquidación que ya fue pagada.',
      );
    }
    if (nuevoEstado == EstadoLiquidacion.pagado &&
        actual.saldoPendienteBs > 0) {
      throw const DomainValidationException(
        'No se puede marcar como pagada sin registrar el movimiento de pago que cubra el saldo.',
      );
    }
  }

  static void validarMovimientoPago({
    required LiquidacionEntregaModel liquidacion,
    required double montoBs,
    required String referenciaComprobante,
    required PerfilUsuario perfilSolicitante,
  }) {
    if (perfilSolicitante == PerfilUsuario.acopiador &&
        liquidacion.estaPagadaTotalmente) {
      throw const DomainValidationException(
        'Un acopiador no puede alterar pagos de una liquidación cerrada.',
      );
    }
    if (!montoBs.isFinite || montoBs <= 0) {
      throw const DomainValidationException(
        'El monto del pago debe ser mayor a Bs 0.',
      );
    }
    if (montoBs > liquidacion.saldoPendienteBs + 0.000001) {
      throw DomainValidationException(
        'El pago (Bs ${montoBs.toStringAsFixed(2)}) supera el saldo pendiente (Bs ${liquidacion.saldoPendienteBs.toStringAsFixed(2)}).',
      );
    }
    if (referenciaComprobante.trim().isEmpty) {
      throw const DomainValidationException(
        'Ingresa un número de recibo o comprobante para respaldar el pago.',
      );
    }
  }

  static void validarElaboracionQueseria({
    required double litrosLecheUsados,
    required double cantidadObtenida,
    required double mermasCantidad,
    required double precioVentaUnitarioBs,
  }) {
    if (litrosLecheUsados <= 0) {
      throw const DomainValidationException(
        'Ingresa los litros de leche utilizados en el lote.',
      );
    }
    if (cantidadObtenida <= 0) {
      throw const DomainValidationException(
        'La cantidad obtenida del lote debe ser mayor a 0.',
      );
    }
    if (mermasCantidad < 0 || mermasCantidad > cantidadObtenida) {
      throw const DomainValidationException(
        'La merma no puede ser negativa ni mayor a la cantidad obtenida.',
      );
    }
    if (precioVentaUnitarioBs <= 0) {
      throw const DomainValidationException(
        'Ingresa un precio de venta unitario válido en Bs.',
      );
    }
  }

  /// Calcula el resumen financiero del productor diferenciando explícitamente
  /// gastos registrados vs. resultados estimados y antigüedad de deudas.
  static ResumenEconomicoProductor calcularResumenProductor({
    required List<RegistroOrdenoModel> ordenos,
    required List<GastoGanaderoModel> gastos,
    required List<LiquidacionEntregaModel> liquidaciones,
    required double tarifaReferenciaBs,
    DateTime? ahoraUtc,
  }) {
    final now = (ahoraUtc ?? DateTime.now().toUtc()).toLocal();
    final inicioMes = DateTime(now.year, now.month, 1);

    bool esHoy(DateTime dt) {
      final l = dt.toLocal();
      return l.year == now.year && l.month == now.month && l.day == now.day;
    }

    bool esMesActual(DateTime dt) {
      final l = dt.toLocal();
      return !l.isBefore(inicioMes) &&
          l.month == now.month &&
          l.year == now.year;
    }

    double litrosHoy = 0;
    double litrosEntregadosHoy = 0;
    double litrosConservadosHoy = 0;
    double litrosMes = 0;

    for (final o in ordenos) {
      if (esHoy(o.fechaUtc)) {
        litrosHoy += o.litros;
        if (o.destino == DestinoOrdeno.entregaPlanta) {
          litrosEntregadosHoy += o.litros;
        } else {
          litrosConservadosHoy += o.litros;
        }
      }
      if (esMesActual(o.fechaUtc)) {
        litrosMes += o.litros;
      }
    }

    int gastosMesCentavos = 0;
    for (final g in gastos) {
      if (esMesActual(g.fechaUtc)) {
        gastosMesCentavos += (g.montoBs * 100).round();
      }
    }

    int pendienteCobroCentavos = 0;
    int mayorDiasDeuda = 0;
    int totalLiquidacionesMesCentavos = 0;

    for (final liq in liquidaciones) {
      if (!liq.esConfirmada) continue;
      if (liq.saldoPendienteCentavos > 0) {
        pendienteCobroCentavos += liq.saldoPendienteCentavos;
        if (liq.diasDesdeEntrega > mayorDiasDeuda) {
          mayorDiasDeuda = liq.diasDesdeEntrega;
        }
      }
      if (esMesActual(liq.fechaEntregaUtc)) {
        totalLiquidacionesMesCentavos += liq.totalEsperadoCentavos;
      }
    }

    final gastosMes = gastosMesCentavos / 100.0;
    final pendienteCobro = pendienteCobroCentavos / 100.0;
    final totalLiquidacionesMes = totalLiquidacionesMesCentavos / 100.0;

    final dineroEstimadoProduccion =
        litrosMes > 0 ? litrosMes * tarifaReferenciaBs : totalLiquidacionesMes;
    final ingresoBaseCalculo = totalLiquidacionesMes > 0
        ? totalLiquidacionesMes
        : dineroEstimadoProduccion;

    final double? costoRealPorLitro =
        (litrosMes > 0 && gastosMes > 0) ? gastosMes / litrosMes : null;

    return ResumenEconomicoProductor(
      litrosProducidosHoy: double.parse(litrosHoy.toStringAsFixed(1)),
      litrosEntregadosHoy: double.parse(litrosEntregadosHoy.toStringAsFixed(1)),
      litrosConservadosHoy:
          double.parse(litrosConservadosHoy.toStringAsFixed(1)),
      litrosProducidosMes: double.parse(litrosMes.toStringAsFixed(1)),
      dineroEstimadoProduccionBs:
          double.parse(dineroEstimadoProduccion.toStringAsFixed(2)),
      dineroPendienteCobroBs: double.parse(pendienteCobro.toStringAsFixed(2)),
      diasMayorAntiguedadDeuda: mayorDiasDeuda,
      gastosRegistradosBs: double.parse(gastosMes.toStringAsFixed(2)),
      gananciaBrutaEstimadaBs:
          double.parse(ingresoBaseCalculo.toStringAsFixed(2)),
      resultadoNetoEstimadoBs:
          double.parse((ingresoBaseCalculo - gastosMes).toStringAsFixed(2)),
      costoRealPorLitroRegistradoBs: costoRealPorLitro == null
          ? null
          : double.parse(costoRealPorLitro.toStringAsFixed(2)),
    );
  }
}
