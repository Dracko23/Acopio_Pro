import 'package:equatable/equatable.dart';

class TarjetaRecallModel extends Equatable {
  const TarjetaRecallModel({
    required this.id,
    required this.categoria,
    required this.pregunta,
    required this.pista,
    required this.respuestaOficial,
    required this.explicacionCampo,
    required this.fuente,
    required this.esEjemploDemostracion,
    required this.nivelDominio,
    required this.vecesRepasada,
    required this.vecesOlvidada,
    this.ultimoRepasoUtc,
  });

  final String id;
  final String categoria;
  final String pregunta;
  final String pista;
  final String respuestaOficial;
  final String explicacionCampo;
  final String fuente;
  final bool esEjemploDemostracion;
  final int nivelDominio;
  final int vecesRepasada;
  final int vecesOlvidada;
  final DateTime? ultimoRepasoUtc;

  bool get dominada => nivelDominio >= 3;

  @override
  List<Object?> get props => [
        id,
        categoria,
        pregunta,
        pista,
        respuestaOficial,
        explicacionCampo,
        fuente,
        esEjemploDemostracion,
        nivelDominio,
        vecesRepasada,
        vecesOlvidada,
        ultimoRepasoUtc,
      ];
}

class HistorialVerificacionModel extends Equatable {
  const HistorialVerificacionModel({
    required this.id,
    required this.tarjetaId,
    required this.categoria,
    required this.respuestaUsuario,
    required this.autoevaluacion,
    required this.fechaUtc,
  });

  final String id;
  final String tarjetaId;
  final String categoria;
  final String respuestaUsuario;
  final String autoevaluacion;
  final DateTime fechaUtc;

  @override
  List<Object?> get props => [
        id,
        tarjetaId,
        categoria,
        respuestaUsuario,
        autoevaluacion,
        fechaUtc,
      ];
}
