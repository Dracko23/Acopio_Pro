import '../../../core/utils/validators.dart';
import '../../models/entrega_con_calidad.dart';
import '../../models/estado_operativo.dart';
import '../../repositories/acopio_repository.dart';
import '../domain_validation_exception.dart';

class ActualizarEntregaParams {
  const ActualizarEntregaParams({
    required this.entregaId,
    required this.controlId,
    required this.jornadaId,
    required this.productorId,
    required this.recolectorId,
    required this.codigoLoteTrazabilidad,
    required this.cantidadLitros,
    required this.tipoEnvase,
    required this.estadoOperativo,
    required this.observaciones,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    this.motivoRechazo,
    this.observacionesCalidad = '',
  });

  final String entregaId;
  final String controlId;
  final String jornadaId;
  final String productorId;
  final String recolectorId;
  final String codigoLoteTrazabilidad;
  final double cantidadLitros;
  final String tipoEnvase;
  final EstadoOperativoEntrega estadoOperativo;
  final String observaciones;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final String? motivoRechazo;
  final String observacionesCalidad;
}

/// Caso de uso: valida y actualiza una entrega existente conservando
/// `estadoSync = PENDIENTE`.
class ActualizarEntregaUseCase {
  const ActualizarEntregaUseCase(this._repository);

  final AcopioRepository _repository;

  Future<List<EntregaConCalidad>> call(ActualizarEntregaParams params) async {
    final motivoError = params.estadoOperativo == EstadoOperativoEntrega.rechazada &&
            (params.motivoRechazo == null || params.motivoRechazo!.trim().length < 5)
        ? 'Describe la causa verificada del rechazo (mínimo 5 caracteres).'
        : null;
    final error =
        LactoValidators.validateCodigoLote(params.codigoLoteTrazabilidad) ??
            LactoValidators.validateLitros(params.cantidadLitros) ??
            LactoValidators.validateTemperatura(params.temperaturaCelsius) ??
            LactoValidators.validateDensidad(params.densidad) ??
            LactoValidators.validateTipoEnvase(params.tipoEnvase) ??
            motivoError;

    if (error != null) {
      throw DomainValidationException(error);
    }

    await _repository.actualizarEntrega(
      entregaId: params.entregaId,
      controlId: params.controlId,
      jornadaId: params.jornadaId,
      productorId: params.productorId,
      recolectorId: params.recolectorId,
      codigoLoteTrazabilidad: params.codigoLoteTrazabilidad,
      cantidadLitros: params.cantidadLitros,
      tipoEnvase: params.tipoEnvase,
      estadoOperativo: params.estadoOperativo,
      observaciones: params.observaciones,
      temperaturaCelsius: params.temperaturaCelsius,
      pruebaAlcoholAprobada: params.pruebaAlcoholAprobada,
      densidad: params.densidad,
      motivoRechazo: params.motivoRechazo,
      observacionesCalidad: params.observacionesCalidad,
    );
    return _repository.getEntregasConCalidad();
  }
}
