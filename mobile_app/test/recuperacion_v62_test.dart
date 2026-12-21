import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/services/jornada_sync.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';

void main() {
  test(
      'Sin red conserva cambios y evidencia, reintenta sin duplicar al reabrir',
      () async {
    final dir = await Directory.systemTemp.createTemp('reintento-');
    addTearDown(() => dir.delete(recursive: true));
    AppDatabase abrir() =>
        AppDatabase.forTesting(NativeDatabase(File('${dir.path}/reintento.db')),
            seedDemoData: false);
    var conectado = false;
    final recibidos = <String, dynamic>{};
    var enviados = 0;
    var intentos = 0;
    JornadaSync crear(AppDatabase db) =>
        JornadaSync(db, client: MockClient((req) async {
          if (req.method == 'GET') {
            return http.Response(
                '{"org":"valle","user":"uno","farm":"sur","role":"productor"}',
                200);
          }
          intentos++;
          if (!conectado) throw http.ClientException('Sin red');
          final cambios =
              jsonDecode(utf8.decode(req.bodyBytes))['changes'] as List;
          enviados += cambios.length;
          for (final item in cambios) {
            recibidos['${item["type"]}/${item["data"]["id"]}'] = {
              'rev': 1,
              'data': item['data']
            };
          }
          return http.Response.bytes(utf8.encode(jsonEncode(recibidos)), 200);
        }), intervalo: const Duration(milliseconds: 120));
    var db = abrir();
    final p = await AcopioRepositoryImpl(database: db)
        .inicializarPrimeraFinca(nombreFinca: 'Valle', municipio: 'Tarija');
    final g = GestionGanaderaRepositoryImpl(database: db);
    final now = DateTime.now().toUtc();
    final o = await g.registrarOrdeno(
        productorId: p,
        fechaUtc: now,
        turno: TurnoOrdeno.manana,
        litros: 15,
        vacasEnOrdeno: 1,
        destino: DestinoOrdeno.porAsignar);
    await g.registrarDeclaracionEntrega(
        productorId: p,
        fechaHoraUtc: now,
        litros: 12,
        origenOrdenoId: o.id,
        compradorNombre: 'Quesería');
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    await CapturaCampo(db).guardar('animal:lab', bytes);
    var sync = crear(db);
    Future<bool> login() => sync.conectar(
        'https://ejemplo.invalid', 'a' * 32, p, (_) async => true);
    expect(await login(), true);
    expect(sync.estado, contains('se enviará cuando vuelva la conexión'));
    sync.dispose();
    await db.close();
    db = abrir();
    sync = crear(db);
    addTearDown(db.close);
    addTearDown(sync.dispose);
    expect(await CapturaCampo(db).foto('animal:lab'), bytes);
    expect(await login(), true);
    conectado = true;
    for (int i = 0; i < 30 && sync.estado != 'Recibido por el centro'; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 35));
    }
    expect(intentos, greaterThanOrEqualTo(3));
    expect(sync.estado, 'Recibido por el centro');
    expect(await sync.actualizar(), isTrue);
    expect(enviados, 2);
    expect(
        (await db.select(db.entregasDeclaradas).get()).single.syncStatus.index,
        0);
    expect(recibidos.keys, hasLength(2));
  });
}
