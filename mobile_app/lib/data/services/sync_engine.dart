import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/estado_sincronizacion.dart';
import '../local/app_database.dart';
import '../local/database_seeder.dart';

/// Resultado detallado de un ciclo completo bidireccional `PUSH` + `PULL`.
class SyncCycleResult {
  const SyncCycleResult({
    required this.insertados,
    required this.actualizados,
    required this.conflictosServidorGana,
    required this.descargadosPull,
    required this.timestampServidorMs,
  });

  final int insertados;
  final int actualizados;
  final int conflictosServidorGana;
  final int descargadosPull;
  final int timestampServidorMs;
}

/// Motor bidireccional Offline-First (`PUSH` + `PULL`) con resolución
/// **Last-Write-Wins (LWW)** en Epoch UTC ms y propagación de **Soft Delete**.
///
/// Regla crítica cumplida:
/// - Todas las llamadas HTTP (`POST /push`, `GET /pull`) se ejecutan **FUERA**
///   de `db.transaction()`.
/// - Todas las escrituras locales por lote se ejecutan **DENTRO** de
///   `db.transaction()` para mantener la BD local como Única Fuente de Verdad (SSOT).
class SyncEngine {
  SyncEngine({
    required this.db,
    String? baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 5),
  })  : _baseUrl = _normalizarUrl(baseUrl ?? defaultBaseUrl),
        _client = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  static const String prefBaseUrlKey = 'lactoruta_sync_base_url';
  static const String prefLastSyncMsKey = 'lactoruta_sync_last_ms';

  static String get defaultBaseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5050/api/sync';
    }
    return 'http://localhost:5050/api/sync';
  }

  final AppDatabase db;
  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;
  static const _uuid = Uuid();

  String _baseUrl;
  String get baseUrl => _baseUrl;

  static String _normalizarUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Future<void> cargarPreferencias() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(prefBaseUrlKey);
      if (savedUrl != null && savedUrl.trim().isNotEmpty) {
        _baseUrl = _normalizarUrl(savedUrl);
      }
    } catch (_) {
      // Fallback seguro si SharedPreferences no está inicializado en entorno aislado
    }
  }

  Future<void> actualizarBaseUrl(String nuevaUrl) async {
    final limpia = _normalizarUrl(nuevaUrl);
    if (limpia.isEmpty) return;
    _baseUrl = limpia;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefBaseUrlKey, limpia);
    } catch (_) {}
  }

  Future<int> obtenerLastSyncMs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(prefLastSyncMsKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> guardarLastSyncMs(int value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(prefLastSyncMsKey, value);
    } catch (_) {}
  }

  /// Ejecuta el ciclo completo:
  /// 1) `PUSH` de registros locales pendientes (HTTP fuera de transacción, confirmación en `db.transaction()`).
  /// 2) `PULL` de cambios remotos desde [lastSyncMs] (HTTP fuera de transacción, LWW + Soft Delete en `db.transaction()`).
  Future<SyncCycleResult> synchronize({int? lastSyncMsOverride}) async {
    final lastSyncMs = lastSyncMsOverride ?? await obtenerLastSyncMs();

    var insertados = 0;
    var actualizados = 0;
    var conflictosServidorGana = 0;
    var serverTimestampMs = DateTime.now().toUtc().millisecondsSinceEpoch;

    // -------------------------------------------------------------------------
    // PASO 1: PUSH (Leer pendientes -> HTTP POST fuera de transacción -> Confirmar en db.transaction)
    // -------------------------------------------------------------------------
    final pendingProductores = await (db.select(db.productores)
          ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
        .get();
    final pendingEntregas = await (db.select(db.entregasLeche)
          ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
        .get();

    if (pendingProductores.isNotEmpty || pendingEntregas.isNotEmpty) {
      final allProductores = await db.select(db.productores).get();
      final prodMap = {for (final p in allProductores) p.id: p};
      final allControles = await (db.select(db.controlesCalidad)
            ..orderBy([(t) => OrderingTerm.desc(t.fechaEvaluacion)]))
          .get();
      final ultimoControlPorEntrega = <String, ControlCalidadRow>{};
      for (final c in allControles) {
        ultimoControlPorEntrega.putIfAbsent(c.entregaLecheId, () => c);
      }

      final payload = <String, Object?>{
        'productores': pendingProductores
            .map(
              (p) => {
                'id': p.id,
                'codigoProductor': p.codigoProductor,
                'nombreCompleto': p.nombreCompleto,
                'comunidad': p.comunidad,
                'telefono': p.telefono,
                'updatedAtMs': p.updatedAtMs > 0
                    ? p.updatedAtMs
                    : p.fechaActualizacion.toUtc().millisecondsSinceEpoch,
                'isDeleted': p.isDeleted,
              },
            )
            .toList(),
        'entregas': pendingEntregas.map((e) {
          final prod = prodMap[e.productorId];
          final ctl = ultimoControlPorEntrega[e.id];
          return {
            'id': e.id,
            'codigoLote': e.codigoLoteTrazabilidad,
            'productorId': e.productorId,
            'productorNombre': prod?.nombreCompleto ?? 'Productor',
            'comunidad': prod?.comunidad ?? 'Tarija',
            'cantidadLitros': e.cantidadLitros,
            'temperaturaCelsius': ctl?.temperaturaCelsius ?? 4.0,
            'tipoEnvase': e.tipoEnvase,
            'estadoOperativo': e.estadoOperativo,
            'updatedAtMs': e.updatedAtMs > 0
                ? e.updatedAtMs
                : e.fechaActualizacion.toUtc().millisecondsSinceEpoch,
            'isDeleted': e.isDeleted,
          };
        }).toList(),
      };

      // Llamada HTTP POST estrictamente FUERA de db.transaction()
      final pushResponse = await _sendPushBatch(payload);
      insertados = (pushResponse['insertados'] as num?)?.toInt() ?? 0;
      actualizados = (pushResponse['actualizados'] as num?)?.toInt() ?? 0;
      conflictosServidorGana =
          (pushResponse['conflictosServidorGana'] as num?)?.toInt() ?? 0;
      serverTimestampMs =
          (pushResponse['timestampServidorMs'] as num?)?.toInt() ??
              serverTimestampMs;

      // Confirmación local por lote estrictamente DENTRO de db.transaction()
      final syncLabel = EstadoSincronizacion.sincronizado.valor;
      await db.transaction(() async {
        for (final p in pendingProductores) {
          if (p.isDeleted) {
            await (db.delete(db.productores)..where((t) => t.id.equals(p.id)))
                .go();
          } else {
            await (db.update(db.productores)..where((t) => t.id.equals(p.id)))
                .write(
              ProductoresCompanion(
                remoteId: Value(p.id),
                syncStatus: const Value(SyncStatus.synced),
                estadoSync: Value(syncLabel),
              ),
            );
          }
        }

        for (final e in pendingEntregas) {
          if (e.isDeleted) {
            await (db.delete(db.entregasLeche)..where((t) => t.id.equals(e.id)))
                .go();
          } else {
            await (db.update(db.entregasLeche)..where((t) => t.id.equals(e.id)))
                .write(
              EntregasLecheCompanion(
                remoteId: Value(e.id),
                syncStatus: const Value(SyncStatus.synced),
                estadoSync: Value(syncLabel),
              ),
            );
            await (db.update(db.controlesCalidad)
                  ..where((t) => t.entregaLecheId.equals(e.id)))
                .write(
              ControlesCalidadCompanion(
                estadoSync: Value(syncLabel),
              ),
            );
          }
        }
      });
    }

    // -------------------------------------------------------------------------
    // PASO 2: PULL (HTTP GET fuera de transacción -> Aplicar LWW + Soft Delete en db.transaction)
    // -------------------------------------------------------------------------
    final pullResponse = await _fetchRemoteChanges(lastSyncMs);
    final remoteProductores =
        (pullResponse['productores'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
    final remoteEntregas =
        (pullResponse['entregas'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
    serverTimestampMs =
        (pullResponse['timestampServidorMs'] as num?)?.toInt() ??
            serverTimestampMs;

    var maxSeenMs = lastSyncMs;
    var descargadosPull = 0;
    final syncLabel = EstadoSincronizacion.sincronizado.valor;

    if (remoteProductores.isNotEmpty || remoteEntregas.isNotEmpty) {
      await db.transaction(() async {
        final rutas = await db.select(db.rutasAcopio).get();
        final rutaDefaultId = rutas.isNotEmpty
            ? rutas.first.id
            : DatabaseSeeder.rutaSanLorenzoId;
        final jornadas = await db.select(db.jornadas).get();
        final jornadaDefaultId = jornadas.isNotEmpty
            ? jornadas.first.id
            : DatabaseSeeder.jornadaHoyId;
        final recolectores = await db.select(db.recolectores).get();
        final recolectorDefaultId = recolectores.isNotEmpty
            ? recolectores.first.id
            : DatabaseSeeder.recCarlosId;

        for (final r in remoteProductores) {
          final id = (r['id'] ?? '').toString();
          if (id.isEmpty) continue;
          final remoteUpdatedMs = (r['updatedAtMs'] as num?)?.toInt() ?? 0;
          final remoteDeleted = (r['isDeleted'] as bool?) ?? false;
          if (remoteUpdatedMs > maxSeenMs) maxSeenMs = remoteUpdatedMs;

          final local = await (db.select(db.productores)
                ..where((t) => t.id.equals(id)))
              .getSingleOrNull();

          if (remoteDeleted) {
            if (local != null) {
              await (db.delete(db.productores)..where((t) => t.id.equals(id)))
                  .go();
              descargadosPull++;
            }
          } else if (local == null ||
              local.syncStatus == SyncStatus.synced ||
              remoteUpdatedMs > local.updatedAtMs) {
            final fechaUtc =
                DateTime.fromMillisecondsSinceEpoch(remoteUpdatedMs, isUtc: true);
            await db.into(db.productores).insertOnConflictUpdate(
                  ProductoresCompanion.insert(
                    id: id,
                    rutaAcopioId: local?.rutaAcopioId ?? rutaDefaultId,
                    codigoProductor: (r['codigoProductor'] ?? 'PROD-$id')
                        .toString(),
                    nombreCompleto: (r['nombreCompleto'] ?? 'Productor')
                        .toString(),
                    documentoIdentidad: local?.documentoIdentidad ?? 'S/D',
                    telefono: Value((r['telefono'] ?? '').toString()),
                    comunidad: (r['comunidad'] ?? 'Tarija').toString(),
                    estadoSync: Value(syncLabel),
                    remoteId: Value(id),
                    syncStatus: const Value(SyncStatus.synced),
                    updatedAtMs: Value(remoteUpdatedMs),
                    isDeleted: const Value(false),
                    fechaCreacion: Value(local?.fechaCreacion ?? fechaUtc),
                    fechaActualizacion: Value(fechaUtc),
                  ),
                );
            descargadosPull++;
          }
        }

        for (final r in remoteEntregas) {
          final id = (r['id'] ?? '').toString();
          if (id.isEmpty) continue;
          final remoteUpdatedMs = (r['updatedAtMs'] as num?)?.toInt() ?? 0;
          final remoteDeleted = (r['isDeleted'] as bool?) ?? false;
          if (remoteUpdatedMs > maxSeenMs) maxSeenMs = remoteUpdatedMs;

          final local = await (db.select(db.entregasLeche)
                ..where((t) => t.id.equals(id)))
              .getSingleOrNull();

          if (remoteDeleted) {
            if (local != null) {
              await (db.delete(db.entregasLeche)..where((t) => t.id.equals(id)))
                  .go();
              descargadosPull++;
            }
          } else if (local == null ||
              local.syncStatus == SyncStatus.synced ||
              remoteUpdatedMs > local.updatedAtMs) {
            final fechaUtc =
                DateTime.fromMillisecondsSinceEpoch(remoteUpdatedMs, isUtc: true);
            var productorId = (r['productorId'] ?? '').toString();

            // Garantiza integridad referencial si la entrega vino desde otro nodo/Swagger
            final prodExiste = productorId.isNotEmpty
                ? await (db.select(db.productores)
                      ..where((t) => t.id.equals(productorId)))
                    .getSingleOrNull()
                : null;
            if (prodExiste == null) {
              final primerProd = await (db.select(db.productores)
                    ..where((t) => t.isDeleted.equals(false))
                    ..limit(1))
                  .getSingleOrNull();
              if (productorId.isEmpty && primerProd != null) {
                productorId = primerProd.id;
              } else {
                if (productorId.isEmpty) productorId = _uuid.v4();
                await db.into(db.productores).insertOnConflictUpdate(
                      ProductoresCompanion.insert(
                        id: productorId,
                        rutaAcopioId: rutaDefaultId,
                        codigoProductor:
                            'PROD-SYNC-${productorId.substring(0, productorId.length >= 6 ? 6 : productorId.length).toUpperCase()}',
                        nombreCompleto:
                            (r['productorNombre'] ?? 'Productor Remoto')
                                .toString(),
                        documentoIdentidad: 'S/D',
                        comunidad: (r['comunidad'] ?? 'Tarija').toString(),
                        estadoSync: Value(syncLabel),
                        remoteId: Value(productorId),
                        syncStatus: const Value(SyncStatus.synced),
                        updatedAtMs: Value(remoteUpdatedMs),
                        isDeleted: const Value(false),
                        fechaCreacion: Value(fechaUtc),
                        fechaActualizacion: Value(fechaUtc),
                      ),
                    );
              }
            }

            final litros = (r['cantidadLitros'] as num?)?.toDouble() ?? 1.0;
            final tempC = (r['temperaturaCelsius'] as num?)?.toDouble() ?? 4.0;

            await db.into(db.entregasLeche).insertOnConflictUpdate(
                  EntregasLecheCompanion.insert(
                    id: id,
                    jornadaId: local?.jornadaId ?? jornadaDefaultId,
                    productorId: productorId,
                    recolectorId: local?.recolectorId ?? recolectorDefaultId,
                    codigoLoteTrazabilidad:
                        (r['codigoLote'] ?? 'LR-TJ-SYNC-$id').toString(),
                    fechaHoraEntrega: local?.fechaHoraEntrega ?? fechaUtc,
                    cantidadLitros: litros,
                    tipoEnvase:
                        (r['tipoEnvase'] ?? 'Bidón Acero Inoxidable').toString(),
                    estadoOperativo:
                        Value((r['estadoOperativo'] ?? 'ACEPTADA').toString()),
                    observaciones: Value(
                      local?.observaciones ?? 'Sincronizado desde servidor central',
                    ),
                    estadoSync: Value(syncLabel),
                    remoteId: Value(id),
                    syncStatus: const Value(SyncStatus.synced),
                    updatedAtMs: Value(remoteUpdatedMs),
                    isDeleted: const Value(false),
                    fechaCreacion: Value(local?.fechaCreacion ?? fechaUtc),
                    fechaActualizacion: Value(fechaUtc),
                  ),
                );

            // Asegura un control de calidad sincronizado para renderizar en UI
            final controlExistente = await (db.select(db.controlesCalidad)
                  ..where((t) => t.entregaLecheId.equals(id))
                  ..orderBy([(t) => OrderingTerm.desc(t.fechaEvaluacion)])
                  ..limit(1))
                .getSingleOrNull();

            if (controlExistente == null) {
              await db.into(db.controlesCalidad).insert(
                    ControlesCalidadCompanion.insert(
                      id: _uuid.v4(),
                      entregaLecheId: id,
                      temperaturaCelsius: tempC,
                      pruebaAlcoholAprobada: true,
                      densidad: 1.031,
                      observaciones: const Value('Control sincronizado'),
                      fechaEvaluacion: fechaUtc,
                      estadoSync: Value(syncLabel),
                      fechaCreacion: Value(fechaUtc),
                      fechaActualizacion: Value(fechaUtc),
                    ),
                  );
            } else {
              await (db.update(db.controlesCalidad)
                    ..where((t) => t.id.equals(controlExistente.id)))
                  .write(
                ControlesCalidadCompanion(
                  temperaturaCelsius: Value(tempC),
                  estadoSync: Value(syncLabel),
                  fechaActualizacion: Value(fechaUtc),
                ),
              );
            }
            descargadosPull++;
          }
        }
      });
    }

    final nextSyncMs =
        serverTimestampMs > maxSeenMs ? serverTimestampMs : maxSeenMs;
    await guardarLastSyncMs(nextSyncMs);

    return SyncCycleResult(
      insertados: insertados,
      actualizados: actualizados,
      conflictosServidorGana: conflictosServidorGana,
      descargadosPull: descargadosPull,
      timestampServidorMs: nextSyncMs,
    );
  }

  Future<Map<String, dynamic>> _sendPushBatch(
    Map<String, Object?> payload,
  ) async {
    final uri = Uri.parse('$_baseUrl/push');
    final response = await _client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Error HTTP ${response.statusCode} en PUSH: ${response.body}',
        uri: uri,
      );
    }

    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> _fetchRemoteChanges(int sinceMs) async {
    final uri = Uri.parse('$_baseUrl/pull?since=$sinceMs');
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Error HTTP ${response.statusCode} en PULL: ${response.body}',
        uri: uri,
      );
    }

    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
