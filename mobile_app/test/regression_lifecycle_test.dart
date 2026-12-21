import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';

import 'widget/test_app_factory.dart';

Future<AppDatabase> _configuredDatabase() async {
  final db = emptyTestDatabase();
  final producerId =
      await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
    nombreFinca: 'Finca de pruebas',
    municipio: 'San Lorenzo',
  );
  SharedPreferences.setMockInitialValues({
    ...testSharedPreferences,
    'lactoruta.setup.productor.v1': producerId,
  });
  return db;
}

void main() {
  testWidgets('Resize móvil y panel ancho sin errores de ciclo de vida',
      (tester) async {
    setTestViewport(tester, const Size(360, 800));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = await _configuredDatabase();
    addTearDown(db.close);

    await tester.pumpWidget(testLactoRutaApp(db));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'móvil 360x800');
    tester.view.physicalSize = const Size(412, 915);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'móvil 412x915');
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'escritorio 1440x900');
    tester.view.physicalSize = const Size(360, 800);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'móvil tras resize');
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'escritorio 1024x768');
    tester.view.physicalSize = const Size(1366, 768);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'escritorio 1366x768');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Navegación unificada conserva estado al cambiar de módulo',
      (tester) async {
    setTestViewport(tester, const Size(1280, 800));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = await _configuredDatabase();
    addTearDown(db.close);

    await tester.pumpWidget(testLactoRutaApp(db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Negocio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fab_nuevo_ordeno')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ordeno_litros_field')), '45');
    await tester.tap(find.byKey(const Key('btn_guardar_ordeno')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Acopio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recepciones').last);
    await tester.pumpAndSettle();
    expect(find.text('Importar CSV'), findsOneWidget);

    await tester.tap(find.text('Transformar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fab_nueva_elaboracion')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_guardar_elaboracion')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mi campo').last);
    await tester.pumpAndSettle();
    expect(find.text('Capacitación'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Reconstrucción de la raíz no desmonta proveedores activos',
      (tester) async {
    setTestViewport(tester, const Size(1440, 900));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = await _configuredDatabase();
    addTearDown(db.close);

    await tester.pumpWidget(testLactoRutaApp(db));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Negocio').last);
    await tester.pumpAndSettle();
    await tester.pumpWidget(testLactoRutaApp(db));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
