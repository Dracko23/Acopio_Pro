import 'estado_operativo.dart';

/// Fila de una planilla de recolección (CSV o JSON) validada en `Isolate.run()`
/// y lista para persistirse en `entregas_leche` y `controles_calidad`.
class FilaPlanillaValidada {
  const FilaPlanillaValidada({
    required this.numeroFila,
    required this.productorId,
    required this.codigoProductor,
    required this.cantidadLitros,
    required this.temperaturaCelsius,
    required this.tipoEnvase,
    required this.pruebaAlcoholAprobada,
    required this.densidad,
    required this.estadoOperativo,
    required this.observaciones,
    this.motivoRechazo,
  });

  final int numeroFila;
  final String productorId;
  final String codigoProductor;
  final double cantidadLitros;
  final double temperaturaCelsius;
  final String tipoEnvase;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final EstadoOperativoEntrega estadoOperativo;
  final String observaciones;
  final String? motivoRechazo;
}

/// Inconsistencia detectada en una fila específica de la planilla importada.
/// Se aísla para revisión administrativa sin interrumpir las filas válidas.
class IncidenciaImportacion {
  const IncidenciaImportacion({
    required this.numeroFila,
    required this.contenidoCrudo,
    required this.motivo,
  });

  final int numeroFila;
  final String contenidoCrudo;
  final String motivo;
}

/// Resultado inmutable retornado por el Isolate tras parsear y validar la planilla.
class ResultadoValidacionPlanilla {
  const ResultadoValidacionPlanilla({
    required this.validas,
    required this.incidencias,
    required this.totalLitrosValidos,
    required this.tiempoProcesamientoMs,
  });

  final List<FilaPlanillaValidada> validas;
  final List<IncidenciaImportacion> incidencias;
  final double totalLitrosValidos;
  final int tiempoProcesamientoMs;

  int get totalFilasEvaluadas => validas.length + incidencias.length;
}

/// Resumen final tras persistir atómicamente en SQLite las filas válidas.
class ResumenImportacionPersistida {
  const ResumenImportacionPersistida({
    required this.entregasGuardadas,
    required this.incidencias,
    required this.totalLitrosValidos,
    required this.tiempoProcesamientoMs,
  });

  final int entregasGuardadas;
  final List<IncidenciaImportacion> incidencias;
  final double totalLitrosValidos;
  final int tiempoProcesamientoMs;
}
