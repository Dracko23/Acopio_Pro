import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/repositories/trabajo_campo.dart';
import 'package:lactoruta_tarija/data/services/herramientas.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/presentation/screens/trabajo_campo.dart';
import 'widget/test_app_factory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Distancias, parcelas, privacidad y ausencia de saltos al reanudar',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final r = TrabajoRepository(db, 'A'), otra = TrabajoRepository(db, 'B');
    const a = (lat: 0.0, lon: 0.0),
        b = (lat: 0.0, lon: .001),
        c = (lat: .001, lon: .001),
        d = (lat: .001, lon: 0.0);
    expect(distanciaCampo(a, b), closeTo(111.2, .1));
    expect(superficieCampo([a, b, c, d]), closeTo(12364, 3));
    final lista = [
      for (final (i, p) in [a, b, c, d].indexed)
        (pos: p, ms: 1000 + i, tramo: i ~/ 2)
    ];
    final id = await r.guardar(
        tipo: 'ruta', nombre: 'Lote A', puntos: lista, cerrar: false);
    await expectLater(
        otra.guardar(id: id, nombre: 'B', tipo: 'ruta', puntos: lista),
        throwsFormatException);
    await r.guardar(
        id: id, tipo: 'ruta', nombre: 'A', puntos: lista, segundos: 12);
    final t = (await r.historial()).single;
    expect(t.metros, closeTo(222.4, .1));
    expect(t.cerrado, isTrue);
    expect(jsonDecode(exportarTrabajo(t))['features'], hasLength(2));
    expect(await otra.historial(), isEmpty);
    await expectLater(
        r.guardar(id: id, nombre: 'A', tipo: 'ruta', puntos: lista),
        throwsFormatException);
    await r.borrar(id);
    await r.guardar(tipo: 'parcela', nombre: 'Parcela 1', puntos: lista);
    final geo = jsonDecode(exportarTrabajo((await r.historial()).single));
    expect(geo['features'][0]['geometry']['coordinates'][0], hasLength(5));
    await expectLater(
        r.guardar(tipo: 'parcela', nombre: 'F', puntos: lista.take(2).toList()),
        throwsFormatException);
  });
  test('Límites del audio y error de escritura conservan lo guardado',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final repo = CapturaCampo(db);
    await repo.guardarAudio('animal:x', Uint8List(200));
    await expectLater(repo.guardarAudio('animal:x', Uint8List(500001)),
        throwsFormatException);
    await db.customStatement(
        "CREATE TRIGGER sin_espacio BEFORE INSERT ON notas_audio BEGIN SELECT RAISE(ABORT,'sin espacio'); END");
    await expectLater(
        repo.guardarAudio('animal:x', Uint8List(300)), throwsA(anything));
    expect((await repo.audio('animal:x'))!.length, 200);
    await repo.quitarAudio('animal:x');
    expect(await repo.audio('animal:x'), isNull);
  });
  for (final gps in [false, true]) {
    testWidgets('Trabajo con GPS $gps · sin brújula ni seguimiento sin permiso',
        (t) async {
      final db = emptyTestDatabase();
      addTearDown(db.close);
      final llamadas = <String>[];
      final mock = t.binding.defaultBinaryMessenger;
      mock.setMockMethodCallHandler(Herramientas.canal, (call) async {
        llamadas.add(call.method);
        return switch (call.method) {
          'capacidades' => {
              'GPS': gps,
              'Acelerómetro': true,
              'Magnetómetro': false
            },
          'autorizar' => false,
          'muestra' => {'bateria': 77},
          _ => null
        };
      });
      addTearDown(
          () => mock.setMockMethodCallHandler(Herramientas.canal, null));
      await t.pumpWidget(MaterialApp(
          home: Scaffold(body: TrabajoCampo(TrabajoRepository(db, 'A')))));
      await t.pumpAndSettle();
      expect(find.textContaining('brújula'), findsNothing);
      if (gps) {
        await t.tap(find.text('Iniciar recorrido'));
        await t.pumpAndSettle();
        await t.tap(find.text('Usar GPS'));
        await t.pumpAndSettle();
        expect(find.textContaining('sin permiso'), findsOneWidget);
      } else {
        expect(find.textContaining('GPS no disponible'), findsOneWidget);
      }
      expect(llamadas, isNot(contains('iniciar')));
      expect((await TrabajoRepository(db, 'A').historial()), isEmpty);
    });
  }
}
