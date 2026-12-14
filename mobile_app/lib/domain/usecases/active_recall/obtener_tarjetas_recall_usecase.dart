import '../../models/tarjeta_recall_model.dart';
import '../../repositories/recall_repository.dart';

/// Instantánea de tarjetas e historial reciente para el módulo Active Recall.
class RecallSnapshot {
  const RecallSnapshot({
    required this.tarjetas,
    required this.historialReciente,
  });

  final List<TarjetaRecallModel> tarjetas;
  final List<HistorialVerificacionModel> historialReciente;
}

/// Caso de uso que recupera las tarjetas de verificación operativa de calidad
/// ordenadas por dominio junto con el historial reciente de repasos.
class ObtenerTarjetasRecallUseCase {
  const ObtenerTarjetasRecallUseCase(this._repository);

  final RecallRepository _repository;

  Future<RecallSnapshot> call({int limiteHistorial = 10}) async {
    final tarjetas = await _repository.getTarjetas();
    final historial = await _repository.getHistorialReciente(
      limite: limiteHistorial,
    );
    return RecallSnapshot(
      tarjetas: tarjetas,
      historialReciente: historial,
    );
  }
}
