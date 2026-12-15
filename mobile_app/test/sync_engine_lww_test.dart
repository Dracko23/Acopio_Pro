import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/sync_engine.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Actividad 7 — SyncEngine Bidireccional (PUSH/PULL, LWW y Soft Delete)',
      () {
    test(
      'creación/edición offline asigna SyncStatus y updatedAtMs UTC, y PUSH elimina físicamente pendingDelete tras 200 OK',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = AcopioRepositoryImpl(database: db);

        // 1. Crear entrega offline -> pendingInsert + updatedAtMs UTC
        final entregaId = await repo.crearEntrega(
          jornadaId: DatabaseSeeder.jornadaHoyId,
          productorId: DatabaseSeeder.prodJuanCarlosId,
          recolectorId: DatabaseSeeder.recCarlosId,
          codigoLoteTrazabilidad: 'LR-TJ-20261215-701',
          cantidadLitros: 64.0,
          tipoEnvase: 'Bidón Acero Inoxidable',
          estadoOperativo: EstadoOperativoEntrega.aceptada,
          observaciones: 'Creada offline en San Lorenzo',
          temperaturaCelsius: 3.9,
          pruebaAlcoholAprobada: true,
          densidad: 1.031,
        );

        final filaCreada = await (db.select(db.entregasLeche)
              ..where((t) => t.id.equals(entregaId)))
            .getSingle();
        expect(filaCreada.syncStatus, SyncStatus.pendingInsert);
        expect(filaCreada.updatedAtMs, greaterThan(0));
        expect(filaCreada.isDeleted, isFalse);

        // 2. Primer PUSH exitoso marca todo como synced
        final pushedPayloads = <Map<String, dynamic>>[];
        final mockClient = MockClient((request) async {
          if (request.method == 'POST' && request.url.path.endsWith('/push')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            pushedPayloads.add(body);
            final entregas = body['entregas'] as List<dynamic>;
            final productores = body['productores'] as List<dynamic>;
            return http.Response(
              jsonEncode({
                'insertados': entregas.length + productores.length,
                'actualizados': 0,
                'conflictosServidorGana': 0,
                'timestampServidorMs':
                    DateTime.now().toUtc().millisecondsSinceEpoch,
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({
              'productores': const <Object>[],
              'entregas': const <Object>[],
              'timestampServidorMs':
                  DateTime.now().toUtc().millisecondsSinceEpoch,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final engine = SyncEngine(
          db: db,
          baseUrl: 'http://localhost:5050/api/sync',
          httpClient: mockClient,
        );

        final res1 = await engine.synchronize();
        expect(res1.insertados, greaterThan(0));

        final filaSync = await (db.select(db.entregasLeche)
              ..where((t) => t.id.equals(entregaId)))
            .getSingle();
        expect(filaSync.syncStatus, SyncStatus.synced);
        expect(filaSync.remoteId, entregaId);

        // 3. Editar entrega ya sincronizada -> pendingUpdate + updatedAtMs mayor
        final entregaModel = (await repo.getEntregasConCalidad())
            .firstWhere((e) => e.id == entregaId);
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await repo.actualizarEntrega(
          entregaId: entregaId,
          controlId: entregaModel.controlCalidad.id,
          jornadaId: DatabaseSeeder.jornadaHoyId,
          productorId: DatabaseSeeder.prodJuanCarlosId,
          recolectorId: DatabaseSeeder.recCarlosId,
          codigoLoteTrazabilidad: 'LR-TJ-20261215-701',
          cantidadLitros: 71.5,
          tipoEnvase: 'Bidón Acero Inoxidable',
          estadoOperativo: EstadoOperativoEntrega.aceptada,
          observaciones: 'Editada offline',
          temperaturaCelsius: 4.1,
          pruebaAlcoholAprobada: true,
          densidad: 1.031,
        );

        final filaEditada = await (db.select(db.entregasLeche)
              ..where((t) => t.id.equals(entregaId)))
            .getSingle();
        expect(filaEditada.syncStatus, SyncStatus.pendingUpdate);
        expect(filaEditada.updatedAtMs, greaterThanOrEqualTo(filaSync.updatedAtMs));

        // 4. Eliminar entrega ya sincronizada -> Soft Delete (isDeleted=true, pendingDelete)
        await repo.eliminarEntrega(entregaId);
        final visibles = await repo.getEntregasConCalidad();
        expect(visibles.any((e) => e.id == entregaId), isFalse);

        final filaSoftDeleted = await (db.select(db.entregasLeche)
              ..where((t) => t.id.equals(entregaId)))
            .getSingleOrNull();
        expect(filaSoftDeleted, isNotNull);
        expect(filaSoftDeleted!.isDeleted, isTrue);
        expect(filaSoftDeleted.syncStatus, SyncStatus.pendingDelete);

        // 5. Segundo PUSH confirma Soft Delete -> borrado físico definitivo en SQLite
        await engine.synchronize();
        final ultimoPushEntregas =
            pushedPayloads.last['entregas'] as List<dynamic>;
        expect(
          ultimoPushEntregas.any(
            (e) =>
                (e as Map<String, dynamic>)['id'] == entregaId &&
                e['isDeleted'] == true,
          ),
          isTrue,
        );

        final trasConfirmacion = await (db.select(db.entregasLeche)
              ..where((t) => t.id.equals(entregaId)))
            .getSingleOrNull();
        expect(trasConfirmacion, isNull);
      },
    );

    test(
      'PULL resuelve conflictos Last-Write-Wins (LWW) por updatedAtMs y propaga isDeleted=true desde servidor',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = AcopioRepositoryImpl(database: db);

        // Marcar semillas como sincronizadas para aislar la prueba PULL
        await db.update(db.productores).write(
              const ProductoresCompanion(
                syncStatus: Value(SyncStatus.synced),
                estadoSync: Value('SINCRONIZADO'),
              ),
            );
        await db.update(db.entregasLeche).write(
              const EntregasLecheCompanion(
                syncStatus: Value(SyncStatus.synced),
                estadoSync: Value('SINCRONIZADO'),
              ),
            );

        // Preparar conflicto LWW en entrega1: local editada en t=2000, servidor en t=5000 (gana servidor)
        await (db.update(db.entregasLeche)
              ..where((t) => t.id.equals(DatabaseSeeder.entrega1Id)))
            .write(
          const EntregasLecheCompanion(
            cantidadLitros: Value(50.0),
            syncStatus: Value(SyncStatus.pendingUpdate),
            estadoSync: Value('PENDIENTE'),
            updatedAtMs: Value(2000),
          ),
        );

        final mockClient = MockClient((request) async {
          if (request.method == 'POST' && request.url.path.endsWith('/push')) {
            return http.Response(
              jsonEncode({
                'insertados': 0,
                'actualizados': 0,
                'conflictosServidorGana': 1,
                'timestampServidorMs': 5000,
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          // PULL devuelve entrega1 actualizada con t=5000 (más reciente) y entrega2 con isDeleted=true
          return http.Response(
            jsonEncode({
              'productores': const <Object>[],
              'entregas': [
                {
                  'id': DatabaseSeeder.entrega1Id,
                  'codigoLote': 'LR-TJ-20261215-LWW1',
                  'productorId': DatabaseSeeder.prodJuanCarlosId,
                  'productorNombre': 'Juan Carlos Méndez',
                  'comunidad': 'Erquis',
                  'cantidadLitros': 99.5,
                  'temperaturaCelsius': 3.6,
                  'tipoEnvase': 'Tanque Frío Móvil',
                  'estadoOperativo': 'ACEPTADA',
                  'updatedAtMs': 5000,
                  'isDeleted': false,
                },
                {
                  'id': DatabaseSeeder.entrega2Id,
                  'codigoLote': 'LR-TJ-20261215-DEL2',
                  'productorId': DatabaseSeeder.prodMariaElenaId,
                  'productorNombre': 'María Elena Flores',
                  'comunidad': 'Canasmoro',
                  'cantidadLitros': 40.0,
                  'temperaturaCelsius': 4.0,
                  'tipoEnvase': 'Bidón Acero Inoxidable',
                  'estadoOperativo': 'ACEPTADA',
                  'updatedAtMs': 5000,
                  'isDeleted': true,
                },
              ],
              'timestampServidorMs': 5000,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final engine = SyncEngine(
          db: db,
          baseUrl: 'http://localhost:5050/api/sync',
          httpClient: mockClient,
        );

        final res = await engine.synchronize(lastSyncMsOverride: 0);
        expect(res.conflictosServidorGana, 1);
        expect(res.descargadosPull, 2);

        // Gana la versión del servidor (99.5 L, t=5000, synced)
        final ent1 = await (db.select(db.entregasLeche)
              ..where((t) => t.id.equals(DatabaseSeeder.entrega1Id)))
            .getSingle();
        expect(ent1.cantidadLitros, 99.5);
        expect(ent1.updatedAtMs, 5000);
        expect(ent1.syncStatus, SyncStatus.synced);

        // Soft Delete remoto propagado: entrega2 eliminada localmente
        final ent2 = await (db.select(db.entregasLeche)
              ..where((t) => t.id.equals(DatabaseSeeder.entrega2Id)))
            .getSingleOrNull();
        expect(ent2, isNull);
        expect(
          (await repo.getEntregasConCalidad())
              .any((e) => e.id == DatabaseSeeder.entrega2Id),
          isFalse,
        );
      },
    );
  });
}
