/// Contrato preparado en `data/remote/` para futuras fuentes de datos remotas
/// (sincronización Cloud, backend de planta y servicio de clima en Unidad 3).
///
/// En la versión 1 (offline-first) todas las operaciones operan contra SQLite
/// marcando `estadoSync = 'PENDIENTE'`.
abstract interface class RemoteSyncDataSource {
  /// Indica si existe un endpoint remoto configurado y habilitado.
  bool get estaConfigurado;

  /// Punto de extensión para sincronizar lotes locales pendientes con el
  /// servidor central cuando exista conectividad.
  Future<int> sincronizarPendientes();
}

/// Implementación offline-first por defecto para V1 (sin dependencia HTTP).
class OfflineOnlySyncDataSource implements RemoteSyncDataSource {
  const OfflineOnlySyncDataSource();

  @override
  bool get estaConfigurado => false;

  @override
  Future<int> sincronizarPendientes() async => 0;
}
