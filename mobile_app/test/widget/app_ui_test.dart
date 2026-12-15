import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/main.dart';

void main() {
  testWidgets(
      'LactoRutaApp renderiza las 4 pestañas sin overflow y oculta criterio en Active Recall',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(LactoRutaApp(database: db));
    await tester.pumpAndSettle();

    // 1. Inicio operativo
    expect(find.text('LactoRuta Tarija'), findsOneWidget);
    expect(find.text('Registrar entrega'), findsOneWidget);

    // 2. Pestaña Entregas + búsqueda
    await tester.tap(find.text('Entregas'));
    await tester.pumpAndSettle();
    expect(find.text('Entregas de leche'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('registros_search_field')),
      'Erquis',
    );
    await tester.pumpAndSettle();
    expect(find.text('Juan Carlos Méndez'), findsOneWidget);

    // 3. Pestaña Productores
    await tester.tap(find.text('Productores'));
    await tester.pumpAndSettle();
    expect(find.text('Productores lecheros'), findsOneWidget);

    // 4. Pestaña Calidad (Verificación Operativa de Calidad / Active Recall)
    await tester.tap(find.text('Calidad'));
    await tester.pumpAndSettle();
    expect(find.text('Verificación Operativa de Calidad'), findsAtLeast(1));
    // En fase oculta, los botones de autoevaluación NO deben existir aún
    expect(find.byKey(const Key('recall_eval_bien')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('recall_respuesta_field')),
      'Temperatura, alcohol y densidad',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('recall_revelar_btn')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('recall_eval_bien')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Desmonta el árbol para liberar streams Drift antes de db.close()
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
