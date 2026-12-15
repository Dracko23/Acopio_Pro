import '../models/tarjeta_recall_model.dart';

/// Autoevaluación del operario en el módulo Active Recall.
enum ResultadoAutoevaluacionRecall {
  olvidado('Olvidado'),
  bien('Bien'),
  facil('Fácil');

  const ResultadoAutoevaluacionRecall(this.etiqueta);
  final String etiqueta;
}

/// Contrato puro de dominio para la persistencia de Verificación Operativa
/// de Calidad (Active Recall).
abstract interface class RecallRepository {
  Future<List<TarjetaRecallModel>> getTarjetas();

  Future<List<HistorialVerificacionModel>> getHistorialReciente({
    int limite = 10,
  });

  Future<TarjetaRecallModel> guardarEvaluacionTarjeta({
    required TarjetaRecallModel tarjetaActualizada,
    required String respuestaUsuario,
    required ResultadoAutoevaluacionRecall resultado,
    required DateTime fechaUtc,
  });
}
