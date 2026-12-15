/// Estado operativo de la cola de sincronización local -> servidor central.
enum FaseSincronizacion {
  inactiva('En espera'),
  sincronizando('Sincronizando'),
  sincronizado('Al día'),
  sinConexion('Sin conexión'),
  error('Error controlado');

  const FaseSincronizacion(this.etiqueta);
  final String etiqueta;
}

/// Conteo real de registros en SQLite con `estadoSync = 'PENDIENTE'`.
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
    this.ultimoTotalEnviado = 0,
    this.mensajeEstado,
    this.mensajeError,
    this.servidorConfigurado = false,
  });

  final FaseSincronizacion fase;
  final ResumenPendientesLocales pendientes;
  final DateTime? ultimaSincronizacionUtc;
  final int ultimoTotalEnviado;
  final String? mensajeEstado;
  final String? mensajeError;
  final bool servidorConfigurado;

  bool get estaSincronizando => fase == FaseSincronizacion.sincronizando;

  EstadoSincronizacionCola copyWith({
    FaseSincronizacion? fase,
    ResumenPendientesLocales? pendientes,
    DateTime? ultimaSincronizacionUtc,
    int? ultimoTotalEnviado,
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
      ultimoTotalEnviado: ultimoTotalEnviado ?? this.ultimoTotalEnviado,
      mensajeEstado:
          clearEstado ? null : (mensajeEstado ?? this.mensajeEstado),
      mensajeError: clearError ? null : (mensajeError ?? this.mensajeError),
      servidorConfigurado: servidorConfigurado ?? this.servidorConfigurado,
    );
  }
}

/// Contrato puro de dominio para observar y despachar la cola offline de SQLite.
abstract interface class SincronizacionRepository {
  Stream<EstadoSincronizacionCola> get stream;

  EstadoSincronizacionCola get estadoActual;

  Future<void> refrescarPendientes();

  Future<EstadoSincronizacionCola> sincronizarPendientes();

  void dispose();
}
