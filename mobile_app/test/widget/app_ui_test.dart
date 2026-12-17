import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

    expect(find.text('Buen día, Finca Esperanza'), findsOneWidget);
    expect(find.byKey(const Key('unified_bottom_navigation')), findsOneWidget);
    expect(find.textContaining('Clima en vivo'), findsOneWidget);

    await tester.tap(find.text('Mi Finca').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fab_nuevo_ordeno')), findsOneWidget);

    await tester.tap(find.text('Acopio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entregas').last);
    await tester.pumpAndSettle();
    expect(find.text('Importar CSV'), findsOneWidget);

    await tester.tap(find.text('Más').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculadora de campo'));
    await tester.pumpAndSettle();
    expect(find.text('Pago de leche'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Panel de administración en 1440x900 sin overflow',
      (tester) async {
    setTestViewport(tester, const Size(1440, 900));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(testSharedPreferences);
    final database = emptyTestDatabase();
    addTearDown(database.close);

    await tester.pumpWidget(testLactoRutaApp(database));
    await tester.pumpAndSettle();
    expect(find.text('LactoRuta Tarija'), findsOneWidget);
    expect(find.text('Buen día, Finca de prueba'), findsOneWidget);
    expect(find.text('Nuevo registro'), findsOneWidget);

    await tester.tap(find.text('Acopio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entregas').last);
    await tester.pumpAndSettle();
    expect(find.text('Importar CSV'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
