import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../domain/models/estado_sincronizacion.dart';
import '../../domain/repositories/acopio_repository.dart';
import '../../domain/repositories/sincronizacion_repository.dart';
import '../local/app_database.dart';
import '../remote/remote_sync_datasource.dart';
import 'sync_engine.dart';

/// Servicio reactivo de sincronización bidireccional (`Stream` + `SyncEngine`).
///
/// Observa directamente las tablas SQLite `productores`, `entregas_leche` y
/// `controles_calidad` filtradas por `syncStatus != SyncStatus.synced` y
/// ejecuta `PUSH` / `PULL` con resolución LWW y manejo explícito de
/// `TimeoutException`, `SocketException` y `HttpException`.
class SincronizacionStreamService implements SincronizacionRepository {
  SincronizacionStreamService({
    required AppDatabase database,
    required AcopioRepository acopioRepository,
    SyncEngine? syncEngine,
    RemoteSyncDataSource? remoteSyncDataSource,
    Duration timeout = const Duration(seconds: 5),
  })  : _db = database,
        _acopioRepository = acopioRepository,
        _remoteSync = remoteSyncDataSource,
        _syncEngine = syncEngine ?? SyncEngine(db: database, timeout: timeout),
        _ownsEngine = syncEngine == null,
        _timeout = timeout,
        _estadoActual = EstadoSincronizacionCola(
          baseUrl: (syncEngine?.baseUrl) ?? SyncEngine.defaultBaseUrl,
          servidorConfigurado: remoteSyncDataSource?.estaConfigurado ?? true,
        ) {
    _inicializar();
  }

  final AppDatabase _db;
  final AcopioRepository _acopioRepository;
  final RemoteSyncDataSource? _remoteSync;
  final SyncEngine _syncEngine;
  final bool _ownsEngine;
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

  @override
  String get baseUrlActual => _syncEngine.baseUrl;

  void _emit(EstadoSincronizacionCola nuevoEstado) {
    if (_isDisposed || _controller.isClosed) return;
    _estadoActual = nuevoEstado;
    _controller.add(nuevoEstado);
  }

  Future<void> _inicializar() async {
    await _syncEngine.cargarPreferencias();
    final lastMs = await _syncEngine.obtenerLastSyncMs();
    if (_isDisposed) return;

    _emit(
      _estadoActual.copyWith(
        baseUrl: _syncEngine.baseUrl,
        lastSyncMs: lastMs,
        ultimaSincronizacionUtc: lastMs > 0
            ? DateTime.fromMillisecondsSinceEpoch(lastMs, isUtc: true)
            : null,
      ),
    );
    _iniciarObservadoresSqlite();
  }

  void _iniciarObservadoresSqlite() {
    final p = EstadoSincronizacion.pendiente.valor;

    _suscripciones.add(
      (_db.select(_db.productores)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
          .watch()
          .listen((rows) {
        _prodPendientes = rows.length;
        _emitirConteoActualizado();
      }),
    );

    _suscripciones.add(
      (_db.select(_db.entregasLeche)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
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
        baseUrl: _syncEngine.baseUrl,
      ),
    );
  }

  @override
  Future<void> actualizarBaseUrl(String nuevaUrl) async {
    await _syncEngine.actualizarBaseUrl(nuevaUrl);
    if (_isDisposed) return;
    _emit(
      _estadoActual.copyWith(
        baseUrl: _syncEngine.baseUrl,
        mensajeEstado: 'Servidor configurado: ${_syncEngine.baseUrl}',
        clearError: true,
      ),
    );
  }

  @override
  Future<void> refrescarPendientes() async {
    if (_isDisposed) return;
    final p = EstadoSincronizacion.pendiente.valor;
    final conteos = await Future.wait<int>([
      (_db.select(_db.productores)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
          .get()
          .then((r) => r.length),
      (_db.select(_db.entregasLeche)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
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

    _emit(
      _estadoActual.copyWith(
        fase: FaseSincronizacion.sincronizando,
        mensajeEstado: 'Ejecutando PUSH / PULL con ${_syncEngine.baseUrl}...',
        clearError: true,
      ),
    );

    // Compatibilidad con pruebas que inyectan RemoteSyncDataSource directamente
    if (_remoteSync != null) {
      return _sincronizarConRemoteDataSource(_remoteSync);
    }

    try {
      final ciclo = await _syncEngine.synchronize();
      if (_isDisposed) return _estadoActual;

      await refrescarPendientes();
      final ahoraUtc = DateTime.fromMillisecondsSinceEpoch(
        ciclo.timestampServidorMs,
        isUtc: true,
      );

      final resultadoOk = _estadoActual.copyWith(
        fase: FaseSincronizacion.sincronizado,
        ultimaSincronizacionUtc: ahoraUtc,
        lastSyncMs: ciclo.timestampServidorMs,
        insertados: ciclo.insertados,
        actualizados: ciclo.actualizados,
        conflictosLwwResueltos: ciclo.conflictosServidorGana,
        descargadosPull: ciclo.descargadosPull,
        mensajeEstado:
            'PUSH/PULL completado · ${ciclo.insertados} insertados, '
            '${ciclo.actualizados} actualizados, '
            '${ciclo.conflictosServidorGana} LWW servidor, '
            '${ciclo.descargadosPull} aplicados en PULL.',
        clearError: true,
      );
      _emit(resultadoOk);
      return resultadoOk;
    } on TimeoutException {
      final res = _estadoActual.copyWith(
        fase: FaseSincronizacion.sinConexion,
        mensajeError:
            'Tiempo de espera agotado al contactar ${_syncEngine.baseUrl} (5 s). '
            'Tus registros permanecen resguardados localmente en estado PENDIENTE.',
        clearEstado: true,
      );
      _emit(res);
      return res;
    } on SocketException {
      final res = _estadoActual.copyWith(
        fase: FaseSincronizacion.sinConexion,
        mensajeError:
            'Sin enlace con la Web API (${_syncEngine.baseUrl}) o sin señal 4G. '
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

  Future<EstadoSincronizacionCola> _sincronizarConRemoteDataSource(
    RemoteSyncDataSource remote,
  ) async {
    try {
      final conectado =
          await remote.verificarConexionServidor(timeout: _timeout).timeout(_timeout);
      if (!conectado) {
        throw const SocketException('El servidor de planta no respondió.');
      }

      final lectura = await Future.wait<Object>([
        _acopioRepository.getProductores(),
        _acopioRepository.getEntregasConCalidad(),
      ]);
      if (_isDisposed) return _estadoActual;

      final prodPendientes = (lectura[0] as List<dynamic>)
          .where((p) => p.estadoSync == EstadoSincronizacion.pendiente)
          .toList();
      final entPendientes = (lectura[1] as List<dynamic>)
          .where(
            (e) =>
                e.estadoSync == EstadoSincronizacion.pendiente ||
                e.controlesCalidad.any(
                  (c) => c.estadoSync == EstadoSincronizacion.pendiente,
                ),
          )
          .toList();

      final prodEnviados = await remote
          .subirProductoresPendientes(prodPendientes.cast(), timeout: _timeout)
          .timeout(_timeout);
      final entEnviadas = await remote
          .subirEntregasPendientes(entPendientes.cast(), timeout: _timeout)
          .timeout(_timeout);
      if (_isDisposed) return _estadoActual;

      final nowUtc = DateTime.now().toUtc();
      final syncLabel = EstadoSincronizacion.sincronizado.valor;
      final pendLabel = EstadoSincronizacion.pendiente.valor;

      await _db.transaction(() async {
        await (_db.update(_db.productores)
              ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
            .write(
          ProductoresCompanion(
            syncStatus: const Value(SyncStatus.synced),
            estadoSync: Value(syncLabel),
            fechaActualizacion: Value(nowUtc),
          ),
        );
        await (_db.update(_db.entregasLeche)
              ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
            .write(
          EntregasLecheCompanion(
            syncStatus: const Value(SyncStatus.synced),
            estadoSync: Value(syncLabel),
            fechaActualizacion: Value(nowUtc),
          ),
        );
        await (_db.update(_db.controlesCalidad)
              ..where((t) => t.estadoSync.equals(pendLabel)))
            .write(
          ControlesCalidadCompanion(
            estadoSync: Value(syncLabel),
            fechaActualizacion: Value(nowUtc),
          ),
        );
      });

      await refrescarPendientes();
      final total = prodEnviados + entEnviadas;
      final resOk = _estadoActual.copyWith(
        fase: FaseSincronizacion.sincronizado,
        ultimaSincronizacionUtc: nowUtc,
        lastSyncMs: nowUtc.millisecondsSinceEpoch,
        insertados: total,
        mensajeEstado: 'Sincronización completada ($total registros enviados).',
        clearError: true,
      );
      _emit(resOk);
      return resOk;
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
    if (_ownsEngine) {
      _syncEngine.dispose();
    }
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
