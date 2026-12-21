import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/recall_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/estado_sincronizacion.dart';
import 'package:lactoruta_tarija/domain/repositories/recall_repository.dart';
import 'package:lactoruta_tarija/domain/usecases/active_recall/evaluar_recuerdo_usecase.dart';

void main() {
  group('SQLite / Drift CRUD completo, cascada y persistencia tras reinicio',
      () {
    test('CRUD completo + control adicional + borrado en cascada en memoria',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = AcopioRepositoryImpl(database: db);
      addTearDown(db.close);

      // 1. Read inicial (semillas de demostración + jornadas)
      final jornadas = await repo.getJornadas();
      final iniciales = await repo.getEntregasConCalidad();
      expect(jornadas.length, greaterThanOrEqualTo(2));
      expect(iniciales.length, 5);
      expect(
        iniciales.every((e) => e.estadoSync == EstadoSincronizacion.pendiente),
        isTrue,
      );

      // 2. Create productor local (RF01)
      final prod = await repo.crearProductorLocal(
        rutaAcopioId: DatabaseSeeder.rutaSanLorenzoId,
        nombreCompleto: 'Rosaura Gutiérrez',
        comunidad: 'San Mateo',
        documentoIdentidad: '5099881 TJ',
      );
      expect(prod.estadoSync, EstadoSincronizacion.pendiente);

      await db.customStatement(
          "INSERT INTO registros_ordeno(id,productor_id,fecha_utc,turno,litros,vacas_en_ordeno,destino) VALUES('ordeno-local-test',?,0,'MANANA',100,1,'POR_ASIGNAR')",
          [prod.id]);
      // 3. Create entrega + control de calidad inicial (RF03)
      final entregaId = await repo.crearEntrega(
        jornadaId: DatabaseSeeder.jornadaHoyId,
        productorId: prod.id,
        recolectorId: DatabaseSeeder.recCarlosId,
        codigoLoteTrazabilidad: 'LR-TJ-20261209-099',
        origenOrdenoId: 'ordeno-local-test',
        cantidadLitros: 72.5,
        tipoEnvase: 'Bidón Acero Inoxidable',
        estadoOperativo: EstadoOperativoEntrega.aceptada,
        observaciones: 'Entrega de prueba local',
        temperaturaCelsius: 4.1,
        pruebaAlcoholAprobada: true,
        densidad: 1.031,
      );

      var lista = await repo.getEntregasConCalidad();
      final creada = lista.firstWhere((e) => e.id == entregaId);
      expect(creada.cantidadLitros, 72.5);
      expect(creada.estadoOperativo, EstadoOperativoEntrega.aceptada);
      expect(creada.origenOrdenoId, 'ordeno-local-test');
      expect(creada.estadoSync, EstadoSincronizacion.pendiente);
      expect(creada.controlesCalidad.length, 1);

      // 4. Registrar control de calidad adicional (RF09 + RF10)
      await repo.registrarControlCalidadAdicional(
        entregaId: entregaId,
        temperaturaCelsius: 8.8,
        pruebaAlcoholAprobada: true,
        densidad: 1.029,
        nuevoEstadoOperativo: EstadoOperativoEntrega.observada,
        observaciones: 'Segunda verificación al llegar al centro',
      );
      lista = await repo.getEntregasConCalidad();
      final conDosControles = lista.firstWhere((e) => e.id == entregaId);
      expect(conDosControles.controlesCalidad.length, 2);
      expect(
        conDosControles.estadoOperativo,
        EstadoOperativoEntrega.observada,
      );

      // 5. Update entrega (RF07)
      await repo.actualizarEntrega(
        entregaId: entregaId,
        controlId: conDosControles.controlCalidad.id,
        jornadaId: DatabaseSeeder.jornadaHoyId,
        productorId: prod.id,
        recolectorId: DatabaseSeeder.recCarlosId,
        codigoLoteTrazabilidad: 'LR-TJ-20261209-099',
        cantidadLitros: 78.0,
        tipoEnvase: 'Bidón Aluminio Alimenticio',
        estadoOperativo: EstadoOperativoEntrega.aceptada,
        observaciones: 'Volumen corregido',
        temperaturaCelsius: 4.5,
        pruebaAlcoholAprobada: true,
        densidad: 1.031,
      );
      lista = await repo.getEntregasConCalidad();
      final editada = lista.firstWhere((e) => e.id == entregaId);
      expect(editada.cantidadLitros, 78.0);
      expect(editada.estadoOperativo, EstadoOperativoEntrega.aceptada);
      expect(editada.estadoSync, EstadoSincronizacion.pendiente);

      // 6. Delete + verificación ON DELETE CASCADE (RF08)
      await repo.eliminarEntrega(entregaId);
      final controlesRestantes = await (db.select(db.controlesCalidad)
            ..where((t) => t.entregaLecheId.equals(entregaId)))
          .get();
      expect(controlesRestantes, isEmpty);
    });

    test('persiste datos reales en archivo SQLite tras cerrar y reabrir la BD',
        () async {
      final tmpDir = await Directory.systemTemp.createTemp('lactoruta_db_');
      final dbFile = File('${tmpDir.path}/lactoruta_persist_test.sqlite');
      addTearDown(() async {
        if (await tmpDir.exists()) {
          await tmpDir.delete(recursive: true);
        }
      });

      // Sesión 1: crear entrega y guardar ejercicio Active Recall
      final db1 = AppDatabase.forTesting(NativeDatabase(dbFile));
      final repo1 = AcopioRepositoryImpl(database: db1);
      final recallRepo1 = RecallRepositoryImpl(database: db1);
      final evaluarRecuerdo1 = EvaluarRecuerdoUseCase(recallRepo1);

      final entregaId = await repo1.crearEntrega(
        jornadaId: DatabaseSeeder.jornadaHoyId,
        productorId: DatabaseSeeder.prodJuanCarlosId,
        recolectorId: DatabaseSeeder.recCarlosId,
        codigoLoteTrazabilidad: 'LR-TJ-20261209-123',
        cantidadLitros: 95.0,
        tipoEnvase: 'Bidón Acero Inoxidable',
        estadoOperativo: EstadoOperativoEntrega.aceptada,
        observaciones: 'Persistencia tras reinicio',
        temperaturaCelsius: 3.8,
        pruebaAlcoholAprobada: true,
        densidad: 1.032,
      );

      final tarjetas1 = await recallRepo1.getTarjetas();
      await evaluarRecuerdo1(
        EvaluarRecuerdoParams(
          tarjeta: tarjetas1.first,
          respuestaUsuario: 'Verificar temperatura, alcohol, densidad y envase',
          resultado: ResultadoAutoevaluacionRecall.facil,
        ),
      );

      // Cerrar por completo la base de datos (simula cierre total de la app)
      await db1.close();

      // Sesión 2: reabrir el mismo archivo SQLite desde cero
      final db2 = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db2.close);
      final repo2 = AcopioRepositoryImpl(database: db2);
      final recallRepo2 = RecallRepositoryImpl(database: db2);

      final entregasReabiertas = await repo2.getEntregasConCalidad();
      final encontrada =
          entregasReabiertas.where((e) => e.id == entregaId).toList();
      expect(encontrada.length, 1);
      expect(encontrada.first.codigoLoteTrazabilidad, 'LR-TJ-20261209-123');
      expect(encontrada.first.cantidadLitros, 95.0);
      expect(encontrada.first.estadoSync, EstadoSincronizacion.pendiente);

      final historialReabierto = await recallRepo2.getHistorialReciente();
      expect(historialReabierto.length, 1);
      expect(historialReabierto.first.autoevaluacion, 'Fácil');
    });
  });
}
