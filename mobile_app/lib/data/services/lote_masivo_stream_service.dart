import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../domain/repositories/concurrencia_repository.dart';
import '../../domain/usecases/concurrencia/procesar_lote_masivo_usecase.dart';
import '../local/app_database.dart';
import '../remote/remote_sync_datasource.dart';

/// Servicio reactivo de procesamiento masivo de lotes y resiliencia de red.
///
/// Combina:
/// 1. Procesamiento intensivo de CPU en hilo paralelo (`Isolate.run()`).
/// 2. Inserción E/S progresiva por bloques transaccionales (`batch`) en SQLite.
/// 3. Flujo reactivo continuo (`StreamController<EstadoCargaMasiva>.broadcast()`).
/// 4. Captura explícita de `TimeoutException` / `SocketException` sin crash.
/// 5. Limpieza segura en `dispose()` para evitar fugas de memoria o `Bad state`.
class LoteMasivoStreamService implements ConcurrenciaRepository {
  LoteMasivoStreamService({
    required AppDatabase database,
    RemoteSyncDataSource remoteSyncDataSource =
        const OfflineOnlySyncDataSource(),
    ProcesarLoteMasivoUseCase procesarLoteUseCase =
        const ProcesarLoteMasivoUseCase(),
  })  : _db = database,
        _remoteSync = remoteSyncDataSource,
        _procesarLoteUseCase = procesarLoteUseCase;

  final AppDatabase _db;
  final RemoteSyncDataSource _remoteSync;
  final ProcesarLoteMasivoUseCase _procesarLoteUseCase;

  final _controller = StreamController<EstadoCargaMasiva>.broadcast();
  EstadoCargaMasiva _estadoActual = const EstadoCargaMasiva();
  bool _isDisposed = false;
  bool _tablaStagingInicializada = false;

  @override
  Stream<EstadoCargaMasiva> get stream => _controller.stream;

  @override
  EstadoCargaMasiva get estadoActual => _estadoActual;

  void _emit(EstadoCargaMasiva nuevoEstado) {
    if (_isDisposed || _controller.isClosed) return;
    _estadoActual = nuevoEstado;
    _controller.add(nuevoEstado);
  }

  Future<void> _asegurarTablaStaging() async {
    if (_tablaStagingInicializada) return;
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS lotes_masivos_staging (
        codigo_lote TEXT PRIMARY KEY,
        codigo_productor TEXT NOT NULL,
        comunidad TEXT NOT NULL,
        litros REAL NOT NULL,
        temperatura_c REAL NOT NULL,
        clasificacion_termica TEXT NOT NULL,
        estado_sync TEXT NOT NULL DEFAULT 'PENDIENTE'
      )
    ''');
    _tablaStagingInicializada = true;
  }

  @override
  Future<void> ejecutarProcesamientoMasivo({
    int cantidadRegistros = 5000,
    bool incluirCorruptos = true,
    bool simularFalloRed = false,
    bool simularSocketException = false,
    Duration? pausaPorBloque,
  }) async {
    if (_isDisposed) return;

    // 1. Verificación controlada de conectividad (Control de Error 1)
    if (simularFalloRed || simularSocketException) {
      _emit(
        _estadoActual.copyWith(
          faseActual: FaseCargaMasiva.procesandoCpuIsolate,
          progreso: 0.08,
          procesados: 0,
          total: cantidadRegistros,
          clearError: true,
        ),
      );
      try {
        await _remoteSync.sincronizarPendientes(
          simularTimeout: simularFalloRed && !simularSocketException,
          simularSinSenal: simularSocketException,
          timeout: const Duration(seconds: 2),
        );
      } on TimeoutException {
        _emit(
          _estadoActual.copyWith(
            faseActual: FaseCargaMasiva.errorRed,
            progreso: 0.0,
            mensajeError:
                'Sin señal 4G en ruta rural / Tiempo de espera agotado (TimeoutException). '
                'Tus lotes siguen seguros en SQLite.',
          ),
        );
        return;
      } on SocketException {
        _emit(
          _estadoActual.copyWith(
            faseActual: FaseCargaMasiva.errorRed,
            progreso: 0.0,
            mensajeError:
                'Sin señal 4G en ruta rural (SocketException). '
                'Tus lotes siguen seguros en SQLite.',
          ),
        );
        return;
      } catch (e) {
        _emit(
          _estadoActual.copyWith(
            faseActual: FaseCargaMasiva.errorRed,
            progreso: 0.0,
            mensajeError: 'Error controlado de sincronización: $e',
          ),
        );
        return;
      }
    }

    // 2. Fase CPU en hilo paralelo real mediante Isolate.run()
    _emit(
      EstadoCargaMasiva(
        faseActual: FaseCargaMasiva.procesandoCpuIsolate,
        progreso: 0.05,
        procesados: 0,
        total: cantidadRegistros,
        totalPersistidosEnSqlite: _estadoActual.totalPersistidosEnSqlite,
      ),
    );

    final ResultadoProcesamientoIsolate resultado;
    try {
      resultado = await _procesarLoteUseCase(
        ParametrosLoteMasivo(
          cantidadRegistros: cantidadRegistros,
          incluirCorruptos: incluirCorruptos,
        ),
      );
    } catch (e) {
      _emit(
        _estadoActual.copyWith(
          faseActual: FaseCargaMasiva.errorRed,
          mensajeError: 'Error controlado en Isolate: $e',
        ),
      );
      return;
    }

    if (_isDisposed || _controller.isClosed) return;

    // 3. Fase E/S progresiva por bloques transaccionales en SQLite (batch)
    await _asegurarTablaStaging();
    if (_isDisposed || _controller.isClosed) return;

    await _db.customStatement('DELETE FROM lotes_masivos_staging');

    final validos = resultado.validos;
    const tamanoBloque = 250;
    final pausa = pausaPorBloque ?? const Duration(milliseconds: 180);
    var insertados = 0;

    _emit(
      EstadoCargaMasiva(
        faseActual: FaseCargaMasiva.insertandoSqliteBatch,
        progreso: 0.12,
        procesados: 0,
        total: validos.length,
        validosCount: validos.length,
        corruptosCount: resultado.corruptos.length,
        totalLitrosValidos: resultado.totalLitrosValidos,
        tiempoCpuMs: resultado.tiempoCpuMs,
        resumenEstadistico: resultado.resumenEstadistico,
        detalleCorruptos: resultado.corruptos.take(15).toList(growable: false),
        ultimosRegistros: const [],
        totalPersistidosEnSqlite: 0,
      ),
    );

    for (var inicio = 0; inicio < validos.length; inicio += tamanoBloque) {
      if (_isDisposed || _controller.isClosed) return;

      final fin = (inicio + tamanoBloque) > validos.length
          ? validos.length
          : inicio + tamanoBloque;
      final bloque = validos.sublist(inicio, fin);

      await _db.transaction(() async {
        for (final item in bloque) {
          await _db.customInsert(
            'INSERT OR REPLACE INTO lotes_masivos_staging '
            '(codigo_lote, codigo_productor, comunidad, litros, temperatura_c, clasificacion_termica, estado_sync) '
            'VALUES (?, ?, ?, ?, ?, ?, ?)',
            variables: [
              Variable.withString(item.codigoLote),
              Variable.withString(item.codigoProductor),
              Variable.withString(item.comunidad),
              Variable.withReal(item.litros),
              Variable.withReal(item.temperaturaC),
              Variable.withString(item.clasificacionTermica),
              Variable.withString(item.estadoSync),
            ],
          );
        }
      });

      insertados += bloque.length;
      final progresoActual =
          0.12 + (0.88 * (insertados / (validos.isEmpty ? 1 : validos.length)));

      _emit(
        _estadoActual.copyWith(
          faseActual: FaseCargaMasiva.insertandoSqliteBatch,
          progreso: progresoActual.clamp(0.0, 1.0),
          procesados: insertados,
          total: validos.length,
          ultimosRegistros: List.unmodifiable(bloque.reversed.take(40)),
          totalPersistidosEnSqlite: insertados,
          clearError: true,
        ),
      );

      if (pausa > Duration.zero && fin < validos.length) {
        await Future<void>.delayed(pausa);
      }
    }

    if (_isDisposed || _controller.isClosed) return;

    _emit(
      _estadoActual.copyWith(
        faseActual: FaseCargaMasiva.completado,
        progreso: 1.0,
        procesados: insertados,
        total: validos.length,
        totalPersistidosEnSqlite: insertados,
        clearError: true,
      ),
    );
  }

  @override
  Future<void> reintentarSincronizacion({
    bool incluirCorruptos = true,
    Duration? pausaPorBloque,
  }) {
    return ejecutarProcesamientoMasivo(
      cantidadRegistros: _estadoActual.total > 0 ? _estadoActual.total : 5000,
      incluirCorruptos: incluirCorruptos,
      simularFalloRed: false,
      simularSocketException: false,
      pausaPorBloque: pausaPorBloque,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
