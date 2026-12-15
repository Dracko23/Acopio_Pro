import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../domain/models/estado_sincronizacion.dart';
import '../../domain/repositories/acopio_repository.dart';
import '../../domain/repositories/sincronizacion_repository.dart';
import '../local/app_database.dart';
import '../remote/remote_sync_datasource.dart';

/// Servicio reactivo real de sincronización offline (`Stream`).
///
/// Observa directamente las tablas SQLite `productores`, `entregas_leche` y
/// `controles_calidad` filtradas por `estadoSync = 'PENDIENTE'` y despacha los
/// lotes con control explícito de `TimeoutException` y `SocketException`.
class SincronizacionStreamService implements SincronizacionRepository {
  SincronizacionStreamService({
    required AppDatabase database,
    required AcopioRepository acopioRepository,
    RemoteSyncDataSource remoteSyncDataSource =
        const PlantRemoteSyncDataSource(),
    Duration timeout = const Duration(seconds: 5),
  })  : _db = database,
        _acopioRepository = acopioRepository,
        _remoteSync = remoteSyncDataSource,
        _timeout = timeout,
        _estadoActual = EstadoSincronizacionCola(
          servidorConfigurado: remoteSyncDataSource.estaConfigurado,
        ) {
    _iniciarObservadoresSqlite();
  }

  final AppDatabase _db;
  final AcopioRepository _acopioRepository;
  final RemoteSyncDataSource _remoteSync;
  final Duration _timeout;

  final _controller = StreamController<EstadoSincronizacionCola>.broadcast();
  final List<StreamSubscription<Object?>> _suscripciones = [];

  EstadoSincronizacionCola _estadoActual;
  int _prodPendientes = 0;
  int _entPendientes = 0;
  int _ctlPendientes = 0;
  bool _isDisposed = false;

  @override
  Stream<EstadoSincronizacionCola> get stream => _controller.stream;

  @override
  EstadoSincronizacionCola get estadoActual => _estadoActual;

  void _emit(EstadoSincronizacionCola nuevoEstado) {
    if (_isDisposed || _controller.isClosed) return;
    _estadoActual = nuevoEstado;
    _controller.add(nuevoEstado);
  }

  void _iniciarObservadoresSqlite() {
    final p = EstadoSincronizacion.pendiente.valor;

    _suscripciones.add(
      (_db.select(_db.productores)..where((t) => t.estadoSync.equals(p)))
          .watch()
          .listen((rows) {
        _prodPendientes = rows.length;
        _emitirConteoActualizado();
      }),
    );

    _suscripciones.add(
      (_db.select(_db.entregasLeche)..where((t) => t.estadoSync.equals(p)))
          .watch()
          .listen((rows) {
        _entPendientes = rows.length;
        _emitirConteoActualizado();
      }),
    );

    _suscripciones.add(
      (_db.select(_db.controlesCalidad)..where((t) => t.estadoSync.equals(p)))
          .watch()
          .listen((rows) {
        _ctlPendientes = rows.length;
        _emitirConteoActualizado();
      }),
    );
  }

  void _emitirConteoActualizado() {
    final resumen = ResumenPendientesLocales(
      productoresPendientes: _prodPendientes,
      entregasPendientes: _entPendientes,
      controlesPendientes: _ctlPendientes,
    );
    final nuevaFase = _estadoActual.estaSincronizando
        ? _estadoActual.fase
        : (resumen.totalPendientes == 0 &&
                _estadoActual.ultimaSincronizacionUtc != null
            ? FaseSincronizacion.sincronizado
            : _estadoActual.fase);

    _emit(
      _estadoActual.copyWith(
        fase: nuevaFase,
        pendientes: resumen,
        servidorConfigurado: _remoteSync.estaConfigurado,
      ),
    );
  }

  @override
  Future<void> refrescarPendientes() async {
    if (_isDisposed) return;
    final p = EstadoSincronizacion.pendiente.valor;
    final conteos = await Future.wait<int>([
      (_db.select(_db.productores)..where((t) => t.estadoSync.equals(p)))
          .get()
          .then((r) => r.length),
      (_db.select(_db.entregasLeche)..where((t) => t.estadoSync.equals(p)))
          .get()
          .then((r) => r.length),
      (_db.select(_db.controlesCalidad)..where((t) => t.estadoSync.equals(p)))
          .get()
          .then((r) => r.length),
    ]);
    if (_isDisposed) return;

    _prodPendientes = conteos[0];
    _entPendientes = conteos[1];
    _ctlPendientes = conteos[2];
    _emitirConteoActualizado();
  }

  @override
  Future<EstadoSincronizacionCola> sincronizarPendientes() async {
    if (_isDisposed) return _estadoActual;

    await refrescarPendientes();
    if (_isDisposed) return _estadoActual;

    if (_estadoActual.pendientes.totalPendientes == 0) {
      final alDia = _estadoActual.copyWith(
        fase: FaseSincronizacion.sincronizado,
        mensajeEstado: 'No hay registros pendientes por enviar.',
        clearError: true,
      );
      _emit(alDia);
      return alDia;
    }

    _emit(
      _estadoActual.copyWith(
        fase: FaseSincronizacion.sincronizando,
        mensajeEstado: 'Conectando con el servidor central de planta...',
        clearError: true,
      ),
    );

    try {
      final conectado = await _remoteSync
          .verificarConexionServidor(timeout: _timeout)
          .timeout(_timeout);
      if (!conectado) {
        throw const SocketException(
          'El servidor de planta no respondió correctamente.',
        );
      }

      final lecturaParalela = await Future.wait<Object>([
        _acopioRepository.getProductores(),
        _acopioRepository.getEntregasConCalidad(),
      ]);
      if (_isDisposed) return _estadoActual;

      final productoresPendientes = (lecturaParalela[0] as List<dynamic>)
          .where((p) => p.estadoSync == EstadoSincronizacion.pendiente)
          .toList();
      final entregasPendientes = (lecturaParalela[1] as List<dynamic>)
          .where(
            (e) =>
                e.estadoSync == EstadoSincronizacion.pendiente ||
                e.controlesCalidad.any(
                  (c) => c.estadoSync == EstadoSincronizacion.pendiente,
                ),
          )
          .toList();

      final prodEnviados = await _remoteSync
          .subirProductoresPendientes(
            productoresPendientes.cast(),
            timeout: _timeout,
          )
          .timeout(_timeout);

      final entEnviadas = await _remoteSync
          .subirEntregasPendientes(
            entregasPendientes.cast(),
            timeout: _timeout,
          )
          .timeout(_timeout);

      if (_isDisposed) return _estadoActual;

      // Actualización atómica SQLite: PENDIENTE -> SINCRONIZADO
      final nowUtc = DateTime.now().toUtc();
      final sincronizado = EstadoSincronizacion.sincronizado.valor;
      final pendiente = EstadoSincronizacion.pendiente.valor;

      await _db.transaction(() async {
        await (_db.update(_db.productores)
              ..where((t) => t.estadoSync.equals(pendiente)))
            .write(
          ProductoresCompanion(
            estadoSync: Value(sincronizado),
            fechaActualizacion: Value(nowUtc),
          ),
        );
        await (_db.update(_db.entregasLeche)
              ..where((t) => t.estadoSync.equals(pendiente)))
            .write(
          EntregasLecheCompanion(
            estadoSync: Value(sincronizado),
            fechaActualizacion: Value(nowUtc),
          ),
        );
        await (_db.update(_db.controlesCalidad)
              ..where((t) => t.estadoSync.equals(pendiente)))
            .write(
          ControlesCalidadCompanion(
            estadoSync: Value(sincronizado),
            fechaActualizacion: Value(nowUtc),
          ),
        );
      });

      if (_isDisposed) return _estadoActual;

      await refrescarPendientes();
      final totalEnviado = prodEnviados + entEnviadas;
      final resultadoOk = _estadoActual.copyWith(
        fase: FaseSincronizacion.sincronizado,
        ultimaSincronizacionUtc: nowUtc,
        ultimoTotalEnviado: totalEnviado,
        mensajeEstado:
            'Sincronización completada ($totalEnviado registros enviados).',
        clearError: true,
      );
      _emit(resultadoOk);
      return resultadoOk;
    } on TimeoutException {
      final res = _estadoActual.copyWith(
        fase: FaseSincronizacion.sinConexion,
        mensajeError:
            'Tiempo de espera agotado al contactar el servidor de planta (5 s). '
            'Tus registros permanecen resguardados localmente en estado PENDIENTE.',
        clearEstado: true,
      );
      _emit(res);
      return res;
    } on SocketException {
      final res = _estadoActual.copyWith(
        fase: FaseSincronizacion.sinConexion,
        mensajeError:
            'Sin enlace con el servidor central de planta o sin señal 4G en ruta. '
            'Todos los registros continúan seguros en SQLite (PENDIENTE).',
        clearEstado: true,
      );
      _emit(res);
      return res;
    } catch (e) {
      final res = _estadoActual.copyWith(
        fase: FaseSincronizacion.error,
        mensajeError: 'No se pudo completar la sincronización: $e',
        clearEstado: true,
      );
      _emit(res);
      return res;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final sub in _suscripciones) {
      sub.cancel();
    }
    _suscripciones.clear();
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
