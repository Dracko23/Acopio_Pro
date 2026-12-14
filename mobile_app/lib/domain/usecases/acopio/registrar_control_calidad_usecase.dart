import '../../../core/utils/validators.dart';
import '../../models/entrega_con_calidad.dart';
import '../../models/estado_operativo.dart';
import '../../repositories/acopio_repository.dart';
import '../domain_validation_exception.dart';

/// Parámetros de entrada para registrar un control de calidad adicional.
class RegistrarControlCalidadParams {
  const RegistrarControlCalidadParams({
    required this.entregaId,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    required this.nuevoEstadoOperativo,
    this.motivoRechazo,
    this.observaciones = '',
  });

  final String entregaId;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final EstadoOperativoEntrega nuevoEstadoOperativo;
  final String? motivoRechazo;
  final String observaciones;
}

/// Caso de uso para registrar un nuevo control de calidad sobre una entrega
/// existente, aplicando validaciones sanitarias antes de persistir.
class RegistrarControlCalidadUseCase {
  const RegistrarControlCalidadUseCase(this._repository);

  final AcopioRepository _repository;

  Future<List<EntregaConCalidad>> call(
    RegistrarControlCalidadParams params,
  ) async {
    final validationError =
        LactoValidators.validateTemperatura(params.temperaturaCelsius) ??
            LactoValidators.validateDensidad(params.densidad) ??
            LactoValidators.validateMotivoRechazo(
              temperaturaC: params.temperaturaCelsius,
              pruebaAlcoholAprobada: params.pruebaAlcoholAprobada,
              motivo: params.motivoRechazo,
              estadoOperativo: params.nuevoEstadoOperativo,
            );

    if (validationError != null) {
      throw DomainValidationException(validationError);
    }

    await _repository.registrarControlCalidadAdicional(
      entregaId: params.entregaId,
      temperaturaCelsius: params.temperaturaCelsius,
      pruebaAlcoholAprobada: params.pruebaAlcoholAprobada,
      densidad: params.densidad,
      nuevoEstadoOperativo: params.nuevoEstadoOperativo,
      motivoRechazo: params.motivoRechazo,
      observaciones: params.observaciones,
    );

    return _repository.getEntregasConCalidad();
  }
}
