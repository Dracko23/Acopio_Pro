import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/validators.dart';
import '../../../data/repositories/recall_repository.dart';
import 'active_recall_event.dart';
import 'active_recall_state.dart';

class ActiveRecallBloc extends Bloc<ActiveRecallEvent, ActiveRecallState> {
  ActiveRecallBloc({required RecallRepository repository})
      : _repository = repository,
        super(const ActiveRecallState()) {
    on<CargarTarjetasRecallEvent>(_onCargar);
    on<ActualizarRespuestaUsuarioEvent>(_onActualizarRespuesta);
    on<AlternarPistaRecallEvent>(_onAlternarPista);
    on<RevelarRespuestaRecallEvent>(_onRevelarRespuesta);
    on<AutoevaluarTarjetaEvent>(_onAutoevaluar);
    on<ReiniciarSesionRecallEvent>(_onReiniciar);
  }

  final RecallRepository _repository;

  Future<void> _onCargar(
    CargarTarjetasRecallEvent event,
    Emitter<ActiveRecallState> emit,
  ) async {
    emit(state.copyWith(
      cargando: true,
      clearError: true,
      clearSavedMessage: true,
    ));
    try {
      final tarjetas = await _repository.getTarjetas();
      final historial = await _repository.getHistorialReciente();
      emit(ActiveRecallState(
        cargando: false,
        tarjetas: tarjetas,
        historialReciente: historial,
        indiceActual: 0,
        fase: tarjetas.isEmpty ? RecallFase.completada : RecallFase.oculta,
      ));
    } catch (_) {
      emit(state.copyWith(
        cargando: false,
        errorMessage:
            'No se pudieron cargar las situaciones de verificación operativa.',
      ));
    }
  }

  void _onActualizarRespuesta(
    ActualizarRespuestaUsuarioEvent event,
    Emitter<ActiveRecallState> emit,
  ) {
    if (state.fase != RecallFase.oculta) return;
    emit(state.copyWith(respuestaUsuario: event.respuesta, clearError: true));
  }

  void _onAlternarPista(
    AlternarPistaRecallEvent event,
    Emitter<ActiveRecallState> emit,
  ) {
    if (state.fase != RecallFase.oculta) return;
    emit(state.copyWith(mostrarPista: !state.mostrarPista));
  }

  void _onRevelarRespuesta(
    RevelarRespuestaRecallEvent event,
    Emitter<ActiveRecallState> emit,
  ) {
    if (state.fase != RecallFase.oculta) return;
    if (!LactoValidators.puedeRevelarRecall(state.respuestaUsuario)) {
      emit(state.copyWith(
        errorMessage:
            'Escribe primero tu respuesta (al menos 2 caracteres) antes de revelar el criterio.',
      ));
      return;
    }
    emit(state.copyWith(fase: RecallFase.revelada, clearError: true));
  }

  Future<void> _onAutoevaluar(
    AutoevaluarTarjetaEvent event,
    Emitter<ActiveRecallState> emit,
  ) async {
    final actual = state.tarjetaActual;
    if (actual == null || state.fase != RecallFase.revelada) return;

    try {
      final actualizada = await _repository.registrarAutoevaluacion(
        tarjeta: actual,
        respuestaUsuario: state.respuestaUsuario,
        resultado: event.resultado,
      );
      final historial = await _repository.getHistorialReciente();

      final listaActualizada = List.of(state.tarjetas);
      listaActualizada[state.indiceActual] = actualizada;

      final siguiente = state.indiceActual + 1;
      final completada = siguiente >= listaActualizada.length;

      emit(state.copyWith(
        tarjetas: listaActualizada,
        historialReciente: historial,
        indiceActual: completada ? state.indiceActual : siguiente,
        fase: completada ? RecallFase.completada : RecallFase.oculta,
        respuestaUsuario: '',
        mostrarPista: false,
        repasadasEnSesion: state.repasadasEnSesion + 1,
        olvidadasEnSesion: state.olvidadasEnSesion +
            (event.resultado == ResultadoAutoevaluacionRecall.olvidado ? 1 : 0),
        ultimoMensajeGuardado:
            'Ejercicio registrado como «${event.resultado.etiqueta}» (dominio ${actualizada.nivelDominio}/5).',
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        errorMessage: 'No se pudo guardar el resultado del ejercicio en SQLite.',
      ));
    }
  }

  Future<void> _onReiniciar(
    ReiniciarSesionRecallEvent event,
    Emitter<ActiveRecallState> emit,
  ) async {
    add(const CargarTarjetasRecallEvent());
  }
}
