import '../../repositories/sincronizacion_repository.dart';

/// Caso de uso de dominio para despachar los lotes pendientes en SQLite hacia
/// el servidor central de planta manteniendo resiliencia ante cortes de señal.
class SincronizarPendientesUseCase {
  const SincronizarPendientesUseCase(this._repository);

  final SincronizacionRepository _repository;

  Future<EstadoSincronizacionCola> call() {
    return _repository.sincronizarPendientes();
  }
}
