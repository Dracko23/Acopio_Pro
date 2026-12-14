import 'dart:async';
import 'dart:io';

/// Contrato en `data/remote/` para fuentes de datos remotas (sincronización
/// Cloud y resiliencia de red en rutas rurales de Tarija).
abstract interface class RemoteSyncDataSource {
  /// Indica si existe un endpoint remoto configurado y habilitado.
  bool get estaConfigurado;

  /// Sincroniza lotes pendientes aplicando control de `TimeoutException` y
  /// `SocketException`.
  Future<int> sincronizarPendientes({
    bool simularTimeout = false,
    bool simularSinSenal = false,
    Duration timeout = const Duration(seconds: 2),
  });
}

/// Implementación offline-first con soporte de simulación controlada de fallos
/// de conectividad rural (Control de Error 1 — Actividad 6).
class OfflineOnlySyncDataSource implements RemoteSyncDataSource {
  const OfflineOnlySyncDataSource();

  @override
  bool get estaConfigurado => false;

  @override
  Future<int> sincronizarPendientes({
    bool simularTimeout = false,
    bool simularSinSenal = false,
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (simularSinSenal) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      throw const SocketException(
        'Sin señal 4G en ruta rural (San Lorenzo / Cercado).',
      );
    }

    if (simularTimeout) {
      // Fuerza un retraso superior al límite para disparar TimeoutException real
      await Future<void>.delayed(timeout + const Duration(seconds: 2))
          .timeout(timeout);
    }

    await Future<void>.delayed(const Duration(milliseconds: 120))
        .timeout(timeout);
    return 0;
  }
}
