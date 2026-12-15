import '../../models/tarjeta_recall_model.dart';
import '../../repositories/recall_repository.dart';

/// Parámetros para evaluar el recuerdo del operario sobre una tarjeta.
class EvaluarRecuerdoParams {
  const EvaluarRecuerdoParams({
    required this.tarjeta,
    required this.respuestaUsuario,
    required this.resultado,
  });

  final TarjetaRecallModel tarjeta;
  final String respuestaUsuario;
  final ResultadoAutoevaluacionRecall resultado;
}

/// Resultado de la evaluación: tarjeta con nuevo nivel de dominio e historial.
class EvaluacionRecuerdoResultado {
  const EvaluacionRecuerdoResultado({
    required this.tarjetaActualizada,
    required this.historialReciente,
  });

  final TarjetaRecallModel tarjetaActualizada;
  final List<HistorialVerificacionModel> historialReciente;
}

/// Caso de uso de Active Recall que encapsula la regla pura de dominio para
/// calcular el nuevo nivel de dominio (Olvidado = 0, Bien = +1, Fácil = +2,
/// acotado entre 0 y 5) y delega la persistencia al contrato [RecallRepository].
class EvaluarRecuerdoUseCase {
  const EvaluarRecuerdoUseCase(this._repository);

  final RecallRepository _repository;

  /// Calcula el próximo nivel de dominio sin efectos secundarios (testeable en
  /// aislamiento puro sin base de datos).
  static int calcularNuevoNivelDominio({
    required int nivelActual,
    required ResultadoAutoevaluacionRecall resultado,
  }) {
    return switch (resultado) {
      ResultadoAutoevaluacionRecall.olvidado => 0,
      ResultadoAutoevaluacionRecall.bien => (nivelActual + 1).clamp(0, 5),
      ResultadoAutoevaluacionRecall.facil => (nivelActual + 2).clamp(0, 5),
    };
  }

  Future<EvaluacionRecuerdoResultado> call(
    EvaluarRecuerdoParams params, {
    DateTime? fechaUtc,
    int limiteHistorial = 10,
  }) async {
    final now = (fechaUtc ?? DateTime.now()).toUtc();
    final nuevoDominio = calcularNuevoNivelDominio(
      nivelActual: params.tarjeta.nivelDominio,
      resultado: params.resultado,
    );
    final nuevasRepasadas = params.tarjeta.vecesRepasada + 1;
    final nuevasOlvidadas = params.tarjeta.vecesOlvidada +
        (params.resultado == ResultadoAutoevaluacionRecall.olvidado ? 1 : 0);

    final tarjetaActualizada = TarjetaRecallModel(
      id: params.tarjeta.id,
      categoria: params.tarjeta.categoria,
      pregunta: params.tarjeta.pregunta,
      pista: params.tarjeta.pista,
      respuestaOficial: params.tarjeta.respuestaOficial,
      explicacionCampo: params.tarjeta.explicacionCampo,
      fuente: params.tarjeta.fuente,
      esEjemploDemostracion: params.tarjeta.esEjemploDemostracion,
      nivelDominio: nuevoDominio,
      vecesRepasada: nuevasRepasadas,
      vecesOlvidada: nuevasOlvidadas,
      ultimoRepasoUtc: now,
    );

    final persistida = await _repository.guardarEvaluacionTarjeta(
      tarjetaActualizada: tarjetaActualizada,
      respuestaUsuario: params.respuestaUsuario.trim(),
      resultado: params.resultado,
      fechaUtc: now,
    );
    final historial = await _repository.getHistorialReciente(
      limite: limiteHistorial,
    );

    return EvaluacionRecuerdoResultado(
      tarjetaActualizada: persistida,
      historialReciente: historial,
    );
  }
}
