import 'dart:io';
import 'dart:typed_data';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/recall_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/repositories/recall_repository.dart';
import 'package:lactoruta_tarija/domain/usecases/active_recall/evaluar_recuerdo_usecase.dart';
import 'package:lactoruta_tarija/domain/usecases/domain_validation_exception.dart';

void main() {
  for (final (equipo, primero, segundo, nuevo, total) in [
    ('A', 18.0, 10.0, 12.0, 30.0),
    ('B', 14.0, 9.0, 11.0, 25.0)
  ]) {
    test(
        '$equipo · corrección, aviso, anulación y práctica tras reabrir SQLite · $total L',
        () async {
      final dir = await Directory.systemTemp.createTemp('a09');
      AppDatabase abrir() =>
          AppDatabase.forTesting(NativeDatabase(File('${dir.path}/lab.db')),
              seedDemoData: false);
      var db = abrir();
      addTearDown(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
      final finca = await AcopioRepositoryImpl(database: db)
          .inicializarPrimeraFinca(
              nombreFinca: 'Laboratorio $equipo', municipio: 'San Lorenzo');
      final g = GestionGanaderaRepositoryImpl(database: db);
      await g.guardarConfiguracionPerfil(
          perfil: PerfilUsuario.productor,
          modo: ModoOperacion.real,
          productorActivoId: finca);
      expect(await g.getRegistrosOrdeno(), isEmpty);
      Future<RegistroOrdenoModel> alta(int hora, double litros) =>
          g.registrarOrdeno(
              productorId: finca,
              fechaUtc: DateTime.utc(2026, 12, 15, hora),
              turno: hora == 10 ? TurnoOrdeno.manana : TurnoOrdeno.tarde,
              litros: litros,
              vacasEnOrdeno: 2,
              destino: DestinoOrdeno.porAsignar);
      final error = throwsA(isA<DomainValidationException>());
      await alta(10, primero);
      await expectLater(alta(10, primero), error);
      final o = await alta(20, segundo);
      Future<void> cambiar(double valor, {String? otra}) => g.editarOrdeno(
          id: o.id,
          productorId: otra ?? finca,
          litros: valor,
          anteriores: segundo);
      for (final valor in [0.0, -1.0, double.nan, double.infinity, 5001.0]) {
        await expectLater(cambiar(valor), error);
      }
      await expectLater(cambiar(nuevo, otra: 'Otra finca'), error);
      final cambio =
          g.observarOrdenos().first.timeout(const Duration(seconds: 4));
      await cambiar(nuevo);
      await cambio;
      await expectLater(cambiar(nuevo + 2), error);
      final tercero = await alta(22, 3.5);
      await g.eliminarOrdeno(tercero.id);
      final recall = RecallRepositoryImpl(database: db);
      final tarjeta = (await recall.getTarjetas()).first;
      expect(tarjeta.respuestaOficial, '23 L');
      await EvaluarRecuerdoUseCase(recall)(EvaluarRecuerdoParams(
          tarjeta: tarjeta,
          respuestaUsuario: '24',
          resultado: ResultadoAutoevaluacionRecall.olvidado));
      final imagen = Uint8List.fromList([10, 20, 30]);
      await CapturaCampo(db).guardar('animal:lab', imagen);
      await expectLater(CapturaCampo(db).guardar('animal:lab', Uint8List(0)),
          throwsFormatException);
      await db.close();
      db = abrir();
      final lista = await GestionGanaderaRepositoryImpl(database: db)
          .getRegistrosOrdeno();
      expect(lista.map((r) => r.litros), unorderedEquals([primero, nuevo]));
      expect(lista.fold<double>(0, (n, r) => n + r.litros), total);
      expect(
          (await db
                  .customSelect(
                      'SELECT accion FROM bitacora_ordeno ORDER BY id')
                  .get())
              .map((r) => r.read<String>('accion')),
          ['corregido', 'anulado']);
      final reabierto = RecallRepositoryImpl(database: db);
      expect((await reabierto.getHistorialReciente()).single.respuestaUsuario,
          '24');
      expect((await reabierto.getTarjetas()).first.vecesOlvidada, 1);
      expect(await CapturaCampo(db).foto('animal:lab'), imagen);
    });
  }
}
