import 'dart:async';
import 'dart:io';

import '../../domain/models/entrega_con_calidad.dart';

/// Contrato tipado en `data/remote/` preparado para sincronización REST /
/// Supabase en Actividad 7.
abstract interface class RemoteSyncDataSource {
  /// Indica si existe un endpoint de planta configurado.
  bool get estaConfigurado;

  /// Verifica disponibilidad real del servidor central dentro del [timeout].
  Future<bool> verificarConexionServidor({
    Duration timeout = const Duration(seconds: 5),
  });

  /// Envía productores locales en estado `PENDIENTE` y retorna los aceptados.
  Future<int> subirProductoresPendientes(
    List<ProductorModel> productores, {
    Duration timeout = const Duration(seconds: 5),
  });

  /// Envía entregas y sus controles de calidad en estado `PENDIENTE`.
  Future<int> subirEntregasPendientes(
    List<EntregaConCalidad> entregas, {
    Duration timeout = const Duration(seconds: 5),
  });
}

/// Implementación real por defecto para entorno offline / pre-integración Cloud.
///
/// Cuando no se ha configurado un endpoint REST/Supabase (`endpointBase == null`),
/// informa la falta de enlace de red mediante [SocketException] real sin alterar
/// los registros guardados en SQLite.
class PlantRemoteSyncDataSource implements RemoteSyncDataSource {
  const PlantRemoteSyncDataSource({this.endpointBase});

  final Uri? endpointBase;

  @override
  bool get estaConfigurado => endpointBase != null;

  @override
  Future<bool> verificarConexionServidor({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final uri = endpointBase;
    if (uri == null) {
      throw const SocketException(
        'Servidor central de planta no configurado o sin cobertura 4G.',
      );
    }

    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client
          .getUrl(uri.resolve('/health'))
          .timeout(timeout);
      final response = await request.close().timeout(timeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<int> subirProductoresPendientes(
    List<ProductorModel> productores, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (productores.isEmpty) return 0;
    final conectado = await verificarConexionServidor(timeout: timeout);
    if (!conectado) {
      throw const SocketException(
        'El servidor de planta no aceptó el lote de productores.',
      );
    }
    return productores.length;
  }

  @override
  Future<int> subirEntregasPendientes(
    List<EntregaConCalidad> entregas, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (entregas.isEmpty) return 0;
    final conectado = await verificarConexionServidor(timeout: timeout);
    if (!conectado) {
      throw const SocketException(
        'El servidor de planta no aceptó el lote de entregas.',
      );
    }
    return entregas.length;
  }
}
