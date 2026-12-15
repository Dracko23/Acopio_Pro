import '../models/queseria_costos_models.dart';

/// Contrato puro de dominio para la bitácora local offline de transformación a
/// queso criollo, queso chaqueño y yogurt artesanal.
abstract interface class QueseriaRepository {
  Future<List<LoteTransformacionModel>> getBitacoraTransformacion();

  Future<LoteTransformacionModel> guardarLoteTransformacion(
    ResultadoCalculoQueseria calculo,
  );
}
