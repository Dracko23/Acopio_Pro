import '../../models/entrega_con_calidad.dart';
import '../../repositories/acopio_repository.dart';

/// Caso de uso para eliminar una entrega local (y en cascada sus controles
/// de calidad asociados) devolviendo el listado actualizado.
class EliminarEntregaUseCase {
  const EliminarEntregaUseCase(this._repository);

  final AcopioRepository _repository;

  Future<List<EntregaConCalidad>> call(String entregaId) async {
    await _repository.eliminarEntrega(entregaId);
    return _repository.getEntregasConCalidad();
  }
}
