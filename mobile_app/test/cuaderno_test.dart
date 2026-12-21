import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/cuaderno_repository.dart';
import 'package:lactoruta_tarija/data/services/comprobante_pdf_service.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'widget/test_app_factory.dart';

void main() {
  test(
      'Medición individual es única por día y no duplica el ordeño de la finca',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final p = await AcopioRepositoryImpl(database: db)
        .inicializarPrimeraFinca(nombreFinca: 'Pruebas', municipio: 'Tarija');
    final r = CuadernoRepository(db);
    final g = GestionGanaderaRepositoryImpl(database: db);
    final a = await g.registrarAnimal(
        productorId: p,
        codigoIdentificacion: 'TJ-01',
        nombre: 'Luna',
        raza: 'Criolla',
        fechaNacimientoUtc: DateTime.utc(2020),
        estadoProductivo: EstadoProductivoAnimal.enOrdeno);
    final fecha = DateTime.now();
    await r.medir(p, a.id, fecha, 12.5);
    await expectLater(r.medir(p, a.id, fecha, 13), throwsA(anything));
    expect((await r.historial(a.id)).single.litros, 12.5);
    expect(await g.getRegistrosOrdeno(productorId: p), isEmpty);
  });

  test('Dos confirmaciones simultáneas de deuda generan un solo gasto',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final p = await AcopioRepositoryImpl(database: db)
        .inicializarPrimeraFinca(nombreFinca: 'Pruebas', municipio: 'Tarija');
    final r = CuadernoRepository(db);
    final id = await r.agendar(
        p, 'Por pagar', 'Compra de forraje', DateTime.now(),
        centavos: 1525);
    final respuestas = await Future.wait(List.generate(2, (_) async {
      try {
        await r.realizar(p, id);
        return true;
      } on StateError {
        return false;
      }
    }));
    expect(respuestas.where((v) => v).length, 1);
    expect(
        (await GestionGanaderaRepositoryImpl(database: db).getGastos())
            .single
            .montoBs,
        15.25);
    expect((await r.cargar(p)).tareas.single.hecha, isTrue);
  });
  testWidgets('Agenda con teclado y balance en pantalla pequeña', (t) async {
    setTestViewport(t, const Size(360, 800));
    addTearDown(t.view.reset);
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final p = await AcopioRepositoryImpl(database: db)
        .inicializarPrimeraFinca(nombreFinca: 'Pruebas', municipio: 'Tarija');
    SharedPreferences.setMockInitialValues(
        {...testSharedPreferences, 'lactoruta.setup.productor.v1': p});
    await t.pumpWidget(testLactoRutaApp(db));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.last);
      await t.pumpAndSettle();
      await t.tap(f.last);
      await t.pumpAndSettle();
    }

    await tap(find.text('Mi campo'));
    await tap(find.text('Agenda de campo'));
    await tap(find.byKey(const Key('nueva_tarea')));
    t.view.viewInsets = const FakeViewPadding(bottom: 290);
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('titulo_tarea')), 'Revisar bomba');
    await tap(find.text('Guardar actividad'));
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    expect(find.text('Revisar bomba'), findsOneWidget);
    await tap(find.text('Completar'));
    await tap(find.byTooltip('Volver'));
    await tap(find.text('Estado de cuenta'));
    expect(find.text('Cobros reales'), findsOneWidget);
    await tap(find.text('Mes'));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
  });
  test('Estado de cuenta paginado y QR individual en documentos reales',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final pdf = ComprobantePdfService();
    final bytes = await pdf.estadoCuenta(
        '17/12/2026', List.generate(60, (i) => ('Recibo $i', 'Bs 12')));
    expect(bytes.length, greaterThan(500));
    final animal = AnimalHatoModel(
        id: 'a',
        productorId: 'p',
        codigoIdentificacion: 'TJ-31',
        nombre: 'Prueba',
        raza: 'Criolla',
        fechaNacimientoUtc: DateTime.utc(2020),
        estadoProductivo: EstadoProductivoAnimal.enOrdeno,
        totalPartos: 1);
    expect((await pdf.arete(animal)).length, greaterThan(500));
  });
}
