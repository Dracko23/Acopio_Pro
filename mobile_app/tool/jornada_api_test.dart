import 'dart:convert';
import 'package:lactoruta_tarija/data/repositories/red_campo.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/services/jornada_sync.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';

void main() {
  test('PostgreSQL, cuatro SQLite, fotos, permisos y reintentos', () async {
    const url = 'http://127.0.0.1:5167';
    String token(int i) => Platform.environment['LAB_$i']!;
    final dbs = List.generate(
        4,
        (_) => AppDatabase.forTesting(NativeDatabase.memory(),
            seedDemoData: false));
    final sync = dbs.map((d) => JornadaSync(d)).toList();
    final agro =
        dbs.map((d) => GestionGanaderaRepositoryImpl(database: d)).toList();
    final acopio = dbs.map((d) => AcopioRepositoryImpl(database: d)).toList();
    addTearDown(() async {
      for (final s in sync) {
        s.dispose();
      }
      for (final db in dbs) {
        await db.close();
      }
    });
    final ids = await Future.wait(acopio.map((a) => a.inicializarPrimeraFinca(
        nombreFinca: 'Laboratorio', municipio: 'San Lorenzo')));
    final fecha = DateTime.now().toUtc();
    final animal = await agro.first.registrarAnimal(
        productorId: ids.first,
        codigoIdentificacion: 'L-14',
        nombre: 'Luna',
        raza: 'Criolla',
        fechaNacimientoUtc: DateTime.utc(2021),
        estadoProductivo: EstadoProductivoAnimal.enOrdeno);
    final jpeg = await File('assets/campo/hato.jpg').readAsBytes();
    await CapturaCampo(dbs.first).guardar('animal:${animal.id}', jpeg);
    final o = await agro.first.registrarOrdeno(
        productorId: ids.first,
        fechaUtc: fecha,
        turno: TurnoOrdeno.manana,
        litros: 30,
        vacasEnOrdeno: 1,
        destino: DestinoOrdeno.porAsignar);
    final d = await agro.first.registrarDeclaracionEntrega(
        productorId: ids.first,
        fechaHoraUtc: fecha,
        litros: 25,
        origenOrdenoId: o.id);
    expect((await http.get(Uri.parse('$url/api/v62/sesion'))).statusCode, 401);
    for (final (i, s) in sync.indexed) {
      expect(
          await s.conectar(
              url, token([0, 1, 3, 4][i]), ids[i], (_) async => true),
          true,
          reason: s.estado);
      expect(await s.actualizar(), true, reason: s.estado);
    }
    expect((await agro[1].getDeclaracionesEntrega()).single.id, d.id);
    expect(await agro[2].getDeclaracionesEntrega(), isEmpty);
    expect(await agro[1].getAnimales(), isEmpty);
    expect((await agro.last.getAnimales()).single.codigoIdentificacion, 'L-14');
    expect(await CapturaCampo(dbs.last).foto('animal:${animal.id}'), jpeg);
    expect(sync.last.administrador, isTrue);
    expect(await sync.last.resumenTecnico(), contains('Fotos en espera: 0'));
    final j = (await dbs[1].select(dbs[1].jornadas).get()).single;
    final e = await acopio[1].crearEntrega(
        jornadaId: j.id,
        productorId: ids[1],
        recolectorId: j.recolectorId,
        codigoLoteTrazabilidad: 'LAB-01',
        cantidadLitros: 25,
        tipoEnvase: 'Acero',
        estadoOperativo: EstadoOperativoEntrega.aceptada,
        observaciones: '',
        temperaturaCelsius: 4,
        pruebaAlcoholAprobada: true,
        densidad: 1.03,
        litrosRechazados: 2,
        motivoRechazo: 'Envase',
        declaracionId: d.id);
    final l = await agro[1].crearLiquidacionEntrega(
        entregaId: e,
        productorId: ids[1],
        compradorId: '',
        nombreComprador: 'Centro',
        fechaEntregaUtc: fecha,
        litros: 23,
        precioPactadoBs: 5);
    await agro[1].registrarMovimientoPago(
        liquidacionId: l.id,
        montoBs: 50,
        metodoPago: 'Caja',
        referenciaComprobante: 'A12',
        perfilSolicitante: PerfilUsuario.plantaQueseria);
    final foto = await File('assets/campo/hato.jpg').readAsBytes();
    await CapturaCampo(dbs[1]).guardar('recepcion:$e', foto);
    for (final i in [1, 0, 0, 1]) {
      expect(await sync[i].actualizar(), true, reason: sync[i].estado);
    }
    expect((await agro.first.getLiquidaciones()).single.saldoPendienteBs, 65);
    expect((await acopio.first.getEntregasConCalidad()).single.litrosAceptados,
        23);
    expect(await CapturaCampo(dbs[0]).foto('recepcion:$e'), foto);
    expect(await CapturaCampo(dbs[2]).foto('recepcion:$e'), isNull);
    final cambio = await File('assets/campo/queso.jpg').readAsBytes();
    await CapturaCampo(dbs[1]).guardar('recepcion:$e', cambio);
    for (final i in [1, 0, 2]) {
      expect(await sync[i].actualizar(), true, reason: sync[i].estado);
    }
    expect(await CapturaCampo(dbs[0]).foto('recepcion:$e'), cambio);
    expect(await CapturaCampo(dbs[2]).foto('recepcion:$e'), isNull);
    expect(sync.first.administrador, isFalse);
    await expectLater(sync.first.resumenTecnico(), throwsStateError);
    final headers = {
      'authorization': 'Bearer ${token(2)}',
      'Content-Type': 'application/json'
    };
    final identity = jsonDecode(
        (await http.get(Uri.parse('$url/api/v62/sesion'), headers: headers))
            .body);
    Future<int> post(Map<String, dynamic> args) async =>
        (await http.post(Uri.parse('$url/api/v62/jornada'),
                headers: headers, body: jsonEncode({...identity, ...args})))
            .statusCode;
    expect(await post({'org': 'norte', 'changes': []}), 403);
    expect(
        await post({
          'changes': [
            {'type': 'pago'}
          ]
        }),
        403);
    expect(
        await post({
          'changes': [
            {
              'type': 'recepcion',
              'rev': 0,
              'data': {'id': e}
            }
          ]
        }),
        409);
    final nueva = await agro.first.registrarDeclaracionEntrega(
        productorId: ids.first,
        fechaHoraUtc: fecha,
        litros: 3,
        origenOrdenoId: o.id);
    expect(await sync.first.actualizar(), isTrue);
    expect(await sync.last.actualizar(), isTrue);
    Future<void> editar(int i, double litros) async {
      await agro[i].actualizarDeclaracionEntrega(
          declaracionId: nueva.id,
          productorId: ids[i],
          fechaHoraUtc: fecha,
          litros: litros,
          origenOrdenoId: o.id);
    }

    for (final local in [false, true]) {
      await editar(0, local ? 3 : 4);
      await editar(3, local ? 1 : 2);
      expect(await sync.first.actualizar(), isTrue, reason: sync.first.estado);
      expect(await sync.last.actualizar(), isFalse);
      final cambio = sync.last.diferencia;
      expect(cambio, isNotNull, reason: sync.last.estado);
      await sync.last.resolver(cambio!, usarLocal: local);
      expect(sync.last.diferencia, isNull, reason: sync.last.estado);
      expect(await sync.first.actualizar(), isTrue, reason: sync.first.estado);
      for (final i in [0, 3]) {
        expect(
            (await agro[i].getDeclaracionesEntrega())
                .singleWhere((v) => v.id == nueva.id)
                .litros,
            local ? 1 : 4);
      }
    }
    expect(
        (await dbs.last.customSelect('SELECT * FROM decisiones_entrega').get())
            .length,
        2);
    final red = dbs.map(RedCampo.new).toList();
    final postRed = await red.first.crear(
        texto: 'Ejemplo de cierre de camino',
        tema: 'Caminos afectados',
        alias: 'Ejemplo',
        municipio: 'San Lorenzo',
        comunidad: 'Laboratorio',
        departamento: 'Tarija',
        org: sync.first.organizacion,
        formato: 'foto',
        archivo: jpeg,
        lat: -21.4331,
        lon: -64.8263);
    await red.first.crear(
        texto: 'Privado del laboratorio',
        tema: 'Pregunta',
        alias: 'L',
        municipio: 'San Lorenzo',
        comunidad: 'Laboratorio',
        departamento: 'Tarija');
    for (final i in [0, 1, 2, 3, 0, 1]) {
      expect(await sync[i].actualizar(), isTrue, reason: sync[i].estado);
    }
    final ficha = (await red[1].leer()).single;
    expect(ficha.p.id, postRed);
    expect(ficha.datos['lat'], -21.4);
    expect(await red[1].archivo(postRed), jpeg);
    expect(await red[2].leer(), isEmpty);
    await red[1].comentar(ficha, 'Gracias por avisar', 'Centro');
    await red[1].util(ficha);
    await red[1].util(ficha);
    for (final i in [1, 0, 0, 3]) {
      expect(await sync[i].actualizar(), isTrue, reason: sync[i].estado);
    }
    final regreso =
        (await red.first.leer()).singleWhere((f) => f.p.id == postRed);
    expect(regreso.p.respuestas.single.contenido, 'Gracias por avisar');
    expect(regreso.p.votosUtiles, 1);
    await expectLater(red[1].ocultar(ficha, eliminar: true), throwsStateError);
    await red[1].ocultar(ficha, eliminar: false);
    for (final i in [1, 3]) {
      expect(await sync[i].actualizar(), isTrue);
    }
    final reportada = (await red.last.leer()).single;
    expect(reportada.datos['denunciada'], 1);
    await red.last.ocultar(reportada, eliminar: true, administrador: true);
    for (final i in [3, 0, 1]) {
      expect(await sync[i].actualizar(), isTrue);
    }
    expect(
        (await red.first.leer()).single.p.problema, 'Privado del laboratorio');
    expect(await red.first.archivo(postRed), isNull);
    sync.first.salir();
    expect(
        await sync.first.conectar(url, token(3), ids.first, (_) async => true),
        false);
  });
}
