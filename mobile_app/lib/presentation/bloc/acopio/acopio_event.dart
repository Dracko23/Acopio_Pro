import 'package:equatable/equatable.dart';

import '../../../domain/models/estado_operativo.dart';
import 'acopio_state.dart';

sealed class AcopioEvent extends Equatable {
  const AcopioEvent();

  @override
  List<Object?> get props => [];
}

class CargarAcopioEvent extends AcopioEvent {
  const CargarAcopioEvent();
}

class BuscarEntregasEvent extends AcopioEvent {
  const BuscarEntregasEvent(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class BuscarProductoresEvent extends AcopioEvent {
  const BuscarProductoresEvent(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class CambiarFiltroAcopioEvent extends AcopioEvent {
  const CambiarFiltroAcopioEvent(this.filtro);
  final FiltroAcopio filtro;

  @override
  List<Object?> get props => [filtro];
}

class CambiarFiltroFechaEvent extends AcopioEvent {
  const CambiarFiltroFechaEvent(this.filtroFecha);
  final FiltroFecha filtroFecha;

  @override
  List<Object?> get props => [filtroFecha];
}

class CrearJornadaEvent extends AcopioEvent {
  const CrearJornadaEvent({
    required this.rutaAcopioId,
    required this.recolectorId,
    required this.fechaJornada,
    required this.turno,
  });

  final String rutaAcopioId;
  final String recolectorId;
  final DateTime fechaJornada;
  final String turno;

  @override
  List<Object?> get props => [rutaAcopioId, recolectorId, fechaJornada, turno];
}

class CrearEntregaEvent extends AcopioEvent {
  const CrearEntregaEvent({
    required this.jornadaId,
    required this.productorId,
    required this.recolectorId,
    required this.codigoLoteTrazabilidad,
    this.origenOrdenoId,
    this.declaracionId,
    this.litrosRechazados = 0,
    required this.cantidadLitros,
    required this.tipoEnvase,
    required this.estadoOperativo,
    required this.observaciones,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    this.motivoRechazo,
    this.observacionesCalidad = '',
  });

  final String jornadaId;
  final String productorId;
  final String recolectorId;
  final String codigoLoteTrazabilidad;
  final String? origenOrdenoId;
  final String? declaracionId;
  final double litrosRechazados;
  final double cantidadLitros;
  final String tipoEnvase;
  final EstadoOperativoEntrega estadoOperativo;
  final String observaciones;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final String? motivoRechazo;
  final String observacionesCalidad;

  @override
  List<Object?> get props => [
        jornadaId,
        productorId,
        recolectorId,
        codigoLoteTrazabilidad,
        origenOrdenoId,
        declaracionId,
        litrosRechazados,
        cantidadLitros,
        tipoEnvase,
        estadoOperativo,
        observaciones,
        temperaturaCelsius,
        pruebaAlcoholAprobada,
        densidad,
        motivoRechazo,
        observacionesCalidad,
      ];
}

class ActualizarEntregaEvent extends AcopioEvent {
  const ActualizarEntregaEvent({
    required this.entregaId,
    required this.controlId,
    required this.jornadaId,
    required this.productorId,
    required this.recolectorId,
    required this.codigoLoteTrazabilidad,
    required this.cantidadLitros,
    required this.tipoEnvase,
    required this.estadoOperativo,
    required this.observaciones,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    this.motivoRechazo,
    this.observacionesCalidad = '',
  });

  final String entregaId;
  final String controlId;
  final String jornadaId;
  final String productorId;
  final String recolectorId;
  final String codigoLoteTrazabilidad;
  final double cantidadLitros;
  final String tipoEnvase;
  final EstadoOperativoEntrega estadoOperativo;
  final String observaciones;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final String? motivoRechazo;
  final String observacionesCalidad;

  @override
  List<Object?> get props => [
        entregaId,
        controlId,
        jornadaId,
        productorId,
        recolectorId,
        codigoLoteTrazabilidad,
        cantidadLitros,
        tipoEnvase,
        estadoOperativo,
        observaciones,
        temperaturaCelsius,
        pruebaAlcoholAprobada,
        densidad,
        motivoRechazo,
        observacionesCalidad,
      ];
}

class RegistrarControlCalidadEvent extends AcopioEvent {
  const RegistrarControlCalidadEvent({
    required this.entregaId,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    required this.nuevoEstadoOperativo,
    this.motivoRechazo,
    this.observaciones = '',
  });

  final String entregaId;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final EstadoOperativoEntrega nuevoEstadoOperativo;
  final String? motivoRechazo;
  final String observaciones;

  @override
  List<Object?> get props => [
        entregaId,
        temperaturaCelsius,
        pruebaAlcoholAprobada,
        densidad,
        nuevoEstadoOperativo,
        motivoRechazo,
        observaciones,
      ];
}

class EliminarEntregaEvent extends AcopioEvent {
  const EliminarEntregaEvent({required this.entregaId});

  final String entregaId;

  @override
  List<Object?> get props => [entregaId];
}

class CrearProductorRapidoEvent extends AcopioEvent {
  const CrearProductorRapidoEvent({
    required this.rutaAcopioId,
    required this.nombreCompleto,
    required this.comunidad,
    required this.documentoIdentidad,
    this.telefono = '',
    this.razaPredominante = 'Sin registrar',
    this.totalCabezas = 0,
    this.vacasEnOrdeno = 0,
    this.estadoSanitarioHato = 'Sin evaluación registrada',
  });

  final String rutaAcopioId;
  final String nombreCompleto;
  final String comunidad;
  final String documentoIdentidad;
  final String telefono;
  final String razaPredominante;
  final int totalCabezas;
  final int vacasEnOrdeno;
  final String estadoSanitarioHato;

  @override
  List<Object?> get props => [
        rutaAcopioId,
        nombreCompleto,
        comunidad,
        documentoIdentidad,
        telefono,
        razaPredominante,
        totalCabezas,
        vacasEnOrdeno,
        estadoSanitarioHato,
      ];
}

class LimpiarMensajeAcopioEvent extends AcopioEvent {
  const LimpiarMensajeAcopioEvent();
}
