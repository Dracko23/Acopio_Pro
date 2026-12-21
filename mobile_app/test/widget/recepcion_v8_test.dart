import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/borradores.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'test_app_factory.dart';

void main() {
  testWidgets(
      'Buscar entre dos productores separa volumen y control de la recepción',
      (t) async {
    setTestViewport(t, const Size(360, 800));
    addTearDown(t.view.reset);
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final a = AcopioRepositoryImpl(database: db);
    final p = await a.inicializarPrimeraFinca(
        nombreFinca: 'Los Pinos', municipio: 'San Lorenzo');
    final fila = (await db.select(db.productores).get()).single;
    final jornada = (await db.select(db.jornadas).get()).single.id;
    final q = await a.crearProductorLocal(
        rutaAcopioId: fila.rutaAcopioId,
        nombreCompleto: 'Los Olivos',
        comunidad: 'Erquis',
        documentoIdentidad: '');
    SharedPreferences.setMockInitialValues({
      ...testSharedPreferences,
      'lactoruta.setup.productor.v1': p,
      'lactoruta.setup.operacion.v1': 'centroAcopio'
    });
    await t.pumpWidget(testLactoRutaApp(db));
    await t.pumpAndSettle();
    Future<void> toca(Finder f) async {
      await t.ensureVisible(f.last);
      await t.pumpAndSettle();
      await t.tap(f.last);
      await t.pumpAndSettle();
    }

    Future<void> cambiar(String nombre) async {
      await toca(find.text('Buscar productor'));
      await toca(find.textContaining('$nombre ·'));
    }

    await toca(find.text('Recibir leche'));
    await cambiar('Los Pinos');
    final litros = find.byKey(const Key('form_litros_field'));
    await t.enterText(litros, '24,5');
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('form_temp_field')), '4');
    await t.pumpAndSettle();
    await cambiar('Los Olivos');
    expect(find.text('24,5'), findsNothing);
    expect(find.text('4'), findsNothing);
    await t.enterText(litros, '12');
    await t.pumpAndSettle();
    await cambiar('Los Pinos');
    expect(find.text('24,5'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect((await Borradores(db).leer('recepcion:$jornada:${q.id}'))['litros'],
        '12');
    expect(await db.select(db.entregasLeche).get(), isEmpty);
    expect(t.takeException(), isNull);
  });
}
