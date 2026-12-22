import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app_factory.dart';

void main() {
  testWidgets('Inicio rápido y navegación unificada en 360x800',
      (tester) async {
    setTestViewport(tester, const Size(360, 800));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final database = emptyTestDatabase();
    addTearDown(database.close);

    await tester.pumpWidget(testLactoRutaApp(database));
    await tester.pumpAndSettle();
    expect(find.text('Tu finca, lista para empezar'), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('setup_name_field')), 'Finca Esperanza');
    await tester.enterText(find.byKey(const Key('setup_price_field')), '3.75');
    await tester.tap(find.byKey(const Key('setup_start_button')));
    await tester.pumpAndSettle();

    expect(
        find.textContaining(
            RegExp(r'^(Buen día|Buenas tardes|Buenas noches), Finca Esperanza$')),
        findsOneWidget);
    expect(find.byKey(const Key('unified_bottom_navigation')), findsOneWidget);
    expect(find.textContaining('Pronóstico'), findsOneWidget);

    await tester.tap(find.text('Negocio').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fab_nuevo_ordeno')), findsOneWidget);

    await tester.tap(find.text('Acopio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recepciones').last);
    await tester.pumpAndSettle();
    expect(find.text('Importar CSV'), findsOneWidget);

    await tester.tap(find.text('Mi campo').last);
    await tester.pumpAndSettle();
    final calc = find.text('Calculadora de campo');
    await tester.ensureVisible(calc);
    await tester.pumpAndSettle();
    await tester.tap(calc);
    await tester.pumpAndSettle();
    expect(find.text('Pago de leche'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Registrar entrega propia la guarda como declaración y permite anularla',
      (tester) async {
    setTestViewport(tester, const Size(360, 800));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final database = emptyTestDatabase();
    addTearDown(database.close);

    await tester.pumpWidget(testLactoRutaApp(database));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('setup_name_field')), 'Finca de prueba');
    await tester.tap(find.byKey(const Key('setup_start_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('registrar_action_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Declarar entrega'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('declaracion_litros_field')), '25');
    await tester.enterText(find.byKey(const Key('declaracion_comprador_field')),
        'Comprador local');
    await tester.tap(find.byKey(const Key('guardar_declaracion_button')));
    await tester.pumpAndSettle();

    final rows =
        await database.customSelect('SELECT * FROM entregas_declaradas').get();
    expect(rows, hasLength(1));
    expect(rows.single.read<double>('litros'), 25);
    expect(rows.single.readNullable<double>('precio_pactado_bs'), isNull);
    expect(rows.single.read<String>('estado'), 'DECLARADA');
    final counts = await database.customSelect('''
      SELECT
        (SELECT COUNT(*) FROM entregas_leche) AS recepciones,
        (SELECT COUNT(*) FROM liquidaciones_entregas) AS liquidaciones
    ''').getSingle();
    expect(counts.read<int>('recepciones'), 0);
    expect(counts.read<int>('liquidaciones'), 0);

    await tester.tap(find.byTooltip('Actividad').last);
    await tester.pumpAndSettle();
    expect(find.text('Entrega declarada'), findsOneWidget);
    expect(find.textContaining('Comprador local'), findsOneWidget);
    await tester.tap(find.text('Entrega declarada'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('editar_declaracion_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('declaracion_litros_field')), '24');
    await tester.enterText(find.byKey(const Key('declaracion_comprador_field')),
        'Comprador actualizado');
    await tester.tap(find.byKey(const Key('guardar_declaracion_button')));
    await tester.pumpAndSettle();

    final edited = await database
        .customSelect('SELECT * FROM entregas_declaradas')
        .getSingle();
    expect(edited.read<double>('litros'), 24);
    expect(edited.readNullable<String>('comprador_nombre'),
        'Comprador actualizado');

    await tester.tap(find.text('Entrega declarada'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('anular_declaracion_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anular').last);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 200));

    final estado = await database
        .customSelect(
          'SELECT estado FROM entregas_declaradas',
        )
        .getSingle();
    expect(estado.read<String>('estado'), 'ANULADA');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Omitir configuración no crea finca, animales ni ordeños',
      (tester) async {
    setTestViewport(tester, const Size(360, 800));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final database = emptyTestDatabase();
    addTearDown(database.close);

    await tester.pumpWidget(testLactoRutaApp(database));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup_skip_button')));
    await tester.pumpAndSettle();

    final counts = await database.customSelect('''
      SELECT
        (SELECT COUNT(*) FROM productores) AS productores,
        (SELECT COUNT(*) FROM animales_hato) AS animales,
        (SELECT COUNT(*) FROM registros_ordeno) AS ordenos
    ''').getSingle();
    expect(counts.read<int>('productores'), 0);
    expect(counts.read<int>('animales'), 0);
    expect(counts.read<int>('ordenos'), 0);

    await tester.tap(find.text('Negocio').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Completa primero'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Panel de administración en 1440x900 sin overflow',
      (tester) async {
    setTestViewport(tester, const Size(1440, 900));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = emptyTestDatabase();
    addTearDown(database.close);
    final fincaId =
        await AcopioRepositoryImpl(database: database).inicializarPrimeraFinca(
      nombreFinca: 'Finca de prueba',
      municipio: 'San Lorenzo',
    );
    SharedPreferences.setMockInitialValues({
      ...testSharedPreferences,
      'lactoruta.setup.productor.v1': fincaId,
    });

    await tester.pumpWidget(testLactoRutaApp(database));
    await tester.pumpAndSettle();
    expect(find.text('LactoRuta Tarija'), findsOneWidget);
    expect(
        find.textContaining(
            RegExp(r'^(Buen día|Buenas tardes|Buenas noches), Finca de prueba$')),
        findsOneWidget);
    expect(find.text('Registrar'), findsOneWidget);

    await tester.tap(find.text('Negocio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acopio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recepciones').last);
    await tester.pumpAndSettle();
    expect(find.text('Importar CSV'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
