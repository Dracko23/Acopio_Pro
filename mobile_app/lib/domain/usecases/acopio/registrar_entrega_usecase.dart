import '../../../core/utils/validators.dart';
import '../../models/entrega_con_calidad.dart';
import '../../models/estado_operativo.dart';
import '../../repositories/acopio_repository.dart';
import '../domain_validation_exception.dart';

/// Parámetros de negocio para registrar una nueva entrega de leche cruda.
class RegistrarEntregaParams {
  const RegistrarEntregaParams({
    required this.jornadaId,
    required this.productorId,
    required this.recolectorId,
    required this.codigoLoteTrazabilidad,
    this.origenOrdenoId,
    this.declaracionId,
    this.litrosRechazados = 0,
    required this.cantidadLitros,
    required this.tipoEnvase,
    required this.estadoOperativo,
    required this.observaciones,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    this.motivoRechazo,
    this.observacionesCalidad = '',
    this.fechaHoraEntrega,
  });

  final String jornadaId;
  final String productorId;
  final String recolectorId;
  final String codigoLoteTrazabilidad;
  final String? origenOrdenoId;
  final String? declaracionId;
  final double litrosRechazados;
  final double cantidadLitros;
  final String tipoEnvase;
  final EstadoOperativoEntrega estadoOperativo;
  final String observaciones;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final String? motivoRechazo;
  final String observacionesCalidad;
  final DateTime? fechaHoraEntrega;
}

/// Caso de uso: valida reglas sanitarias/de volumen, genera lote `LR-TJ-...` si
/// no se proporcionó uno y persiste la entrega con `estadoSync = PENDIENTE`.
class RegistrarEntregaUseCase {
  const RegistrarEntregaUseCase(this._repository);

  final AcopioRepository _repository;

  Future<List<EntregaConCalidad>> call(RegistrarEntregaParams params) async {
    final codigoLote = params.codigoLoteTrazabilidad.trim().isEmpty
        ? await _repository.sugerirSiguienteCodigoLote()
        : params.codigoLoteTrazabilidad.trim();

    final motivoError =
        params.estadoOperativo == EstadoOperativoEntrega.rechazada &&
                (params.motivoRechazo == null ||
                    params.motivoRechazo!.trim().length < 5)
            ? 'Describe la causa verificada del rechazo (mínimo 5 caracteres).'
            : null;
    final error = LactoValidators.validateCodigoLote(codigoLote) ??
        LactoValidators.validateLitros(params.cantidadLitros) ??
        LactoValidators.validateTemperatura(params.temperaturaCelsius) ??
        LactoValidators.validateDensidad(params.densidad) ??
        LactoValidators.validateTipoEnvase(params.tipoEnvase) ??
        motivoError;

    if (error != null) {
      throw DomainValidationException(error);
    }

    await _repository.crearEntrega(
      jornadaId: params.jornadaId,
      productorId: params.productorId,
      recolectorId: params.recolectorId,
      codigoLoteTrazabilidad: codigoLote,
      origenOrdenoId: params.origenOrdenoId,
      declaracionId: params.declaracionId,
      litrosRechazados: params.litrosRechazados,
      cantidadLitros: params.cantidadLitros,
      tipoEnvase: params.tipoEnvase,
      estadoOperativo: params.estadoOperativo,
      observaciones: params.observaciones,
      temperaturaCelsius: params.temperaturaCelsius,
      pruebaAlcoholAprobada: params.pruebaAlcoholAprobada,
      densidad: params.densidad,
      motivoRechazo: params.motivoRechazo,
      observacionesCalidad: params.observacionesCalidad,
      fechaHoraEntrega: params.fechaHoraEntrega,
    );
    return _repository.getEntregasConCalidad();
  }
}
