import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/remote/remote_sync_datasource.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/sincronizacion_stream_service.dart';
import 'package:lactoruta_tarija/domain/models/entrega_con_calidad.dart';
import 'package:lactoruta_tarija/domain/repositories/sincronizacion_repository.dart';

class _FakeRemoteSync implements RemoteSyncDataSource {
  _FakeRemoteSync({this.lanzarTimeout = false});

  bool lanzarTimeout;
  bool lanzarSocket = false;

  @override
  bool get estaConfigurado => true;

  @override
  Future<bool> verificarConexionServidor({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (lanzarTimeout) {
      throw TimeoutException('Timeout de conexión con planta', timeout);
    }
    if (lanzarSocket) {
      throw const SocketException('Sin cobertura 4G en ruta rural');
    }
    return true;
  }

  @override
  Future<int> subirProductoresPendientes(
    List<ProductorModel> productores, {
    Duration timeout = const Duration(seconds: 5),
  }) async =>
      productores.length;

  @override
  Future<int> subirEntregasPendientes(
    List<EntregaConCalidad> entregas, {
    Duration timeout = const Duration(seconds: 5),
  }) async =>
      entregas.length;
}

void main() {
  group('SincronizacionStreamService — Cola reactiva SQLite y resiliencia de red',
      () {
    test(
      'captura TimeoutException y SocketException conservando registros en PENDIENTE y sincroniza al reconectar',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        final acopioRepo = AcopioRepositoryImpl(database: db);
        final remote = _FakeRemoteSync(lanzarTimeout: true);
        final syncService = SincronizacionStreamService(
          database: db,
          acopioRepository: acopioRepo,
          remoteSyncDataSource: remote,
          timeout: const Duration(milliseconds: 500),
        );
        final estados = <EstadoSincronizacionCola>[];
        final sub = syncService.stream.listen(estados.add);
        addTearDown(() async {
          await sub.cancel();
          syncService.dispose();
        });

        await syncService.refrescarPendientes();
        expect(syncService.estadoActual.pendientes.totalPendientes, greaterThan(0));

        // 1. TimeoutException conserva todos los registros en PENDIENTE
        final resTimeout = await syncService.sincronizarPendientes();
        expect(resTimeout.fase, FaseSincronizacion.sinConexion);
        expect(resTimeout.mensajeError, contains('Tiempo de espera agotado'));
        expect(resTimeout.pendientes.totalPendientes, greaterThan(0));

        // 2. SocketException conserva todos los registros en PENDIENTE
        remote
          ..lanzarTimeout = false
          ..lanzarSocket = true;
        final resSocket = await syncService.sincronizarPendientes();
        expect(resSocket.fase, FaseSincronizacion.sinConexion);
        expect(resSocket.mensajeError, contains('PENDIENTE'));
        expect(resSocket.pendientes.totalPendientes, greaterThan(0));

        // 3. Reintento exitoso marca PENDIENTE -> SINCRONIZADO y baja cola a 0
        remote.lanzarSocket = false;
        final resOk = await syncService.sincronizarPendientes();
        await Future<void>.delayed(Duration.zero);

        expect(resOk.fase, FaseSincronizacion.sincronizado);
        expect(resOk.mensajeError, isNull);
        expect(resOk.pendientes.totalPendientes, 0);
        expect(estados.last.pendientes.totalPendientes, 0);

        // 4. dispose() cierra el StreamController de forma segura sin fugas
        syncService.dispose();
        await expectLater(syncService.refrescarPendientes(), completes);
      },
    );
  });
}
