import 'estado_operativo.dart';
import 'estado_sincronizacion.dart';

/// Clases POCO puras en Dart del dominio LactoRuta Tarija.
///
/// Conservan las 7 entidades oficiales definidas en la Actividad 3
/// (`CentroAcopio`, `RutaAcopio`, `Recolector`, `Productor`, `EntregaLeche`,
/// `ControlCalidad`, `DetalleRecepcionPlanta`) e incorporan de forma
/// documentada la entidad `Jornada` para organizar cada operación diaria de
/// recolección por ruta y fecha (relación N:M `Jornada–Productor` mediante
/// `EntregaLeche`).

class CentroAcopioPoco {
  const CentroAcopioPoco({
    required this.id,
    required this.nombreCentro,
    required this.ubicacion,
    required this.capacidadLitros,
    this.temperaturaObjetivoC = 4.0,
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  final String id;
  final String nombreCentro;
  final String ubicacion;
  final double capacidadLitros;
  final double temperaturaObjetivoC;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}

class RutaAcopioPoco {
  const RutaAcopioPoco({
    required this.id,
    required this.centroAcopioId,
    required this.nombreRuta,
    required this.zonaCobertura,
    required this.diaRecoleccion,
    this.activa = true,
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  final String id;
  final String centroAcopioId;
  final String nombreRuta;
  final String zonaCobertura;
  final String diaRecoleccion;
  final bool activa;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}

class RecolectorPoco {
  const RecolectorPoco({
    required this.id,
    required this.nombreCompleto,
    required this.documentoIdentidad,
    required this.codigoVehiculoRuta,
    this.rol = 'Recolector',
    this.activo = true,
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  final String id;
  final String nombreCompleto;
  final String documentoIdentidad;
  final String codigoVehiculoRuta;
  final String rol;
  final bool activo;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}

/// Ampliación justificada en Etapa 1 sobre Actividad 3:
/// representa una operación diaria de recolección en una fecha, ruta y centro.
class JornadaPoco {
  const JornadaPoco({
    required this.id,
    required this.rutaAcopioId,
    required this.centroAcopioId,
    required this.recolectorId,
    required this.fechaJornada,
    this.turno = 'Madrugada',
    this.estadoJornada = 'ABIERTA',
    this.observaciones = '',
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  final String id;
  final String rutaAcopioId;
  final String centroAcopioId;
  final String recolectorId;
  final DateTime fechaJornada;
  final String turno;
  final String estadoJornada;
  final String observaciones;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}

class ProductorPoco {
  const ProductorPoco({
    required this.id,
    required this.rutaAcopioId,
    required this.codigoProductor,
    required this.nombreCompleto,
    required this.documentoIdentidad,
    this.telefono = '',
    required this.comunidad,
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  final String id;
  final String rutaAcopioId;
  final String codigoProductor;
  final String nombreCompleto;
  final String documentoIdentidad;
  final String telefono;
  final String comunidad;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}

class EntregaLechePoco {
  const EntregaLechePoco({
    required this.id,
    required this.jornadaId,
    required this.productorId,
    required this.recolectorId,
    required this.codigoLoteTrazabilidad,
    required this.fechaHoraEntrega,
    required this.cantidadLitros,
    required this.tipoEnvase,
    this.estadoOperativo = EstadoOperativoEntrega.registrada,
    this.observaciones = '',
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  final String id;
  final String jornadaId;
  final String productorId;
  final String recolectorId;
  final String codigoLoteTrazabilidad;
  final DateTime fechaHoraEntrega;
  final double cantidadLitros;
  final String tipoEnvase;
  final EstadoOperativoEntrega estadoOperativo;
  final String observaciones;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}

class ControlCalidadPoco {
  const ControlCalidadPoco({
    required this.id,
    required this.entregaLecheId,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    this.motivoRechazo,
    this.observaciones = '',
    required this.fechaEvaluacion,
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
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
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}

/// Clase de asociación N:M conservada de Actividad 3 entre EntregaLeche y CentroAcopio.
class DetalleRecepcionPlantaPoco {
  const DetalleRecepcionPlantaPoco({
    required this.id,
    required this.entregaLecheId,
    required this.centroAcopioId,
    required this.fechaRecepcion,
    required this.litrosConfirmados,
    required this.temperaturaRecepcionC,
    required this.numeroTanqueDestino,
    this.estadoRecepcion = 'Recibido',
    this.estadoSync = EstadoSincronizacion.pendiente,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  final String id;
  final String entregaLecheId;
  final String centroAcopioId;
  final DateTime fechaRecepcion;
  final double litrosConfirmados;
  final double temperaturaRecepcionC;
  final String numeroTanqueDestino;
  final String estadoRecepcion;
  final EstadoSincronizacion estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
}
