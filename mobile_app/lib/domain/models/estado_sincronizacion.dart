enum EstadoSincronizacion {
  pendiente('PENDIENTE', 'Sin enviar'),
  sincronizado('SINCRONIZADO', 'Enviado'),
  conflicto('CONFLICTO', 'Con conflicto');

  const EstadoSincronizacion(this.valor, this.etiqueta);

  /// Valor literal guardado en SQLite (`estado_sync`).
  final String valor;

  /// Texto comprensible para el usuario.
  final String etiqueta;

  static EstadoSincronizacion fromString(String raw) {
    switch (raw.toUpperCase()) {
      case 'SINCRONIZADO':
        return EstadoSincronizacion.sincronizado;
      case 'CONFLICTO':
        return EstadoSincronizacion.conflicto;
      default:
        return EstadoSincronizacion.pendiente;
    }
  }
}
