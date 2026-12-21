import '../../domain/models/entrega_con_calidad.dart';
import '../../domain/models/estado_operativo.dart';
import '../../domain/models/estado_sincronizacion.dart';
import '../local/app_database.dart';

/// Mappers explícitos entre filas Drift (SQLite) y entidades puras de dominio
/// para el módulo de acopio lechero.
extension CentroAcopioRowMapper on CentroAcopioRow {
  CentroAcopioModel toDomain() {
    return CentroAcopioModel(
      id: id,
      nombreCentro: nombreCentro,
      ubicacion: ubicacion,
      capacidadLitros: capacidadLitros,
      temperaturaObjetivoC: temperaturaObjetivoC,
    );
  }
}

extension RutaAcopioRowMapper on RutaAcopioRow {
  RutaAcopioModel toDomain() {
    return RutaAcopioModel(
      id: id,
      centroAcopioId: centroAcopioId,
      nombreRuta: nombreRuta,
      zonaCobertura: zonaCobertura,
      diaRecoleccion: diaRecoleccion,
    );
  }
}

extension RecolectorRowMapper on RecolectorRow {
  RecolectorModel toDomain() {
    return RecolectorModel(
      id: id,
      nombreCompleto: nombreCompleto,
      codigoVehiculoRuta: codigoVehiculoRuta,
      rol: rol,
    );
  }
}

extension JornadaRowMapper on JornadaRow {
  JornadaModel toDomain({
    required String rutaNombre,
    required String centroNombre,
    required String recolectorNombre,
  }) {
    return JornadaModel(
      id: id,
      rutaAcopioId: rutaAcopioId,
      centroAcopioId: centroAcopioId,
      recolectorId: recolectorId,
      fechaJornada: fechaJornada,
      turno: turno,
      estadoJornada: estadoJornada,
      rutaNombre: rutaNombre,
      centroNombre: centroNombre,
      recolectorNombre: recolectorNombre,
    );
  }
}

extension ProductorRowMapper on ProductorRow {
  ProductorModel toDomain({
    required String rutaNombre,
    String razaPredominante = 'Sin registrar',
    int totalCabezas = 0,
    int vacasEnOrdeno = 0,
    double promedioLitrosVaca = 0,
    String estadoSanitarioHato = 'Sin evaluación registrada',
  }) {
    return ProductorModel(
      id: id,
      rutaAcopioId: rutaAcopioId,
      codigoProductor: codigoProductor,
      nombreCompleto: nombreCompleto,
      documentoIdentidad: documentoIdentidad,
      telefono: telefono,
      comunidad: comunidad,
      rutaNombre: rutaNombre,
      estadoSync: EstadoSincronizacion.fromString(estadoSync),
      razaPredominante: razaPredominante,
      totalCabezas: totalCabezas,
      vacasEnOrdeno: vacasEnOrdeno,
      promedioLitrosVaca: promedioLitrosVaca,
      estadoSanitarioHato: estadoSanitarioHato,
    );
  }
}

extension ControlCalidadRowMapper on ControlCalidadRow {
  ControlCalidadModel toDomain() {
    return ControlCalidadModel(
      id: id,
      entregaLecheId: entregaLecheId,
      temperaturaCelsius: temperaturaCelsius,
      pruebaAlcoholAprobada: pruebaAlcoholAprobada,
      densidad: densidad,
      motivoRechazo: motivoRechazo,
      observaciones: observaciones,
      fechaEvaluacion: fechaEvaluacion,
      estadoSync: EstadoSincronizacion.fromString(estadoSync),
    );
  }
}

extension EntregaLecheRowMapper on EntregaLecheRow {
  EntregaConCalidad toDomain({
    required ProductorRow productor,
    required String rutaNombre,
    required String centroAcopioNombre,
    required String turnoJornada,
    required String recolectorNombre,
    required List<ControlCalidadModel> controlesCalidad,
    String? declaracionId,
    double litrosRechazados = 0,
    String razaHato = 'Holstein',
  }) {
    return EntregaConCalidad(
      id: id,
      jornadaId: jornadaId,
      productorId: productorId,
      recolectorId: recolectorId,
      codigoLoteTrazabilidad: codigoLoteTrazabilidad,
      origenOrdenoId: origenOrdenoId,
      declaracionId: declaracionId,
      litrosRechazados: litrosRechazados,
      fechaHoraEntrega: fechaHoraEntrega,
      cantidadLitros: cantidadLitros,
      tipoEnvase: tipoEnvase,
      estadoOperativo: EstadoOperativoEntrega.fromString(estadoOperativo),
      observaciones: observaciones,
      estadoSync: EstadoSincronizacion.fromString(estadoSync),
      fechaCreacion: fechaCreacion,
      fechaActualizacion: fechaActualizacion,
      productorNombre: productor.nombreCompleto,
      productorCodigo: productor.codigoProductor,
      comunidad: productor.comunidad,
      rutaNombre: rutaNombre,
      centroAcopioNombre: centroAcopioNombre,
      turnoJornada: turnoJornada,
      recolectorNombre: recolectorNombre,
      controlCalidad: controlesCalidad.first,
      controlesCalidad: controlesCalidad,
      razaHato: razaHato,
    );
  }
}
