import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:lactoruta_tarija/domain/usecases/ganaderia/ficha_campo.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/cuaderno_repository.dart';
import 'package:lactoruta_tarija/data/services/clima_service.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'widget/test_app_factory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Arete exacto, borroso, desconocido, repetido y QR de otra finca',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final p = await AcopioRepositoryImpl(database: db)
        .inicializarPrimeraFinca(nombreFinca: 'Pruebas', municipio: 'Tarija');
    final g = GestionGanaderaRepositoryImpl(database: db);
    final a = await g.registrarAnimal(
        productorId: p,
        codigoIdentificacion: 'TJ-01',
        nombre: 'Luna',
        raza: 'Criolla',
        fechaNacimientoUtc: DateTime.utc(2020),
        estadoProductivo: EstadoProductivoAnimal.enOrdeno);
    expect(identificarArete([a], p, 'tj-01'), a);
    for (final valor in ['', 'TJ-O1', 'TJ-90', 'lr7/r/${a.id}']) {
      expect(identificarArete([a], p, valor), isNull);
    }
    expect(identificarArete([a, a], p, 'TJ-01'), isNull);
    expect(identificarArete([a], 'otra', 'lr7/a/${a.id}'), isNull);
    expect(identificarArete([a], p, 'lr7/a/${a.id}'), a);
    final r = CuadernoRepository(db);
    final fecha = DateTime(2026, 1, 30);
    await r.medir(p, a.id, fecha, 0);
    await r.medir(p, a.id, DateTime(2026, 1, 20), 14);
    final lista = await r.historial(a.id);
    expect(
        produccionAnimal(lista, fecha, 7), (dias: 7, cantidad: 1, litros: 0.0));
    expect(produccionAnimal(lista, fecha, 30),
        (dias: 30, cantidad: 2, litros: 14.0));
    expect(produccionAnimal(lista, fecha, 7, desfase: 14).cantidad, 0);
    expect(await g.getRegistrosOrdeno(), isEmpty);
    await r.guardarNotaAnimal(
        p, a.id, 'Observación', Uint8List.fromList([1, 2]));
    expect((await r.notasAnimal(p, a.id)).single.imagen, [1, 2]);
    expect(await r.notasAnimal('otra', a.id), isEmpty);
    expect(await db.customSelect('SELECT * FROM cola_fotos').get(), isEmpty);
  });
  test('Venta directa y consumo no admiten repartir dos veces el ordeño',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final p = await AcopioRepositoryImpl(database: db)
        .inicializarPrimeraFinca(nombreFinca: 'Pruebas', municipio: 'Tarija');
    final g = GestionGanaderaRepositoryImpl(database: db);
    final o = await g.registrarOrdeno(
        productorId: p,
        fechaUtc: DateTime.now().toUtc(),
        turno: TurnoOrdeno.manana,
        litros: 30,
        vacasEnOrdeno: 1,
        destino: DestinoOrdeno.porAsignar);
    final r = CuadernoRepository(db);
    await r.destinar(p, o.id, 'Venta directa', 25, 'Venta de prueba',
        importeCent: 12500);
    await r.destinar(p, o.id, 'Consumo familiar', 5, 'Casa');
    await expectLater(
        r.destinar(p, o.id, 'Descarte', 1, 'Otro'), throwsFormatException);
    expect((await g.getRegistrosOrdeno()).single.libres, 0);
    final movimientos = (await r.cargar(p)).ventas;
    expect(movimientos.map((v) => v.total), unorderedEquals([12500, 0]));
    expect(movimientos.singleWhere((v) => v.total > 0).cantidad, 25);
    expect(movimientos.singleWhere((v) => v.total == 0).cantidad, 5);
  });
  test('Pronóstico sin red con caché vacía y antigua, separada por sitio',
      () async {
    SharedPreferences.setMockInitialValues({});
    final c =
        ClimaService(client: MockClient((req) async => http.Response('', 503)));
    final error = throwsA(isA<ClimaServiceException>());
    await expectLater(c.pronostico(0, 0), error);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'pronostico.0.000.0.000',
        jsonEncode({
          'hora': DateTime.now()
              .subtract(const Duration(days: 2))
              .millisecondsSinceEpoch,
          'datos': {
            'current': {'time': '2026-01-01T00:00'},
            'hourly': {'time': []},
            'daily': {'time': []}
          }
        }));
    final d = await c.pronostico(0, 0);
    expect(d.cache, isTrue);
    expect(DateTime.now().difference(d.guardado).inHours,
        greaterThanOrEqualTo(48));
    await expectLater(c.pronostico(1, 1), error);
  });
}
