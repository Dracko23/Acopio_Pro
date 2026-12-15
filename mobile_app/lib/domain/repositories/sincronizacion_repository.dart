/// Estado operativo de la cola de sincronización bidireccional (PUSH / PULL).
enum FaseSincronizacion {
  inactiva('En espera'),
  sincronizando('Sincronizando'),
  sincronizado('Sincronizado'),
  sinConexion('Sin conexión'),
  error('Error controlado');

  const FaseSincronizacion(this.etiqueta);
  final String etiqueta;
}

/// Conteo real de registros en SQLite con `syncStatus != SyncStatus.synced`.
class ResumenPendientesLocales {
  const ResumenPendientesLocales({
    this.productoresPendientes = 0,
    this.entregasPendientes = 0,
    this.controlesPendientes = 0,
  });

  final int productoresPendientes;
  final int entregasPendientes;
  final int controlesPendientes;

  int get totalPendientes =>
      productoresPendientes + entregasPendientes + controlesPendientes;
}

/// Estado inmutable emitido continuamente por `Stream<EstadoSincronizacionCola>`.
class EstadoSincronizacionCola {
  const EstadoSincronizacionCola({
    this.fase = FaseSincronizacion.inactiva,
    this.pendientes = const ResumenPendientesLocales(),
    this.ultimaSincronizacionUtc,
    this.lastSyncMs = 0,
    this.insertados = 0,
    this.actualizados = 0,
    this.conflictosLwwResueltos = 0,
    this.descargadosPull = 0,
    this.baseUrl = 'http://10.0.2.2:5050/api/sync',
    this.mensajeEstado,
    this.mensajeError,
    this.servidorConfigurado = true,
  });

  final FaseSincronizacion fase;
  final ResumenPendientesLocales pendientes;
  final DateTime? ultimaSincronizacionUtc;
  final int lastSyncMs;
  final int insertados;
  final int actualizados;
  final int conflictosLwwResueltos;
  final int descargadosPull;
  final String baseUrl;
  final String? mensajeEstado;
  final String? mensajeError;
  final bool servidorConfigurado;

  bool get estaSincronizando => fase == FaseSincronizacion.sincronizando;

  EstadoSincronizacionCola copyWith({
    FaseSincronizacion? fase,
    ResumenPendientesLocales? pendientes,
    DateTime? ultimaSincronizacionUtc,
    int? lastSyncMs,
    int? insertados,
    int? actualizados,
    int? conflictosLwwResueltos,
    int? descargadosPull,
    String? baseUrl,
    String? mensajeEstado,
    String? mensajeError,
    bool clearError = false,
    bool clearEstado = false,
    bool? servidorConfigurado,
  }) {
    return EstadoSincronizacionCola(
      fase: fase ?? this.fase,
      pendientes: pendientes ?? this.pendientes,
      ultimaSincronizacionUtc:
          ultimaSincronizacionUtc ?? this.ultimaSincronizacionUtc,
      lastSyncMs: lastSyncMs ?? this.lastSyncMs,
      insertados: insertados ?? this.insertados,
      actualizados: actualizados ?? this.actualizados,
      conflictosLwwResueltos:
          conflictosLwwResueltos ?? this.conflictosLwwResueltos,
      descargadosPull: descargadosPull ?? this.descargadosPull,
      baseUrl: baseUrl ?? this.baseUrl,
      mensajeEstado:
          clearEstado ? null : (mensajeEstado ?? this.mensajeEstado),
      mensajeError: clearError ? null : (mensajeError ?? this.mensajeError),
      servidorConfigurado: servidorConfigurado ?? this.servidorConfigurado,
    );
  }
}

/// Contrato puro de dominio para observar y ejecutar sincronización PUSH/PULL.
abstract interface class SincronizacionRepository {
  Stream<EstadoSincronizacionCola> get stream;

  EstadoSincronizacionCola get estadoActual;

  String get baseUrlActual;

  Future<void> actualizarBaseUrl(String nuevaUrl);

  Future<void> refrescarPendientes();

  Future<EstadoSincronizacionCola> sincronizarPendientes();

  void dispose();
}
