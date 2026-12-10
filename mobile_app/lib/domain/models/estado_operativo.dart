/// Estado operativo de clasificación de la entrega de leche cruda.
///
/// Es conceptualmente distinto de `EstadoSincronizacion`: este enum clasifica
/// la decisión operativa/sanitaria sobre el lote recibido en campo.
enum EstadoOperativoEntrega {
  registrada('REGISTRADA', 'Registrada'),
  pendienteRevision('PENDIENTE_REVISION', 'Pendiente de revisión'),
  aceptada('ACEPTADA', 'Aceptada'),
  observada('OBSERVADA', 'Observada'),
  rechazada('RECHAZADA', 'Rechazada');

  const EstadoOperativoEntrega(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static EstadoOperativoEntrega fromString(String raw) {
    switch (raw.toUpperCase()) {
      case 'REGISTRADA':
        return EstadoOperativoEntrega.registrada;
      case 'PENDIENTE_REVISION':
        return EstadoOperativoEntrega.pendienteRevision;
      case 'ACEPTADA':
        return EstadoOperativoEntrega.aceptada;
      case 'OBSERVADA':
        return EstadoOperativoEntrega.observada;
      case 'RECHAZADA':
        return EstadoOperativoEntrega.rechazada;
      default:
        return EstadoOperativoEntrega.registrada;
    }
  }
}
