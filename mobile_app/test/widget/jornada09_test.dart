import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/recall_repository_impl.dart';
import 'test_app_factory.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';

void main() {
  testWidgets(
      'Hoy · coma decimal, doble toque, corregir en historial y practicar en 360 px',
      (t) async {
    setTestViewport(t, const Size(360, 800));
    addTearDown(t.view.reset);
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final id = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
        nombreFinca: 'Finca del ensayo', municipio: 'San Lorenzo');
    SharedPreferences.setMockInitialValues(
        {...testSharedPreferences, 'lactoruta.setup.productor.v1': id});
    await t.pumpWidget(testLactoRutaApp(db));
    await t.pumpAndSettle();
    Finder k(String s) => find.byKey(Key(s));
    Future<void> pulsar(Finder f, {bool dos = false}) async {
      expect(f, findsWidgets);
      await t.ensureVisible(f.last);
      await t.pumpAndSettle();
      final pos = t.getCenter(f.last);
      await t.tap(f.last);
      if (dos) await t.tapAt(pos);
      await t.pumpAndSettle();
    }

    for (final qty in ['18,0', '10']) {
      await pulsar(find.text('Anotar ordeño'));
      await t.enterText(k('ordeno_litros_field'), qty);
      await t.enterText(k('ordeno_vacas_field'), '2');
      await pulsar(k('btn_guardar_ordeno'), dos: true);
    }
    final g = GestionGanaderaRepositoryImpl(database: db);
    expect(await g.getRegistrosOrdeno(), hasLength(2));
    await pulsar(find.text('Historial de ordeños'));
    await pulsar(find.textContaining('10.0 L ·'));
    await pulsar(find.text('Editar litros'));
    await t.enterText(k('editar_ordeno_litros'), '0');
    await pulsar(k('confirmar_edicion_ordeno'));
    expect(find.textContaining('Ingresa más de'), findsOneWidget);
    await t.enterText(k('editar_ordeno_litros'), '12,0');
    await pulsar(k('confirmar_edicion_ordeno'));
    expect(find.textContaining('12.0 L ·'), findsOneWidget);
    expect((await g.getRegistrosOrdeno()).map((e) => e.litros),
        unorderedEquals([18, 12]));
    await pulsar(find.text('Mi campo'));
    await pulsar(find.text('Capacitación'));
    await pulsar(find.text('Practicar sin internet'));
    await t.enterText(k('recall_respuesta_field'), '23 L');
    await t.pumpAndSettle();
    await pulsar(find.text('Ver solución'));
    await pulsar(find.text('Bien'));
    expect(
        (await RecallRepositoryImpl(database: db).getHistorialReciente())
            .single
            .respuestaUsuario,
        '23 L');
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'Mi campo · el productor confirma el arete antes de abrir el historial',
      (t) async {
    setTestViewport(t, const Size(360, 800));
    addTearDown(t.view.reset);
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final id = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
        nombreFinca: 'Laboratorio', municipio: 'San Lorenzo');
    await GestionGanaderaRepositoryImpl(database: db).registrarAnimal(
        productorId: id,
        codigoIdentificacion: 'TJ-01',
        nombre: 'Luna',
        raza: 'Criolla',
        fechaNacimientoUtc: DateTime.utc(2020),
        estadoProductivo: EstadoProductivoAnimal.enOrdeno);
    SharedPreferences.setMockInitialValues(
        {...testSharedPreferences, 'lactoruta.setup.productor.v1': id});
    await t.pumpWidget(testLactoRutaApp(db));
    await t.pumpAndSettle();
    Future<void> tocar(String texto) async {
      final f = find.text(texto).last;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    for (final titulo in [
      'Mi campo',
      'Ganado',
      'Identificar animal',
      'Escribir código'
    ]) {
      await tocar(titulo);
    }
    final campo = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextFormField));
    await t.enterText(campo, 'TJ-O1');
    await t.pumpAndSettle();
    expect(find.textContaining('Escribe el código exacto'), findsOneWidget);
    await t.enterText(campo, 'TJ-01');
    await t.pumpAndSettle();
    await tocar('Confirmar animal');
    expect(find.text('Sin datos'), findsNWidgets(2));
    await tocar('Añadir nota privada');
    await t.enterText(
        find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'Revisar arete');
    await tocar('Guardar nota');
    expect(find.text('Revisar arete'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
