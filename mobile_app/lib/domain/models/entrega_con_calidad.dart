import 'package:equatable/equatable.dart';

import 'estado_operativo.dart';
import 'estado_sincronizacion.dart';
import 'queseria_costos_models.dart';
import '../usecases/queseria/calculador_queseria_costos_usecase.dart';

class CentroAcopioModel extends Equatable {
  const CentroAcopioModel({
    required this.id,
    required this.nombreCentro,
    required this.ubicacion,
    required this.capacidadLitros,
    required this.temperaturaObjetivoC,
  });

  final String id;
  final String nombreCentro;
  final String ubicacion;
  final double capacidadLitros;
  final double temperaturaObjetivoC;

  @override
  List<Object?> get props => [
        id,
        nombreCentro,
        ubicacion,
        capacidadLitros,
        temperaturaObjetivoC,
      ];
}

class RutaAcopioModel extends Equatable {
  const RutaAcopioModel({
    required this.id,
    required this.centroAcopioId,
    required this.nombreRuta,
    required this.zonaCobertura,
    required this.diaRecoleccion,
  });

  final String id;
  final String centroAcopioId;
  final String nombreRuta;
  final String zonaCobertura;
  final String diaRecoleccion;

  @override
  List<Object?> get props => [
        id,
        centroAcopioId,
        nombreRuta,
        zonaCobertura,
        diaRecoleccion,
      ];
}

class JornadaModel extends Equatable {
  const JornadaModel({
    required this.id,
    required this.rutaAcopioId,
    required this.centroAcopioId,
    required this.recolectorId,
    required this.fechaJornada,
    required this.turno,
    required this.estadoJornada,
    required this.rutaNombre,
    required this.centroNombre,
    required this.recolectorNombre,
  });

  final String id;
  final String rutaAcopioId;
  final String centroAcopioId;
  final String recolectorId;
  final DateTime fechaJornada;
  final String turno;
  final String estadoJornada;
  final String rutaNombre;
  final String centroNombre;
  final String recolectorNombre;

  @override
  List<Object?> get props => [
        id,
        rutaAcopioId,
        centroAcopioId,
        recolectorId,
        fechaJornada,
        turno,
        estadoJornada,
        rutaNombre,
        centroNombre,
        recolectorNombre,
      ];
}

class ProductorModel extends Equatable {
  const ProductorModel({
    required this.id,
    required this.rutaAcopioId,
    required this.codigoProductor,
    required this.nombreCompleto,
    required this.documentoIdentidad,
    required this.telefono,
    required this.comunidad,
    required this.rutaNombre,
    this.estadoSync = EstadoSincronizacion.pendiente,
    this.razaPredominante = 'Sin registrar',
    this.totalCabezas = 0,
    this.vacasEnOrdeno = 0,
    this.promedioLitrosVaca = 0,
    this.estadoSanitarioHato = 'Sin evaluación registrada',
  });

  final String id;
  final String rutaAcopioId;
  final String codigoProductor;
  final String nombreCompleto;
  final String documentoIdentidad;
  final String telefono;
  final String comunidad;
  final String rutaNombre;
  final EstadoSincronizacion estadoSync;
  final String razaPredominante;
  final int totalCabezas;
  final int vacasEnOrdeno;
  final double promedioLitrosVaca;
  final String estadoSanitarioHato;

  bool get tieneAlertaSanitaria {
    final s = estadoSanitarioHato.toLowerCase();
    return s.contains('alerta') ||
        s.contains('pendiente cmt') ||
        s.contains('reactivo') ||
        s.contains('positivo') ||
        s.contains('sospecha') ||
        s.contains('mastitis');
  }

  @override
  List<Object?> get props => [
        id,
        rutaAcopioId,
        codigoProductor,
        nombreCompleto,
        documentoIdentidad,
        telefono,
        comunidad,
        rutaNombre,
        estadoSync,
        razaPredominante,
        totalCabezas,
        vacasEnOrdeno,
        promedioLitrosVaca,
        estadoSanitarioHato,
      ];
}

class RecolectorModel extends Equatable {
  const RecolectorModel({
    required this.id,
    required this.nombreCompleto,
    required this.codigoVehiculoRuta,
    required this.rol,
  });

  final String id;
  final String nombreCompleto;
  final String codigoVehiculoRuta;
  final String rol;

  @override
  List<Object?> get props => [id, nombreCompleto, codigoVehiculoRuta, rol];
}

class ControlCalidadModel extends Equatable {
  const ControlCalidadModel({
    required this.id,
    required this.entregaLecheId,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    this.motivoRechazo,
    this.observaciones = '',
    required this.fechaEvaluacion,
    this.estadoSync = EstadoSincronizacion.pendiente,
  });

  final String id;
  final String entregaLecheId;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final String? motivoRechazo;
  final String observaciones;
  final DateTime fechaEvaluacion;
  final EstadoSincronizacion estadoSync;

  /// Parámetro de demostración configurable: rechazo cuando falla alcohol o > 10 °C.
  bool get esRechazada => !pruebaAlcoholAprobada || temperaturaCelsius > 10.0;

  bool get esObservada =>
      !esRechazada &&
      (temperaturaCelsius > 8.0 || densidad < 1.028 || densidad > 1.033);

  @override
  List<Object?> get props => [
        id,
        entregaLecheId,
        temperaturaCelsius,
        pruebaAlcoholAprobada,
        densidad,
        motivoRechazo,
        observaciones,
        fechaEvaluacion,
        estadoSync,
      ];
}

class EntregaConCalidad extends Equatable {
  const EntregaConCalidad({
    required this.id,
    required this.jornadaId,
    required this.productorId,
    required this.recolectorId,
    required this.codigoLoteTrazabilidad,
    this.origenOrdenoId,
    this.declaracionId,
    this.litrosRechazados = 0,
    required this.fechaHoraEntrega,
    required this.cantidadLitros,
    required this.tipoEnvase,
    required this.estadoOperativo,
    required this.observaciones,
    required this.estadoSync,
    required this.fechaCreacion,
    required this.fechaActualizacion,
    required this.productorNombre,
    required this.productorCodigo,
    required this.comunidad,
    required this.rutaNombre,
    required this.centroAcopioNombre,
    required this.turnoJornada,
    required this.recolectorNombre,
    required this.controlCalidad,
    this.controlesCalidad = const [],
    this.razaHato = 'Holstein',
  });

  final String id;
  final String jornadaId;
  final String productorId;
  final String recolectorId;
  final String codigoLoteTrazabilidad;
  final String? origenOrdenoId;
  final String? declaracionId;
  final double litrosRechazados;
  final DateTime fechaHoraEntrega;
  final double cantidadLitros;
  final String tipoEnvase;
  final EstadoOperativoEntrega estadoOperativo;
  final String observaciones;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  final String productorNombre;
  final String productorCodigo;
  final String comunidad;
  final String rutaNombre;
  final String centroAcopioNombre;
  final String turnoJornada;
  final String recolectorNombre;
  final ControlCalidadModel controlCalidad;
  final List<ControlCalidadModel> controlesCalidad;
  final String razaHato;

  bool get esRechazada => estadoOperativo == EstadoOperativoEntrega.rechazada;
  double get litrosAceptados =>
      esAceptada ? cantidadLitros - litrosRechazados : 0;
  double get rechazoTotal => esRechazada ? cantidadLitros : litrosRechazados;
  bool get esAceptada => estadoOperativo == EstadoOperativoEntrega.aceptada;
  bool get esObservada => estadoOperativo == EstadoOperativoEntrega.observada;
  bool get estaPendienteSync => estadoSync != EstadoSincronizacion.sincronizado;

  /// Enrutamiento inteligente según cadena de frío y prueba de alcohol 72°.
  DestinoLecheTarija get destinoSugerido {
    if (esRechazada) return DestinoLecheTarija.rechazada;
    return CalculadorQueseriaCostosUseCase.determinarDestino(
      temperaturaCelsius: controlCalidad.temperaturaCelsius,
      pruebaAlcoholAprobada: controlCalidad.pruebaAlcoholAprobada,
    );
  }

  /// Monto estimado en Bolivianos (Bs.) según tarifa negociada de Tarija.
  double get montoEstimadoBs =>
      CalculadorQueseriaCostosUseCase.calcularMontoLiquidacionBs(
        litros: litrosAceptados,
        destino: destinoSugerido,
      );

  @override
  List<Object?> get props => [
        id,
        jornadaId,
        productorId,
        recolectorId,
        codigoLoteTrazabilidad,
        origenOrdenoId,
        declaracionId,
        litrosRechazados,
        fechaHoraEntrega,
        cantidadLitros,
        tipoEnvase,
        estadoOperativo,
        observaciones,
        estadoSync,
        fechaCreacion,
        fechaActualizacion,
        productorNombre,
        productorCodigo,
        comunidad,
        rutaNombre,
        centroAcopioNombre,
        turnoJornada,
        recolectorNombre,
        controlCalidad,
        controlesCalidad,
        razaHato,
      ];
}
