/// Fases del ciclo de procesamiento masivo concurrente y resiliencia de red.
enum FaseCargaMasiva {
  idle('En espera'),
  procesandoCpuIsolate('Procesando CPU en Isolate'),
  insertandoSqliteBatch('Insertando lotes en SQLite (batch)'),
  completado('Completado'),
  errorRed('Error de red / Timeout');

  const FaseCargaMasiva(this.etiqueta);
  final String etiqueta;
}

/// Registro válido de acopio lechero generado y validado en `Isolate.run()`.
class RegistroLoteProcesado {
  const RegistroLoteProcesado({
    required this.codigoLote,
    required this.codigoProductor,
    required this.comunidad,
    required this.litros,
    required this.temperaturaC,
    required this.clasificacionTermica,
    required this.estadoSync,
  });

  final String codigoLote;
  final String codigoProductor;
  final String comunidad;
  final double litros;
  final double temperaturaC;
  final String clasificacionTermica;
  final String estadoSync;
}

/// Registro corrupto detectado y aislado sin interrumpir el lote completo.
class RegistroCorruptoDetectado {
  const RegistroCorruptoDetectado({
    required this.indiceOriginal,
    required this.codigoLote,
    required this.motivoRechazo,
  });

  final int indiceOriginal;
  final String codigoLote;
  final String motivoRechazo;
}

/// Resultado inmutable retornado por `Isolate.run()`.
class ResultadoProcesamientoIsolate {
  const ResultadoProcesamientoIsolate({
    required this.validos,
    required this.corruptos,
    required this.totalLitrosValidos,
    required this.tiempoCpuMs,
    required this.resumenEstadistico,
  });

  final List<RegistroLoteProcesado> validos;
  final List<RegistroCorruptoDetectado> corruptos;
  final double totalLitrosValidos;
  final int tiempoCpuMs;
  final String resumenEstadistico;
}

/// Estado inmutable emitido continuamente por `Stream<EstadoCargaMasiva>`.
class EstadoCargaMasiva {
  const EstadoCargaMasiva({
    this.faseActual = FaseCargaMasiva.idle,
    this.progreso = 0.0,
    this.procesados = 0,
    this.total = 0,
    this.validosCount = 0,
    this.corruptosCount = 0,
    this.totalLitrosValidos = 0.0,
    this.tiempoCpuMs = 0,
    this.resumenEstadistico = '',
    this.ultimosRegistros = const [],
    this.detalleCorruptos = const [],
    this.mensajeError,
    this.totalPersistidosEnSqlite = 0,
  });

  final FaseCargaMasiva faseActual;
  final double progreso;
  final int procesados;
  final int total;
  final int validosCount;
  final int corruptosCount;
  final double totalLitrosValidos;
  final int tiempoCpuMs;
  final String resumenEstadistico;
  final List<RegistroLoteProcesado> ultimosRegistros;
  final List<RegistroCorruptoDetectado> detalleCorruptos;
  final String? mensajeError;
  final int totalPersistidosEnSqlite;

  bool get estaEnCurso =>
      faseActual == FaseCargaMasiva.procesandoCpuIsolate ||
      faseActual == FaseCargaMasiva.insertandoSqliteBatch;

  EstadoCargaMasiva copyWith({
    FaseCargaMasiva? faseActual,
    double? progreso,
    int? procesados,
    int? total,
    int? validosCount,
    int? corruptosCount,
    double? totalLitrosValidos,
    int? tiempoCpuMs,
    String? resumenEstadistico,
    List<RegistroLoteProcesado>? ultimosRegistros,
    List<RegistroCorruptoDetectado>? detalleCorruptos,
    String? mensajeError,
    bool clearError = false,
    int? totalPersistidosEnSqlite,
  }) {
    return EstadoCargaMasiva(
      faseActual: faseActual ?? this.faseActual,
      progreso: progreso ?? this.progreso,
      procesados: procesados ?? this.procesados,
      total: total ?? this.total,
      validosCount: validosCount ?? this.validosCount,
      corruptosCount: corruptosCount ?? this.corruptosCount,
      totalLitrosValidos: totalLitrosValidos ?? this.totalLitrosValidos,
      tiempoCpuMs: tiempoCpuMs ?? this.tiempoCpuMs,
      resumenEstadistico: resumenEstadistico ?? this.resumenEstadistico,
      ultimosRegistros: ultimosRegistros ?? this.ultimosRegistros,
      detalleCorruptos: detalleCorruptos ?? this.detalleCorruptos,
      mensajeError: clearError ? null : (mensajeError ?? this.mensajeError),
      totalPersistidosEnSqlite:
          totalPersistidosEnSqlite ?? this.totalPersistidosEnSqlite,
    );
  }
}

/// Contrato puro de dominio para la ejecución concurrente de lotes masivos y
/// su observación reactiva mediante `Stream<EstadoCargaMasiva>`.
abstract interface class ConcurrenciaRepository {
  Stream<EstadoCargaMasiva> get stream;

  EstadoCargaMasiva get estadoActual;

  Future<void> ejecutarProcesamientoMasivo({
    int cantidadRegistros = 5000,
    bool incluirCorruptos = true,
    bool simularFalloRed = false,
    bool simularSocketException = false,
    Duration? pausaPorBloque,
  });

  Future<void> reintentarSincronizacion({
    bool incluirCorruptos = true,
    Duration? pausaPorBloque,
  });

  void dispose();
}
