import 'package:equatable/equatable.dart';

import '../../../domain/repositories/recall_repository.dart';

sealed class ActiveRecallEvent extends Equatable {
  const ActiveRecallEvent();

  @override
  List<Object?> get props => [];
}

class CargarTarjetasRecallEvent extends ActiveRecallEvent {
  const CargarTarjetasRecallEvent();
}

class ActualizarRespuestaUsuarioEvent extends ActiveRecallEvent {
  const ActualizarRespuestaUsuarioEvent(this.respuesta);
  final String respuesta;

  @override
  List<Object?> get props => [respuesta];
}

class AlternarPistaRecallEvent extends ActiveRecallEvent {
  const AlternarPistaRecallEvent();
}

class RevelarRespuestaRecallEvent extends ActiveRecallEvent {
  const RevelarRespuestaRecallEvent();
}

class AutoevaluarTarjetaEvent extends ActiveRecallEvent {
  const AutoevaluarTarjetaEvent(this.resultado);
  final ResultadoAutoevaluacionRecall resultado;

  @override
  List<Object?> get props => [resultado];
}

class ReiniciarSesionRecallEvent extends ActiveRecallEvent {
  const ReiniciarSesionRecallEvent();
}
