import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/usecases/domain_validation_exception.dart';

void main() {
  test('declaración persiste aparte, limita litros y permite anulación',
      () async {
    final directory = await Directory.systemTemp.createTemp('lactoruta-decl-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/producer.sqlite');
    var database = AppDatabase.forTesting(
      NativeDatabase(file),
      seedDemoData: false,
    );
    final productorId =
        await AcopioRepositoryImpl(database: database).inicializarPrimeraFinca(
      nombreFinca: 'Finca de laboratorio',
      municipio: 'San Lorenzo',
    );
    final repository = GestionGanaderaRepositoryImpl(database: database);
    final now = DateTime.now().toUtc();
    final ordeno = await repository.registrarOrdeno(
      productorId: productorId,
      fechaUtc: now,
      turno: TurnoOrdeno.manana,
      litros: 30,
      vacasEnOrdeno: 1,
      destino: DestinoOrdeno.porAsignar,
    );
    final declaracion = await repository.registrarDeclaracionEntrega(
      productorId: productorId,
      fechaHoraUtc: now,
      litros: 25,
      compradorNombre: 'Comprador de prueba',
      origenOrdenoId: ordeno.id,
    );

    expect(declaracion.precioPactadoBs, isNull);
    expect(declaracion.estaVigente, isTrue);
    await database.close();

    database = AppDatabase.forTesting(
      NativeDatabase(file),
      seedDemoData: false,
    );
    addTearDown(database.close);
    final reopened = GestionGanaderaRepositoryImpl(database: database);
    final saved = await reopened.getDeclaracionesEntrega(
      productorId: productorId,
    );
    expect(saved, hasLength(1));
    expect(saved.single.id, declaracion.id);
    expect(saved.single.origenOrdenoId, ordeno.id);
    expect(saved.single.precioPactadoBs, isNull);
    await expectLater(
      reopened.eliminarOrdeno(ordeno.id),
      throwsA(isA<DomainValidationException>()),
    );

    final operations = await database.customSelect('''
      SELECT
        (SELECT COUNT(*) FROM entregas_leche WHERE productor_id = ?) AS recepciones,
        (SELECT COUNT(*) FROM liquidaciones_entregas WHERE productor_id = ?) AS liquidaciones
    ''', variables: [
      Variable.withString(productorId),
      Variable.withString(productorId),
    ]).getSingle();
    expect(operations.read<int>('recepciones'), 0);
    expect(operations.read<int>('liquidaciones'), 0);

    await expectLater(
      reopened.registrarDeclaracionEntrega(
        productorId: productorId,
        fechaHoraUtc: now,
        litros: 6,
        origenOrdenoId: ordeno.id,
      ),
      throwsA(isA<DomainValidationException>()),
    );

    await expectLater(
      reopened.actualizarDeclaracionEntrega(
        declaracionId: declaracion.id,
        productorId: productorId,
        fechaHoraUtc: now,
        litros: 31,
        origenOrdenoId: ordeno.id,
      ),
      throwsA(isA<DomainValidationException>()),
    );
    final edited = await reopened.actualizarDeclaracionEntrega(
      declaracionId: declaracion.id,
      productorId: productorId,
      fechaHoraUtc: now,
      litros: 20,
      compradorNombre: 'Comprador actualizado',
      precioPactadoBs: 3.8,
      origenOrdenoId: ordeno.id,
    );
    expect(edited.litros, 20);
    expect(edited.precioPactadoBs, 3.8);
    await expectLater(
      reopened.registrarDeclaracionEntrega(
        productorId: productorId,
        fechaHoraUtc: now,
        litros: 11,
        origenOrdenoId: ordeno.id,
      ),
      throwsA(isA<DomainValidationException>()),
    );

    await reopened.anularDeclaracionEntrega(
      declaracionId: declaracion.id,
      productorId: productorId,
    );
    final afterCancellation = await reopened.getDeclaracionesEntrega(
      productorId: productorId,
    );
    expect(afterCancellation.single.estaVigente, isFalse);

    final replacement = await reopened.registrarDeclaracionEntrega(
      productorId: productorId,
      fechaHoraUtc: now,
      litros: 30,
      origenOrdenoId: ordeno.id,
    );
    expect(replacement.litros, 30);
  });
}
