import 'package:equatable/equatable.dart';

import '../../../core/utils/validators.dart';
import '../../../domain/models/tarjeta_recall_model.dart';

enum RecallFase { oculta, revelada, completada }

class ActiveRecallState extends Equatable {
  const ActiveRecallState({
    this.cargando = false,
    this.tarjetas = const [],
    this.historialReciente = const [],
    this.indiceActual = 0,
    this.fase = RecallFase.oculta,
    this.respuestaUsuario = '',
    this.mostrarPista = false,
    this.repasadasEnSesion = 0,
    this.olvidadasEnSesion = 0,
    this.ultimoMensajeGuardado,
    this.errorMessage,
  });

  final bool cargando;
  final List<TarjetaRecallModel> tarjetas;
  final List<HistorialVerificacionModel> historialReciente;
  final int indiceActual;
  final RecallFase fase;
  final String respuestaUsuario;
  final bool mostrarPista;
  final int repasadasEnSesion;
  final int olvidadasEnSesion;
  final String? ultimoMensajeGuardado;
  final String? errorMessage;

  TarjetaRecallModel? get tarjetaActual {
    if (tarjetas.isEmpty || indiceActual >= tarjetas.length) return null;
    return tarjetas[indiceActual];
  }

  bool get puedeRevelar =>
      fase == RecallFase.oculta &&
      LactoValidators.puedeRevelarRecall(respuestaUsuario);

  double get progreso {
    if (tarjetas.isEmpty) return 0;
    if (fase == RecallFase.completada) return 1.0;
    return indiceActual / tarjetas.length;
  }

  int get tarjetasDominadas => tarjetas.where((t) => t.dominada).length;

  int get tarjetasRepasadas =>
      tarjetas.where((t) => t.vecesRepasada > 0).length;

  int get totalRepasosAcumulados =>
      tarjetas.fold(0, (acc, t) => acc + t.vecesRepasada);

  double get porcentajeDominio {
    if (tarjetas.isEmpty) return 0;
    final puntos = tarjetas.fold<int>(0, (acc, t) => acc + t.nivelDominio);
    return puntos / (tarjetas.length * 5);
  }

  ActiveRecallState copyWith({
    bool? cargando,
    List<TarjetaRecallModel>? tarjetas,
    List<HistorialVerificacionModel>? historialReciente,
    int? indiceActual,
    RecallFase? fase,
    String? respuestaUsuario,
    bool? mostrarPista,
    int? repasadasEnSesion,
    int? olvidadasEnSesion,
    String? ultimoMensajeGuardado,
    String? errorMessage,
    bool clearError = false,
    bool clearSavedMessage = false,
  }) {
    return ActiveRecallState(
      cargando: cargando ?? this.cargando,
      tarjetas: tarjetas ?? this.tarjetas,
      historialReciente: historialReciente ?? this.historialReciente,
      indiceActual: indiceActual ?? this.indiceActual,
      fase: fase ?? this.fase,
      respuestaUsuario: respuestaUsuario ?? this.respuestaUsuario,
      mostrarPista: mostrarPista ?? this.mostrarPista,
      repasadasEnSesion: repasadasEnSesion ?? this.repasadasEnSesion,
      olvidadasEnSesion: olvidadasEnSesion ?? this.olvidadasEnSesion,
      ultimoMensajeGuardado: clearSavedMessage
          ? null
          : (ultimoMensajeGuardado ?? this.ultimoMensajeGuardado),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        cargando,
        tarjetas,
        historialReciente,
        indiceActual,
        fase,
        respuestaUsuario,
        mostrarPista,
        repasadasEnSesion,
        olvidadasEnSesion,
        ultimoMensajeGuardado,
        errorMessage,
      ];
}
